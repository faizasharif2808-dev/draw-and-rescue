import 'dart:math';

import 'package:flame_audio/flame_audio.dart';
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
  Future<void> _set(String key, Object value) async {
    await Progress.set(key, value);
    if (mounted) setState(() {});
  }

  Widget _switch(String title, bool value, String key) => SwitchListTile(
    title: Text(title),
    value: value,
    onChanged: (v) => _set(key, v),
  );

  Widget _choice<T>(String title, T value, Map<T, String> items, String key) =>
      ListTile(
        title: Text(title),
        trailing: DropdownButton<T>(
          value: value,
          items: [
            for (final e in items.entries)
              DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
          onChanged: (v) => _set(key, v as Object),
        ),
      );

  // A sum that small children cannot easily solve.
  Future<void> _reset() async {
    final a = 6 + Random().nextInt(4), b = 6 + Random().nextInt(4);
    var answer = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Parents: what is $a × $b?'),
        content: TextField(
          keyboardType: TextInputType.number,
          onChanged: (v) => answer = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, answer.trim() == '${a * b}'),
            child: const Text('Reset progress'),
          ),
        ],
      ),
    );
    if (ok == true) await Progress.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Backdrop(
      child: Card(
        margin: const EdgeInsets.all(12),
        child: SizedBox(
          width: 420,
          child: ListView(
            children: [
              const Row(children: [BackButton()]),
              SwitchListTile(
                title: const Text('Music'),
                value: Progress.musicOn,
                onChanged: (v) async {
                  await Progress.setMusic(v);
                  v ? Audio.startMusic() : Audio.stopMusic();
                  setState(() {});
                },
              ),
              ListTile(
                title: const Text('Music volume'),
                subtitle: Slider(
                  value: Progress.volume,
                  onChanged: (v) {
                    FlameAudio.bgm.audioPlayer.setVolume(v);
                    _set('volume', v);
                  },
                ),
              ),
              _switch('Sound effects', Progress.soundOn, 'sound'),
              _switch('Voice', Progress.voiceOn, 'voice'),
              _switch('Vibration', Progress.vibrationOn, 'vibration'),
              _switch('Auto hint', Progress.autoHint, 'autoHint'),
              _choice('Difficulty', Progress.difficulty, const {
                0: 'Easy',
                1: 'Normal',
                2: 'Hard',
              }, 'difficulty'),
              _choice('Chick speed', Progress.speed, {
                1.1: 'Slow',
                1.5: 'Normal',
                2.0: 'Fast',
              }, 'speed'),
              _choice('Line color', Progress.lineColor, const {
                0xFF4E342E: 'Brown',
                0xFF6A1B9A: 'Purple',
                0xFFC62828: 'Red',
                0xFF1565C0: 'Blue',
              }, 'lineColor'),
              _choice('Line thickness', Progress.lineWidth, {
                0.1: 'Thin',
                0.14: 'Normal',
                0.22: 'Thick',
              }, 'lineWidth'),
              _switch('Buttons on the left', Progress.leftButtons,
                  'leftButtons'),
              _switch('Fewer animations', Progress.calm, 'calm'),
              _choice('Break reminder', Progress.breakMinutes, const {
                0: 'Off',
                15: '15 min',
                30: '30 min',
              }, 'break'),
              const ListTile(
                title: Text('Privacy'),
                subtitle: Text(
                  'No ads and no accounts. Progress stays on this device.',
                ),
              ),
              TextButton(
                onPressed: _reset,
                child: const Text('Reset progress'),
              ),
              const ListTile(title: Text('Version 2.0.0')),
            ],
          ),
        ),
      ),
    );
  }
}
