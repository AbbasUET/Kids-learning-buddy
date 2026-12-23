import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../alphabet/services/game_sound_service.dart';
import '../data/numbers_data.dart';
import '../services/number_speech_service.dart';

const _ink = Color(0xFF26324A);
const _purple = Color(0xFF7048E8);
const _palePurple = Color(0xFFF0EBFF);
const _palette = <Color>[
  Color(0xFF4D96FF),
  Color(0xFFFF6B9A),
  Color(0xFFFFB547),
  Color(0xFF39C987),
  Color(0xFF8B6FE8),
];

/// A drag-and-drop counting game covering every number from 1 to 100.
///
/// Numbers are presented five at a time, like 1–5, 6–10 and so on, so the
/// activity stays manageable for young children while still reaching 100.
/// Children can drag a number into its place, or tap a number and then tap
/// the matching place.
class NumberDragGameScreen extends StatefulWidget {
  const NumberDragGameScreen({
    super.key,
    this.voiceEnabled = true,
    this.initialRound = 0,
    this.onComplete,
  }) : assert(initialRound >= 0 && initialRound < 20);

  final bool voiceEnabled;

  /// Zero-based round to start on. Round 0 is 1–5 and round 19 is 96–100.
  final int initialRound;

  /// Called once when the child finishes the 96–100 round. The value is the
  /// number of rounds completed during this visit.
  final ValueChanged<int>? onComplete;

  @override
  State<NumberDragGameScreen> createState() => _NumberDragGameScreenState();
}

class _NumberDragGameScreenState extends State<NumberDragGameScreen> {
  static const _numbersPerRound = 5;
  static const _roundCount = 20;

  final Random _random = Random();
  final Set<int> _completedRounds = <int>{};

  late int _round;
  late List<int> _trayNumbers;
  final Set<int> _placedNumbers = <int>{};
  int? _selectedNumber;
  String _message = 'Drag each number into its right place!';
  bool _completionReported = false;

  int get _firstNumber => _round * _numbersPerRound + 1;
  int get _lastNumber => min(_firstNumber + _numbersPerRound - 1, 100);
  List<int> get _targets => List<int>.generate(
    _lastNumber - _firstNumber + 1,
    (i) => _firstNumber + i,
  );
  bool get _roundComplete => _placedNumbers.length == _targets.length;
  bool get _isLastRound => _round == _roundCount - 1;
  int get _numbersFinished => _completedRounds.length * _numbersPerRound;

  @override
  void initState() {
    super.initState();
    _round = widget.initialRound;
    _prepareRound(announce: false);
    if (widget.voiceEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _announceRound();
      });
    }
  }

  @override
  void dispose() {
    unawaited(NumberSpeechService.instance.stop());
    super.dispose();
  }

  void _prepareRound({bool announce = true}) {
    _placedNumbers.clear();
    _selectedNumber = null;
    _message = 'Drag each number into its right place!';

    final shuffled = List<int>.of(_targets);
    do {
      shuffled.shuffle(_random);
    } while (_sameOrder(shuffled, _targets));
    _trayNumbers = shuffled;

    if (announce) _announceRound();
  }

  bool _sameOrder(List<int> first, List<int> second) {
    if (first.length != second.length) return false;
    for (var i = 0; i < first.length; i++) {
      if (first[i] != second[i]) return false;
    }
    return true;
  }

  void _announceRound() {
    if (!widget.voiceEnabled) return;
    unawaited(
      NumberSpeechService.instance.speak(
        'Drag the numbers from ${numberWord(_firstNumber)} '
        'to ${numberWord(_lastNumber)} into the right places!',
      ),
    );
  }

  void _goToRound(int round) {
    setState(() {
      _round = round;
      _prepareRound(announce: false);
    });
    _announceRound();
  }

  void _restart() {
    setState(() {
      _completedRounds.clear();
      _completionReported = false;
      _round = 0;
      _prepareRound(announce: false);
    });
    _announceRound();
  }

  void _selectNumber(int value) {
    setState(() {
      _selectedNumber = _selectedNumber == value ? null : value;
      _message = _selectedNumber == null
          ? 'Drag each number into its right place!'
          : 'Now tap the place for $value.';
    });
    if (widget.voiceEnabled && _selectedNumber != null) {
      unawaited(NumberSpeechService.instance.speak(numberWord(value)));
    }
  }

  void _tryPlace(int value, int target) {
    if (_placedNumbers.contains(target)) return;

    if (value != target) {
      setState(() {
        _message = 'That is $value. Find the place for $value.';
      });
      if (widget.voiceEnabled) {
        unawaited(GameSoundService.instance.playWrong());
        unawaited(
          NumberSpeechService.instance.speak(
            'Try again. Find the place for ${numberWord(value)}.',
          ),
        );
      }
      return;
    }

    setState(() {
      _placedNumbers.add(value);
      _selectedNumber = null;
      if (_roundComplete) _completedRounds.add(_round);
      _message = _roundComplete
          ? (_isLastRound
                ? (_completedRounds.length == _roundCount
                      ? 'Amazing! You finished 1 to 100!'
                      : 'Amazing! You reached 100!')
                : 'Great job! You finished $_firstNumber to $_lastNumber!')
          : 'Great job! That is $value.';
    });

    if (widget.voiceEnabled) {
      unawaited(GameSoundService.instance.playCollect());
      unawaited(NumberSpeechService.instance.speak(numberWord(value)));
    }

    if (_roundComplete && _isLastRound && !_completionReported) {
      _completionReported = true;
      widget.onComplete?.call(_completedRounds.length);
      if (widget.voiceEnabled) {
        unawaited(GameSoundService.instance.playSuccess());
      }
    }
  }

  Color _colourFor(int value) => _palette[(value - 1) % _palette.length];

  Widget _numberTile(int value, {required double size, bool faded = false}) {
    final selected = _selectedNumber == value;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _colourFor(value).withValues(alpha: faded ? .25 : 1),
        borderRadius: BorderRadius.circular(size * .28),
        border: Border.all(
          color: selected ? _ink : Colors.white,
          width: selected ? 4 : 3,
        ),
        boxShadow: faded
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: size * .10,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _eye(size),
                SizedBox(width: size * .08),
                _eye(size),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: size * .16),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$value',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size * .48,
                  height: 1,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _eye(double tileSize) {
    final eyeSize = max(7.0, tileSize * .14);
    return Container(
      width: eyeSize,
      height: eyeSize,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: eyeSize * .45,
          height: eyeSize * .45,
          decoration: const BoxDecoration(color: _ink, shape: BoxShape.circle),
        ),
      ),
    );
  }

  Widget _slot(int target, double size) {
    final placed = _placedNumbers.contains(target);
    return DragTarget<int>(
      key: ValueKey('number-slot-$target'),
      onWillAcceptWithDetails: (_) => !placed,
      onAcceptWithDetails: (details) => _tryPlace(details.data, target),
      builder: (context, candidateData, rejectedData) {
        final highlighted = candidateData.isNotEmpty;
        return GestureDetector(
          onTap: () {
            final selected = _selectedNumber;
            if (selected != null) _tryPlace(selected, target);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: placed
                  ? _colourFor(target)
                  : highlighted
                  ? _palePurple
                  : Colors.white,
              borderRadius: BorderRadius.circular(size * .28),
              border: Border.all(
                color: highlighted ? _purple : const Color(0xFFD8D2F2),
                width: highlighted ? 4 : 3,
              ),
            ),
            child: placed
                ? _numberTile(target, size: size)
                : Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$target',
                        style: TextStyle(
                          color: const Color(0xFFB9B2D9),
                          fontSize: size * .48,
                          height: 1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _draggableNumber(int value, double size) {
    if (_placedNumbers.contains(value)) {
      return SizedBox(width: size, height: size);
    }
    return Draggable<int>(
      key: ValueKey('drag-number-$value'),
      data: value,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.12,
          child: _numberTile(value, size: size),
        ),
      ),
      childWhenDragging: _numberTile(value, size: size, faded: true),
      child: GestureDetector(
        onTap: () => _selectNumber(value),
        child: _numberTile(value, size: size),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Drag Numbers 1–100'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _restart,
            tooltip: 'Start again from 1',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 520;
            final horizontalPadding = compact ? 14.0 : 24.0;
            final available =
                min(constraints.maxWidth, 820.0) - horizontalPadding * 2;
            final tileSize = min(112.0, (available - 4 * 10) / 5);

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                12,
                horizontalPadding,
                28,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Put the numbers in order!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _ink,
                          fontSize: compact ? 24 : 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Drag a number to its place, or tap a number and '
                        'then tap its place.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54, fontSize: 15),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Round ${_round + 1} of $_roundCount',
                              style: const TextStyle(
                                color: _ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            '$_firstNumber–$_lastNumber',
                            style: const TextStyle(
                              color: _purple,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: _numbersFinished / 100,
                          minHeight: 10,
                          color: _purple,
                          backgroundColor: _palePurple,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$_numbersFinished of 100 numbers finished',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final target in _targets)
                            _slot(target, tileSize),
                        ],
                      ),
                      const SizedBox(height: 18),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          _message,
                          key: ValueKey(_message),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7E8),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: const Color(0xFFFFE1A8),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (final value in _trayNumbers)
                              _draggableNumber(value, tileSize),
                          ],
                        ),
                      ),
                      if (_roundComplete) ...[
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: _isLastRound
                              ? _restart
                              : () => _goToRound(_round + 1),
                          icon: Icon(
                            _isLastRound
                                ? Icons.refresh_rounded
                                : Icons.arrow_forward_rounded,
                          ),
                          label: Text(
                            _isLastRound
                                ? 'Play again from 1'
                                : 'Next numbers '
                                      '${_lastNumber + 1}–${_lastNumber + 5}',
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: _purple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 28),
                      const Text(
                        'Jump to a group',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var start = 1; start <= 100; start += 10)
                            ChoiceChip(
                              label: Text('$start–${start + 9}'),
                              selected:
                                  _firstNumber >= start &&
                                  _firstNumber <= start + 9,
                              onSelected: (_) =>
                                  _goToRound((start - 1) ~/ _numbersPerRound),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
