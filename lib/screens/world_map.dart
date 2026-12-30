import 'package:flutter/material.dart';

import '../services/progress.dart';
import '../widgets/ui.dart';
import 'home.dart';
import 'level_select.dart';

class WorldMapScreen extends StatefulWidget {
  const WorldMapScreen({super.key});

  @override
  State<WorldMapScreen> createState() => _WorldMapScreenState();
}

class _WorldMapScreenState extends State<WorldMapScreen> {
  Future<void> _open(int world) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LevelSelectScreen(world: world)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    const worlds = [
      ('Garden', Icons.local_florist, Colors.green),
      ('Snow', Icons.ac_unit, Colors.blue),
      ('Night', Icons.nightlight, Colors.deepPurple),
    ];
    return Backdrop(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const BackButton(),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: [
                for (final (i, (name, icon, color)) in worlds.indexed)
                  GameButton(
                    icon: Progress.unlocked(i * 10) ? icon : Icons.lock,
                    label: name,
                    color: color,
                    size: 30,
                    onTap: () {
                      if (Progress.unlocked(i * 10)) _open(i);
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
