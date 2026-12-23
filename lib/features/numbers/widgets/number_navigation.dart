import 'package:flutter/material.dart';

class NumberNavigation extends StatelessWidget {
  const NumberNavigation({
    super.key,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    required this.onPlaySound,
    required this.soundEnabled,
  });

  final bool canGoPrevious;
  final bool canGoNext;
  final bool soundEnabled;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPlaySound;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 54,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: canGoPrevious ? onPrevious : null,
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Previous'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: canGoNext ? onNext : null,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Next'),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        width: double.infinity,
        height: 50,
        child: FilledButton.tonalIcon(
          onPressed: soundEnabled ? onPlaySound : null,
          icon: Icon(soundEnabled ? Icons.volume_up_rounded : Icons.volume_off),
          label: const Text('Play Sound'),
        ),
      ),
    ],
  );
}
