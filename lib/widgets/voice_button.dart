import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class VoiceButton extends StatelessWidget {
  const VoiceButton({
    super.key,
    required this.onPressed,
    this.enabled = true,
    this.listening = false,
    this.label = 'Listen',
    this.compact = false,
  });

  final VoidCallback? onPressed;
  final bool enabled;
  final bool listening;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: enabled ? onPressed : null,
    style: FilledButton.styleFrom(
      backgroundColor: listening ? const Color(0xFFE45D6C) : readerPurple,
      foregroundColor: Colors.white,
      minimumSize: Size(compact ? 56 : 160, compact ? 50 : 54),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    icon: Icon(listening ? Icons.mic_rounded : Icons.volume_up_rounded),
    label: compact ? const SizedBox.shrink() : Text(label),
  );
}
