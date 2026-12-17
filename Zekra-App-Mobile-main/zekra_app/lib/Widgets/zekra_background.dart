import 'package:flutter/material.dart';
import 'package:zekra_app/Widgets/islamic_pattern_painter.dart';

class ZekraBackground extends StatelessWidget {
  const ZekraBackground({
    super.key,
    required this.child,
    this.showPattern = true,
  });

  final Widget child;
  final bool showPattern;

  static const Color gold = Color(0xFFD7B46A);
  static const Color deepGreen = Color(0xFF0B3B2E);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Gradient background
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color(0xFF0B3B2E),
                Color(0xFF0A2A22),
                Color(0xFF081F19),
              ],
            ),
          ),
        ),

        // Islamic subtle pattern
        if (showPattern)
          Positioned.fill(
            child: Opacity(
              opacity: 0.10,
              child: CustomPaint(
                painter: IslamicPatternPainter(color: gold),
              ),
            ),
          ),

        child,
      ],
    );
  }
}
