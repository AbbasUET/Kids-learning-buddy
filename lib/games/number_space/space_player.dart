import 'package:flutter/material.dart';

class SpacePlayer extends StatelessWidget {
  const SpacePlayer({super.key, required this.thrust});

  final bool thrust;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 76,
    height: 86,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        AnimatedScale(
          scale: thrust ? 1.12 : 1,
          duration: const Duration(milliseconds: 120),
          child: const Text('🏹', style: TextStyle(fontSize: 54)),
        ),
        AnimatedOpacity(
          opacity: thrust ? 1 : .45,
          duration: const Duration(milliseconds: 130),
          child: const Text(
            '➶',
            style: TextStyle(color: Color(0xFFE5A33B), fontSize: 22),
          ),
        ),
      ],
    ),
  );
}
