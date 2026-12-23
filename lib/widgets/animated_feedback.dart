import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AnimatedFeedback extends StatelessWidget {
  const AnimatedFeedback({
    super.key,
    required this.correct,
    required this.word,
  });
  final bool correct;
  final String word;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: .45, end: 1),
    duration: const Duration(milliseconds: 750),
    curve: Curves.elasticOut,
    builder: (context, scale, child) =>
        Transform.scale(scale: scale, child: child),
    child: Column(
      children: [
        Text(correct ? '⭐🎉⭐' : '💛', style: const TextStyle(fontSize: 72)),
        const SizedBox(height: 8),
        Text(
          correct ? 'You read “$word”!' : 'Good try! Let’s practice again.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w900,
            color: correct ? readerPurple : readerInk,
          ),
        ),
      ],
    ),
  );
}
