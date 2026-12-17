import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zekra_app/Widgets/islamic_pattern_painter.dart';

class ZekraAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ZekraAppBar({
    super.key,
    this.title = 'ذِكرى',
    this.height = 66,
  });

  final String title;
  final double height;

  static const Color gold = Color(0xFFD7B46A);
  static const Color deepGreen = Color(0xFF0B3B2E);
  static const Color teal = Color(0xFF0E6B5B);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Material(
        color: Colors.transparent,
        elevation: 0,
        child: Container(
          height: preferredSize.height,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color(0xFF0E5A49),
                Color(0xFF0B3B2E),
                Color(0xFF081F19),
              ],
            ),
            boxShadow: [
              BoxShadow(
                blurRadius: 18,
                offset: const Offset(0, 10),
                color: Colors.black.withOpacity(0.25),
              ),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                // Subtle pattern
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.10,
                    child: CustomPaint(
                      painter: IslamicPatternPainter(color: gold),
                    ),
                  ),
                ),

                // Bottom gold line for premium feel
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 1,
                    color: gold.withOpacity(0.35),
                  ),
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: [
                      Builder(
                        builder: (context) => IconButton(
                          icon: const Icon(Icons.menu_rounded),
                          color: gold,
                          splashRadius: 22,
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        ),
                      ),

                      const Spacer(),

                      // Title (gold, Islamic font)
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: gold,
                          fontFamily: 'Amiri',
                          height: 1.0,
                          letterSpacing: 0.2,
                        ),
                      ),

                      const Spacer(),

                      // Optional: small decorative icon (keeps symmetry)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Icon(
                          Icons.auto_awesome,
                          color: gold.withOpacity(0.7),
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(height);
}
