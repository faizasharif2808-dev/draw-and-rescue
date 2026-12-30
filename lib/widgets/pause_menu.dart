import 'package:flutter/material.dart';

import 'ui.dart';

class PauseMenu extends StatelessWidget {
  const PauseMenu({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onSettings,
    required this.onHome,
  });

  final VoidCallback onResume, onRestart, onSettings, onHome;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              for (final (icon, label, color, tap) in [
                (Icons.play_arrow, 'Resume', Colors.green, onResume),
                (Icons.replay, 'Restart', Colors.orange, onRestart),
                (Icons.settings, 'Settings', Colors.blue, onSettings),
                (Icons.home, 'Home', Colors.purple, onHome),
              ])
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: GameButton(
                    icon: icon,
                    label: label,
                    color: color,
                    onTap: tap,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
