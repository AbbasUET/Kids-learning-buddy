import 'package:flutter/material.dart';

import '../models/number_item.dart';
import 'number_animation.dart';

const _ink = Color(0xFF26324A);
const _palette = <Color>[
  Color(0xFFFFD86B),
  Color(0xFFA8E8D0),
  Color(0xFFFFB9A8),
  Color(0xFFB9C9FF),
  Color(0xFFFFC8E1),
];

class NumberCard extends StatefulWidget {
  const NumberCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.progressLabel,
  });

  final NumberItem item;
  final VoidCallback onTap;
  final String progressLabel;

  @override
  State<NumberCard> createState() => _NumberCardState();
}

class _NumberCardState extends State<NumberCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tapController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    lowerBound: 0,
    upperBound: .08,
  );

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  Future<void> _tap() async {
    await _tapController.forward(from: 0);
    if (mounted) await _tapController.reverse();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final color = _palette[(widget.item.value - 1) % _palette.length];
    return AnimatedBuilder(
      animation: _tapController,
      builder: (context, child) => Transform.scale(
        scale: 1 + _tapController.value,
        child: child,
      ),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(32),
        child: InkWell(
          onTap: _tap,
          borderRadius: BorderRadius.circular(32),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.progressLabel,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Expanded(
                  child: Center(
                    child: NumberAnimation(
                      itemKey: widget.item.value,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${widget.item.value}',
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 112,
                            height: 1,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  widget.item.word,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tap the number to hear it',
                  style: TextStyle(color: _ink, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
