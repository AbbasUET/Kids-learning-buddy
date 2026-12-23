import 'dart:math' as math;

import 'package:flutter/material.dart';

class RoadBackground extends StatelessWidget {
  const RoadBackground({super.key, required this.phase});

  final double phase;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _RoadPainter(phase), child: const SizedBox.expand());
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter(this.phase);

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF20A9F5), Color(0xFFB8EEFF), Color(0xFF78C85A)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    final horizon = size.height * .36;
    final building = Paint()..color = const Color(0x88638CA6);
    for (var index = 0; index < 11; index++) {
      final x = size.width * (index / 11);
      final w = size.width * (.045 + (index % 3) * .012);
      final h = size.height * (.10 + (index % 4) * .045);
      canvas.drawRect(Rect.fromLTWH(x, horizon - h, w, h), building);
      final windows = Paint()..color = const Color(0x99D8F5FF);
      for (var row = 0; row < 3; row++) {
        canvas.drawRect(
          Rect.fromLTWH(x + w * .2, horizon - h + 7 + row * 12, w * .18, 5),
          windows,
        );
      }
    }

    final grass = Paint()..color = const Color(0xFF64B849);
    canvas.drawRect(
      Rect.fromLTWH(0, horizon, size.width, size.height - horizon),
      grass,
    );
    final roadPath = Path()
      ..moveTo(size.width * .40, horizon)
      ..lineTo(size.width * .60, horizon)
      ..lineTo(size.width * 1.02, size.height)
      ..lineTo(size.width * -.02, size.height)
      ..close();
    canvas.drawPath(roadPath, Paint()..color = const Color(0xFF444A55));

    final shoulder = Paint()
      ..color = const Color(0xFFFFD45F)
      ..strokeWidth = 4;
    canvas.drawLine(
      Offset(size.width * .40, horizon),
      Offset(size.width * -.02, size.height),
      shoulder,
    );
    canvas.drawLine(
      Offset(size.width * .60, horizon),
      Offset(size.width * 1.02, size.height),
      shoulder,
    );

    double roadX(double lanePosition, double depth) {
      final left = size.width * (.40 - .42 * depth);
      final width = size.width * (.20 + .84 * depth);
      return left + width * lanePosition;
    }

    final dashPaint = Paint()..color = Colors.white.withValues(alpha: .88);
    for (final lanePosition in [.333, .667]) {
      for (var index = 0; index < 9; index++) {
        final depth = ((index / 9 + phase) % 1);
        final nextDepth = (depth + .035 + depth * .045).clamp(0.0, 1.0);
        final y1 = horizon + (size.height - horizon) * depth;
        final y2 = horizon + (size.height - horizon) * nextDepth;
        canvas.drawLine(
          Offset(roadX(lanePosition, depth), y1),
          Offset(roadX(lanePosition, nextDepth), y2),
          dashPaint..strokeWidth = 1.4 + depth * 5,
        );
      }
    }

    for (var index = 0; index < 12; index++) {
      final depth = ((index / 12 + phase) % 1);
      final y = horizon + (size.height - horizon) * depth;
      final radius = 4 + depth * 22;
      final left = Paint()..color = const Color(0xFF287D38);
      final right = Paint()..color = const Color(0xFF358D3D);
      canvas.drawCircle(
        Offset(size.width * (.05 - .01 * depth), y),
        radius,
        left,
      );
      canvas.drawCircle(
        Offset(size.width * (.95 + .01 * depth), y),
        radius,
        right,
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(size.width * (.05 - .01 * depth), y + radius),
          width: 5 + depth * 8,
          height: radius * 1.3,
        ),
        Paint()..color = const Color(0xFF795433),
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(size.width * (.95 + .01 * depth), y + radius),
          width: 5 + depth * 8,
          height: radius * 1.3,
        ),
        Paint()..color = const Color(0xFF795433),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter oldDelegate) =>
      oldDelegate.phase != phase;
}

double movingBob(double phase, int index) =>
    math.sin((phase * math.pi * 2) + index * 1.7) * 7;
