
import 'package:flutter/material.dart';

/// Very light geometric "Islamic-ish" pattern (simple + fast)
class IslamicPatternPainter extends CustomPainter {
  IslamicPatternPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const step = 42.0;
    for (double y = -step; y < size.height + step; y += step) {
      for (double x = -step; x < size.width + step; x += step) {
        final cx = x + step / 2;
        final cy = y + step / 2;

        // Draw a simple 8-point star-like shape
        final r = step * 0.22;
        final path = Path()
          ..moveTo(cx, cy - r)
          ..lineTo(cx + r * 0.7, cy - r * 0.3)
          ..lineTo(cx + r, cy)
          ..lineTo(cx + r * 0.7, cy + r * 0.3)
          ..lineTo(cx, cy + r)
          ..lineTo(cx - r * 0.7, cy + r * 0.3)
          ..lineTo(cx - r, cy)
          ..lineTo(cx - r * 0.7, cy - r * 0.3)
          ..close();

        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
