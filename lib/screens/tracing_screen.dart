import 'package:flutter/material.dart';

import '../models/word_model.dart';
import '../services/text_to_speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/tracing_area.dart';

class TracingScreen extends StatefulWidget {
  const TracingScreen({super.key, required this.word});
  final WordModel word;

  @override
  State<TracingScreen> createState() => _TracingScreenState();
}

class _TracingScreenState extends State<TracingScreen> {
  int _pointCount = 0;
  int _clearKey = 0;

  @override
  Widget build(BuildContext context) {
    final letter = widget.word.firstLetter;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context, false),
          icon: const Icon(Icons.close_rounded),
        ),
        title: const Text('Trace the letter'),
        actions: [
          IconButton(
            tooltip: 'Hear the word',
            onPressed: () => TextToSpeechService.instance.speak(
              '${widget.word.word}. ${widget.word.phonics}.',
            ),
            icon: const Icon(Icons.volume_up_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Trace the first letter in “${widget.word.word}”',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                color: readerInk,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Follow the pale letter with your finger.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            TracingArea(
              key: ValueKey(_clearKey),
              letter: letter,
              onChanged: (count) => setState(() => _pointCount = count),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _pointCount == 0
                  ? null
                  : () => setState(() {
                      _pointCount = 0;
                      _clearKey++;
                    }),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Clear tracing'),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _pointCount < 5
                  ? null
                  : () => Navigator.pop(context, true),
              icon: const Icon(Icons.check_rounded),
              label: const Text('Done tracing'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                backgroundColor: readerPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
