import 'package:flutter/material.dart';

class TracingArea extends StatefulWidget {
  const TracingArea({super.key, required this.letter, required this.onChanged});
  final String letter;
  final ValueChanged<int> onChanged;

  @override
  State<TracingArea> createState() => _TracingAreaState();
}

class _TracingAreaState extends State<TracingArea> {
  final List<List<Offset>> _strokes = [];

  void _start(DragStartDetails details) {
    setState(() => _strokes.add([details.localPosition]));
    widget.onChanged(_pointCount);
  }

  void _move(DragUpdateDetails details) {
    if (_strokes.isEmpty) return;
    setState(() => _strokes.last.add(details.localPosition));
    widget.onChanged(_pointCount);
  }

  int get _pointCount => _strokes.fold(0, (sum, stroke) => sum + stroke.length);

  void clear() {
    setState(_strokes.clear);
    widget.onChanged(0);
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: GestureDetector(
      onPanStart: _start,
      onPanUpdate: _move,
      child: Container(
        height: 300,
        width: double.infinity,
        color: const Color(0xFFFFFEF8),
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.letter,
                    style: const TextStyle(
                      fontSize: 210,
                      color: Color(0x22A4A0B3),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(painter: _StrokePainter(_strokes)),
            ),
            Positioned(
              left: 16,
              right: 16,
              top: 0,
              child: Divider(color: Colors.blueGrey.shade100, height: 1),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 0,
              child: Divider(color: Colors.blueGrey.shade200, height: 1),
            ),
          ],
        ),
      ),
    ),
  );
}

class _StrokePainter extends CustomPainter {
  const _StrokePainter(this.strokes);
  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF704CE5)
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StrokePainter oldDelegate) => true;
}
