import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/word_game_controller.dart';
import '../data/alphabet_data.dart';
import '../models/alphabet_item.dart';
import '../services/game_sound_service.dart';
import '../services/speech_service.dart';
import '../widgets/answer_area.dart';
import '../widgets/letter_card.dart';
import '../widgets/success_animation.dart';
import '../widgets/word_letter_button.dart';

const _ink = Color(0xFF28324A);
const _purple = Color(0xFF765DE8);

class WordLearningScreen extends StatefulWidget {
  const WordLearningScreen({
    super.key,
    required this.initialIndex,
    required this.voiceEnabled,
    this.onWordComplete,
  });

  final int initialIndex;
  final bool voiceEnabled;
  final ValueChanged<AlphabetItem>? onWordComplete;

  @override
  State<WordLearningScreen> createState() => _WordLearningScreenState();
}

class _WordLearningScreenState extends State<WordLearningScreen> {
  late final WordGameController<AlphabetItem> _game = WordGameController(
    items: alphabetData,
    initialIndex: widget.initialIndex,
  );
  bool _teaching = true;
  int _revealedLetters = 0;
  int _teachingRun = 0;
  bool _finishedAlphabet = false;
  bool _wordRecorded = false;
  String? _message;
  bool _friendlyRetry = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_teachCurrentWord());
    });
  }

  @override
  void dispose() {
    _teachingRun++;
    unawaited(AlphabetSpeechService.instance.stop());
    _game.dispose();
    super.dispose();
  }

  Future<void> _say(String words, int run) async {
    if (widget.voiceEnabled) {
      await AlphabetSpeechService.instance.speak(words);
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 380));
    }
    if (!mounted || run != _teachingRun) return;
  }

  Future<void> _teachCurrentWord() async {
    final run = ++_teachingRun;
    final item = _game.item;
    setState(() {
      _teaching = true;
      _revealedLetters = 0;
      _message = null;
      _friendlyRetry = false;
      _finishedAlphabet = false;
    });

    await _say(item.letterPronunciation, run);
    if (!mounted || run != _teachingRun) return;

    for (var index = 0; index < item.word.length; index++) {
      setState(() => _revealedLetters = index + 1);
      await _say(item.word[index], run);
      if (!mounted || run != _teachingRun) return;
      await Future<void>.delayed(const Duration(milliseconds: 180));
    }

    await _say(item.wordPronunciation, run);
    if (!mounted || run != _teachingRun) return;
    setState(() => _teaching = false);
  }

  Future<void> _chooseLetter(LetterChoice choice) async {
    final correct = _game.choose(choice.id);
    if (!correct) {
      setState(() {
        _message = 'Good try! Find the next letter in the word.';
        _friendlyRetry = true;
      });
      await GameSoundService.instance.playWrongLetter();
      return;
    }

    setState(() {
      _message = null;
      _friendlyRetry = false;
    });
    await GameSoundService.instance.playLetterPlaced();
    if (widget.voiceEnabled) {
      await AlphabetSpeechService.instance.speak(choice.letter);
    }

    if (_game.isComplete) {
      await GameSoundService.instance.playSuccess();
      if (widget.voiceEnabled) {
        await AlphabetSpeechService.instance.speak(
          'Correct! ${_game.item.wordPronunciation}.',
        );
      }
    }
  }

  Future<void> _sayTargetAgain() async {
    final item = _game.item;
    if (widget.voiceEnabled) {
      await AlphabetSpeechService.instance.speak(
        '${item.letterPronunciation}. ${item.wordPronunciation}.',
      );
    }
  }

  void _continue() {
    if (!_game.isComplete) return;
    if (!_wordRecorded) {
      widget.onWordComplete?.call(_game.item);
      _wordRecorded = true;
    }
    if (_game.next()) {
      setState(() {
        _wordRecorded = false;
        _message = null;
        _friendlyRetry = false;
      });
      unawaited(_teachCurrentWord());
    } else {
      setState(() => _finishedAlphabet = true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
    title: Text(
      '${_game.item.letter}  ·  ${_game.index + 1} of ${_game.items.length}',
    ),
      centerTitle: true,
    ),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 450;
          return AnimatedBuilder(
            animation: _game,
            builder: (context, _) => SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                compact ? 16 : 24,
                10,
                compact ? 16 : 24,
                28,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey('letter-progress-${_game.index}'),
                          tween: Tween(
                            begin: 0,
                            end: (_game.index + 1) / _game.items.length,
                          ),
                          duration: const Duration(milliseconds: 450),
                          builder: (context, value, _) =>
                              LinearProgressIndicator(
                                value: value,
                                minHeight: 9,
                                color: _purple,
                                backgroundColor: const Color(0xFFECE9FF),
                              ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _teaching
                            ? 'Look, listen, and learn!'
                            : 'Build the word ${_game.item.word}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _ink,
                          fontSize: compact ? 22 : 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 12),
                      LetterCard(
                        item: _game.item,
                        index: _game.index,
                        showWord: !_teaching,
                      ),
                      const SizedBox(height: 15),
                      _buildLetterReveal(_game.item),
                      const SizedBox(height: 12),
                      if (_teaching) ...[
                        const Text(
                          'Watch the letters appear. Listen to each sound!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            _teachingRun++;
                            unawaited(AlphabetSpeechService.instance.stop());
                            setState(() => _teaching = false);
                          },
                          icon: const Icon(Icons.skip_next_rounded),
                          label: const Text('Skip to word game'),
                        ),
                      ] else ...[
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Tap the letters in order',
                                style: TextStyle(
                                  color: _ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _sayTargetAgain,
                              icon: const Icon(Icons.volume_up_rounded),
                              label: const Text('Listen'),
                            ),
                          ],
                        ),
                        AnswerArea(
                          target: _game.item.word,
                          letters: _game.answerLetters,
                          isComplete: _game.isComplete,
                        ),
                        const SizedBox(height: 12),
                        if (_message != null && !_game.isComplete)
                          _RetryMessage(message: _message!),
                        if (_game.isComplete) ...[
                          SuccessAnimation(
                            word: _finishedAlphabet
                                ? 'the whole alphabet'
                                : _game.item.word,
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 52,
                            child: FilledButton.icon(
                              onPressed: _finishedAlphabet
                                  ? () => Navigator.of(context).pop()
                                  : _continue,
                              icon: Icon(
                                _finishedAlphabet
                                    ? Icons.abc_rounded
                                    : Icons.arrow_forward_rounded,
                              ),
                              label: Text(
                                _finishedAlphabet
                                    ? 'Choose another letter'
                                    : 'Continue',
                              ),
                            ),
                          ),
                        ] else
                          _buildLetterChoices(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _buildLetterReveal(AlphabetItem item) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 7,
    children: [
      for (var index = 0; index < item.word.length; index++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutBack,
          width: item.word.length > 7 ? 34 : 42,
          height: 45,
          decoration: BoxDecoration(
            color: index < _revealedLetters
                ? const Color(0xFFFFD76C)
                : const Color(0xFFF1F3FF),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: CurvedAnimation(
                  parent: animation,
                  curve: Curves.elasticOut,
                ),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Text(
                index < _revealedLetters ? item.word[index] : '',
                key: ValueKey(
                  '$index-${index < _revealedLetters ? 'shown' : 'hidden'}',
                ),
                style: const TextStyle(
                  color: _ink,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget _buildLetterChoices() => Wrap(
    alignment: WrapAlignment.center,
    spacing: 10,
    runSpacing: 10,
    children: [
      for (final choice in _game.choices)
        SizedBox(
          width: 58,
          height: 60,
          child: WordLetterButton(
            choice: choice,
            isUsed: _game.usedChoiceIds.contains(choice.id),
            isWrong: _friendlyRetry && _game.wrongChoiceId == choice.id,
            wrongVersion: _game.wrongVersion,
            onTap: () => _chooseLetter(choice),
          ),
        ),
    ],
  );
}

class _RetryMessage extends StatelessWidget {
  const _RetryMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: .85, end: 1),
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOutBack,
    builder: (context, scale, child) =>
        Transform.scale(scale: scale, child: child),
    child: Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEE9),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: _ink, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
