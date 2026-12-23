import 'dart:math' as math;

import 'package:flutter/material.dart';

class LaserBeam extends StatelessWidget {
  const LaserBeam({
    super.key,
    required this.progress,
    required this.playerX,
    required this.target,
  });

  final double progress;
  final double playerX;
  final Offset target;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _LaserPainter(progress, playerX, target),
    child: const SizedBox.expand(),
  );
}

class _LaserPainter extends CustomPainter {
  const _LaserPainter(this.progress, this.playerX, this.target);

  final double progress;
  final double playerX;
  final Offset target;

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(playerX * size.width, size.height * .91);
    final end = Offset(target.dx * size.width, target.dy * size.height);
    final current = Offset.lerp(start, end, progress)!;

    canvas.drawLine(
      start,
      current,
      Paint()
        ..color = const Color(0xFFFFB329).withValues(alpha: .4)
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawLine(
      start,
      current,
      Paint()
        ..color = const Color(0xFFB56A25)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      start,
      current,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    final angle = math.atan2(current.dy - start.dy, current.dx - start.dx);
    final arrowHead = Path()
      ..moveTo(current.dx, current.dy)
      ..lineTo(
        current.dx - 16 * math.cos(angle - .45),
        current.dy - 16 * math.sin(angle - .45),
      )
      ..lineTo(
        current.dx - 16 * math.cos(angle + .45),
        current.dy - 16 * math.sin(angle + .45),
      )
      ..close();
    canvas.drawPath(arrowHead, Paint()..color = const Color(0xFFE2A33D));
  }

  @override
  bool shouldRepaint(covariant _LaserPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.playerX != playerX ||
      oldDelegate.target != target;
}
