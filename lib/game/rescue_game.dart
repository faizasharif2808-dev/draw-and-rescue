import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/levels.dart';
import '../services/audio.dart';
import '../services/progress.dart';
import '../services/voice.dart';
import 'accessories.dart';
import 'effects.dart';
import 'hazards.dart';
import 'tutorial.dart';

class RescueGame extends Forge2DGame with DragCallbacks {
  RescueGame(int start, {this.daily = false}) : level = ValueNotifier<int>(start);

  final ValueNotifier<int> level;
  final extras = <Component>[]; // rocks and hint
  final jumped = <double>{};
  final result = ValueNotifier<int?>(null); // stars, 0 means failed
  final inkLeft = ValueNotifier<double>(1);

  double get maxInk =>
      const [14.0, 11.0, 9.0][Progress.difficulty] * levels[level.value].ink;
  double get walkSpeed => Progress.speed * (levels[level.value].ice ? 1.35 : 1);
  final bool daily; // bonus round: no stars saved
  int fails = 0;
  bool shieldUsed = false;

  Chick? chick;
  final lines = <DrawnLine>[];
  DrawnLine? current;
  double inkUsed = 0;
  bool walking = false;
  bool finished = false;
  double stuckTime = 0;
  int? pendingStars; // popup waits so the player sees the celebration
  double waitTime = 0;
  double hopTime = 0;
  double lastX = -4.5;
  final scenery = <Component>[];
  SpriteComponent? background;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await images.loadAll([
      'chick_body.png',
      'duck_body.png',
      'bunny_body.png',
      'background_snow.png',
      'background_night.png',
      'hen.png',
      'ground.png',
      'rock.png',
      'water.png',
      'background.png',
    ]);
    await FlameAudio.audioCache.loadAll([
      'draw.wav',
      'jump.wav',
      'win.wav',
      'fail.wav',
      'music.wav',
    ]);
    background = SpriteComponent(
      sprite: Sprite(images.fromCache('background.png')),
      size: size,
    );
    camera.backdrop.add(background!);
    camera.viewfinder.visibleGameSize = Vector2(12, 7);
    _buildLevel();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    background?.size = size;
  }

  // Levels 1-3 garden, 4-6 snow, 7-10 night.
  String get theme => level.value < 10
      ? 'background.png'
      : (level.value < 20 ? 'background_snow.png' : 'background_night.png');

  bool get snowy => level.value >= 10 && level.value < 20;

  void _buildLevel() {
    Audio.setTrack(
      level.value < 10
          ? 'music.wav'
          : (level.value < 20 ? 'music_snow.wav' : 'music_night.wav'),
    );
    final data = levels[level.value];
    background?.sprite = Sprite(images.fromCache(theme));
    for (final item in scenery) {
      item.removeFromParent();
    }
    scenery
      ..clear()
      ..addAll([
        Ground(-14, data.leftEdge, 1.5),
        Ground(data.rightEdge, 14, data.henGround),
        Hen(position: Vector2(4.5, data.henGround - 0.45)),
        if (data.water) Water(data.leftEdge, data.rightEdge),
        for (final x in data.spikes)
          Spikes(x, x < 0 ? 1.5 : data.henGround),
        for (final x in data.hurdles)
          Hurdle(x, x < 0 ? 1.5 : data.henGround),
      ]);
    world.addAll(scenery);
    reset();
  }

  void nextLevel() {
    fails = 0;
    level.value = (level.value + 1) % levels.length;
    _buildLevel();
  }

  void _addChick() {
    chick = Chick();
    world.add(chick!);
  }

  void go() {
    if (finished || walking) return;
    Audio.play('jump.wav');
    walking = true;
    for (final rock in extras.whereType<Rock>()) {
      rock.armed = true;
    }
  }

  void reset() {
    chick?.removeFromParent();
    for (final line in lines) {
      line.removeFromParent();
    }
    lines.clear();
    current = null;
    inkUsed = 0;
    inkLeft.value = 1;
    stuckTime = 0;
    lastX = -4.5;
    walking = false;
    finished = false;
    result.value = null;
    pendingStars = null;
    for (final item in extras) {
      item.removeFromParent();
    }
    jumped.clear();
    shieldUsed = false;
    extras
      ..clear()
      ..addAll([for (final x in levels[level.value].rocks) Rock(x)]);
    if (level.value == 0) extras.add(Tutorial());
    world.addAll(extras);
    _addChick();
    if (fails >= 2 && Progress.autoHint) showHint();
    Voice.say(levels[level.value].tip);
  }

  void undo() {
    if (walking || finished || lines.isEmpty) return;
    final line = lines.removeLast();
    for (var i = 1; i < line.points.length; i++) {
      inkUsed -= line.points[i - 1].distanceTo(line.points[i]);
    }
    inkLeft.value = 1 - inkUsed / maxInk;
    line.removeFromParent();
  }

  void skip() {
    Progress.setSkipped(level.value);
    nextLevel();
  }

  void showHint() {
    if (walking || finished || extras.any((e) => e is Hint)) return;
    final hint = Hint(levels[level.value]);
    extras.add(hint);
    world.add(hint);
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (walking || finished || inkUsed >= maxInk) return;
    Audio.startMusic();
    Audio.play('draw.wav');
    for (final hand in extras.whereType<Tutorial>()) {
      hand.removeFromParent();
    }
    current = DrawnLine(screenToWorld(event.canvasPosition));
    lines.add(current!);
    world.add(current!);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    final line = current;
    if (line == null) return;
    final point = screenToWorld(event.canvasEndPosition);
    final length = line.points.last.distanceTo(point);
    if (length < 0.15 || inkUsed + length > maxInk) return;
    inkUsed += length;
    line.points.add(point);
    inkLeft.value = 1 - inkUsed / maxInk;
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    if (current != null && level.value == 0) Voice.say('Now tap go!');
    current?.makeSolid();
    current = null;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final c = chick;
    if (c == null || !c.isLoaded) return;
    final stars = pendingStars;
    if (stars != null) {
      waitTime -= dt;
      hopTime -= dt;
      if (stars > 0 && hopTime <= 0) {
        c.body.linearVelocity = Vector2(0, -3);
        hopTime = 0.65;
      }
      if (waitTime <= 0) {
        pendingStars = null;
        _showResult(stars);
      }
    }
    if (!walking) return;

    c.body.linearVelocity = Vector2(walkSpeed, c.body.linearVelocity.y);

    final data = levels[level.value];
    final position = c.body.position;
    // Jump when a hurdle is just ahead.
    for (final x in data.hurdles) {
      final gap = x - position.x;
      if (gap > 0 && gap < walkSpeed * 0.53 && jumped.add(x)) {
        c.body.linearVelocity = Vector2(walkSpeed, -4.5);
        Audio.play('jump.wav');
      }
    }

    var hit = false;
    for (final rock in extras.whereType<Rock>()) {
      if (rock.hits(position)) {
        // The umbrella saves the chick once in each try.
        if (Progress.accessory == 'umbrella' && !shieldUsed) {
          shieldUsed = true;
          rock.removeFromParent();
          continue;
        }
        hit = true;
      }
      rock.watch(position.x, dt, walkSpeed, data.wind);
    }

    for (final x in data.spikes) {
      final ground = x < 0 ? 1.5 : data.henGround;
      if ((position.x - x).abs() < 0.4 && position.y > ground - 0.5) {
        hit = true;
      }
    }

    if ((position.x - lastX).abs() > 0.1) {
      lastX = position.x;
      stuckTime = 0;
    } else {
      stuckTime += dt;
    }

    if (hit) {
      Audio.play('fail.wav');
      _finish(0);
    } else if (position.x > 3.9 && position.y < data.henGround) {
      c.body.linearVelocity = Vector2.zero();
      final needed = Vector2(
        data.rightEdge - data.leftEdge,
        data.henGround - 1.5,
      ).length +
          data.rocks.length * 1.5;
      final ratio = inkUsed / needed;
      Audio.play('win.wav');
      _finish(ratio <= 1.4 ? 3 : (ratio <= 1.9 ? 2 : 1));
    } else if (position.y > (data.water ? 2.4 : 4) || stuckTime > 3) {
      Audio.play('fail.wav');
      _finish(0);
    }
  }

  void _finish(int stars) {
    walking = false;
    finished = true;
    pendingStars = stars;
    waitTime = stars > 0 ? 1.6 : 0.9;
    hopTime = 0;
    final position = chick!.body.position;
    final splash = stars == 0 && levels[level.value].water && position.y > 2;
    if (stars > 0 || splash) {
      final burst = Burst(
        splash
            ? Vector2(position.x, 2.3)
            : Vector2(4.5, levels[level.value].henGround - 1.4),
        splash: splash,
      );
      extras.add(burst);
      world.add(burst);
    }
    if (stars > 0) {
      if (daily) {
        Progress.claimDaily();
      } else {
        Progress.save(level.value, stars);
        Progress.addCoins(stars * 5);
      }
    }
  }

  void _showResult(int stars) {
    if (stars == 0) fails++;
    if (Progress.vibrationOn) HapticFeedback.mediumImpact();
    result.value = stars;
    Voice.say(
      stars == 0
          ? 'Oh no! Try again!'
          : level.value == levels.length - 1
              ? 'Hooray! You win the game!'
              : 'Great job! You win!',
    );
  }
}

class Ground extends BodyComponent {
  Ground(this.left, this.right, this.top) : super(renderBody: false);

  final double left;
  final double right;
  final double top;

  static const bottom = 9.0;

  @override
  Body createBody() {
    final center = Vector2((left + right) / 2, (top + bottom) / 2);
    return world.createBody(BodyDef(position: center))
      ..createShape(
        Polygon.box((right - left) / 2, (bottom - top) / 2),
        ShapeDef(),
      );
  }

  @override
  void render(Canvas canvas) {
    // The body sits at the center, so draw relative to it.
    final halfWidth = (right - left) / 2;
    final halfHeight = (bottom - top) / 2;
    final sprite = Sprite(
      (game as RescueGame).images.fromCache('ground.png'),
    );
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(-halfWidth, -halfHeight, halfWidth, halfHeight),
    );
    canvas.drawRect(
      Rect.fromLTRB(-halfWidth, -halfHeight, halfWidth, halfHeight),
      Paint()..color = const Color(0xFF8D5A3B),
    );
    for (var x = -halfWidth; x < halfWidth; x += 4) {
      sprite.render(
        canvas,
        position: Vector2(x, -halfHeight),
        size: Vector2(4.02, 2),
      );
    }
    if ((game as RescueGame).snowy) {
      canvas.drawRect(
        Rect.fromLTRB(-halfWidth, -halfHeight, halfWidth, -halfHeight + 0.25),
        Paint()..color = Colors.white,
      );
    }
    canvas.restore();
  }
}

class Chick extends BodyComponent {
  Chick()
      : super(
          renderBody: false,
          priority: 2,
          bodyDef: BodyDef(
            type: BodyType.dynamic,
            position: Vector2(-4.5, 1.1),
            fixedRotation: true,
            enableSleep: false,
          ),
          shapeSpecs: [ShapeSpec(Circle(radius: 0.35), ShapeDef())],
        );

  @override
  void render(Canvas canvas) {
    final rescue = game as RescueGame;
    final step = rescue.walking ? sin(body.position.x * 14) : 0.0;
    final leg = Paint()
      ..color = Colors.deepOrange
      ..strokeWidth = 0.06
      ..strokeCap = StrokeCap.round;
    for (final (hip, swing) in [(-0.1, step), (0.1, -step)]) {
      final foot = Offset(hip + swing * 0.14, 0.33 - max(0.0, swing) * 0.08);
      canvas.drawLine(Offset(hip, 0.2), foot, leg);
      canvas.drawLine(foot, foot.translate(0.1, 0), leg);
    }
    Sprite(rescue.images.fromCache('${Progress.character}_body.png')).render(
      canvas,
      position: Vector2(0, -0.06),
      size: Vector2.all(0.9),
      anchor: Anchor.center,
    );
    drawAccessory(canvas, Progress.accessory);
  }
}

class Hen extends PositionComponent with HasGameReference<RescueGame> {
  Hen({super.position});

  double time = 0;

  @override
  void update(double dt) => time += dt;

  @override
  void render(Canvas canvas) {
    Sprite(game.images.fromCache('hen.png')).render(
      canvas,
      // Mum hen bobs while she waits.
      position: Vector2(0, -0.1 - 0.05 * (time * 2 % 2 - 1).abs()),
      size: Vector2.all(1.2),
      anchor: Anchor.center,
    );
  }
}

class DrawnLine extends BodyComponent {
  DrawnLine(Vector2 start)
      : points = [start],
        super(renderBody: false, priority: 1);

  final List<Vector2> points;
  bool _solid = false;

  @override
  Body createBody() => world.createBody(BodyDef());

  void makeSolid() {
    _solid = true;
    if (isLoaded) _addShapes();
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    if (_solid) _addShapes();
  }

  void _addShapes() {
    for (var i = 1; i < points.length; i++) {
      body.createShape(
        Capsule(center1: points[i - 1], center2: points[i], radius: Progress.lineWidth / 2),
        ShapeDef(),
      );
    }
  }

  @override
  void render(Canvas canvas) {
    final path = Path()..moveTo(points.first.x, points.first.y);
    for (final p in points.skip(1)) {
      path.lineTo(p.x, p.y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Color(Progress.lineColor)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = Progress.lineWidth,
    );
  }
}
