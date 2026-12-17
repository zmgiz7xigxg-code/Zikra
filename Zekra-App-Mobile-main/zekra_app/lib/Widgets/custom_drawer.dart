import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:zekra_app/Cache_Helper/cache_helper.dart';
import 'package:zekra_app/Screens/daily_task_screen.dart';
import 'package:zekra_app/Screens/previous_days_tasks_screen.dart';
import 'package:zekra_app/Screens/profile_screen.dart';
import 'package:zekra_app/Widgets/islamic_pattern_painter.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';
import 'package:zekra_app/network/constants_and_endpoints.dart';
import 'package:zekra_app/network/dio_helper.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  static const Color gold = Color(0xFFD7B46A);
  static const Color deepGreen = Color(0xFF0B3B2E);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Drawer(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: SafeArea(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: gold.withOpacity(0.22)),
              boxShadow: [
                BoxShadow(
                  blurRadius: 22,
                  offset: const Offset(0, 12),
                  color: Colors.black.withOpacity(0.30),
                ),
              ],
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Color(0xFF0B3B2E),
                  Color(0xFF0A2A22),
                  Color(0xFF081F19),
                ],
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                children: [
                  // Islamic subtle pattern
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.10,
                      child: CustomPaint(
                        painter: IslamicPatternPainter(color: gold),
                      ),
                    ),
                  ),

                  Column(
                    children: [
                      _DrawerHeader(),
                      const SizedBox(height: 10),

                      _DrawerItem(
                        icon: Icons.person_rounded,
                        title: 'الملف الشخصي',
                        onTap: () {
                          // final previousDate = DateTime.now().subtract(const Duration(days: 1));

                          Navigator.pop(context);
                          Navigator.pushReplacementNamed(
                            context,
                            ProfileScreen.routeName,
                            // arguments: {'date': previousDate},
                          );
                        },

                      ),
                      _DrawerItem(
                        icon: Icons.house,
                        title: 'الصفحة الرئيسية',
                        onTap: () {
                          // final previousDate = DateTime.now().subtract(const Duration(days: 1));

                          Navigator.pop(context);
                          Navigator.pushReplacementNamed(
                            context,
                            DailyTasksScreen.routeName,
                            // arguments: {'date': previousDate},
                          );
                        },
                      ),

                      _DrawerItem(
                        icon: Icons.history_rounded,
                        title: 'الأيام السابقة',
                        onTap: () {
                          final previousDate = DateTime.now().subtract(
                            const Duration(days: 1),
                          );

                          Navigator.pop(context);
                          Navigator.pushReplacementNamed(
                            context,
                            PreviousDaysScreen.routeName,
                            arguments: {'date': previousDate},
                          );
                        },
                      ),

                      _DrawerItem(
                        icon: Icons.bar_chart_rounded,
                        title: 'الإحصائيات',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushReplacementNamed(context, '/statistics');
                        },
                      ),

                      const Spacer(),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Divider(
                          color: gold.withOpacity(0.22),
                          height: 1,
                        ),
                      ),

                      const SizedBox(height: 8),

                      _DrawerItem(
                        icon: Icons.logout_rounded,
                        title: 'تسجيل الخروج',
                        isDanger: true,
                        onTap: () {
                          Navigator.pop(context);
                          _logout(context);
                        },
                      ),

                      const SizedBox(height: 14),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
  try {
    // POST {{base_mobile_url}}/user-auth/logout
    // DioHelper interceptor should attach Authorization: Bearer <token>
    // print the used token 
    print('Logging out with token: $accessToken');

    await DioHelper.post(
      path: logOutEndPoint,
      data: {}, // optional, backend usually doesn't need a body
    );

    // print the response 
    print('Logout successful');
  } on DioException catch (e) {
    // optional: show message, but still proceed to local logout
    final msg = e.response?.data?['message']?.toString() ?? 'فشل تسجيل الخروج';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: ZekraBackground.deepGreen,
        content: Text(msg),
        duration: const Duration(seconds: 2),
      ),
    );
  } finally {
    // Always clear local token + navigate out
    await CacheHelper.removeData(key:'token'); // adjust if your signature differs
    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }
}

}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  static const Color gold = Color(0xFFD7B46A);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [gold.withOpacity(0.22), Colors.white.withOpacity(0.04)],
        ),
        border: Border(bottom: BorderSide(color: gold.withOpacity(0.20))),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: gold.withOpacity(0.35)),
              color: gold.withOpacity(0.12),
            ),
            child: Icon(
              Icons.mosque_rounded,
              color: gold.withOpacity(0.9),
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ذِكرى',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: gold,
                    fontFamily: 'Amiri',
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '﴿ أَلَا بِذِكْرِ ٱللَّهِ تَطْمَئِنُّ ٱلْقُلُوبُ ﴾',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withOpacity(0.70),
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDanger = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDanger;

  static const Color gold = Color(0xFFD7B46A);

  @override
  Widget build(BuildContext context) {
    final Color iconColor = isDanger
        ? Colors.redAccent.withOpacity(0.95)
        : gold.withOpacity(0.95);

    final Color textColor = isDanger
        ? Colors.redAccent.withOpacity(0.95)
        : Colors.white;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Material(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDanger
                    ? Colors.redAccent.withOpacity(0.25)
                    : gold.withOpacity(0.16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: iconColor.withOpacity(0.12),
                    border: Border.all(color: iconColor.withOpacity(0.22)),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_left_rounded,
                  color: (isDanger ? Colors.redAccent : gold).withOpacity(0.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
