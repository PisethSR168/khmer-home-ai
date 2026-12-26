import 'package:flutter/material.dart';

class FlagIcon extends StatelessWidget {
  final String locale; // 'en' or 'km'
  final double width;
  final double height;

  const FlagIcon({
    super.key,
    required this.locale,
    this.width = 20,
    this.height = 14,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: locale == 'km' ? _CambodiaFlagPainter() : _UkFlagPainter(),
        ),
      ),
    );
  }
}

class _UkFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFF012169));

    final whiteDiag = Paint()
      ..color = Colors.white
      ..strokeWidth = h * 0.22;
    canvas.drawLine(Offset.zero, Offset(w, h), whiteDiag);
    canvas.drawLine(Offset(w, 0), Offset(0, h), whiteDiag);

    final redDiag = Paint()
      ..color = const Color(0xFFC8102E)
      ..strokeWidth = h * 0.12;
    canvas.drawLine(Offset.zero, Offset(w, h), redDiag);
    canvas.drawLine(Offset(w, 0), Offset(0, h), redDiag);

    final whiteCross = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(w * 0.4, 0, w * 0.2, h), whiteCross);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.36, w, h * 0.28), whiteCross);

    final redCross = Paint()..color = const Color(0xFFC8102E);
    canvas.drawRect(Rect.fromLTWH(w * 0.44, 0, w * 0.12, h), redCross);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.42, w, h * 0.16), redCross);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CambodiaFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Blue top & bottom stripes, red center stripe
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFF032EA1));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.25, w, h * 0.5), Paint()..color = const Color(0xFFE00025));

    // Simplified white Angkor Wat silhouette
    final white = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(w * 0.32, h * 0.61, w * 0.36, h * 0.08), white);
    canvas.drawRect(Rect.fromLTWH(w * 0.35, h * 0.53, w * 0.30, h * 0.08), white);
    // Center tower
    canvas.drawRect(Rect.fromLTWH(w * 0.46, h * 0.35, w * 0.08, h * 0.18), white);
    // Left tower
    canvas.drawRect(Rect.fromLTWH(w * 0.37, h * 0.41, w * 0.06, h * 0.12), white);
    // Right tower
    canvas.drawRect(Rect.fromLTWH(w * 0.57, h * 0.41, w * 0.06, h * 0.12), white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
