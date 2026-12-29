import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

// A hand that shows where to draw the first bridge.
class Tutorial extends Component {
  Tutorial() : super(priority: 10);

  static const from = Offset(-1.8, 1.45);
  static const to = Offset(1.8, 1.45);

  double time = 0;

  @override
  void update(double dt) => time += dt;

  @override
  void render(Canvas canvas) {
    final t = min(1.0, (time % 2.5) / 1.8);
    final tip = Offset.lerp(from, to, t)!;

    canvas.drawLine(
      from,
      tip,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 0.12
        ..strokeCap = StrokeCap.round,
    );

    // Pointing hand: one finger and a palm.
    final finger = RRect.fromLTRBR(
      tip.dx - 0.12,
      tip.dy,
      tip.dx + 0.12,
      tip.dy + 0.7,
      const Radius.circular(0.12),
    );
    final palm = RRect.fromLTRBR(
      tip.dx - 0.16,
      tip.dy + 0.45,
      tip.dx + 0.55,
      tip.dy + 1.1,
      const Radius.circular(0.22),
    );
    final hand = Path.combine(
      PathOperation.union,
      Path()..addRRect(finger),
      Path()..addRRect(palm),
    );
    canvas.drawPath(hand, Paint()..color = const Color(0xFFFFD7B0));
    canvas.drawPath(
      hand,
      Paint()
        ..color = Colors.brown
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.05,
    );
  }
}
