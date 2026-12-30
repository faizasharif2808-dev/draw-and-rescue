import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../data/levels.dart';
import '../game/rescue_game.dart';
import '../services/progress.dart';
import '../widgets/result_popup.dart';
import '../widgets/pause_menu.dart';
import '../widgets/ui.dart';
import 'settings.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.level, this.daily = false});

  final bool daily;

  final int level;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final game = RescueGame(widget.level, daily: widget.daily);

  String _task(int i) => levels[i].tip;

  bool paused = false;
  static final _played = Stopwatch()..start();
  Timer? _breakTimer;

  @override
  void initState() {
    super.initState();
    _breakTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      final limit = Progress.breakMinutes;
      if (limit == 0 || paused || _played.elapsed.inMinutes < limit) return;
      _played.reset();
      _setPaused(true);
      showDialog<void>(
        context: context,
        builder: (_) => const AlertDialog(
          title: Text('Time for a break!'),
          content: Text('Rest your eyes and drink some water.'),
        ),
      );
    });
  }

  @override
  void dispose() {
    _breakTimer?.cancel();
    super.dispose();
  }

  void _setPaused(bool value) {
    value ? game.pauseEngine() : game.resumeEngine();
    setState(() => paused = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: game),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: game.level,
                    builder: (_, level, _) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.orange, width: 3),
                      ),
                      child: Text(
                        'Level ${level + 1}: ${_task(level)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ValueListenableBuilder<double>(
                    valueListenable: game.inkLeft,
                    builder: (_, ink, _) => SizedBox(
                      width: 220,
                      child: LinearProgressIndicator(
                        value: ink,
                        minHeight: 14,
                        borderRadius: BorderRadius.circular(10),
                        color: ink > 0.3 ? Colors.green : Colors.red,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Align(
                    alignment: Progress.leftButtons
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: FittedBox(
                    child: Row(
                      children: [
                        GameButton(
                          icon: Icons.pause,
                          color: Colors.blue,
                          onTap: () => _setPaused(true),
                        ),
                        const SizedBox(width: 12),
                        GameButton(
                          icon: Icons.undo,
                          color: Colors.teal,
                          onTap: game.undo,
                        ),
                        const SizedBox(width: 12),
                        GameButton(
                          icon: Icons.lightbulb,
                          label: 'Hint',
                          color: Colors.purple,
                          onTap: game.showHint,
                        ),
                        const SizedBox(width: 12),
                        GameButton(
                          icon: Icons.replay,
                          label: 'Reset',
                          onTap: game.reset,
                        ),
                        const SizedBox(width: 12),
                        GameButton(
                          icon: Icons.play_arrow,
                          label: 'GO!',
                          color: Colors.green,
                          size: 28,
                          onTap: game.go,
                        ),
                      ],
                    ),
                  ),
                  ),
                ],
              ),
            ),
          ),
          ValueListenableBuilder<int?>(
            valueListenable: game.result,
            builder: (_, stars, _) => stars == null
                ? const SizedBox.shrink()
                : ResultPopup(
                    stars: stars,
                    last: game.level.value == levels.length - 1,
                    onNext: widget.daily
                        ? () => Navigator.pop(context)
                        : game.nextLevel,
                    onRetry: game.reset,
                    onLevels: () => Navigator.pop(context),
                    onSkip: !widget.daily && game.fails >= 3 ? game.skip : null,
                  ),
          ),
          if (paused)
            PauseMenu(
              onResume: () => _setPaused(false),
              onRestart: () {
                game.reset();
                _setPaused(false);
              },
              onSettings: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
              onHome: () => Navigator.popUntil(context, (r) => r.isFirst),
            ),
        ],
      ),
    );
  }
}
