import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../features/alphabet/services/game_sound_service.dart';
import '../../features/alphabet/services/speech_service.dart';

/// Letter Rush 3D — a friendly driving game where children steer a car
/// down a city road and collect the letters A to Z in order.
///
/// The "3D" look is honest pseudo-3D: a perspective road, buildings and
/// objects that grow as they approach are all drawn with Flutter shapes
/// and [CustomPaint]. No external assets or 3D engine are used.
class LetterRushScreen extends StatefulWidget {
  const LetterRushScreen({
    super.key,
    this.voiceEnabled = true,
    this.onComplete,
  });

  final bool voiceEnabled;

  /// Called once when the child wins, with the letters collected (26).
  final ValueChanged<int>? onComplete;

  @override
  State<LetterRushScreen> createState() => _LetterRushScreenState();
}

class _LetterWord {
  const _LetterWord(this.letter, this.word, this.emoji);
  final String letter;
  final String word;
  final String emoji;

  String get phrase => '$letter is for $word';
}

const _letterWords = <_LetterWord>[
  _LetterWord('A', 'Apple', '🍎'),
  _LetterWord('B', 'Ball', '⚽'),
  _LetterWord('C', 'Cat', '🐱'),
  _LetterWord('D', 'Dog', '🐶'),
  _LetterWord('E', 'Elephant', '🐘'),
  _LetterWord('F', 'Fish', '🐟'),
  _LetterWord('G', 'Grapes', '🍇'),
  _LetterWord('H', 'House', '🏠'),
  _LetterWord('I', 'Ice cream', '🍦'),
  _LetterWord('J', 'Juice', '🧃'),
  _LetterWord('K', 'Kite', '🪁'),
  _LetterWord('L', 'Lion', '🦁'),
  _LetterWord('M', 'Mango', '🥭'),
  _LetterWord('N', 'Nest', '🪺'),
  _LetterWord('O', 'Orange', '🍊'),
  _LetterWord('P', 'Penguin', '🐧'),
  _LetterWord('Q', 'Queen', '👸'),
  _LetterWord('R', 'Rabbit', '🐰'),
  _LetterWord('S', 'Sun', '☀️'),
  _LetterWord('T', 'Tiger', '🐯'),
  _LetterWord('U', 'Umbrella', '☂️'),
  _LetterWord('V', 'Van', '🚐'),
  _LetterWord('W', 'Watch', '⌚'),
  _LetterWord('X', 'Xylophone', '🎼'),
  _LetterWord('Y', 'Yo-yo', '🪀'),
  _LetterWord('Z', 'Zebra', '🦓'),
];

enum _Phase { ready, playing, paused, gameOver, won }

enum _ObjectKind { letter, traffic }

class _RoadObject {
  _RoadObject({
    required this.kind,
    required this.lane,
    this.letterIndex = -1,
    required this.color,
  });

  final _ObjectKind kind;

  /// 0 = left, 1 = centre, 2 = right.
  final int lane;

  /// Index into [_letterWords] for letter objects, otherwise -1.
  final int letterIndex;
  final Color color;

  /// 0 at the horizon, 1 at the player's car.
  double z = 0;

  /// True once the object has been collected, hit, or passed the player.
  bool resolved = false;
}

class _LetterRushScreenState extends State<LetterRushScreen>
    with SingleTickerProviderStateMixin {
  static const _totalLetters = 26;
  static const _boostDuration = 1.2;
  static const _boostCooldownTotal = 4.0;

  final math.Random _random = math.Random();
  final FocusNode _focusNode = FocusNode();
  late final Ticker _ticker;
  Duration? _lastTick;

  _Phase _phase = _Phase.ready;
  int _score = 0;
  int _lives = 3;
  int _targetIndex = 0;
  int _lane = 1;
  double _laneX = 0; // Animated lane position, -1 (left) to 1 (right).
  final List<_RoadObject> _objects = [];
  double _roadOffset = 0;
  double _spawnTimer = 0;
  int _spawnStep = 0;
  double _boostTime = 0;
  double _boostCooldown = 0;
  double _invulnerableTime = 0;
  double _hitFlashTime = 0;
  String? _message;
  double _messageTime = 0;
  late bool _soundOn;
  bool _completionReported = false;

  static const _trafficColors = <Color>[
    Color(0xFF2E8DEB),
    Color(0xFFFFC342),
    Color(0xFF36C992),
    Color(0xFF9B65E8),
    Color(0xFFFF8A3D),
  ];

  /// Repeating spawn pattern so the target letter appears regularly and
  /// is always reachable, mixed with wrong letters and traffic.
  static const _spawnPattern = <_ObjectKind?>[
    null, // target letter
    _ObjectKind.traffic,
    _ObjectKind.letter, // wrong / out-of-order letter
    null, // target letter
    _ObjectKind.traffic,
    null, // target letter
    _ObjectKind.letter,
    _ObjectKind.traffic,
  ];

  @override
  void initState() {
    super.initState();
    _soundOn = widget.voiceEnabled;
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focusNode.dispose();
    AlphabetSpeechService.instance.stop();
    super.dispose();
  }

  // ---------------------------------------------------------------- game flow

  void _startGame() {
    setState(() {
      _phase = _Phase.playing;
      _score = 0;
      _lives = 3;
      _targetIndex = 0;
      _lane = 1;
      _laneX = 0;
      _objects.clear();
      _roadOffset = 0;
      _spawnStep = 0;
      _spawnTimer = 0.85;
      _boostTime = 0;
      _boostCooldown = 0;
      _invulnerableTime = 0;
      _hitFlashTime = 0;
      _message = 'Find the letter A!';
      _messageTime = 2;
      _completionReported = false;
      _lastTick = null;
      _spawnNext(); // First target letter appears straight away.
    });
    _focusNode.requestFocus();
  }

  void _togglePause() {
    if (_phase == _Phase.playing) {
      setState(() {
        _phase = _Phase.paused;
        _lastTick = null;
      });
      AlphabetSpeechService.instance.stop();
    } else if (_phase == _Phase.paused) {
      setState(() {
        _phase = _Phase.playing;
        _lastTick = null;
      });
      _focusNode.requestFocus();
    }
  }

  void _steer(int direction) {
    if (_phase != _Phase.playing) return;
    setState(() => _lane = (_lane + direction).clamp(0, 2));
  }

  void _boost() {
    if (_phase != _Phase.playing || _boostCooldown > 0) return;
    setState(() {
      _boostTime = _boostDuration;
      _boostCooldown = _boostCooldownTotal;
      _message = 'Boost! 🚀';
      _messageTime = 1;
    });
  }

  void _showMessage(String message, [double seconds = 1.8]) {
    _message = message;
    _messageTime = seconds;
  }

  // ------------------------------------------------------------------- update

  void _onTick(Duration elapsed) {
    if (_phase != _Phase.playing) {
      // Pause (and every non-playing phase) truly freezes the game.
      _lastTick = elapsed;
      return;
    }
    final last = _lastTick;
    _lastTick = elapsed;
    if (last == null) return;
    final dt = math.min((elapsed - last).inMicroseconds / 1e6, 0.05);
    if (dt <= 0) return;

    setState(() {
      final speedFactor = _boostTime > 0 ? 1.8 : 1.0;
      _roadOffset = (_roadOffset + dt * 0.9 * speedFactor) % 1;

      // Smooth lane changes.
      final targetX = (_lane - 1).toDouble();
      final step = 6 * dt;
      if ((_laneX - targetX).abs() <= step) {
        _laneX = targetX;
      } else {
        _laneX += step * (targetX - _laneX).sign;
      }

      if (_boostTime > 0) _boostTime = math.max(0, _boostTime - dt);
      if (_boostCooldown > 0) {
        _boostCooldown = math.max(0, _boostCooldown - dt);
      }
      if (_invulnerableTime > 0) {
        _invulnerableTime = math.max(0, _invulnerableTime - dt);
      }
      if (_hitFlashTime > 0) _hitFlashTime = math.max(0, _hitFlashTime - dt);
      if (_messageTime > 0) {
        _messageTime = math.max(0, _messageTime - dt);
        if (_messageTime == 0) _message = null;
      }

      _spawnTimer -= dt;
      if (_spawnTimer <= 0) {
        _spawnTimer = 0.85;
        _spawnNext();
      }

      final playerLane = (_laneX + 1).round().clamp(0, 2);
      for (final object in _objects) {
        object.z += dt * 0.27 * speedFactor;
        if (!object.resolved && object.z >= 0.94 && object.z <= 1.08) {
          if (object.lane == playerLane) {
            object.resolved = true;
            if (object.kind == _ObjectKind.traffic) {
              _hitTraffic();
            } else if (object.letterIndex == _targetIndex) {
              _collectLetter(object.letterIndex);
            } else {
              _touchWrongLetter(object.letterIndex);
            }
            if (_phase != _Phase.playing) return;
          }
        }
        if (!object.resolved && object.z > 1.08) {
          // Missed objects simply pass by. A missed target letter will
          // spawn again from the regular spawn pattern.
          object.resolved = true;
        }
      }
      _objects.removeWhere((object) => object.z > 1.25);
    });
  }

  void _spawnNext() {
    if (_targetIndex >= _totalLetters) return;
    final step = _spawnPattern[_spawnStep % _spawnPattern.length];
    _spawnStep++;

    if (step == null) {
      // Target letter — only one on the road at a time so it stays clear.
      final targetOnRoad = _objects.any(
        (o) =>
            o.kind == _ObjectKind.letter &&
            o.letterIndex == _targetIndex &&
            !o.resolved,
      );
      if (targetOnRoad) {
        _spawnTraffic();
        return;
      }
      _objects.add(
        _RoadObject(
          kind: _ObjectKind.letter,
          lane: _random.nextInt(3),
          letterIndex: _targetIndex,
          color: const Color(0xFFFFC342),
        ),
      );
    } else if (step == _ObjectKind.letter) {
      // A wrong / out-of-order letter near the target in the alphabet.
      var wrong = (_targetIndex + 1 + _random.nextInt(6)) % _totalLetters;
      if (wrong == _targetIndex) wrong = (wrong + 1) % _totalLetters;
      _objects.add(
        _RoadObject(
          kind: _ObjectKind.letter,
          lane: _random.nextInt(3),
          letterIndex: wrong,
          color: const Color(0xFF7ED6DF),
        ),
      );
    } else {
      _spawnTraffic();
    }
  }

  void _spawnTraffic() {
    var lane = _random.nextInt(3);
    // Keep the target letter reachable: do not drop a car right on top of
    // a target letter that has just appeared in the same lane.
    final blockingTarget = _objects.any(
      (o) =>
          o.kind == _ObjectKind.letter &&
          o.letterIndex == _targetIndex &&
          !o.resolved &&
          o.z < 0.35 &&
          o.lane == lane,
    );
    if (blockingTarget) lane = (lane + 1 + _random.nextInt(2)) % 3;
    _objects.add(
      _RoadObject(
        kind: _ObjectKind.traffic,
        lane: lane,
        color: _trafficColors[_random.nextInt(_trafficColors.length)],
      ),
    );
  }

  void _collectLetter(int letterIndex) {
    final collected = _letterWords[letterIndex];
    _score += 10;
    _targetIndex++;
    if (_soundOn) {
      GameSoundService.instance.playCollect();
      AlphabetSpeechService.instance.speak(collected.phrase);
    }
    if (_targetIndex >= _totalLetters) {
      _phase = _Phase.won;
      _showMessage('Amazing! You collected A to Z! 🏆', 4);
      if (_soundOn) {
        GameSoundService.instance.playSuccess();
        AlphabetSpeechService.instance.speak(
          'Amazing! You collected all the letters, A to Z!',
        );
      }
      if (!_completionReported) {
        _completionReported = true;
        widget.onComplete?.call(_totalLetters);
      }
    } else {
      _showMessage(
        '${collected.phrase}! ${collected.emoji}  '
        'Now find ${_letterWords[_targetIndex].letter}!',
      );
    }
  }

  void _touchWrongLetter(int letterIndex) {
    // Gentle hint only: no progress, no life lost.
    final touched = _letterWords[letterIndex];
    final target = _letterWords[_targetIndex];
    _showMessage(
      "That's ${touched.letter}! Find the letter ${target.letter} ⭐",
    );
  }

  void _hitTraffic() {
    if (_invulnerableTime > 0) return; // One crash counts once.
    _lives = math.max(0, _lives - 1);
    _invulnerableTime = 1.6;
    _hitFlashTime = 0.35;
    if (_soundOn) GameSoundService.instance.playWrong();
    if (_lives <= 0) {
      _phase = _Phase.gameOver;
      _showMessage('Oh no! No hearts left.', 3);
      AlphabetSpeechService.instance.stop();
    } else {
      _showMessage('Ouch! Watch out for cars! 💥');
    }
  }

  // -------------------------------------------------------------------- input

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      _steer(-1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.keyD) {
      _steer(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      if (_phase == _Phase.playing) {
        if (key == LogicalKeyboardKey.space) _boost();
      } else if (_phase == _Phase.paused) {
        _togglePause();
      } else {
        _startGame();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyP || key == LogicalKeyboardKey.escape) {
      _togglePause();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // ----------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBFE9FF),
      body: SafeArea(
        child: Focus(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: _onKey,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 700;
              return Column(
                children: [
                  _buildHud(),
                  _buildMissionBar(),
                  if (!wide) _buildLearningCard(compact: true),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onHorizontalDragEnd: (details) {
                              final velocity = details.primaryVelocity ?? 0;
                              if (velocity > 180) {
                                _steer(1);
                              } else if (velocity < -180) {
                                _steer(-1);
                              }
                            },
                            child: CustomPaint(
                              painter: _RoadPainter(
                                objects: List.of(_objects),
                                laneX: _laneX,
                                roadOffset: _roadOffset,
                                invulnerable: _invulnerableTime > 0,
                                invulnerableTime: _invulnerableTime,
                                hitFlash: _hitFlashTime > 0,
                                boosting: _boostTime > 0,
                              ),
                              size: Size.infinite,
                            ),
                          ),
                        ),
                        if (wide)
                          Positioned(
                            top: 12,
                            right: 12,
                            child: _buildLearningCard(compact: false),
                          ),
                        if (_message != null &&
                            (_phase == _Phase.playing ||
                                _phase == _Phase.paused))
                          Positioned(
                            top: 12,
                            left: 0,
                            right: wide ? 220 : 0,
                            child: Center(child: _buildMessageBanner()),
                          ),
                        if (_phase != _Phase.playing)
                          Positioned.fill(child: _buildOverlay()),
                      ],
                    ),
                  ),
                  _buildControls(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHud() {
    final narrow = MediaQuery.sizeOf(context).width < 480;
    return Container(
      color: const Color(0xFF6C4CF1),
      padding: EdgeInsets.symmetric(horizontal: narrow ? 8 : 12, vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.emoji_events, color: Color(0xFFFFC342)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Score: $_score',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: narrow ? 16 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: narrow ? 6 : 16),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Icon(
                  i < _lives ? Icons.favorite : Icons.favorite_border,
                  color: i < _lives ? Colors.pinkAccent : Colors.white54,
                  size: narrow ? 20 : 26,
                ),
            ],
          ),
          const Spacer(),
          IconButton(
            key: const ValueKey('letter-rush-sound'),
            tooltip: _soundOn ? 'Sound off' : 'Sound on',
            icon: Icon(
              _soundOn ? Icons.volume_up : Icons.volume_off,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() => _soundOn = !_soundOn);
              if (!_soundOn) AlphabetSpeechService.instance.stop();
            },
          ),
          IconButton(
            key: const ValueKey('letter-rush-pause'),
            tooltip: _phase == _Phase.paused ? 'Resume' : 'Pause',
            icon: Icon(
              _phase == _Phase.paused ? Icons.play_arrow : Icons.pause,
              color: Colors.white,
            ),
            onPressed: (_phase == _Phase.playing || _phase == _Phase.paused)
                ? _togglePause
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildMissionBar() {
    final target = _targetIndex < _totalLetters
        ? _letterWords[_targetIndex].letter
        : '✓';
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Collect All Letters A to Z!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3D6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFC342), width: 2),
                ),
                child: Text(
                  'Find: $target',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _targetIndex / _totalLetters,
              minHeight: 12,
              backgroundColor: const Color(0xFFE3E8F5),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF36C992),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$_targetIndex of $_totalLetters letters collected',
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildLearningCard({required bool compact}) {
    final current = _letterWords[math.min(_targetIndex, _totalLetters - 1)];
    if (compact) {
      // Compact strip above the road so it never covers the driving area
      // on small phone screens.
      return Container(
        color: const Color(0xFFFFF8E7),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              current.letter,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6C4CF1),
              ),
            ),
            const SizedBox(width: 10),
            Text(current.emoji, style: const TextStyle(fontSize: 30)),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                current.phrase,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              current.letter,
              style: const TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6C4CF1),
                height: 1,
              ),
            ),
            Text(current.emoji, style: const TextStyle(fontSize: 44)),
            Text(
              current.phrase,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        _message!,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildControls() {
    final playing = _phase == _Phase.playing;
    final boostReady = playing && _boostCooldown <= 0;
    final narrow = MediaQuery.sizeOf(context).width < 480;
    return Container(
      color: const Color(0xFF2B2350),
      padding: EdgeInsets.symmetric(
        horizontal: narrow ? 8 : 16,
        vertical: narrow ? 8 : 12,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _steerButton(
            key: const ValueKey('letter-rush-left'),
            icon: Icons.arrow_back,
            label: 'Left',
            onPressed: playing ? () => _steer(-1) : null,
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton.icon(
                key: const ValueKey('letter-rush-boost'),
                onPressed: boostReady ? _boost : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8A3D),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: narrow ? 14 : 28,
                    vertical: narrow ? 12 : 16,
                  ),
                  textStyle: TextStyle(
                    fontSize: narrow ? 16 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                icon: const Icon(Icons.rocket_launch),
                label: Text(
                  _boostCooldown > 0
                      ? 'Boost ${_boostCooldown.ceil()}s'
                      : 'Boost',
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: narrow ? 84 : 130,
                child: LinearProgressIndicator(
                  value: _boostCooldown <= 0
                      ? 1
                      : 1 - (_boostCooldown / _boostCooldownTotal),
                  minHeight: 6,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFFFFC342),
                  ),
                ),
              ),
            ],
          ),
          _steerButton(
            key: const ValueKey('letter-rush-right'),
            icon: Icons.arrow_forward,
            label: 'Right',
            onPressed: playing ? () => _steer(1) : null,
          ),
        ],
      ),
    );
  }

  Widget _steerButton({
    required Key key,
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) {
    return ElevatedButton(
      key: key,
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF6C4CF1),
        foregroundColor: Colors.white,
        minimumSize: Size(
          MediaQuery.sizeOf(context).width < 480 ? 70 : 96,
          MediaQuery.sizeOf(context).width < 480 ? 56 : 64,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 30),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildOverlay() {
    final Widget content;
    switch (_phase) {
      case _Phase.ready:
        content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🚗💨', style: TextStyle(fontSize: 36)),
            const Text(
              'Letter Rush 3D',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2B2350),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Drive through the city and collect the letters '
              'A to Z in order!\n'
              'Steer with the buttons, arrow keys, or swipe. '
              'Avoid the other cars — you have 3 hearts.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              key: const ValueKey('letter-rush-start'),
              onPressed: _startGame,
              style: _bigButtonStyle(const Color(0xFF36C992)),
              icon: const Icon(Icons.play_arrow, size: 30),
              label: const Text('Start Game'),
            ),
          ],
        );
      case _Phase.paused:
        content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Paused',
              style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              key: const ValueKey('letter-rush-resume'),
              onPressed: _togglePause,
              style: _bigButtonStyle(const Color(0xFF36C992)),
              icon: const Icon(Icons.play_arrow, size: 30),
              label: const Text('Resume'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const ValueKey('letter-rush-restart-paused'),
              onPressed: _startGame,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Restart'),
            ),
          ],
        );
      case _Phase.gameOver:
        content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('💔', style: TextStyle(fontSize: 48)),
            const Text(
              'Game Over',
              style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Score: $_score', style: const TextStyle(fontSize: 22)),
            Text(
              'Letters collected: $_targetIndex of $_totalLetters',
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              key: const ValueKey('letter-rush-restart'),
              onPressed: _startGame,
              style: _bigButtonStyle(const Color(0xFF6C4CF1)),
              icon: const Icon(Icons.restart_alt, size: 30),
              label: const Text('Restart'),
            ),
          ],
        );
      case _Phase.won:
        content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏆🎉', style: TextStyle(fontSize: 52)),
            const Text(
              'You did it!',
              style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Amazing! You collected all the letters A to Z!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 8),
            Text(
              'Final score: $_score',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              key: const ValueKey('letter-rush-play-again'),
              onPressed: _startGame,
              style: _bigButtonStyle(const Color(0xFF36C992)),
              icon: const Icon(Icons.replay, size: 30),
              label: const Text('Play Again'),
            ),
          ],
        );
      case _Phase.playing:
        content = const SizedBox.shrink();
    }

    // The road area can be short (small landscape windows, phones), and a
    // fixed-height card pushed the Start button off-screen there. Keep the
    // card scrollable and compact so the button is always reachable.
    return Container(
      color: Colors.black.withValues(alpha: 0.35),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        child: Card(
          elevation: 10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: content,
            ),
          ),
        ),
      ),
    );
  }

  ButtonStyle _bigButtonStyle(Color color) {
    return ElevatedButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
      textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    );
  }
}

/// Draws the pseudo-3D city road scene: sky, buildings, a perspective
/// three-lane road with moving markings, approaching letter objects and
/// traffic cars, and the player's car near the bottom.
class _RoadPainter extends CustomPainter {
  _RoadPainter({
    required this.objects,
    required this.laneX,
    required this.roadOffset,
    required this.invulnerable,
    required this.invulnerableTime,
    required this.hitFlash,
    required this.boosting,
  });

  final List<_RoadObject> objects;
  final double laneX;
  final double roadOffset;
  final bool invulnerable;
  final double invulnerableTime;
  final bool hitFlash;
  final bool boosting;

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * 0.42;
    final centreX = size.width / 2;

    _paintSky(canvas, size, horizonY);
    _paintBuildings(canvas, size, horizonY);
    _paintGroundAndRoad(canvas, size, horizonY, centreX);

    // Objects far away first so nearer ones draw on top.
    final sorted = List.of(objects)..sort((a, b) => a.z.compareTo(b.z));
    for (final object in sorted) {
      if (object.z < 0 || object.z > 1.2) continue;
      final pos = _roadPoint(
        size,
        horizonY,
        centreX,
        object.lane - 1,
        object.z,
      );
      final scale = 0.18 + math.pow(object.z, 2) * 1.5;
      if (object.kind == _ObjectKind.traffic) {
        _paintCar(
          canvas,
          pos,
          size.width * 0.16 * scale,
          object.color,
          isPlayer: false,
        );
      } else {
        _paintLetter(canvas, pos, size.width * 0.075 * scale, object);
      }
    }

    // Player car near the bottom centre, blinking while invulnerable.
    final blinkOff = invulnerable && (invulnerableTime * 8).floor().isEven;
    if (!blinkOff) {
      final playerPos = _roadPoint(size, horizonY, centreX, laneX, 1.0);
      _paintCar(
        canvas,
        Offset(playerPos.dx, size.height * 0.97),
        math.min(size.width * 0.24, 220),
        const Color(0xFFF3454D),
        isPlayer: true,
      );
      if (boosting) {
        _paintBoostFlames(
          canvas,
          Offset(playerPos.dx, size.height * 0.97),
          math.min(size.width * 0.24, 220),
        );
      }
    }

    if (hitFlash) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Colors.red.withValues(alpha: 0.25),
      );
    }
  }

  /// Maps a lane position (-1 left, 0 centre, 1 right) and depth z
  /// (0 horizon, 1 player) to a screen point on the road.
  Offset _roadPoint(
    Size size,
    double horizonY,
    double centreX,
    double lanePosition,
    double z,
  ) {
    final t = math.pow(z.clamp(0.0, 1.15), 1.7).toDouble();
    final y = horizonY + (size.height - horizonY) * t;
    final halfWidth = _roadHalfWidth(size, z);
    final x = centreX + lanePosition * (2 / 3) * halfWidth;
    return Offset(x, y);
  }

  double _roadHalfWidth(Size size, double z) {
    final horizonHalf = size.width * 0.07;
    final bottomHalf = size.width * 0.46;
    final t = math.pow(z.clamp(0.0, 1.15), 1.7).toDouble();
    return horizonHalf + (bottomHalf - horizonHalf) * t;
  }

  void _paintSky(Canvas canvas, Size size, double horizonY) {
    final skyRect = Rect.fromLTWH(0, 0, size.width, horizonY);
    canvas.drawRect(
      skyRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7ED6FF), Color(0xFFDFF6FF)],
        ).createShader(skyRect),
    );
    // Sun.
    canvas.drawCircle(
      Offset(size.width * 0.86, horizonY * 0.35),
      math.min(size.width, size.height) * 0.055,
      Paint()..color = const Color(0xFFFFD93D),
    );
    // Clouds.
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    for (final (cx, cy, s) in [
      (0.16, 0.22, 1.0),
      (0.42, 0.13, 0.7),
      (0.66, 0.3, 0.85),
    ]) {
      final base = Offset(size.width * cx, horizonY * cy);
      final r = size.width * 0.035 * s;
      canvas.drawCircle(base, r, cloudPaint);
      canvas.drawCircle(base + Offset(r * 1.1, r * 0.25), r * 0.75, cloudPaint);
      canvas.drawCircle(base - Offset(r * 1.1, -r * 0.2), r * 0.65, cloudPaint);
    }
  }

  void _paintBuildings(Canvas canvas, Size size, double horizonY) {
    const palette = <Color>[
      Color(0xFFB8C6E8),
      Color(0xFFF2C6DE),
      Color(0xFFBDE8C9),
      Color(0xFFF7DC9B),
      Color(0xFFCFC4F5),
    ];
    final windowPaint = Paint()..color = const Color(0xFFFFF6BF);
    for (var side = 0; side < 2; side++) {
      for (var i = 0; i < 6; i++) {
        // Deterministic pseudo-random heights so buildings stay stable.
        final seed = (i * 37 + side * 61) % 10;
        final buildingWidth = size.width * 0.075;
        final buildingHeight = horizonY * (0.35 + seed * 0.06);
        final x = side == 0
            ? i * buildingWidth * 0.92
            : size.width - (i + 1) * buildingWidth * 0.92;
        final rect = Rect.fromLTWH(
          x,
          horizonY - buildingHeight,
          buildingWidth,
          buildingHeight,
        );
        canvas.drawRect(
          rect,
          Paint()..color = palette[(i + side * 2) % palette.length],
        );
        // Windows.
        final cols = 3;
        final rows = math.max(2, (buildingHeight / 26).floor());
        for (var c = 0; c < cols; c++) {
          for (var r = 0; r < rows; r++) {
            if ((c * 7 + r * 13 + i + side) % 3 == 0) continue;
            canvas.drawRect(
              Rect.fromLTWH(
                rect.left + 6 + c * (rect.width - 12) / cols,
                rect.top + 8 + r * (rect.height - 14) / rows,
                (rect.width - 12) / cols - 5,
                (rect.height - 14) / rows - 6,
              ),
              windowPaint,
            );
          }
        }
      }
    }
  }

  void _paintGroundAndRoad(
    Canvas canvas,
    Size size,
    double horizonY,
    double centreX,
  ) {
    // Grass / pavement either side of the road.
    canvas.drawRect(
      Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY),
      Paint()..color = const Color(0xFF7ED957),
    );

    final horizonHalf = _roadHalfWidth(size, 0);
    final bottomHalf = _roadHalfWidth(size, 1);
    final road = Path()
      ..moveTo(centreX - horizonHalf, horizonY)
      ..lineTo(centreX + horizonHalf, horizonY)
      ..lineTo(centreX + bottomHalf, size.height)
      ..lineTo(centreX - bottomHalf, size.height)
      ..close();
    canvas.drawPath(road, Paint()..color = const Color(0xFF4A4A5A));

    // Road edges.
    final edgePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4;
    canvas.drawLine(
      Offset(centreX - horizonHalf, horizonY),
      Offset(centreX - bottomHalf, size.height),
      edgePaint,
    );
    canvas.drawLine(
      Offset(centreX + horizonHalf, horizonY),
      Offset(centreX + bottomHalf, size.height),
      edgePaint,
    );

    // Moving lane markings give the feeling of speed.
    final markingPaint = Paint()..color = const Color(0xFFFFE066);
    const segments = 9;
    for (var i = 0; i < segments; i++) {
      final z = ((i / segments) + roadOffset) % 1.0;
      final zEnd = math.min(z + 0.045, 1.0);
      for (final divider in const [-1 / 3, 1 / 3]) {
        final start = _roadPoint(size, horizonY, centreX, divider * 1.5, z);
        final end = _roadPoint(size, horizonY, centreX, divider * 1.5, zEnd);
        final width = 2 + z * z * 9;
        canvas.drawLine(start, end, markingPaint..strokeWidth = width);
      }
    }
  }

  void _paintLetter(
    Canvas canvas,
    Offset centre,
    double radius,
    _RoadObject object,
  ) {
    final r = math.max(radius, 7.0);
    // Glow.
    canvas.drawCircle(
      centre,
      r * 1.35,
      Paint()
        ..color = object.color.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(centre, r, Paint()..color = object.color);
    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2, r * 0.09),
    );
    final letter = _letterWords[object.letterIndex].letter;
    final textPainter = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          color: const Color(0xFF2B2350),
          fontSize: r * 1.15,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      centre - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  void _paintCar(
    Canvas canvas,
    Offset bottomCentre,
    double width,
    Color color, {
    required bool isPlayer,
  }) {
    final w = math.max(width, 18.0);
    final h = w * 0.62;
    final left = bottomCentre.dx - w / 2;
    final bottom = bottomCentre.dy;
    final bodyRect = Rect.fromLTWH(left, bottom - h * 0.62, w, h * 0.62);
    final cabinRect = Rect.fromLTWH(
      left + w * 0.16,
      bottom - h,
      w * 0.68,
      h * 0.5,
    );

    // Shadow.
    canvas.drawOval(
      Rect.fromLTWH(left - w * 0.04, bottom - h * 0.1, w * 1.08, h * 0.18),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );
    // Wheels.
    final wheelPaint = Paint()..color = const Color(0xFF22222E);
    for (final wx in [left + w * 0.06, left + w * 0.8]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(wx, bottom - h * 0.34, w * 0.14, h * 0.34),
          Radius.circular(w * 0.05),
        ),
        wheelPaint,
      );
    }
    // Body and cabin.
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, Radius.circular(w * 0.12)),
      Paint()..color = color,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cabinRect, Radius.circular(w * 0.14)),
      Paint()..color = color.withValues(alpha: 0.92),
    );
    // Windows.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          cabinRect.left + w * 0.07,
          cabinRect.top + h * 0.07,
          cabinRect.width - w * 0.14,
          cabinRect.height - h * 0.14,
        ),
        Radius.circular(w * 0.09),
      ),
      Paint()..color = const Color(0xFFBFE9FF),
    );
    // Spoiler for the player's car.
    if (isPlayer) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left + w * 0.04, bottom - h * 0.78, w * 0.92, h * 0.1),
          Radius.circular(w * 0.04),
        ),
        Paint()..color = const Color(0xFF2B2350),
      );
    }
    // Lights: headlights for traffic ahead, tail lights for the player.
    final lightPaint = Paint()
      ..color = isPlayer ? const Color(0xFFFF5252) : const Color(0xFFFFF6BF);
    for (final lx in [left + w * 0.1, left + w * 0.78]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(lx, bottom - h * 0.3, w * 0.12, h * 0.13),
          Radius.circular(w * 0.04),
        ),
        lightPaint,
      );
    }
    // Friendly eyes on the windscreen.
    if (w > 60) {
      final eyePaint = Paint()..color = const Color(0xFF2B2350);
      final eyeY = cabinRect.top + cabinRect.height * 0.45;
      canvas.drawCircle(
        Offset(bottomCentre.dx - w * 0.13, eyeY),
        w * 0.035,
        eyePaint,
      );
      canvas.drawCircle(
        Offset(bottomCentre.dx + w * 0.13, eyeY),
        w * 0.035,
        eyePaint,
      );
    }
  }

  void _paintBoostFlames(Canvas canvas, Offset bottomCentre, double width) {
    final flamePaint = Paint()..color = const Color(0xFFFF8A3D);
    final innerPaint = Paint()..color = const Color(0xFFFFD93D);
    for (final fx in [-0.22, 0.22]) {
      final x = bottomCentre.dx + width * fx;
      final flame = Path()
        ..moveTo(x - width * 0.07, bottomCentre.dy)
        ..lineTo(x, bottomCentre.dy + width * 0.34)
        ..lineTo(x + width * 0.07, bottomCentre.dy)
        ..close();
      canvas.drawPath(flame, flamePaint);
      final inner = Path()
        ..moveTo(x - width * 0.035, bottomCentre.dy)
        ..lineTo(x, bottomCentre.dy + width * 0.2)
        ..lineTo(x + width * 0.035, bottomCentre.dy)
        ..close();
      canvas.drawPath(inner, innerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter oldDelegate) => true;
}
