import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';

import '../data/levels.dart';
import 'rescue_game.dart';

// Waits in the sky and falls when the chick comes near.
class Rock extends BodyComponent {
  Rock(this.x)
      : super(
          renderBody: false,
          priority: 3,
          bodyDef: BodyDef(position: Vector2(x, -2.5)),
          shapeSpecs: [ShapeSpec(Circle(radius: 0.35), ShapeDef())],
        );

  final double x;
  bool armed = false;
  double fallTime = 0;

  void watch(double chickX, double dt, double speed, double wind) {
    if (!isMounted || !armed) return;
    if (fallTime == 0 && chickX < x - speed * 0.87) return;
    if (fallTime == 0) body.type = BodyType.dynamic;
    fallTime += dt;
    if (wind != 0 && body.position.y < -0.3) {
      body.linearVelocity = Vector2(wind, body.linearVelocity.y);
    }
    if (fallTime > 2.5) removeFromParent();
  }

  bool hits(Vector2 chick) =>
      isMounted &&
      !isRemoving &&
      body.linearVelocity.length > 1 &&
      body.position.distanceTo(chick) < 0.75;

  @override
  void render(Canvas canvas) {
    Sprite((game as RescueGame).images.fromCache('rock.png')).render(
      canvas,
      size: Vector2.all(0.85),
      anchor: Anchor.center,
    );
  }
}

class Hurdle extends BodyComponent {
  Hurdle(this.x, this.ground) : super(renderBody: false);

  final double x;
  final double ground;

  @override
  Body createBody() {
    return world.createBody(BodyDef(position: Vector2(x, ground - 0.2)))
      ..createShape(Polygon.box(0.15, 0.2), ShapeDef());
  }

  @override
  void render(Canvas canvas) {
    Sprite((game as RescueGame).images.fromCache('rock.png')).render(
      canvas,
      size: Vector2(0.45, 0.5),
      anchor: Anchor.center,
    );
  }
}

class Water extends PositionComponent with HasGameReference<RescueGame> {
  Water(this.left, this.right) : super(priority: -1);

  final double left;
  final double right;

  @override
  void render(Canvas canvas) {
    Sprite(game.images.fromCache('water.png')).render(
      canvas,
      position: Vector2(left, 2.3),
      size: Vector2(right - left, 1.4),
    );
  }
}

// Dotted lines that show where to draw.
class Hint extends Component {
  Hint(this.level);

  final Level level;

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = Colors.white;
    void dots(Offset from, Offset to) {
      for (var i = 0; i <= 16; i++) {
        canvas.drawCircle(Offset.lerp(from, to, i / 16)!, 0.06, paint);
      }
    }

    dots(
      Offset(level.leftEdge - 0.3, 1.45),
      Offset(level.rightEdge + 0.3, level.henGround - 0.05),
    );
    for (final x in level.spikes) {
      final ground = x < 0 ? 1.5 : level.henGround;
      // A low ramp up, across and down again.
      dots(Offset(x - 1.1, ground), Offset(x - 0.5, ground - 0.25));
      dots(Offset(x - 0.5, ground - 0.25), Offset(x + 0.5, ground - 0.25));
      dots(Offset(x + 0.5, ground - 0.25), Offset(x + 1.1, ground));
    }
    for (var x in level.rocks) {
      final ground = x < 0 ? 1.5 : level.henGround;
      x += level.wind * 0.6;
      dots(Offset(x - 0.8, ground - 1.4), Offset(x + 0.8, ground - 1.4));
    }
  }
}

class Spikes extends PositionComponent {
  Spikes(this.x, this.ground) : super(priority: 1);
@override
  final double x;
  final double ground;

  @override
  void render(Canvas canvas) {
    final path = Path()..moveTo(x - 0.4, ground);
    for (var i = 0; i < 4; i++) {
      final start = x - 0.4 + i * 0.2;
      path
        ..lineTo(start + 0.1, ground - 0.25)
        ..lineTo(start + 0.2, ground);
    }
    canvas.drawPath(path, Paint()..color = Colors.blueGrey.shade800);
  }
}
