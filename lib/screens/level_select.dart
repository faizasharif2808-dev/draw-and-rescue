import 'package:flutter/material.dart';

import '../services/progress.dart';
import 'game_screen.dart';
import 'home.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key, required this.world});

  final int world; // 0 garden, 1 snow, 2 night

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  Future<void> _play(int level) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GameScreen(level: level)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Backdrop(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Row(children: [BackButton()]),
            Text(
              const ['Garden', 'Snow', 'Night'][widget.world],
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                for (var i = widget.world * 10; i < widget.world * 10 + 10; i++)
                  _tile(i),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(int i) {
    final open = Progress.unlocked(i);
    return SizedBox(
      width: 100,
      height: 90,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.primaries[(i * 2) % 16].shade600,
          elevation: 8,
          side: const BorderSide(color: Colors.white, width: 3),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: open ? () => _play(i) : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            open
                ? Text('${i + 1}', style: const TextStyle(fontSize: 30))
                : const Icon(Icons.lock),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var s = 0; s < 3; s++)
                  Icon(
                    s < Progress.stars(i) ? Icons.star : Icons.star_border,
                    size: 18,
                    color: Colors.yellow,
                    shadows: const [Shadow(blurRadius: 3)],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
