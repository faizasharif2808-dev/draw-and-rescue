import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

// Floating hearts, or water drops for a splash.
class Burst extends Component {
  Burst(this.origin, {required this.splash}) : super(priority: 10);

  final Vector2 origin;
  final bool splash;
  double time = 0;

  @override
  void update(double dt) {
    time += dt;
    if (time > 1.6) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = splash ? Colors.lightBlueAccent : Colors.pinkAccent;
    for (var i = 0; i < 9; i++) {
      final side = (i - 4) * 0.25;
      if (splash) {
        final x = origin.x + side * time * 1.5;
        final y = origin.y - (3 + i % 3) * time + 4 * time * time;
        canvas.drawCircle(Offset(x, y), 0.09, paint);
      } else {
        final x = origin.x + side + sin(time * 5 + i) * 0.1;
        final y = origin.y - time * (0.6 + (i % 3) * 0.3);
        _heart(canvas, x, y, paint);
      }
    }
  }

  void _heart(Canvas canvas, double x, double y, Paint paint) {
    final path = Path()
      ..moveTo(x, y + 0.14)
      ..cubicTo(x - 0.28, y - 0.05, x - 0.1, y - 0.24, x, y - 0.08)
      ..cubicTo(x + 0.1, y - 0.24, x + 0.28, y - 0.05, x, y + 0.14);
    canvas.drawPath(path, paint);
  }
}
