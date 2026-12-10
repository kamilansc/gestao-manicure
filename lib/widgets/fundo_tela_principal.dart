import 'package:flutter/material.dart';

class FundoTelaPrincipal extends StatelessWidget {
  final Widget child;

  const FundoTelaPrincipal({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white70,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _CurvasSimplesPainter()),
          child,
        ],
      ),
    );
  }
}

class _CurvasSimplesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final paintRoxoSuave = Paint()
      ..color =
          const Color.fromARGB(38, 155, 123, 234) // corRoxo suave
      ..style = PaintingStyle.fill;

    final paintMelanciaSuave = Paint()
      ..color =
          const Color.fromARGB(32, 252, 108, 133) // corMelancia suave
      ..style = PaintingStyle.fill;

    // Curva única no canto superior direito (Lilás)
    final curvaSuperior = Path()
      ..moveTo(w * 0.35, 0)
      ..quadraticBezierTo(w * 0.92, h * 0.04, w, h * 0.36)
      ..lineTo(w, 0)
      ..close();

    canvas.drawPath(curvaSuperior, paintRoxoSuave);

    // Curva única no canto inferior esquerdo (Melancia)
    final curvaInferior = Path()
      ..moveTo(0, h * 0.58)
      ..quadraticBezierTo(w * 0.06, h * 0.94, w * 0.65, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(curvaInferior, paintMelanciaSuave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
