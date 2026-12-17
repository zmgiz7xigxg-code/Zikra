
import 'package:flutter/material.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';
import 'package:zekra_app/Widgets/zekra_card.dart';

class TopControls extends StatelessWidget {
  const TopControls({
    required this.monthText,
    required this.onPickMonth,
    required this.onRefresh,
    required this.loading,
  });

  final String monthText;
  final VoidCallback onPickMonth;
  final VoidCallback onRefresh;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return ZekraCard(
      child: Row(
        children: [
          Expanded(
            child: Text(
              'الشهر: $monthText',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: loading ? null : onPickMonth,
            icon: Icon(Icons.calendar_month_rounded, color: ZekraBackground.gold.withOpacity(0.9)),
            label: Text(
              'تغيير',
              style: TextStyle(
                color: ZekraBackground.gold,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          IconButton(
            onPressed: loading ? null : onRefresh,
            icon: Icon(Icons.refresh_rounded, color: ZekraBackground.gold.withOpacity(0.9)),
          ),
        ],
      ),
    );
  }
}
