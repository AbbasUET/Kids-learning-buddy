import 'dart:math' as math;

import 'package:flutter/material.dart';

class SpaceBackground extends StatelessWidget {
  const SpaceBackground({super.key, required this.phase});

  final double phase;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _SpacePainter(phase),
    child: const SizedBox.expand(),
  );
}

class _SpacePainter extends CustomPainter {
  const _SpacePainter(this.phase);
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final background = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF53C8FF), Color(0xFFB9EBFF), Color(0xFF83CE62)],
      ).createShader(rect);
    canvas.drawRect(rect, background);

    final hills = Paint()..color = const Color(0xFF58A957);
    final hillPath = Path()
      ..moveTo(0, size.height * .48)
      ..quadraticBezierTo(
        size.width * .22,
        size.height * .26,
        size.width * .42,
        size.height * .48,
      )
      ..quadraticBezierTo(
        size.width * .72,
        size.height * .25,
        size.width,
        size.height * .46,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hillPath, hills);

    final castle = Paint()..color = const Color(0xFFB9C9D8);
    final stone = Paint()..color = const Color(0xFF7D91A8);
    final cx = size.width * .5;
    final baseY = size.height * .57;
    canvas.drawRect(Rect.fromLTWH(cx - 74, baseY - 92, 148, 94), castle);
    canvas.drawRect(Rect.fromLTWH(cx - 104, baseY - 126, 43, 128), stone);
    canvas.drawRect(Rect.fromLTWH(cx + 61, baseY - 126, 43, 128), stone);
    canvas.drawRect(Rect.fromLTWH(cx - 31, baseY - 145, 62, 147), castle);
    for (final towerX in [cx - 104.0, cx - 31.0, cx + 61.0]) {
      final towerWidth = towerX == cx - 31 ? 62.0 : 43.0;
      final roof = Path()
        ..moveTo(towerX - 5, baseY - (towerX == cx - 31 ? 145 : 126))
        ..lineTo(
          towerX + towerWidth / 2,
          baseY - (towerX == cx - 31 ? 184 : 165),
        )
        ..lineTo(
          towerX + towerWidth + 5,
          baseY - (towerX == cx - 31 ? 145 : 126),
        )
        ..close();
      canvas.drawPath(roof, Paint()..color = const Color(0xFFB73D44));
    }
    canvas.drawRect(
      Rect.fromLTWH(cx - 14, baseY - 52, 28, 54),
      Paint()..color = const Color(0xFF603B36),
    );
    for (final x in [cx - 87, cx - 13, cx + 78]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x.toDouble(), baseY - 103, 13, 24),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFF6ED8F5),
      );
    }

    final path = Path()
      ..moveTo(size.width * .44, baseY)
      ..lineTo(size.width * .56, baseY)
      ..lineTo(size.width * .98, size.height)
      ..lineTo(size.width * .02, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFD8B07B));

    final grass = Paint()..color = const Color(0xFF3D873E);
    for (var index = 0; index < 16; index++) {
      final y = size.height * (.56 + index / 16 * .4);
      final scale = .35 + index / 16;
      final side = index.isEven ? size.width * .07 : size.width * .89;
      canvas.drawCircle(Offset(side, y), 8 * scale, grass);
    }

    final cloud = Paint()..color = Colors.white.withValues(alpha: .7);
    for (var index = 0; index < 3; index++) {
      final x = (size.width * (.15 + index * .36) + phase * 18) % size.width;
      final y = size.height * (.12 + (index.isOdd ? .07 : 0));
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 72, height: 20),
        cloud,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpacePainter oldDelegate) =>
      oldDelegate.phase != phase;
}

double movingBob(double phase, int index) =>
    math.sin((phase * math.pi * 2) + index * 1.7) * 7;
