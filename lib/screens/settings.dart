import 'package:flutter/material.dart';

import '../services/audio.dart';
import '../services/progress.dart';
import 'home.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Backdrop(
      child: Card(
        child: SizedBox(
          width: 320,
          child: SingleChildScrollView(
            child: Column(
              children: [
                const BackButton(),
                SwitchListTile(
                  title: const Text('Sound effects'),
                  value: Progress.soundOn,
                  onChanged: (v) async {
                    await Progress.setSound(v);
                    setState(() {});
                  },
                ),
                SwitchListTile(
                  title: const Text('Music'),
                  value: Progress.musicOn,
                  onChanged: (v) async {
                    await Progress.setMusic(v);
                    v ? Audio.startMusic() : Audio.stopMusic();
                    setState(() {});
                  },
                ),
                TextButton(
                  onPressed: () async {
                    await Progress.clear();
                  },
                  child: const Text('Reset progress'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
