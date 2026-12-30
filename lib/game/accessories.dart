import 'package:flutter/material.dart';

// Rewards: id, name, stars needed.
const accessories = [
  ('none', 'No hat', 0),
  ('party', 'Party hat', 5),
  ('glasses', 'Glasses', 12),
  ('crown', 'Crown', 22),
];

// Draws around the chick's center, in the game's units (meters).
void drawAccessory(Canvas canvas, String id) {
  Path triangle(List<Offset> points) => Path()..addPolygon(points, true);

  if (id == 'party') {
    canvas.drawPath(
      triangle(const [
        Offset(-0.2, -0.34),
        Offset(0.02, -0.75),
        Offset(0.22, -0.34),
      ]),
      Paint()..color = Colors.pink,
    );
    canvas.drawCircle(
      const Offset(0.02, -0.75),
      0.07,
      Paint()..color = Colors.blue,
    );
  } else if (id == 'glasses') {
    final frame = Paint()
      ..color = Colors.indigo
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.035;
    canvas.drawCircle(const Offset(0.11, -0.16), 0.11, frame);
    canvas.drawCircle(const Offset(-0.14, -0.16), 0.11, frame);
    canvas.drawLine(
      const Offset(-0.03, -0.16),
      const Offset(0, -0.16),
      frame,
    );
  } else if (id == 'umbrella') {
    canvas.drawLine(
      const Offset(-0.05, -0.34),
      const Offset(-0.05, -0.62),
      Paint()
        ..color = Colors.brown
        ..strokeWidth = 0.05,
    );
    canvas.drawArc(
      const Rect.fromLTRB(-0.5, -0.85, 0.4, -0.4),
      3.1416,
      3.1416,
      true,
      Paint()..color = Colors.red,
    );
  } else if (id == 'crown') {
    canvas.drawPath(
      triangle(const [
        Offset(-0.22, -0.34),
        Offset(-0.25, -0.65),
        Offset(-0.11, -0.5),
        Offset(0, -0.72),
        Offset(0.11, -0.5),
        Offset(0.25, -0.65),
        Offset(0.22, -0.34),
      ]),
      Paint()..color = Colors.amber.shade700,
    );
  }
}
