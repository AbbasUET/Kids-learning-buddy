import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/alphabet/data/alphabet_data.dart';
import '../../features/alphabet/services/speech_service.dart';
import '../../features/alphabet/services/game_sound_service.dart';
import 'alphabet_highway_game.dart';

class CarAlphabetScreen extends StatefulWidget {
  const CarAlphabetScreen({
    super.key,
    this.voiceEnabled = true,
    this.onComplete,
  });
  final bool voiceEnabled;
  final ValueChanged<int>? onComplete;
  @override
  State<CarAlphabetScreen> createState() => _CarAlphabetScreenState();
}

enum _Screen { home, cars, race }

class _CarAlphabetScreenState extends State<CarAlphabetScreen> {
  _Screen _screen = _Screen.home;
  AlphabetHighwayGame? _game;
  int _carIndex = 0, _highScore = 0;
  String _message = 'Collect the glowing letters in A to Z order';
  bool _crashing = false;
  bool _soundEnabled = true;
  Timer? _crashTimer;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _carIndex = p.getInt('highway.selectedCar') ?? 0;
      _highScore = p.getInt('highway.highScore') ?? 0;
      _soundEnabled = p.getBool('highway.soundEnabled') ?? true;
    });
  }

  void _notifyGame() {
    if (mounted) setState(() {});
  }

  void _createGame() {
    if (_game != null) {
      _game!.carIndex = _carIndex;
      _game!.reset();
      _game!.resumeEngine();
      return;
    }
    _game = AlphabetHighwayGame(
      carIndex: _carIndex,
      onChanged: _notifyGame,
      onLetter: (correct) {
        if (!mounted) return;
        if (_soundEnabled)
          unawaited(
            correct
                ? GameSoundService.instance.playCollect()
                : GameSoundService.instance.playWrongLetter(),
          );
        final g = _game;
        if (correct && widget.voiceEnabled && g != null) {
          final spokenIndex = (g.targetIndex - 1).clamp(0, 25).toInt();
          final item = alphabetData[spokenIndex];
          unawaited(
            AlphabetSpeechService.instance.speak(
              '${item.letter}, ${item.word}. Now find ${g.target}.',
            ),
          );
        }
        setState(() {
          _message = correct
              ? 'Great! Now find ${_game?.target ?? 'Z'}'
              : 'Try again! Find ${_game?.target ?? 'A'}';
        });
      },
      onCrash: () {
        if (!mounted) return;
        if (_soundEnabled)
          unawaited(GameSoundService.instance.playWrongLetter());
        setState(() {
          _crashing = true;
          _message = 'Crash! Watch out for traffic';
        });
        _crashTimer?.cancel();
        _crashTimer = Timer(const Duration(milliseconds: 550), () {
          if (mounted) setState(() => _crashing = false);
        });
      },
      onFinish: () {
        unawaited(_saveResult());
      },
    );
    _game!.reset();
  }

  Future<void> _saveResult() async {
    final g = _game;
    if (g == null) return;
    final prefs = await SharedPreferences.getInstance();
    final best = g.score > _highScore ? g.score : _highScore;
    await prefs.setInt('highway.highScore', best);
    final unlocks = highwayCars
        .where((c) => c.unlockScore <= best)
        .map((c) => c.name)
        .toList();
    await prefs.setStringList('highway.unlockedCars', unlocks);
    if (g.targetIndex >= 26) {
      final levels =
          prefs.getStringList('highway.completedLevels') ?? <String>[];
      if (!levels.contains('A-Z')) levels.add('A-Z');
      await prefs.setStringList('highway.completedLevels', levels);
    }
    if (!mounted) return;
    setState(() => _highScore = best);
    if (g.targetIndex >= 26) {
      widget.onComplete?.call(g.score);
      if (widget.voiceEnabled)
        unawaited(
          AlphabetSpeechService.instance.speak(
            'Amazing! You collected every letter from A to Z!',
          ),
        );
    }
  }

  Future<void> _selectCar(int index) async {
    final p = await SharedPreferences.getInstance();
    _carIndex = index;
    if (_game != null) _game!.carIndex = index;
    await p.setInt('highway.selectedCar', index);
    if (mounted) setState(() {});
  }

  void _startRace() {
    _createGame();
    setState(() {
      _screen = _Screen.race;
      _message = 'Collect A first!';
    });
    if (widget.voiceEnabled)
      unawaited(AlphabetSpeechService.instance.speak('Find the letter A!'));
  }

  void _leaveGame() {
    _game?.isPaused = true;
    _game?.pauseEngine();
    unawaited(AlphabetSpeechService.instance.stop());
    Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _crashTimer?.cancel();
    _game?.pauseEngine();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF102D3C),
    body: _screen == _Screen.race && _game != null
        ? _buildRace()
        : _buildMenu(),
  );

  Widget _buildMenu() => Stack(
    children: [
      const Positioned.fill(child: CustomPaint(painter: _MenuRoadPainter())),
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: .06),
                const Color(0xBB071F2D),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        left: 10,
        top: 8,
        child: SafeArea(
          child: IconButton.filledTonal(
            tooltip: 'Back to app home',
            onPressed: _leaveGame,
            icon: const Icon(Icons.arrow_back_rounded),
            style: IconButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: const Color(0xCC102D3C),
            ),
          ),
        ),
      ),
      SafeArea(
        child: Center(
          child: _screen == _Screen.cars ? _buildCars() : _buildHome(),
        ),
      ),
    ],
  );

  Widget _buildHome() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text(
        'ALPHABET HIGHWAY',
        style: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          color: Colors.white,
          shadows: [
            Shadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 3)),
          ],
        ),
      ),
      const SizedBox(height: 5),
      const Text(
        'Race the road. Find every letter.',
        style: TextStyle(
          color: Color(0xFFDAF5FF),
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 20),
      _primaryButton('START YOUR RACE', Icons.play_arrow_rounded, _startRace),
      const SizedBox(height: 10),
      _secondaryButton(
        'CHOOSE YOUR CAR',
        Icons.directions_car_rounded,
        () => setState(() => _screen = _Screen.cars),
      ),
      const SizedBox(height: 5),
      TextButton.icon(
        onPressed: () async {
          final next = !_soundEnabled;
          final p = await SharedPreferences.getInstance();
          await p.setBool('highway.soundEnabled', next);
          if (mounted) setState(() => _soundEnabled = next);
        },
        icon: Icon(
          _soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
          color: Colors.white,
        ),
        label: Text(
          _soundEnabled ? 'SOUND ON' : 'SOUND OFF',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        'BEST SCORE  $_highScore',
        style: const TextStyle(
          color: Color(0xFFFFE17B),
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
    ],
  );

  Widget _buildCars() => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 920),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _screen = _Screen.home),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            const Text(
              'PICK YOUR CAR',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [for (var i = 0; i < highwayCars.length; i++) _carTile(i)],
        ),
        const SizedBox(height: 13),
        Text(
          '${highwayCars[_carIndex].name}   •   SPEED ${highwayCars[_carIndex].speed.toStringAsFixed(1)}   •   HANDLING ${highwayCars[_carIndex].handling.toStringAsFixed(1)}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        _primaryButton('LET’S RACE', Icons.flag_rounded, _startRace),
      ],
    ),
  );

  Widget _carTile(int i) {
    final car = highwayCars[i], unlocked = car.unlockScore <= _highScore;
    return GestureDetector(
      onTap: unlocked ? () => _selectCar(i) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 132,
        height: 128,
        margin: const EdgeInsets.symmetric(horizontal: 7),
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: _carIndex == i
              ? const Color(0xFFDAF7FF)
              : const Color(0xEEFFFFFF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _carIndex == i ? const Color(0xFF37D6FF) : Colors.white,
            width: _carIndex == i ? 3 : 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomPaint(
              size: const Size(72, 58),
              painter: _MiniCarPainter(car.color),
            ),
            const SizedBox(height: 5),
            Text(
              car.name,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            if (!unlocked)
              Text(
                'Score ${car.unlockScore} to unlock',
                style: const TextStyle(fontSize: 9, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRace() {
    final g = _game!;
    return Stack(
      fit: StackFit.expand,
      children: [
        GameWidget(game: g),
        if (_crashing)
          const Positioned.fill(
            child: IgnorePointer(child: ColoredBox(color: Color(0x33FF1A22))),
          ),
        Positioned(
          left: 15,
          top: 10,
          child: _glass(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TARGET  ${g.target}',
                  style: const TextStyle(
                    color: Color(0xFFFFDE58),
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                  ),
                ),
                Text(
                  'SCORE  ${g.score}     SPEED  ${(g.speed * 120).round()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        i < g.lives ? Icons.favorite : Icons.favorite_border,
                        color: const Color(0xFFFF6370),
                        size: 21,
                      ),
                    const SizedBox(width: 8),
                    Text(
                      '${g.targetIndex}/26',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                SizedBox(
                  width: 250,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: g.targetIndex / 26,
                      minHeight: 7,
                      backgroundColor: Colors.white24,
                      color: const Color(0xFF67E2A3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 14,
          top: 10,
          child: Row(
            children: [
              _smallButton(Icons.pause_rounded, 'Pause', () => g.togglePause()),
              const SizedBox(width: 8),
              _smallButton(Icons.home_rounded, 'Home', _leaveGame),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 12,
          child: IgnorePointer(
            child: Center(
              child: Text(
                _message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  shadows: [Shadow(color: Colors.black87, blurRadius: 5)],
                ),
              ),
            ),
          ),
        ),
        if (!g.finished && !g.isPaused) ...[
          Positioned(
            left: 18,
            bottom: 14,
            child: Row(
              children: [
                _holdControl(
                  Icons.chevron_left_rounded,
                  'Steer left',
                  () => g.steer(-1),
                  () => g.steer(0),
                ),
                const SizedBox(width: 10),
                _holdControl(
                  Icons.chevron_right_rounded,
                  'Steer right',
                  () => g.steer(1),
                  () => g.steer(0),
                ),
              ],
            ),
          ),
          Positioned(
            right: 18,
            bottom: 14,
            child: Row(
              children: [
                _holdControl(
                  Icons.remove_rounded,
                  'Brake',
                  () => g.throttle(-1),
                  () => g.throttle(0),
                ),
                const SizedBox(width: 9),
                _holdControl(
                  Icons.add_rounded,
                  'Accelerate',
                  () => g.throttle(1),
                  () => g.throttle(0),
                ),
                const SizedBox(width: 10),
                _boostButton(g),
              ],
            ),
          ),
        ],
        if (g.isPaused || g.finished)
          Positioned.fill(
            child: ColoredBox(
              color: const Color(0xA6091D2C),
              child: Center(child: _resultCard(g)),
            ),
          ),
      ],
    );
  }

  Widget _resultCard(AlphabetHighwayGame g) {
    final won = g.targetIndex >= 26;
    return Container(
      width: 380,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF4FBFF),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFF87E0F5), width: 3),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 24)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            won ? '🏆' : '${g.finished ? '💥' : '⏸️'}',
            style: const TextStyle(fontSize: 42),
          ),
          Text(
            won
                ? 'YOU DID IT!'
                : g.finished
                ? 'RACE OVER'
                : 'RACE PAUSED',
            style: const TextStyle(
              color: Color(0xFF15374A),
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            won
                ? 'You raced all the way from A to Z!'
                : '${g.targetIndex} letters collected  •  score ${g.score}',
            style: const TextStyle(
              color: Color(0xFF476475),
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!g.finished)
                _secondaryButton(
                  'RESUME',
                  Icons.play_arrow,
                  () => setState(() => g.togglePause()),
                ),
              if (!g.finished) const SizedBox(width: 10),
              _primaryButton(
                g.finished ? 'RACE AGAIN' : 'RESTART',
                Icons.refresh_rounded,
                () => setState(_startRace),
              ),
            ],
          ),
          if (g.finished)
            TextButton(
              onPressed: () => setState(() => _screen = _Screen.home),
              child: const Text('MAIN MENU'),
            ),
        ],
      ),
    );
  }

  Widget _glass({required Widget child}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xCC102D3C),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.white24),
    ),
    child: child,
  );
  Widget _smallButton(IconData icon, String label, VoidCallback action) =>
      _glass(
        child: InkWell(
          onTap: action,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );
  Widget _holdControl(
    IconData icon,
    String label,
    VoidCallback down,
    VoidCallback up,
  ) => Listener(
    onPointerDown: (_) => down(),
    onPointerUp: (_) => up(),
    onPointerCancel: (_) => up(),
    child: Tooltip(
      message: label,
      child: Container(
        width: 61,
        height: 58,
        decoration: BoxDecoration(
          color: const Color(0xCC12394A),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white70, width: 2),
        ),
        child: Icon(icon, color: Colors.white, size: 40),
      ),
    ),
  );
  Widget _boostButton(AlphabetHighwayGame g) => GestureDetector(
    onTap: () => setState(() => g.toggleBoost()),
    child: Container(
      width: 78,
      height: 58,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: const Color(0xDD087FA9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF9CF3FF), width: 2),
      ),
      child: Column(
        children: [
          const Text(
            'BOOST',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: g.boostFuel,
                color: const Color(0xFF8BF2FF),
                backgroundColor: Colors.white30,
              ),
            ),
          ),
        ],
      ),
    ),
  );
  Widget _primaryButton(String text, IconData icon, VoidCallback action) =>
      FilledButton.icon(
        onPressed: action,
        icon: Icon(icon),
        label: Text(text),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFFFCE47),
          foregroundColor: const Color(0xFF163648),
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: .7,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 5,
        ),
      );
  Widget _secondaryButton(String text, IconData icon, VoidCallback action) =>
      OutlinedButton.icon(
        onPressed: action,
        icon: Icon(icon),
        label: Text(text),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: .5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
}

class _MenuRoadPainter extends CustomPainter {
  const _MenuRoadPainter();
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF32BEEA), Color(0xFFB0E9F4), Color(0xFF50B648)],
        ).createShader(Offset.zero & s),
    );
    final p = Path()
      ..moveTo(s.width * .43, s.height * .28)
      ..lineTo(s.width * .57, s.height * .28)
      ..lineTo(s.width * .9, s.height)
      ..lineTo(s.width * .1, s.height)
      ..close();
    c.drawPath(p, Paint()..color = const Color(0xFF414B56));
    for (final x in [.46, .54])
      for (var i = 0; i < 7; i++) {
        final y = s.height * (.34 + i * .12);
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(s.width * x, y),
              width: 3 + i * 1.5,
              height: 12 + i * 5,
            ),
            const Radius.circular(3),
          ),
          Paint()..color = Colors.white,
        );
      }
    for (var i = 0; i < 9; i++) {
      final x = s.width * i / 9;
      c.drawCircle(
        Offset(x, s.height * .3),
        9 + (i % 3) * 4,
        Paint()..color = const Color(0xFF318A43),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MiniCarPainter extends CustomPainter {
  const _MiniCarPainter(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          s.width * .22,
          s.height * .05,
          s.width * .56,
          s.height * .9,
        ),
        Radius.circular(s.width * .2),
      ),
      Paint()..color = color,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          s.width * .3,
          s.height * .18,
          s.width * .4,
          s.height * .27,
        ),
        Radius.circular(7),
      ),
      Paint()..color = const Color(0xFF294B64),
    );
    for (final x in [.12, .78])
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            s.width * x,
            s.height * .22,
            s.width * .13,
            s.height * .26,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF16212A),
      );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          s.width * .3,
          s.height * .77,
          s.width * .4,
          s.height * .09,
        ),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFF4B51),
    );
  }

  @override
  bool shouldRepaint(covariant _MiniCarPainter old) => old.color != color;
}
