
import 'package:flutter/material.dart';
import 'package:zekra_app/Models/statistics_items_model.dart';

class BarChartPainter extends CustomPainter {
  BarChartPainter({
    required this.items,
    required this.gold,
  });

  final List<StatisticsItemModel> items;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = gold.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // background panel
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(18),
    );
    canvas.drawRRect(rect, bgPaint);
    canvas.drawRRect(rect, borderPaint);

    if (items.isEmpty) return;

    final padding = 14.0;
    final chartW = size.width - padding * 2;
    final chartH = size.height - padding * 2;

    // grid lines (25/50/75/100)
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..strokeWidth = 1;

    for (final p in [0.25, 0.5, 0.75, 1.0]) {
      final y = padding + chartH * (1 - p);
      canvas.drawLine(Offset(padding, y), Offset(padding + chartW, y), gridPaint);
    }

    final barCount = items.length;
    final gap = 10.0;
    final barW = (chartW - gap * (barCount - 1)) / barCount;

    final barPaint = Paint()..color = gold.withOpacity(0.85);
    final barBgPaint = Paint()..color = gold.withOpacity(0.10);

    final textPainter = TextPainter(
      textDirection: TextDirection.rtl,
      maxLines: 1,
      ellipsis: '…',
    );

    for (int i = 0; i < barCount; i++) {
      final item = items[i];
      final x = padding + i * (barW + gap);

      // bar background
      final bg = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, padding, barW, chartH),
        const Radius.circular(10),
      );
      canvas.drawRRect(bg, barBgPaint);

      // bar value
      final percent = item.percentage.clamp(0.0, 100.0) / 100.0;
      final h = chartH * percent;
      final y = padding + (chartH - h);

      final bar = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barW, h),
        const Radius.circular(10),
      );
      canvas.drawRRect(bar, barPaint);

      // label (field name short)
      textPainter.text = TextSpan(
        text: item.fieldName,
        style: TextStyle(
          color: Colors.white.withOpacity(0.75),
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
        ),
      );
      textPainter.layout(maxWidth: barW);
      textPainter.paint(canvas, Offset(x + (barW - textPainter.width) / 2, padding + chartH + 6));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
