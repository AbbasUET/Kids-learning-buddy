import 'package:flutter/material.dart';

class AnswerArea extends StatelessWidget {
  const AnswerArea({
    super.key,
    required this.target,
    required this.letters,
    required this.isComplete,
  });

  final String target;
  final List<String> letters;
  final bool isComplete;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 300),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
    decoration: BoxDecoration(
      color: isComplete ? const Color(0xFFE0F6E7) : const Color(0xFFF1F3FF),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 8,
      children: [
        for (var index = 0; index < target.length; index++)
          SizedBox(
            width: target.length > 7 ? 34 : 42,
            height: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: letters.length > index
                      ? const Color(0xFF76CEA1)
                      : const Color(0xFFD9DDF2),
                  width: 2,
                ),
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, .65),
                      end: Offset.zero,
                    ).animate(animation),
                    child: ScaleTransition(
                      scale: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                  ),
                  child: Text(
                    letters.length > index ? letters[index] : '',
                    key: ValueKey(
                      '$index-${letters.length > index ? letters[index] : 'blank'}',
                    ),
                    style: const TextStyle(
                      color: Color(0xFF28324A),
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
