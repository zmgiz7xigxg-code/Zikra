
import 'package:flutter/material.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';
import 'package:zekra_app/Widgets/zekra_card.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({required this.month});
  final String month;

  @override
  Widget build(BuildContext context) {
    return ZekraCard(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.query_stats_rounded, color: ZekraBackground.gold.withOpacity(0.9), size: 38),
              const SizedBox(height: 10),
              Text(
                'لا توجد بيانات لهذا الشهر',
                style: TextStyle(
                  color: ZekraBackground.gold,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Amiri',
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'جرّب اختيار شهر مختلف: $month',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.65),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
