import 'package:flutter/material.dart';

import '../services/progress.dart';
import '../widgets/ui.dart';
import '../data/levels.dart';
import 'closet.dart';
import 'game_screen.dart';
import 'home.dart';
import 'settings.dart';
import 'stickers.dart';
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

  Future<void> _show(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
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
            Row(
              children: [
                const BackButton(),
                const Spacer(),
                const Icon(Icons.monetization_on, color: Colors.amber),
                Text(
                  ' ${Progress.coins}',
                  style: const TextStyle(fontSize: 26, color: Colors.indigo),
                ),
              ],
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 32),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                GameButton(
                  icon: Progress.dailyDone ? Icons.check : Icons.today,
                  label: Progress.dailyDone ? 'Done today' : 'Daily +30',
                  color: Colors.teal,
                  onTap: () => _show(
                    GameScreen(
                      level: DateTime.now().day % levels.length,
                      daily: true,
                    ),
                  ),
                ),
                GameButton(
                  icon: Icons.storefront,
                  label: 'Shop',
                  onTap: () => _show(const ClosetScreen()),
                ),
                GameButton(
                  icon: Icons.emoji_events,
                  label: 'Stickers',
                  color: Colors.pink,
                  onTap: () => _show(const StickersScreen()),
                ),
                GameButton(
                  icon: Icons.settings,
                  label: 'Settings',
                  color: Colors.blueGrey,
                  onTap: () => _show(const SettingsScreen()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
