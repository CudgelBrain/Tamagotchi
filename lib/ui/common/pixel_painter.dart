import 'package:flutter/material.dart';

class PixelPainter extends CustomPainter {
  final List<String> pixels;
  final Color color;
  final int gridWidth;
  final int gridHeight;

  PixelPainter({
    required this.pixels,
    required this.color,
    this.gridWidth = 16,
    this.gridHeight = 16,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final pixelSize = size.width / gridWidth;

    for (int y = 0; y < pixels.length; y++) {
      for (int x = 0; x < pixels[y].length; x++) {
        if (pixels[y][x] == '1') {
          canvas.drawRect(
            Rect.fromLTWH(
              x * pixelSize,
              y * pixelSize,
              pixelSize,
              pixelSize,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
