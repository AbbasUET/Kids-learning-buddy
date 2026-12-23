import 'package:flutter/material.dart';

/// Animates lesson content whenever the selected item changes.
class NumberAnimation extends StatelessWidget {
  const NumberAnimation({super.key, required this.itemKey, required this.child});

  final Object itemKey;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 360),
    switchInCurve: Curves.easeOutBack,
    switchOutCurve: Curves.easeIn,
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(begin: .76, end: 1).animate(animation),
        child: child,
      ),
    ),
    child: KeyedSubtree(key: ValueKey(itemKey), child: child),
  );
}
