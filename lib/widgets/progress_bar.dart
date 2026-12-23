import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ReaderProgressBar extends StatelessWidget {
  const ReaderProgressBar({
    super.key,
    required this.value,
    required this.label,
  });
  final double value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(color: readerInk, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 7),
      ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: LinearProgressIndicator(
          value: value.clamp(0, 1),
          minHeight: 10,
          backgroundColor: const Color(0xFFE8E4F4),
          color: readerPurple,
        ),
      ),
    ],
  );
}
