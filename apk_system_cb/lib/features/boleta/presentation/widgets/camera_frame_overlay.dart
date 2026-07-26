import 'package:flutter/material.dart';

/// Overlay que dibuja el marco guía para encuadrar la boleta de pago.
/// Oscurece los bordes y deja una ventana transparente en el centro.
class CameraFrameOverlay extends CustomPainter {
  final double frameWidthRatio;  // proporción del ancho de la ventana
  final double frameHeightRatio; // proporción del alto de la ventana
  final Color frameColor;
  final Color overlayColor;

  CameraFrameOverlay({
    this.frameWidthRatio = 0.90,
    this.frameHeightRatio = 0.72,
    this.frameColor = const Color(0xFF1691D5),
    this.overlayColor = const Color(0x88000000),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final frameW = size.width * frameWidthRatio;
    final frameH = size.height * frameHeightRatio;
    final left = (size.width - frameW) / 2;
    final top = (size.height - frameH) / 2;
    final frameRect = Rect.fromLTWH(left, top, frameW, frameH);
    final rRadius = const Radius.circular(8);

    // Fondo oscuro con hueco central
    final bgPaint = Paint()..color = overlayColor;
    final fullPath = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final holePath = Path()..addRRect(RRect.fromRectAndRadius(frameRect, rRadius));
    final combined = Path.combine(PathOperation.difference, fullPath, holePath);
    canvas.drawPath(combined, bgPaint);

    // Esquinas del marco (L-shapes)
    final cornerPaint = Paint()
      ..color = frameColor
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const cornerLen = 24.0;

    void drawCorner(double x, double y, bool right, bool bottom) {
      final dx = right ? -cornerLen : cornerLen;
      final dy = bottom ? -cornerLen : cornerLen;
      canvas.drawLine(Offset(x, y), Offset(x + dx, y), cornerPaint);
      canvas.drawLine(Offset(x, y), Offset(x, y + dy), cornerPaint);
    }

    drawCorner(left, top, false, false);       // top-left
    drawCorner(left + frameW, top, true, false); // top-right
    drawCorner(left, top + frameH, false, true); // bottom-left
    drawCorner(left + frameW, top + frameH, true, true); // bottom-right
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
