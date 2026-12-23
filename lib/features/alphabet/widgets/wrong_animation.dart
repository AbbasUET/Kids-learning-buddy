import 'dart:math' as math;

import 'package:flutter/material.dart';

class WrongAnimation extends StatefulWidget {
  const WrongAnimation({super.key, required this.version, required this.child});

  final int version;
  final Widget child;

  @override
  State<WrongAnimation> createState() => _WrongAnimationState();
}

class _WrongAnimationState extends State<WrongAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );

  @override
  void didUpdateWidget(covariant WrongAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.version != widget.version && widget.version > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) => Transform.translate(
      offset: Offset(
        math.sin(_controller.value * math.pi * 6) * 7 * (1 - _controller.value),
        0,
      ),
      child: child,
    ),
  );
}
