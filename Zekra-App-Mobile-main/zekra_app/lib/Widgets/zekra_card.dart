
import 'package:flutter/material.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';

class ZekraCard extends StatelessWidget {
  const ZekraCard({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ZekraBackground.gold.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            offset: const Offset(0, 8),
            color: Colors.black.withOpacity(0.16),
          ),
        ],
      ),
      child: child,
    );
  }
}
