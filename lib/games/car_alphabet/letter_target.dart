import 'dart:math' as math;

import 'package:flutter/material.dart';

class LetterTarget extends StatefulWidget {
  const LetterTarget({
    super.key,
    required this.letter,
    required this.isCurrent,
    required this.isWrong,
    required this.wrongVersion,
    required this.bob,
    required this.onTap,
  });

  final String letter;
  final bool isCurrent;
  final bool isWrong;
  final int wrongVersion;
  final double bob;
  final VoidCallback onTap;

  @override
  State<LetterTarget> createState() => _LetterTargetState();
}

class _LetterTargetState extends State<LetterTarget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );

  @override
  void didUpdateWidget(covariant LetterTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.wrongVersion != widget.wrongVersion &&
        widget.wrongVersion > 0) {
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shake,
    builder: (context, child) => Transform.translate(
      offset: Offset(
        math.sin(_shake.value * math.pi * 6) * 7 * (1 - _shake.value),
        widget.bob,
      ),
      child: child,
    ),
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: .75, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.elasticOut,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: widget.onTap,
          child: SizedBox(
            width: widget.isCurrent ? 88 : 72,
            height: widget.isCurrent ? 80 : 66,
            child: Center(
              child: Text(
                widget.letter,
                style: TextStyle(
                  color: _letterColor,
                  fontSize: widget.isCurrent ? 62 : 48,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  shadows: [
                    Shadow(
                      color: _letterColor.withValues(alpha: .92),
                      blurRadius: 9,
                    ),
                    Shadow(
                      color: _letterColor.withValues(alpha: .7),
                      blurRadius: 22,
                    ),
                    const Shadow(
                      color: Color(0xCC101928),
                      blurRadius: 4,
                      offset: Offset(3, 5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Color get _letterColor {
    if (widget.isWrong) return const Color(0xFFFF3B4F);
    if (widget.isCurrent) return const Color(0xFFFFD429);
    const palette = [
      Color(0xFFDA3CFF),
      Color(0xFF38E956),
      Color(0xFF24D7FF),
      Color(0xFFFF634D),
      Color(0xFFFFB223),
    ];
    return palette[widget.letter.codeUnitAt(0) % palette.length];
  }
}
