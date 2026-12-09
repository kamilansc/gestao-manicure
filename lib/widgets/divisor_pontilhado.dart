import 'package:flutter/material.dart';

class DivisorPontilhado extends StatelessWidget {
  const DivisorPontilhado({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(painter: DivisorPontilhadoPainter(color)),
    );
  }
}

class DivisorPontilhadoPainter extends CustomPainter {
  const DivisorPontilhadoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 4.0;
    const dashGap = 3.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;

    for (double x = 0; x < size.width; x += dashWidth + dashGap) {
      final endX = (x + dashWidth).clamp(0.0, size.width);
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(endX, size.height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant DivisorPontilhadoPainter oldDelegate) =>
      oldDelegate.color != color;
}
