import 'package:flutter/material.dart';

import '../services/audio.dart';
import '../widgets/ui.dart';
import 'closet.dart';
import 'world_map.dart';
import 'settings.dart';
import 'stickers.dart';

class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(child: Center(child: child)),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Audio.startMusic();
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Backdrop(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                for (final outline in [true, false])
                  Text(
                    'Draw & Rescue',
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.bold,
                      color: outline ? null : Colors.amber,
                      foreground: outline
                          ? (Paint()
                              ..style = PaintingStyle.stroke
                              ..strokeWidth = 10
                              ..color = Colors.brown)
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Floating(
                  child: Image.asset('assets/images/chick.png', width: 70),
                ),
                const SizedBox(width: 40),
                Image.asset('assets/images/hen.png', width: 100),
              ],
            ),
            const SizedBox(height: 20),
            GameButton(
              icon: Icons.play_arrow,
              label: 'PLAY',
              color: Colors.green,
              size: 34,
              onTap: () => _open(context, const WorldMapScreen()),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                GameButton(
                  icon: Icons.storefront,
                  label: 'Shop',
                  color: Colors.purple,
                  onTap: () => _open(context, const ClosetScreen()),
                ),
                GameButton(
                  icon: Icons.emoji_events,
                  label: 'Stickers',
                  color: Colors.pink,
                  onTap: () => _open(context, const StickersScreen()),
                ),
                GameButton(
                  icon: Icons.settings,
                  label: 'Settings',
                  color: Colors.blue,
                  onTap: () => _open(context, const SettingsScreen()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
