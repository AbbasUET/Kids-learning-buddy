import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class LetterCard extends StatelessWidget {
  const LetterCard({super.key, required this.letter});
  final String letter;

  @override
  Widget build(BuildContext context) => Container(
    width: 96,
    height: 116,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xFFE6E2F3), width: 2),
      boxShadow: const [
        BoxShadow(
          color: Color(0x140F2254),
          blurRadius: 12,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: Text(
      letter,
      style: const TextStyle(
        fontSize: 72,
        fontWeight: FontWeight.w900,
        color: readerPurple,
      ),
    ),
  );
}
