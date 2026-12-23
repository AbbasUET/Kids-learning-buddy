import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class HighwayCar {
  const HighwayCar(
    this.name,
    this.color,
    this.speed,
    this.handling,
    this.unlockScore,
  );
  final String name;
  final Color color;
  final double speed;
  final double handling;
  final int unlockScore;
}

const highwayCars = <HighwayCar>[
  HighwayCar('Red Rocket', Color(0xFFF3454D), 1.0, 1.0, 0),
  HighwayCar('Blue Comet', Color(0xFF2E8DEB), 1.12, .94, 40),
  HighwayCar('Sunshine', Color(0xFFFFC342), 1.04, 1.16, 100),
  HighwayCar('Emerald GT', Color(0xFF36C992), 1.2, 1.04, 180),
  HighwayCar('Violet Flash', Color(0xFF9B65E8), 1.1, 1.3, 240),
];

class _RoadObject {
  _RoadObject({
    required this.x,
    required this.y,
    required this.kind,
    required this.color,
    this.letter = '',
    this.police = false,
  });
  double x, y;
  final String kind;
  final Color color;
  final String letter;
  final bool police;
  bool counted = false;
}

/// A small, asset-free arcade racer. Flame owns the frame loop and world paint;
/// Flutter supplies the menus and touch HUD.
class AlphabetHighwayGame extends FlameGame {
  AlphabetHighwayGame({
    required this.carIndex,
    required this.onChanged,
    required this.onLetter,
    required this.onCrash,
    required this.onFinish,
  });

  int carIndex;
  final VoidCallback onChanged;
  final ValueChanged<bool> onLetter;
  final VoidCallback onCrash;
  final VoidCallback onFinish;

  int targetIndex = 0, score = 0, lives = 3;
  double playerX = .5, speed = .45, boostFuel = 1, roadPhase = 0;
  double _trafficClock = 0,
      _letterClock = 0,
      _crashTimer = 0,
      _shake = 0,
      _uiClock = 0;
  double _steer = 0, _throttle = 0;
  bool boosting = false, isPaused = true, finished = false;
  final List<_RoadObject> _objects = [];
  final _random = math.Random();

  static const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  HighwayCar get car =>
      highwayCars[carIndex.clamp(0, highwayCars.length - 1).toInt()];
  String get target => letters[targetIndex.clamp(0, 25).toInt()];

  void steer(double value) => _steer = value.clamp(-1, 1).toDouble();
  void throttle(double value) => _throttle = value.clamp(-1, 1).toDouble();
  void toggleBoost() {
    if (!isPaused && boostFuel > .04) boosting = !boosting;
  }

  void togglePause() {
    isPaused = !isPaused;
    _steer = 0;
    _throttle = 0;
    onChanged();
  }

  void reset() {
    targetIndex = score = 0;
    lives = 3;
    playerX = .5;
    speed = .45;
    boostFuel = 1;
    roadPhase = 0;
    boosting = false;
    isPaused = false;
    finished = false;
    _trafficClock = .8;
    _letterClock = .5;
    _crashTimer = _shake = _uiClock = 0;
    _objects.clear();
    for (var i = 0; i < 3; i++) {
      _objects.add(
        _RoadObject(
          x: [.32, .68, .5][i],
          y: .28 + i * .24,
          kind: 'traffic',
          color: [
            const Color(0xFF35A9CF),
            const Color(0xFFFFB438),
            const Color(0xFFE9EDF2),
          ][i],
          police: i == 2,
        ),
      );
    }
    _spawnLetter();
    onChanged();
  }

  void _spawnLetter() {
    final wrong = _random.nextDouble() < .42;
    final index = wrong
        ? (targetIndex + 1 + _random.nextInt(25)) % 26
        : targetIndex;
    _objects.add(
      _RoadObject(
        x: .28 + _random.nextDouble() * .44,
        y: -.08,
        kind: 'letter',
        color: const Color(0xFFFFDA48),
        letter: letters[index],
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isPaused || finished) return;
    final step = dt.clamp(0, .05).toDouble();
    _uiClock += step;
    if (_crashTimer > 0)
      _crashTimer = math.max(0.0, _crashTimer - step).toDouble();
    if (_shake > 0) _shake = math.max(0.0, _shake - step * 2.4).toDouble();
    if (boosting && boostFuel > 0)
      boostFuel = math.max(0.0, boostFuel - step * .24).toDouble();
    if (boostFuel <= 0)
      boosting = false;
    else if (!boosting)
      boostFuel = math.min(1.0, boostFuel + step * .045).toDouble();
    final desired = (.34 + _throttle * .27 + (boosting ? .30 : 0)) * car.speed;
    speed += (desired - speed) * math.min(1.0, step * 1.7).toDouble();
    playerX = (playerX + _steer * car.handling * step * (1.15 + speed))
        .clamp(.18, .82)
        .toDouble();
    roadPhase = (roadPhase + step * speed * (boosting ? 2.3 : 1)) % 1;
    _trafficClock += step;
    _letterClock += step;
    if (_trafficClock > 2.25) {
      _trafficClock = 0;
      if (_objects.where((o) => o.kind == 'traffic').length < 5) {
        _objects.add(
          _RoadObject(
            x: .25 + _random.nextDouble() * .5,
            y: -.12,
            kind: 'traffic',
            color: [
              const Color(0xFFE65D79),
              const Color(0xFF47BF8A),
              const Color(0xFFFFA73F),
            ][_random.nextInt(3)],
            police: _random.nextDouble() < .28,
          ),
        );
      }
    }
    if (_letterClock > 1.7 &&
        _objects.where((o) => o.kind == 'letter').length < 3) {
      _letterClock = 0;
      _spawnLetter();
    }
    for (final object in _objects) {
      object.y += step * speed * (object.kind == 'traffic' ? .43 : .38);
      if (object.kind == 'traffic' &&
          !object.counted &&
          object.y > .76 &&
          object.y < .96 &&
          (playerX - object.x).abs() < .12 &&
          _crashTimer == 0) {
        object.counted = true;
        lives--;
        speed *= .45;
        _crashTimer = 1.1;
        _shake = .8;
        onCrash();
        if (lives <= 0) {
          isPaused = true;
          finished = true;
          onFinish();
        }
      }
      if (object.kind == 'letter' &&
          !object.counted &&
          object.y > .78 &&
          object.y < .99 &&
          (playerX - object.x).abs() < .105) {
        object.counted = true;
        final correct = object.letter == target;
        if (correct) {
          score += 10;
          targetIndex++;
          if (targetIndex >= 26) {
            finished = true;
            isPaused = true;
            onFinish();
          }
        } else {
          lives--;
          speed *= .78;
          _crashTimer = .45;
          onCrash();
          if (lives <= 0) {
            isPaused = true;
            finished = true;
            onFinish();
          }
        }
        onLetter(correct);
      }
    }
    _objects.removeWhere((o) => o.y > 1.15 || o.counted);
    if (_uiClock >= .08) {
      _uiClock = 0;
      onChanged();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = size.x, h = size.y;
    if (w <= 0 || h <= 0) return;
    canvas.save();
    if (_shake > 0)
      canvas.translate(
        (_random.nextDouble() - .5) * 12 * _shake,
        (_random.nextDouble() - .5) * 9 * _shake,
      );
    _paintWorld(canvas, w, h);
    canvas.restore();
  }

  void _paintWorld(Canvas c, double w, double h) {
    final horizon = h * .32;
    c.drawRect(
      ui.Offset.zero & ui.Size(w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF51C9F2), Color(0xFFB8EDFA), Color(0xFF57B94B)],
        ).createShader(ui.Rect.fromLTWH(0, 0, w, h)),
    );
    // Soft clouds and a distant skyline.
    for (var i = 0; i < 5; i++) {
      final x = ((i * .23 + roadPhase * .015) % 1) * w;
      c.drawOval(
        ui.Rect.fromCenter(
          center: ui.Offset(x, h * (.09 + i % 2 * .07)),
          width: w * .11,
          height: h * .045,
        ),
        Paint()..color = const Color(0xBFFFFFFF),
      );
    }
    for (var i = 0; i < 13; i++) {
      final bw = w * (.025 + (i % 3) * .012), bh = h * (.05 + (i % 4) * .025);
      final x = w * i / 13;
      c.drawRect(
        ui.Rect.fromLTWH(x, horizon - bh, bw, bh),
        Paint()..color = const Color(0xFF7EADBA),
      );
      for (var j = 0; j < 3; j++)
        c.drawRect(
          ui.Rect.fromLTWH(x + bw * .2, horizon - bh + j * 8 + 3, bw * .2, 3),
          Paint()..color = const Color(0xFFFFE58A),
        );
    }
    c.drawRect(
      ui.Rect.fromLTWH(0, horizon, w, h - horizon),
      Paint()..color = const Color(0xFF62B84B),
    );
    final road = ui.Path()
      ..moveTo(w * .40, horizon)
      ..lineTo(w * .60, horizon)
      ..lineTo(w * 1.03, h)
      ..lineTo(w * -.03, h)
      ..close();
    c.drawPath(road, Paint()..color = const Color(0xFF3D4650));
    final edge = Paint()
      ..color = const Color(0xFFF7D974)
      ..strokeWidth = 4;
    c.drawLine(ui.Offset(w * .4, horizon), ui.Offset(w * -.03, h), edge);
    c.drawLine(ui.Offset(w * .6, horizon), ui.Offset(w * 1.03, h), edge);
    for (final lane in [.333, .667]) {
      for (var i = 0; i < 9; i++) {
        final d = (i / 9 + roadPhase) % 1, y = horizon + (h - horizon) * d;
        final rw = .2 + .86 * d, left = .4 - .43 * d;
        c.drawRRect(
          ui.RRect.fromRectAndRadius(
            ui.Rect.fromCenter(
              center: ui.Offset(w * (left + rw * lane), y),
              width: w * (.005 + d * .013),
              height: h * (.017 + d * .045),
            ),
            const ui.Radius.circular(4),
          ),
          Paint()..color = Colors.white.withValues(alpha: .85),
        );
      }
    }
    // Tree rows, moving guardrail blocks and occasional overpass.
    for (var i = 0; i < 11; i++) {
      final d = (i / 11 + roadPhase) % 1;
      final y = horizon + (h - horizon) * d;
      final r = 5 + d * 22;
      for (final side in [.065, .935]) {
        final x = w * (side + (side < .5 ? -.02 : .02) * d);
        c.drawRect(
          ui.Rect.fromCenter(
            center: ui.Offset(x, y + r),
            width: r * .28,
            height: r * 1.8,
          ),
          Paint()..color = const Color(0xFF805A35),
        );
        c.drawCircle(
          ui.Offset(x, y),
          r,
          Paint()..color = const Color(0xFF23834B),
        );
        c.drawCircle(
          ui.Offset(x - r * .35, y - r * .3),
          r * .58,
          Paint()..color = const Color(0xFF40A84D),
        );
      }
      if (i % 2 == 0)
        for (final side in [.25, .75])
          c.drawRect(
            ui.Rect.fromLTWH(w * side, y, w * .055, 4 + d * 13),
            Paint()..color = Colors.white,
          );
    }
    if (roadPhase > .48 && roadPhase < .63) {
      final y = horizon + (roadPhase - .48) * h * 3.4;
      c.drawRect(
        ui.Rect.fromLTWH(w * .32, y, w * .36, h * .025),
        Paint()..color = const Color(0xFFBAC7CC),
      );
    }
    for (final o in _objects) {
      final perspective = (.4 + o.y * .8);
      final x = w * (.4 + o.x * (.2 + .86 * o.y));
      final y = horizon + (h - horizon) * o.y;
      if (o.kind == 'letter')
        _drawLetter(c, x, y, 22 * perspective, o.letter);
      else
        _drawCar(
          c,
          x,
          y,
          w * .078 * perspective,
          h * .12 * perspective,
          o.color,
          police: o.police,
          lights: roadPhase,
        );
    }
    final px = w * (.4 + playerX * (.2 + .86 * .96));
    if (boosting)
      for (var i = 0; i < 9; i++) {
        final x = w * (i / 9);
        c.drawLine(
          ui.Offset(x, h * .42),
          ui.Offset(x + (i - 4) * 13, h * .7),
          Paint()
            ..color = const Color(0x99D9FAFF)
            ..strokeWidth = 2,
        );
      }
    _drawCar(
      c,
      px,
      h * .84,
      w * .18,
      h * .22,
      car.color,
      player: true,
      flame: boosting || speed > .45,
    );
    if (_crashTimer > 0) {
      final p = Paint()
        ..color = const Color(0xAAFFB13B)
        ..strokeWidth = 3;
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        c.drawLine(
          ui.Offset(
            px + math.cos(a) * w * .07,
            h * .84 + math.sin(a) * h * .07,
          ),
          ui.Offset(
            px + math.cos(a) * w * .12,
            h * .84 + math.sin(a) * h * .12,
          ),
          p,
        );
      }
    }
  }

  void _drawLetter(Canvas c, double x, double y, double r, String letter) {
    final pulse = 1 + math.sin(roadPhase * math.pi * 14) * .08;
    c.drawCircle(
      ui.Offset(x, y),
      r * pulse * 1.5,
      Paint()
        ..color = const Color(0x55FFE55D)
        ..maskFilter = const MaskFilter.blur(ui.BlurStyle.normal, 12),
    );
    c.drawCircle(
      ui.Offset(x, y),
      r * pulse,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFFFB4), Color(0xFFFFC632)],
        ).createShader(ui.Rect.fromCircle(center: ui.Offset(x, y), radius: r)),
    );
    final tp = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontSize: r * 1.25,
          fontWeight: FontWeight.w900,
          color: const Color(0xFF25394A),
          shadows: const [Shadow(color: Colors.white, blurRadius: 2)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, ui.Offset(x - tp.width / 2, y - tp.height / 2));
  }

  void _drawCar(
    Canvas c,
    double x,
    double y,
    double w,
    double h,
    Color color, {
    bool police = false,
    bool player = false,
    bool flame = false,
    double lights = 0,
  }) {
    c.drawOval(
      ui.Rect.fromCenter(
        center: ui.Offset(x, y + h * .32),
        width: w * 1.15,
        height: h * .25,
      ),
      Paint()
        ..color = const Color(0x66071321)
        ..maskFilter = const MaskFilter.blur(ui.BlurStyle.normal, 5),
    );
    final rect = ui.Rect.fromCenter(
      center: ui.Offset(x, y),
      width: w,
      height: h,
    );
    c.drawRRect(
      ui.RRect.fromRectAndRadius(
        ui.Rect.fromLTWH(rect.left, rect.top + h * .15, w * .18, h * .63),
        ui.Radius.circular(w * .08),
      ),
      Paint()..color = const Color(0xFF101923),
    );
    c.drawRRect(
      ui.RRect.fromRectAndRadius(
        ui.Rect.fromLTWH(
          rect.right - w * .18,
          rect.top + h * .15,
          w * .18,
          h * .63,
        ),
        ui.Radius.circular(w * .08),
      ),
      Paint()..color = const Color(0xFF101923),
    );
    final body = ui.Path()
      ..moveTo(x - w * .28, y - h * .48)
      ..quadraticBezierTo(x, y - h * .58, x + w * .28, y - h * .48)
      ..lineTo(x + w * .47, y - h * .18)
      ..lineTo(x + w * .5, y + h * .34)
      ..quadraticBezierTo(x + w * .48, y + h * .49, x + w * .32, y + h * .5)
      ..lineTo(x - w * .32, y + h * .5)
      ..quadraticBezierTo(x - w * .48, y + h * .49, x - w * .5, y + h * .34)
      ..lineTo(x - w * .47, y - h * .18)
      ..close();
    c.drawPath(
      body,
      Paint()
        ..shader = ui.Gradient.linear(
          ui.Offset(x - w / 2, y - h / 2),
          ui.Offset(x + w / 2, y + h / 2),
          [
            police ? const Color(0xFFF6F8FA) : color,
            police ? const Color(0xFFADB9C5) : color.withValues(alpha: .7),
          ],
        ),
    );
    final glass = ui.Path()
      ..moveTo(x - w * .25, y - h * .39)
      ..quadraticBezierTo(x, y - h * .49, x + w * .25, y - h * .39)
      ..lineTo(x + w * .34, y - h * .12)
      ..lineTo(x - w * .34, y - h * .12)
      ..close();
    c.drawPath(glass, Paint()..color = const Color(0xFF193A55));
    if (police) {
      c.drawRect(
        ui.Rect.fromCenter(
          center: ui.Offset(x, y + h * .09),
          width: w * .7,
          height: h * .13,
        ),
        Paint()..color = const Color(0xFFFAFBFF),
      );
      c.drawRect(
        ui.Rect.fromCenter(
          center: ui.Offset(x - w * .1, y - h * .46),
          width: w * .12,
          height: h * .07,
        ),
        Paint()
          ..color = (lights % .3 < .15
              ? const Color(0xFFFF4053)
              : const Color(0xFF318EFF)),
      );
      c.drawRect(
        ui.Rect.fromCenter(
          center: ui.Offset(x + w * .1, y - h * .46),
          width: w * .12,
          height: h * .07,
        ),
        Paint()
          ..color = (lights % .3 < .15
              ? const Color(0xFF318EFF)
              : const Color(0xFFFF4053)),
      );
    }
    if (player) {
      c.drawRRect(
        ui.RRect.fromRectAndRadius(
          ui.Rect.fromCenter(
            center: ui.Offset(x, y + h * .38),
            width: w * .65,
            height: h * .08,
          ),
          ui.Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF18232D),
      );
      if (flame) {
        for (final dx in [-.18, .18]) {
          final p = ui.Path()
            ..moveTo(x + w * dx - w * .04, y + h * .47)
            ..lineTo(x + w * dx, y + h * (.7 + _random.nextDouble() * .13))
            ..lineTo(x + w * dx + w * .04, y + h * .47)
            ..close();
          c.drawPath(
            p,
            Paint()
              ..color = (boosting
                  ? const Color(0xFF69E7FF)
                  : const Color(0xFFFF9C3C)),
          );
        }
      }
    } else {
      c.drawRect(
        ui.Rect.fromLTWH(x - w * .36, y + h * .34, w * .18, h * .08),
        Paint()..color = const Color(0xFFFF4650),
      );
      c.drawRect(
        ui.Rect.fromLTWH(x + w * .18, y + h * .34, w * .18, h * .08),
        Paint()..color = const Color(0xFFFF4650),
      );
    }
  }
}
