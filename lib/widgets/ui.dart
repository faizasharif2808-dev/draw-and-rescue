import 'dart:math';

import 'package:flutter/material.dart';

import '../services/audio.dart';

// Big 3D button that sinks when pressed.
class GameButton extends StatefulWidget {
  const GameButton({
    super.key,
    required this.icon,
    this.label,
    this.color = Colors.orange,
    this.size = 22,
    required this.onTap,
  });

  final IconData icon;
  final String? label;
  final MaterialColor color;
  final double size;
  final VoidCallback onTap;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool down = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => down = true),
        onTapCancel: () => setState(() => down = false),
        onTapUp: (_) {
          setState(() => down = false);
          Audio.play('draw.wav');
          widget.onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          margin: EdgeInsets.only(top: down ? 5 : 0, bottom: down ? 0 : 5),
          padding: EdgeInsets.symmetric(
            horizontal: widget.size * 0.8,
            vertical: widget.size * 0.45,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [widget.color.shade300, widget.color.shade600],
            ),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: widget.color.shade900,
                offset: Offset(0, down ? 0 : 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: Colors.white, size: widget.size + 6),
              if (widget.label != null) ...[
                const SizedBox(width: 6),
                Text(
                  widget.label!,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: widget.size,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Gently floats its child up and down.
class Floating extends StatefulWidget {
  const Floating({super.key, required this.child});

  final Widget child;

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: widget.child,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -12 * Curves.easeInOut.transform(controller.value)),
        child: child,
      ),
    );
  }
}

class Confetti extends StatefulWidget {
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ConfettiPainter(controller),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.time) : super(repaint: time);

  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(7);
    for (var i = 0; i < 120; i++) {
      final x = random.nextDouble() * size.width;
      final speed = 1 + random.nextInt(3);
      final y = (random.nextDouble() + time.value * speed) % 1 * size.height;
      canvas.save();
      canvas.translate(x + sin(time.value * 2 * pi * speed + i) * 15, y);
      canvas.rotate(time.value * 2 * pi * speed + i);
      canvas.drawRect(
        const Rect.fromLTWH(-5, -3, 10, 6),
        Paint()..color = Colors.primaries[i % Colors.primaries.length],
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
