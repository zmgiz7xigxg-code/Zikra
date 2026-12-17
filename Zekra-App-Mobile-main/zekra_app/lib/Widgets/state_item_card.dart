
import 'package:flutter/material.dart';
import 'package:zekra_app/Models/statistics_items_model.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';
import 'package:zekra_app/Widgets/zekra_card.dart';

class StatItemCard extends StatelessWidget {
  const StatItemCard({
    required this.item,
    required this.assumedDays,
  });

  final StatisticsItemModel item;
  final int assumedDays;

  @override
  Widget build(BuildContext context) {
    final percent = item.percentage.clamp(0.0, 100.0);
    final progress = percent / 100.0;

    return ZekraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.fieldName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: ZekraBackground.gold.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: ZekraBackground.gold.withOpacity(0.20)),
                ),
                child: Text(
                  '${item.count}/$assumedDays',
                  style: TextStyle(
                    color: ZekraBackground.gold,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${percent.toStringAsFixed(0)}%',
                style: TextStyle(
                  color: ZekraBackground.gold.withOpacity(0.95),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.08),
              valueColor: AlwaysStoppedAnimation(ZekraBackground.gold.withOpacity(0.85)),
            ),
          ),

          const SizedBox(height: 8),
          Text(
            'تم تنفيذ هذا الذكر في ${item.count} يوم خلال الشهر.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}
