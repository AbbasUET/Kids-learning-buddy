import 'package:flutter/material.dart';

class CarPlayer extends StatelessWidget {
  const CarPlayer({super.key, required this.driving});

  final bool driving;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(156, 172),
    painter: _PlayerCarPainter(driving: driving),
  );
}

class _PlayerCarPainter extends CustomPainter {
  const _PlayerCarPainter({required this.driving});

  final bool driving;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 156;
    final sy = size.height / 172;
    canvas.save();
    canvas.scale(sx, sy);

    canvas.drawOval(
      const Rect.fromLTRB(9, 125, 147, 168),
      Paint()
        ..color = const Color(0x99091427)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    if (driving) {
      final flame = Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF7CFBFF), Color(0xFF168BFF), Colors.transparent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(const Rect.fromLTWH(42, 132, 72, 40));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(45, 130, 22, 40),
          const Radius.circular(10),
        ),
        flame,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(88, 130, 22, 40),
          const Radius.circular(10),
        ),
        flame,
      );
    }

    final tire = Paint()..color = const Color(0xFF111827);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(10, 81, 24, 62),
        const Radius.circular(9),
      ),
      tire,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(122, 81, 24, 62),
        const Radius.circular(9),
      ),
      tire,
    );

    final body = Path()
      ..moveTo(42, 26)
      ..quadraticBezierTo(78, 9, 114, 26)
      ..lineTo(140, 61)
      ..quadraticBezierTo(153, 76, 151, 119)
      ..quadraticBezierTo(148, 145, 128, 153)
      ..lineTo(28, 153)
      ..quadraticBezierTo(8, 145, 5, 119)
      ..quadraticBezierTo(3, 76, 16, 61)
      ..close();
    canvas.drawShadow(body, const Color(0xAA101827), 10, true);
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF706B), Color(0xFFFA252A), Color(0xFFB60F20)],
          stops: [0, .43, 1],
        ).createShader(const Rect.fromLTWH(0, 12, 156, 145)),
    );
    canvas.drawPath(
      body,
      Paint()
        ..color = const Color(0xFFFF9D93)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final glass = Path()
      ..moveTo(45, 35)
      ..quadraticBezierTo(78, 20, 111, 35)
      ..lineTo(130, 63)
      ..lineTo(26, 63)
      ..close();
    canvas.drawPath(
      glass,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF7197B2), Color(0xFF172B42)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(const Rect.fromLTWH(26, 20, 104, 44)),
    );
    canvas.drawLine(
      const Offset(78, 29),
      const Offset(78, 63),
      Paint()
        ..color = const Color(0xFFDAE8EF)
        ..strokeWidth = 3,
    );

    final stripe = Paint()..color = const Color(0xFFF8F7F1);
    canvas.drawRect(const Rect.fromLTWH(67, 66, 9, 75), stripe);
    canvas.drawRect(const Rect.fromLTWH(81, 66, 9, 75), stripe);

    final spoiler = Paint()..color = const Color(0xFF76202A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(23, 66, 110, 9),
        const Radius.circular(4),
      ),
      spoiler,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(18, 78, 23, 17),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFFF2732),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(115, 78, 23, 17),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFFF2732),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(30, 122, 96, 18),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF202735),
    );
    for (final x in [48.0, 104.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 144, 13, 14),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF9BCBDF),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PlayerCarPainter oldDelegate) =>
      oldDelegate.driving != driving;
}
