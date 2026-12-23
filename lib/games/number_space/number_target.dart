import 'dart:math' as math;

import 'package:flutter/material.dart';

class NumberTarget extends StatefulWidget {
  const NumberTarget({
    super.key,
    required this.number,
    required this.isCurrent,
    required this.isHit,
    required this.isWrong,
    required this.wrongVersion,
    required this.onTap,
  });

  final int number;
  final bool isCurrent;
  final bool isHit;
  final bool isWrong;
  final int wrongVersion;
  final VoidCallback onTap;

  @override
  State<NumberTarget> createState() => _NumberTargetState();
}

class _NumberTargetState extends State<NumberTarget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );

  @override
  void didUpdateWidget(covariant NumberTarget oldWidget) {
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
        0,
      ),
      child: child,
    ),
    child: AnimatedScale(
      scale: widget.isHit
          ? 1.5
          : widget.isCurrent
          ? 1.13
          : 1,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: Material(
        color: widget.isWrong
            ? const Color(0xFFE63838)
            : widget.isCurrent
            ? const Color(0xFFE63838)
            : const Color(0xFF477CA5),
        shape: const CircleBorder(),
        elevation: 6,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTapIfReady,
          child: Container(
            width: widget.isCurrent ? 88 : 64,
            height: widget.isCurrent ? 88 : 64,
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.isWrong
                    ? const [Color(0xFFFFCFCA), Color(0xFFFFFFFF)]
                    : const [Color(0xFFFFFFFF), Color(0xFFEAF5FF)],
              ),
              border: Border.all(color: const Color(0xFFFFB3B3), width: 3),
              boxShadow: const [
                BoxShadow(color: Color(0x44FFFFFF), blurRadius: 8),
              ],
            ),
            child: Center(
              child: Text(
                '${widget.number}',
                style: TextStyle(
                  color: const Color(0xFF17263A),
                  fontWeight: FontWeight.w900,
                  fontSize: widget.isCurrent ? 38 : 23,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  VoidCallback? get onTapIfReady => widget.isHit ? null : widget.onTap;
}
