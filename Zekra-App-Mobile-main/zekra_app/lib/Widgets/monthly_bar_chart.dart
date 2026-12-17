
import 'package:flutter/material.dart';
import 'package:zekra_app/Models/statistics_items_model.dart';
import 'package:zekra_app/Widgets/bar_chart_painter.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';

class MonthlyBarChart extends StatelessWidget {
  const MonthlyBarChart({required this.items});
  final List<StatisticsItemModel> items;

  @override
  Widget build(BuildContext context) {
    // Bar heights based on percentage (0..100)
    return SizedBox(
      height: 160,
      child: CustomPaint(
        painter: BarChartPainter(
          items: items,
          gold: ZekraBackground.gold,
        ),
      ),
    );
  }
}
