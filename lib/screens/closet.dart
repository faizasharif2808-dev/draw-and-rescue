import 'package:flutter/material.dart';

import '../game/accessories.dart';
import '../services/progress.dart';
import '../widgets/ui.dart';
import 'home.dart';

class ClosetScreen extends StatefulWidget {
  const ClosetScreen({super.key});

  @override
  State<ClosetScreen> createState() => _ClosetScreenState();
}

class _ClosetScreenState extends State<ClosetScreen> {
  @override
  Widget build(BuildContext context) {
    final total = Progress.totalStars;
    return Backdrop(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const BackButton(),
            Text(
              'My Stars: $total',
              style: const TextStyle(fontSize: 32, color: Colors.indigo),
            ),
            SizedBox.square(
              dimension: 180,
              child: CustomPaint(
                foregroundPainter: _Preview(Progress.accessory),
                child: Padding(
                  padding: const EdgeInsets.all(22.5),
                  child: Image.asset('assets/images/chick.png'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                for (final (id, name, need) in accessories)
                  GameButton(
                    icon: total < need
                        ? Icons.lock
                        : (Progress.accessory == id
                              ? Icons.check_circle
                              : Icons.star),
                    label: total < need ? '$name ($need)' : name,
                    color: total < need ? Colors.grey : Colors.purple,
                    size: 18,
                    onTap: () async {
                      if (total < need) return;
                      await Progress.setAccessory(id);
                      setState(() {});
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Preview extends CustomPainter {
  _Preview(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    // The 135 pixel picture is 0.9 game units; chick center is at y 90.
    // In the game the picture sits 0.06 units above the body center.
    canvas.translate(90, 90 + 9);
    canvas.scale(150);
    drawAccessory(canvas, id);
  }

  @override
  bool shouldRepaint(_Preview old) => old.id != id;
}
