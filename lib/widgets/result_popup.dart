import 'package:flutter/material.dart';

import '../services/progress.dart';
import 'ui.dart';

class ResultPopup extends StatelessWidget {
  const ResultPopup({
    super.key,
    required this.stars,
    required this.last,
    required this.onNext,
    required this.onRetry,
    required this.onLevels,
    this.onSkip,
  });

  final int stars; // 0 means failed
  final bool last;
  final VoidCallback onNext;
  final VoidCallback onRetry;
  final VoidCallback onLevels;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final won = stars > 0;
    final title = !won
        ? 'Oh no! Try again'
        : (last ? 'You Win the Game!' : 'You Win!');
    return Stack(
      children: [
        const ModalBarrier(color: Colors.black45, dismissible: false),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: FittedBox(fit: BoxFit.scaleDown, child: _card(won, title)),
          ),
        ),
        if (won && !Progress.calm) const Positioned.fill(child: Confetti()),
      ],
    );
  }

  Widget _card(bool won, String title) {
    return Container(
      width: 420,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.orange, width: 6),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: won ? Colors.deepOrange : Colors.indigo,
            ),
          ),
          if (won && last)
            const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
          if (won)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [for (var i = 0; i < 3; i++) _star(i)],
            ),
          Floating(
            child: Image.asset('assets/images/chick.png', height: 90),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            children: [
              GameButton(icon: Icons.grid_view, color: Colors.blue, onTap: onLevels),
              GameButton(icon: Icons.replay, color: Colors.purple, onTap: onRetry),
              if (!won && onSkip != null)
                GameButton(
                  icon: Icons.skip_next,
                  label: 'Skip',
                  onTap: onSkip!,
                ),
              if (won)
                GameButton(
                  icon: Icons.arrow_forward,
                  label: last ? 'Play again' : 'Next',
                  color: Colors.green,
                  onTap: onNext,
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Stars pop in one after another.
  Widget _star(int i) {
    final earned = i < stars;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1500),
      curve: Interval(0.2 + i * 0.2, 0.6 + i * 0.2, curve: Curves.easeOutBack),
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: Icon(
        Icons.star_rounded,
        size: i == 1 ? 90 : 70,
        color: earned ? Colors.amber : Colors.black12,
      ),
    );
  }
}
