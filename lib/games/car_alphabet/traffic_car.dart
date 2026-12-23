import 'package:flutter/material.dart';

class TrafficCar extends StatelessWidget {
  const TrafficCar({
    super.key,
    this.police = false,
    this.color = const Color(0xFF347FDB),
  });

  final bool police;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(102, 74),
    painter: _TrafficCarPainter(police: police, color: color),
  );
}

class _TrafficCarPainter extends CustomPainter {
  const _TrafficCarPainter({required this.police, required this.color});

  final bool police;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      const Rect.fromLTRB(5, 10, 97, 68),
      Paint()
        ..color = const Color(0x660C1728)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    final tirePaint = Paint()..color = const Color(0xFF141922);
    for (final x in [8.0, 80.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 23, 14, 39),
          const Radius.circular(5),
        ),
        tirePaint,
      );
    }

    final body = Path()
      ..moveTo(27, 5)
      ..quadraticBezierTo(51, -2, 75, 5)
      ..lineTo(94, 22)
      ..lineTo(100, 54)
      ..quadraticBezierTo(99, 66, 85, 68)
      ..lineTo(17, 68)
      ..quadraticBezierTo(3, 66, 2, 54)
      ..lineTo(8, 22)
      ..close();
    canvas.drawPath(
      body,
      Paint()..color = police ? const Color(0xFFEEF3F7) : color,
    );
    canvas.drawPath(
      body,
      Paint()
        ..color = const Color(0xFF263448)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final window = Path()
      ..moveTo(30, 12)
      ..quadraticBezierTo(51, 6, 72, 12)
      ..lineTo(82, 27)
      ..lineTo(20, 27)
      ..close();
    canvas.drawPath(window, Paint()..color = const Color(0xFF24415B));
    canvas.drawRect(
      const Rect.fromLTWH(17, 30, 68, 15),
      Paint()
        ..color = police
            ? const Color(0xFF182D43)
            : color.withValues(alpha: .78),
    );

    if (police) {
      canvas.drawRect(
        const Rect.fromLTWH(15, 31, 72, 12),
        Paint()..color = Colors.white,
      );
      final label = TextPainter(
        text: const TextSpan(
          text: 'POLICE',
          style: TextStyle(
            color: Color(0xFF1B2B3D),
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: .4,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset((size.width - label.width) / 2, 32));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(42, 6, 18, 7),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFFFF3BD),
      );
      canvas.drawRect(
        const Rect.fromLTWH(42, 6, 9, 7),
        Paint()..color = const Color(0xFFFC3448),
      );
      canvas.drawRect(
        const Rect.fromLTWH(51, 6, 9, 7),
        Paint()..color = const Color(0xFF2DA8FF),
      );
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(13, 51, 19, 8),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFF3D43),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(70, 51, 19, 8),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFF3D43),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(31, 61, 40, 5),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF3F4854),
    );
  }

  @override
  bool shouldRepaint(covariant _TrafficCarPainter oldDelegate) =>
      oldDelegate.police != police || oldDelegate.color != color;
}
