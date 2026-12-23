import 'package:flutter/material.dart';

class SuccessAnimation extends StatelessWidget {
  const SuccessAnimation({super.key, required this.word});

  final String word;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: .55, end: 1),
    duration: const Duration(milliseconds: 550),
    curve: Curves.elasticOut,
    builder: (context, scale, child) =>
        Transform.scale(scale: scale, child: child),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3C9),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          const Text('🌟 🎉 🌟', style: TextStyle(fontSize: 30)),
          const SizedBox(height: 4),
          Text(
            'Correct! You built $word!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF28324A),
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
        ],
      ),
    ),
  );
}
