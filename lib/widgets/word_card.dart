import 'package:flutter/material.dart';

import '../models/word_model.dart';
import '../theme/app_theme.dart';

class WordCard extends StatelessWidget {
  const WordCard({super.key, required this.word});
  final WordModel word;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      boxShadow: const [
        BoxShadow(
          color: Color(0x180F2254),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      children: [
        Text(word.emoji, style: const TextStyle(fontSize: 92)),
        const SizedBox(height: 6),
        Text(
          word.word,
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: readerInk,
          ),
        ),
        Text(
          word.word.toUpperCase(),
          style: const TextStyle(
            fontSize: 17,
            letterSpacing: 5,
            fontWeight: FontWeight.w800,
            color: readerPurple,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          word.phonics,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black54,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          word.sentence,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: readerInk),
        ),
      ],
    ),
  );
}
