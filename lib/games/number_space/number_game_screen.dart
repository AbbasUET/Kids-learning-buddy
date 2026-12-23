import 'dart:async';

import 'package:flutter/material.dart';

import '../../features/alphabet/services/game_sound_service.dart';
import '../../features/numbers/data/numbers_data.dart';
import '../../features/numbers/services/number_speech_service.dart';
import '../../widgets/game_celebration.dart';
import 'laser_beam.dart';
import 'number_game_controller.dart';
import 'number_target.dart';
import 'space_background.dart';
import 'space_player.dart';

class NumberGameScreen extends StatefulWidget {
  const NumberGameScreen({
    super.key,
    this.voiceEnabled = true,
    this.onComplete,
  });

  final bool voiceEnabled;
  final ValueChanged<int>? onComplete;

  @override
  State<NumberGameScreen> createState() => _NumberGameScreenState();
}

class _NumberGameScreenState extends State<NumberGameScreen>
    with TickerProviderStateMixin {
  final NumberGameController _game = NumberGameController();
  late final AnimationController _world = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();
  late final AnimationController _laser = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
  );

  static const _spots = <Offset>[
    Offset(.50, .16),
    Offset(.24, .37),
    Offset(.76, .38),
    Offset(.50, .59),
  ];

  bool _started = false;
  bool _busy = false;
  bool _completionReported = false;
  double _rocketX = .5;
  int? _hitNumber;
  int? _wrongNumber;
  int _wrongVersion = 0;
  Offset? _laserTarget;
  int _laserVersion = 0;

  @override
  void dispose() {
    _world.dispose();
    _laser.dispose();
    _game.dispose();
    unawaited(NumberSpeechService.instance.stop());
    super.dispose();
  }

  Future<void> _startGame() async {
    setState(() {
      _started = true;
      _busy = widget.voiceEnabled;
    });
    if (widget.voiceEnabled) {
      await NumberSpeechService.instance.speak('Find and shoot number one!');
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _hitTarget(int number, int slot) async {
    if (!_started || _busy || _game.isComplete) return;
    if (number != _game.targetNumber) {
      setState(() {
        _wrongNumber = number;
        _wrongVersion++;
      });
      await GameSoundService.instance.playWrong();
      if (mounted) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (mounted) setState(() => _wrongNumber = null);
      }
      return;
    }

    setState(() {
      _busy = true;
      _hitNumber = number;
      _laserTarget = _spots[slot];
      _rocketX = _spots[slot].dx;
      _laserVersion++;
    });
    _laser.forward(from: 0);
    await GameSoundService.instance.playCollect();
    await Future<void>.delayed(const Duration(milliseconds: 380));
    if (!mounted) return;

    _game.hit(number);
    setState(() {
      _hitNumber = null;
      _laserTarget = null;
      _rocketX = .5;
    });
    if (widget.voiceEnabled) {
      await NumberSpeechService.instance.speak(numberWord(number));
    }
    if (_game.isComplete) {
      if (!_completionReported) {
        _completionReported = true;
        widget.onComplete?.call(_game.stars);
      }
      await GameSoundService.instance.playSuccess();
      if (widget.voiceEnabled) {
        await NumberSpeechService.instance.speak(
          'One hundred! Archery challenge complete!',
        );
      }
    } else if (widget.voiceEnabled) {
      await NumberSpeechService.instance.speak(
        'Now find ${numberWord(_game.targetNumber)}!',
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  void _restart() {
    _game.restart();
    setState(() {
      _started = true;
      _busy = widget.voiceEnabled;
      _completionReported = false;
      _rocketX = .5;
      _hitNumber = null;
      _wrongNumber = null;
      _laserTarget = null;
    });
    if (widget.voiceEnabled) {
      unawaited(_announceStart());
    }
  }

  Future<void> _announceStart() async {
    await NumberSpeechService.instance.speak('Find and shoot number one!');
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Number Archery'),
      centerTitle: true,
      backgroundColor: const Color(0xFFECEBFF),
    ),
    body: SafeArea(
      child: AnimatedBuilder(
        animation: _game,
        builder: (context, _) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _game.isComplete
                              ? 'ARCHERY COMPLETE!'
                              : 'Hit the number ${_game.targetNumber}',
                          style: const TextStyle(
                            color: Color(0xFF263247),
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      _StarCounter(stars: _game.stars),
                      const SizedBox(width: 8),
                      Text(
                        '${_game.isComplete ? _game.total : _game.index + 1} / ${_game.total}',
                        style: const TextStyle(
                          color: Color(0xFF263247),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: _game.index / _game.total,
                      minHeight: 9,
                      color: const Color(0xFF7164E8),
                      backgroundColor: const Color(0xFFE7E5FF),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final height = constraints.maxHeight;
                    final targets = _game.targets;
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned.fill(
                            child: AnimatedBuilder(
                              animation: _world,
                              builder: (context, _) =>
                                  SpaceBackground(phase: _world.value),
                            ),
                          ),
                          for (var slot = 0; slot < targets.length; slot++)
                            _targetAt(
                              width,
                              height,
                              targets[slot],
                              slot,
                              _spots[slot],
                            ),
                          if (_laserTarget != null)
                            Positioned.fill(
                              child: AnimatedBuilder(
                                key: ValueKey('laser-$_laserVersion'),
                                animation: _laser,
                                builder: (context, _) => LaserBeam(
                                  progress: Curves.easeOut.transform(
                                    _laser.value,
                                  ),
                                  playerX: _rocketX,
                                  target: _laserTarget!,
                                ),
                              ),
                            ),
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            left: (_rocketX * width - 38)
                                .clamp(0, width - 76)
                                .toDouble(),
                            bottom: 7,
                            child: SpacePlayer(thrust: _busy),
                          ),
                          if (_hitNumber != null)
                            Positioned(
                              left: width * _rocketX - 28,
                              top: height * (_laserTarget?.dy ?? .4) - 30,
                              child: const _HitBurst(),
                            ),
                          if (!_started)
                            Positioned.fill(
                              child: ColoredBox(
                                color: const Color(0xAA111738),
                                child: Center(
                                  child: _StartCard(onStart: _startGame),
                                ),
                              ),
                            ),
                          if (_game.isComplete)
                            Positioned.fill(
                              child: ColoredBox(
                                color: const Color(0xAA111738),
                                child: GameCelebration(
                                  title: 'ARCHERY COMPLETE!',
                                  message:
                                      'You hit every number from 1 to 100!',
                                  stars: _game.stars,
                                  buttonLabel: 'Play again',
                                  onPressed: _restart,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            if (_started && !_game.isComplete)
              _NumberSelectionPanel(
                targetNumber: _game.targetNumber,
                choices: _game.targets,
                onSelect: _hitTarget,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Text(
                _wrongNumber != null
                    ? 'Nice try! Find the highlighted number and try again.'
                    : _started && !_game.isComplete
                    ? 'Tap the correct number, then shoot the target!'
                    : 'Aim at number 1 to begin your archery challenge.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF263247),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _targetAt(
    double width,
    double height,
    int number,
    int slot,
    Offset position,
  ) => AnimatedBuilder(
    animation: _world,
    builder: (context, _) {
      final targetSize = number == _game.targetNumber ? 98.0 : 74.0;
      return Positioned(
        left: position.dx * width - targetSize / 2,
        top: position.dy * height + movingBob(_world.value, slot),
        child: NumberTarget(
          key: ValueKey('number-${_game.index}-$number-$slot'),
          number: number,
          isCurrent: number == _game.targetNumber,
          isHit: number == _hitNumber,
          isWrong: number == _wrongNumber,
          wrongVersion: number == _wrongNumber ? _wrongVersion : 0,
          onTap: () => _hitTarget(number, slot),
        ),
      );
    },
  );
}

class _StarCounter extends StatelessWidget {
  const _StarCounter({required this.stars});
  final int stars;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF0BF),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text('⭐ Score: $stars'),
  );
}

class _NumberSelectionPanel extends StatelessWidget {
  const _NumberSelectionPanel({
    required this.targetNumber,
    required this.choices,
    required this.onSelect,
  });

  final int targetNumber;
  final List<int> choices;
  final void Function(int number, int slot) onSelect;

  @override
  Widget build(BuildContext context) {
    final first = ((targetNumber - 1) ~/ 10) * 10 + 1;
    final numbers = List.generate(10, (index) => first + index);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Choose a number to shoot',
              style: TextStyle(
                color: Color(0xFF263247),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, constraints) => Wrap(
              spacing: 4,
              runSpacing: 4,
              children: numbers.map((number) {
                final correct = number == targetNumber;
                final slot = choices.indexOf(number);
                return SizedBox(
                  width: (constraints.maxWidth - 16) / 5,
                  height: 32,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: correct
                          ? const Color(0xFF54D43C)
                          : const Color(0xFF9A6038),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => onSelect(number, slot),
                    child: Text('$number'),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _StartCard extends StatelessWidget {
  const _StartCard({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(28),
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('🏹', style: TextStyle(fontSize: 64)),
        const Text(
          'Ready for archery?',
          style: TextStyle(
            color: Color(0xFF263247),
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Find each number in order and shoot the target with an arrow!',
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: onStart,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Start archery'),
        ),
      ],
    ),
  );
}

class _HitBurst extends StatelessWidget {
  const _HitBurst();

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: .45, end: 1.35),
    duration: const Duration(milliseconds: 430),
    builder: (context, scale, child) => Opacity(
      opacity: (1.4 - scale).clamp(0, 1).toDouble(),
      child: Transform.scale(scale: scale, child: child),
    ),
    child: const Text('💫 ⭐ ✨', style: TextStyle(fontSize: 32)),
  );
}
