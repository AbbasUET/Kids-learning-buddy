import 'package:flutter/material.dart';

import '../models/alphabet_item.dart';
import 'wrong_animation.dart';

class WordLetterButton extends StatelessWidget {
  const WordLetterButton({
    super.key,
    required this.choice,
    required this.isUsed,
    required this.isWrong,
    required this.wrongVersion,
    required this.onTap,
  });

  final LetterChoice choice;
  final bool isUsed;
  final bool isWrong;
  final int wrongVersion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: isUsed ? .34 : 1,
    duration: const Duration(milliseconds: 220),
    child: AnimatedScale(
      scale: isUsed ? .88 : 1,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: WrongAnimation(
        key: ValueKey('wrong-${choice.id}'),
        version: isWrong ? wrongVersion : 0,
        child: Material(
          color: isWrong ? const Color(0xFFFFD6CF) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: isUsed ? null : onTap,
            borderRadius: BorderRadius.circular(20),
            child: Center(
              child: Text(
                choice.letter,
                style: const TextStyle(
                  color: Color(0xFF28324A),
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
