import 'package:flutter/material.dart';

import '../models/word_model.dart';
import '../services/text_to_speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_feedback.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.word,
    required this.recognized,
    required this.correct,
    required this.voiceEnabled,
  });

  final WordModel word;
  final String recognized;
  final bool correct;
  final bool voiceEnabled;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.voiceEnabled) {
      TextToSpeechService.instance.speak(
        widget.correct
            ? 'Great reading! ${widget.word.word}. You earned a star.'
            : 'Good try. Say ${widget.word.word} and try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reading result')),
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedFeedback(correct: widget.correct, word: widget.word.word),
              const SizedBox(height: 18),
              Text(
                'You said: “${widget.recognized}”',
                textAlign: TextAlign.center,
                style: const TextStyle(color: readerInk, fontSize: 17),
              ),
              const SizedBox(height: 24),
              if (widget.correct) ...[
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Next word'),
                  style: FilledButton.styleFrom(
                    backgroundColor: readerPurple,
                    minimumSize: const Size.fromHeight(54),
                  ),
                ),
              ] else ...[
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context, false),
                  icon: const Icon(Icons.mic_rounded),
                  label: const Text('Try again'),
                  style: FilledButton.styleFrom(
                    backgroundColor: readerPurple,
                    minimumSize: const Size.fromHeight(54),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text(
                    'Skip this word',
                    style: TextStyle(color: readerInk),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
