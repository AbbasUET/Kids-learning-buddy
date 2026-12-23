import 'package:flutter/material.dart';

import '../controllers/progress_controller.dart';
import '../controllers/word_controller.dart';
import '../controllers/voice_controller.dart';
import '../models/lesson_model.dart';
import '../services/text_to_speech_service.dart';
import '../services/speech_to_text_service.dart';
import '../theme/app_theme.dart';
import '../widgets/letter_card.dart';
import '../widgets/progress_bar.dart';
import '../widgets/voice_button.dart';
import '../widgets/word_card.dart';
import 'reading_screen.dart';
import 'result_screen.dart';
import 'tracing_screen.dart';

class WordScreen extends StatefulWidget {
  const WordScreen({
    super.key,
    required this.lesson,
    required this.progress,
    required this.voiceEnabled,
  });

  final LessonModel lesson;
  final ProgressController progress;
  final bool voiceEnabled;

  @override
  State<WordScreen> createState() => _WordScreenState();
}

class _WordScreenState extends State<WordScreen> {
  late final WordController _words = WordController(widget.lesson);
  bool _traced = false;
  bool _listened = false;

  Future<void> _listen() async {
    if (!widget.voiceEnabled) return;
    final word = _words.current;
    await TextToSpeechService.instance.speak(
      '${word.word}. ${word.phonics}. ${word.sentence}',
    );
    if (mounted) setState(() => _listened = true);
  }

  Future<void> _trace() async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => TracingScreen(word: _words.current)),
    );
    if (done == true && mounted) setState(() => _traced = true);
  }

  Future<void> _practice() async {
    final word = _words.current;
    final spoken = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) =>
            ReadingScreen(word: word, voiceEnabled: widget.voiceEnabled),
      ),
    );
    if (spoken == null || !mounted) return;
    final correct = VoiceController(SpeechToTextService.instance)
        .matchesWord(spoken, word.word);
    final next = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          word: word,
          recognized: spoken,
          correct: correct,
          voiceEnabled: widget.voiceEnabled,
        ),
      ),
    );
    if (next == false && mounted) {
      await _practice();
      return;
    }
    if (next == true && mounted) {
      if (correct) widget.progress.markCorrect();
      setState(() {
        _words.next();
        _traced = false;
        _listened = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final word = _words.current;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(widget.lesson.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '⭐ ${widget.progress.stars}',
                style: const TextStyle(
                  color: readerInk,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            ReaderProgressBar(
              value: (_words.index + 1) / widget.lesson.words.length,
              label:
                  'Word ${_words.index + 1} of ${widget.lesson.words.length}',
            ),
            const SizedBox(height: 18),
            WordCard(word: word),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LetterCard(letter: word.firstLetter),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StepStatus(label: 'Listen', complete: _listened),
                    const SizedBox(height: 8),
                    _StepStatus(label: 'Trace', complete: _traced),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            VoiceButton(
              onPressed: _listen,
              label: _listened ? 'Listen again' : 'Listen to the word',
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _trace,
              icon: Icon(
                _traced ? Icons.check_circle_rounded : Icons.edit_rounded,
              ),
              label: Text(_traced ? 'Trace again' : 'Trace the first letter'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: readerPurple,
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _practice,
              icon: const Icon(Icons.mic_rounded),
              label: const Text('Say the word'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF31A875),
                minimumSize: const Size.fromHeight(54),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'You can listen, trace, and practice in any order.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepStatus extends StatelessWidget {
  const _StepStatus({required this.label, required this.complete});
  final String label;
  final bool complete;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        complete ? Icons.check_circle_rounded : Icons.circle_outlined,
        size: 19,
        color: complete ? Colors.green : Colors.black38,
      ),
      const SizedBox(width: 6),
      Text(
        label,
        style: TextStyle(
          color: complete ? Colors.green.shade800 : Colors.black54,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
