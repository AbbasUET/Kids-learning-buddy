import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../controllers/progress_controller.dart';
import '../controllers/voice_controller.dart';
import '../models/word_model.dart';
import '../services/speech_to_text_service.dart';
import '../services/text_to_speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/tracing_area.dart';
import '../widgets/voice_button.dart';
import '../widgets/word_card.dart';
import 'reading_screen.dart';
import 'result_screen.dart';

enum LearningMode {
  listen('Listen', Icons.volume_up_rounded),
  speak('Speak', Icons.mic_rounded),
  find('Find', Icons.touch_app_rounded),
  match('Match', Icons.extension_rounded),
  trace('Trace', Icons.edit_rounded),
  picture('Picture', Icons.image_search_rounded);

  const LearningMode(this.label, this.icon);
  final String label;
  final IconData icon;
}

class PracticeActivityScreen extends StatefulWidget {
  const PracticeActivityScreen({
    super.key,
    required this.title,
    required this.items,
    required this.voiceEnabled,
    required this.progress,
    required this.initialMode,
    this.initialIndex = 0,
  });

  final String title;
  final List<WordModel> items;
  final bool voiceEnabled;
  final ProgressController progress;
  final LearningMode initialMode;
  final int initialIndex;

  @override
  State<PracticeActivityScreen> createState() => _PracticeActivityScreenState();
}

class _PracticeActivityScreenState extends State<PracticeActivityScreen> {
  late LearningMode _mode = widget.initialMode;
  late int _index = widget.initialIndex.clamp(0, widget.items.length - 1);
  int _tracePointCount = 0;
  int _traceKey = 0;
  int? _selectedPicture;
  final Set<int> _matchedSlots = {};
  String? _feedback;
  bool? _feedbackCorrect;
  bool _busy = false;

  WordModel get _item => widget.items[_index];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakPrompt());
  }

  Future<void> _speakPrompt() async {
    if (!widget.voiceEnabled || !mounted) return;
    final item = _item;
    final prompt = switch (_mode) {
      LearningMode.listen => '${item.word}. ${item.phonics}. ${item.sentence}',
      LearningMode.speak => 'Say ${item.word}.',
      LearningMode.find => 'Can you find ${item.word}?',
      LearningMode.match => 'Match each picture to its word.',
      LearningMode.trace => 'Trace ${item.firstLetter}.',
      LearningMode.picture => 'Look at the picture. What is it?',
    };
    await TextToSpeechService.instance.speak(prompt);
  }

  void _changeMode(LearningMode mode) {
    setState(() {
      _mode = mode;
      _resetFeedback();
      _resetMatch();
      _tracePointCount = 0;
      _traceKey++;
    });
    unawaited(_speakPrompt());
  }

  void _resetFeedback() {
    _feedback = null;
    _feedbackCorrect = null;
  }

  void _resetMatch() {
    _selectedPicture = null;
    _matchedSlots.clear();
  }

  Future<void> _speakItem() async {
    await TextToSpeechService.instance.speak(
      '${_item.word}. ${_item.phonics}. ${_item.sentence}',
    );
  }

  Future<void> _startSpeaking() async {
    if (_busy) return;
    _busy = true;
    var retry = false;
    try {
      final spoken = await Navigator.of(context).push<String>(
        MaterialPageRoute(
          builder: (_) =>
              ReadingScreen(word: _item, voiceEnabled: widget.voiceEnabled),
        ),
      );
      if (spoken == null || !mounted) return;
      final correct = VoiceController(SpeechToTextService.instance)
          .matchesWord(spoken, _item.word);
      final next = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            word: _item,
            recognized: spoken,
            correct: correct,
            voiceEnabled: widget.voiceEnabled,
          ),
        ),
      );
      if (!mounted) return;
      if (next == true) {
        if (correct) widget.progress.markCorrect();
        _advance();
      } else if (!correct && next == false) {
        _resetFeedback();
        retry = true;
      }
    } finally {
      _busy = false;
    }
    if (retry && mounted) unawaited(_startSpeaking());
  }

  List<int> _choiceIndexes() {
    final indexes = List<int>.generate(
      min(3, widget.items.length),
      (offset) => (_index + offset) % widget.items.length,
    );
    indexes.shuffle(Random(_index * 17 + _mode.index));
    return indexes;
  }

  Future<void> _answer(int itemIndex) async {
    if (_busy || _feedbackCorrect == true) return;
    final correct = itemIndex == _index;
    setState(() {
      _feedbackCorrect = correct;
      _feedback = correct ? 'Great job!' : 'Good try. Listen and try again!';
    });
    if (correct) {
      widget.progress.markCorrect();
      if (widget.voiceEnabled) {
        await TextToSpeechService.instance.speak('Correct! ${_item.word}.');
      }
      if (!mounted) return;
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (mounted) _advance();
    } else if (widget.voiceEnabled) {
      await TextToSpeechService.instance.speak('Not quite. Try again.');
    }
  }

  Future<void> _selectMatchWord(int slot) async {
    if (_selectedPicture == null || _matchedSlots.contains(slot)) return;
    if (_selectedPicture == slot) {
      setState(() {
        _matchedSlots.add(slot);
        _selectedPicture = null;
        _feedback = 'A match!';
        _feedbackCorrect = true;
      });
      widget.progress.markCorrect();
      if (widget.voiceEnabled) {
        await TextToSpeechService.instance.speak('A match! Great job.');
      }
      return;
    }
    setState(() {
      _selectedPicture = null;
      _feedback = 'Not a match. Try another word.';
      _feedbackCorrect = false;
    });
    if (widget.voiceEnabled) {
      await TextToSpeechService.instance.speak('Not a match. Try again.');
    }
  }

  void _advance({int by = 1}) {
    setState(() {
      _index = (_index + by) % widget.items.length;
      _resetFeedback();
      _resetMatch();
      _tracePointCount = 0;
      _traceKey++;
    });
    unawaited(_speakPrompt());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${widget.title} · ${_mode.label}')),
    body: SafeArea(
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
            child: Row(
              children: LearningMode.values
                  .map(
                    (mode) => Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: ChoiceChip(
                        selected: _mode == mode,
                        avatar: Icon(mode.icon, size: 17),
                        label: Text(mode.label),
                        onSelected: (_) => _changeMode(mode),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: ListView(
              key: ValueKey('$_mode-$_index'),
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
              children: [
                _ActivityProgress(index: _index, total: widget.items.length),
                const SizedBox(height: 14),
                _buildActivity(),
                const SizedBox(height: 14),
                _FeedbackBanner(message: _feedback, correct: _feedbackCorrect),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildActivity() => switch (_mode) {
    LearningMode.listen => _listenActivity(),
    LearningMode.speak => _speakActivity(),
    LearningMode.find => _findActivity(picturePrompt: false),
    LearningMode.match => _matchActivity(),
    LearningMode.trace => _traceActivity(),
    LearningMode.picture => _findActivity(picturePrompt: true),
  };

  Widget _listenActivity() => Column(
    children: [
      WordCard(word: _item),
      const SizedBox(height: 12),
      VoiceButton(onPressed: _speakItem, label: 'Listen again'),
      const SizedBox(height: 9),
      FilledButton.icon(
        onPressed: _advance,
        icon: const Icon(Icons.arrow_forward_rounded),
        label: const Text('Next'),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: readerPurple,
        ),
      ),
    ],
  );

  Widget _speakActivity() => Column(
    children: [
      WordCard(word: _item),
      const SizedBox(height: 12),
      VoiceButton(onPressed: _startSpeaking, label: 'Tap and say the word'),
    ],
  );

  Widget _findActivity({required bool picturePrompt}) {
    final choices = _choiceIndexes();
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              Text(
                picturePrompt ? 'What is this picture?' : 'Find this one!',
                style: const TextStyle(
                  color: readerInk,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              if (picturePrompt)
                Text(_item.emoji, style: const TextStyle(fontSize: 92))
              else
                Text(
                  _item.word,
                  style: const TextStyle(
                    color: readerPurple,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              IconButton.filledTonal(
                tooltip: 'Hear the prompt',
                onPressed: _speakPrompt,
                icon: const Icon(Icons.volume_up_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final index in choices)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: _ChoiceCard(
              leading: picturePrompt ? null : widget.items[index].emoji,
              label: picturePrompt
                  ? widget.items[index].word
                  : widget.items[index].traceCharacter ??
                        widget.items[index].word,
              selected: _feedbackCorrect != null && index == _index,
              correct: _feedbackCorrect,
              onTap: () => _answer(index),
            ),
          ),
      ],
    );
  }

  Widget _matchActivity() {
    final pairs = List<int>.generate(
      min(3, widget.items.length),
      (offset) => (_index + offset) % widget.items.length,
    );
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Text(
            'Tap a picture, then tap its matching word.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: readerInk,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  for (var slot = 0; slot < pairs.length; slot++)
                    _MatchTile(
                      label: widget.items[pairs[slot]].emoji,
                      selected: _selectedPicture == slot,
                      matched: _matchedSlots.contains(slot),
                      picture: true,
                      onTap: _matchedSlots.contains(slot)
                          ? null
                          : () => setState(() {
                              _selectedPicture = slot;
                              _resetFeedback();
                            }),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                children: [
                  for (final slot in _shuffledSlots(pairs.length))
                    _MatchTile(
                      label: widget.items[pairs[slot]].word,
                      selected: false,
                      matched: _matchedSlots.contains(slot),
                      picture: false,
                      onTap: _matchedSlots.contains(slot)
                          ? null
                          : () => _selectMatchWord(slot),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (_matchedSlots.length == pairs.length) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _advance(by: pairs.length),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('Next set'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: readerPurple,
            ),
          ),
        ],
      ],
    );
  }

  List<int> _shuffledSlots(int length) {
    final slots = List<int>.generate(length, (index) => index);
    slots.shuffle(Random(_index * 31 + 5));
    return slots;
  }

  Widget _traceActivity() => Column(
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            Text(
              'Trace ${_item.firstLetter}',
              style: const TextStyle(
                color: readerInk,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text('${_item.word}  ·  ${_item.phonics}'),
          ],
        ),
      ),
      const SizedBox(height: 12),
      TracingArea(
        key: ValueKey(_traceKey),
        letter: _item.firstLetter,
        onChanged: (count) => setState(() => _tracePointCount = count),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _tracePointCount == 0
            ? null
            : () => setState(() {
                _tracePointCount = 0;
                _traceKey++;
              }),
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Clear'),
      ),
      const SizedBox(height: 8),
      FilledButton.icon(
        onPressed: _tracePointCount < 5
            ? null
            : () {
                widget.progress.markCorrect();
                _advance();
              },
        icon: const Icon(Icons.check_rounded),
        label: const Text('Done tracing'),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: readerPurple,
        ),
      ),
    ],
  );
}

class _ActivityProgress extends StatelessWidget {
  const _ActivityProgress({required this.index, required this.total});
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: LinearProgressIndicator(
            minHeight: 9,
            value: (index + 1) / total,
            backgroundColor: const Color(0xFFE6E4F0),
            color: readerPurple,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Text('${index + 1} / $total', style: const TextStyle(color: readerInk)),
    ],
  );
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.label,
    required this.selected,
    required this.correct,
    required this.onTap,
    this.leading,
  });
  final String label;
  final String? leading;
  final bool selected;
  final bool? correct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected && correct == true
        ? const Color(0xFFDDF8E7)
        : selected && correct == false
        ? const Color(0xFFFFE9E9)
        : Colors.white;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE6E4F0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leading != null) ...[
                Text(leading!, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: readerInk,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    required this.label,
    required this.selected,
    required this.matched,
    required this.picture,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final bool matched;
  final bool picture;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: matched
          ? const Color(0xFFDDF8E7)
          : selected
          ? const Color(0xFFECE7FF)
          : Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          height: 74,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFE6E4F0)),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: readerInk,
              fontSize: picture ? 34 : 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    ),
  );
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({required this.message, required this.correct});
  final String? message;
  final bool? correct;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 220),
    transitionBuilder: (child, animation) => ScaleTransition(
      scale: animation,
      child: FadeTransition(opacity: animation, child: child),
    ),
    child: message == null
        ? const SizedBox.shrink(key: ValueKey('empty'))
        : Container(
            key: ValueKey(message),
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: correct == true
                  ? const Color(0xFFDDF8E7)
                  : const Color(0xFFFFF1D7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              message!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: readerInk,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
  );
}
