import 'dart:async';

import 'package:flutter/material.dart';

import '../data/numbers_data.dart';
import '../services/number_speech_service.dart';
import '../widgets/number_card.dart';
import '../widgets/number_grid.dart';
import '../widgets/number_navigation.dart';
import 'number_drag_game_screen.dart';

const _ink = Color(0xFF26324A);
const _blue = Color(0xFF687BEA);
const _paleBlue = Color(0xFFE9EDFF);

/// A reusable 1–100 learning experience with speech, navigation, and selection.
class NumberLearningScreen extends StatefulWidget {
  const NumberLearningScreen({
    super.key,
    required this.voiceEnabled,
    required this.onExit,
  });

  final bool voiceEnabled;
  final VoidCallback onExit;

  @override
  State<NumberLearningScreen> createState() => _NumberLearningScreenState();
}

class _NumberLearningScreenState extends State<NumberLearningScreen> {
  int _selectedValue = 1;

  @override
  void initState() {
    super.initState();
    if (widget.voiceEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _speakCurrent());
    }
  }

  @override
  void didUpdateWidget(covariant NumberLearningScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.voiceEnabled && widget.voiceEnabled) _speakCurrent();
    if (oldWidget.voiceEnabled && !widget.voiceEnabled) {
      unawaited(NumberSpeechService.instance.stop());
    }
  }

  @override
  void dispose() {
    unawaited(NumberSpeechService.instance.stop());
    super.dispose();
  }

  Future<void> _speakCurrent() async {
    if (!widget.voiceEnabled) return;
    await NumberSpeechService.instance.speak(numberWord(_selectedValue));
  }

  void _selectNumber(int value) {
    if (value == _selectedValue) {
      _speakCurrent();
      return;
    }
    setState(() => _selectedValue = value);
    _speakCurrent();
  }

  @override
  Widget build(BuildContext context) {
    final item = numbersData[_selectedValue - 1];
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onExit,
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Numbers 1–100'),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 420;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                compact ? 16 : 24,
                12,
                compact ? 16 : 24,
                28,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Let’s count together!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _ink,
                          fontSize: compact ? 22 : 27,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Choose a number, tap to listen, and keep exploring.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => NumberDragGameScreen(
                              voiceEnabled: widget.voiceEnabled,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.drag_indicator_rounded),
                        label: const Text('Play Drag Numbers 1–100'),
                        style: FilledButton.styleFrom(
                          backgroundColor: _blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          textStyle: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: compact ? 270 : 310,
                        child: NumberCard(
                          key: ValueKey('number-card-$_selectedValue'),
                          item: item,
                          progressLabel: '$_selectedValue / 100',
                          onTap: _speakCurrent,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: _selectedValue / 100),
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) => LinearProgressIndicator(
                            value: value,
                            minHeight: 10,
                            color: _blue,
                            backgroundColor: _paleBlue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      NumberNavigation(
                        canGoPrevious: _selectedValue > 1,
                        canGoNext: _selectedValue < numbersData.length,
                        soundEnabled: widget.voiceEnabled,
                        onPrevious: () => _selectNumber(_selectedValue - 1),
                        onNext: () => _selectNumber(_selectedValue + 1),
                        onPlaySound: _speakCurrent,
                      ),
                      const SizedBox(height: 26),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Pick a number',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: _paleBlue,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              child: Text(
                                '${numbersData.length} numbers',
                                style: const TextStyle(
                                  color: _ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      NumberGrid(
                        items: numbersData,
                        selectedValue: _selectedValue,
                        onSelected: (number) => _selectNumber(number.value),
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
