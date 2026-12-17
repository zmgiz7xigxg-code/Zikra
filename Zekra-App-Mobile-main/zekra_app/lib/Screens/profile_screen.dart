import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:zekra_app/Widgets/custom_app_bar.dart';
import 'package:zekra_app/Widgets/custom_drawer.dart';
import 'package:zekra_app/Widgets/islamic_pattern_painter.dart';
import 'package:zekra_app/network/dio_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  static const String routeName = '/profile';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = "—";
  String gender = "—";
  String email = "—";

  bool _loading = true;
  bool _savingName = false;
  bool _changingPassword = false;

  final Color _gold = const Color(0xFFD7B46A);
  final Color _deepGreen = const Color(0xFF0B3B2E);
  final Color _teal = const Color(0xFF0E6B5B);

  @override
  void initState() {
    super.initState();
    _fetchMe();
  }

  String _genderToArabic(String? g) {
    if (g == null) return "—";
    if (g.toLowerCase() == 'male') return "ذكر";
    if (g.toLowerCase() == 'female') return "أنثى";
    return g;
  }

  InputDecoration _dialogInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
      filled: true,
      fillColor: Colors.white.withOpacity(0.06),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _gold.withOpacity(0.35)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _gold.withOpacity(0.25)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: _gold.withOpacity(0.65),
          width: 1.2,
        ),
      ),
    );
  }

  Future<void> _fetchMe() async {
    setState(() => _loading = true);

    try {
      final res = await DioHelper.get(path: '/user-auth/me');

      // Expected: { data: { ...user... }, statusCode: 200, message: "" }
      final body = res.data;
      final userJson = body?['data'] as Map<String, dynamic>?;

      if (userJson != null) {
        setState(() {
          name = (userJson['name'] ?? '—').toString();
          email = (userJson['email'] ?? '—').toString();
          gender = _genderToArabic(userJson['gender']?.toString());
        });
      }
    } on DioException catch (e) {
      final msg = e.response?.data?['message']?.toString() ??
          'حدث خطأ أثناء تحميل بيانات المستخدم';

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: _deepGreen,
            content: Text(msg),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateNameOnServer(String newName) async {
    setState(() => _savingName = true);

    try {
      await DioHelper.patch(
        path: '/user-auth/me',
        data: {'name': newName},
      );

      setState(() => name = newName);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _deepGreen,
          content: const Text('تم تحديث الاسم بنجاح'),
          duration: const Duration(seconds: 2),
        ),
      );
    } on DioException catch (e) {
      final msg =
          e.response?.data?['message']?.toString() ?? 'فشل تحديث الاسم';

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _deepGreen,
          content: Text(msg),
        ),
      );
    } finally {
      if (mounted) setState(() => _savingName = false);
    }
  }

  Future<void> _editNameDialog() async {
    final controller = TextEditingController(text: name);

    final newName = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: const Color(0xFF0D2E26),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: Text(
              "تعديل الاسم",
              style: TextStyle(color: _gold, fontWeight: FontWeight.w800),
            ),
            content: TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              cursorColor: _gold,
              decoration: _dialogInputDecoration("اكتب الاسم الجديد"),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  "إلغاء",
                  style: TextStyle(color: Colors.white.withOpacity(0.75)),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: _deepGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(context, controller.text.trim()),
                child: const Text("حفظ"),
              ),
            ],
          ),
        );
      },
    );

    if (newName != null && newName.isNotEmpty && newName != name) {
      await _updateNameOnServer(newName);
    }
  }

  Future<void> _changePasswordOnServer(String newPassword) async {
    setState(() => _changingPassword = true);

    try {
      await DioHelper.post(
        path: '/user-auth/change-password',
        data: {'newPassword': newPassword},
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _deepGreen,
          content: const Text('تم تغيير كلمة المرور بنجاح'),
          duration: const Duration(seconds: 2),
        ),
      );
    } on DioException catch (e) {
      final msg =
          e.response?.data?['message']?.toString() ?? 'فشل تغيير كلمة المرور';

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _deepGreen,
          content: Text(msg),
        ),
      );
    } finally {
      if (mounted) setState(() => _changingPassword = false);
    }
  }

  Future<void> _changePasswordDialog() async {
    final passController = TextEditingController();
    final confirmController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: const Color(0xFF0D2E26),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: Text(
              "تغيير كلمة المرور",
              style: TextStyle(color: _gold, fontWeight: FontWeight.w800),
            ),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: passController,
                    obscureText: true,
                    style: const TextStyle(color: Colors.white),
                    cursorColor: _gold,
                    decoration: _dialogInputDecoration("كلمة المرور الجديدة"),
                    validator: (v) {
                      final s = (v ?? '').trim();
                      if (s.isEmpty) return 'من فضلك أدخل كلمة المرور';
                      if (s.length < 6) {
                        return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: confirmController,
                    obscureText: true,
                    style: const TextStyle(color: Colors.white),
                    cursorColor: _gold,
                    decoration: _dialogInputDecoration("تأكيد كلمة المرور"),
                    validator: (v) {
                      final s = (v ?? '').trim();
                      if (s.isEmpty) return 'من فضلك أكد كلمة المرور';
                      if (s != passController.text.trim()) {
                        return 'كلمتا المرور غير متطابقتين';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  "إلغاء",
                  style: TextStyle(color: Colors.white.withOpacity(0.75)),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: _deepGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(context, true);
                  }
                },
                child: const Text("حفظ"),
              ),
            ],
          ),
        );
      },
    );

    if (ok == true) {
      await _changePasswordOnServer(passController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _deepGreen,
        appBar: ZekraAppBar(title: "الملف الشخصي"),
        drawer: const CustomDrawer(),
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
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
            Positioned.fill(
              child: Opacity(
                opacity: 0.10,
                child: CustomPaint(
                  painter: IslamicPatternPainter(color: _gold),
                ),
              ),
            ),
            SafeArea(
              child: _loading
                  ? Center(
                      child: CircularProgressIndicator(color: _gold),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),

                          _ProfileInfoTile(
                            title: "الاسم",
                            value: name,
                            icon: Icons.badge_outlined,
                            gold: _gold,
                          ),
                          const SizedBox(height: 12),
                          _ProfileInfoTile(
                            title: "النوع",
                            value: gender,
                            icon: Icons.wc_outlined,
                            gold: _gold,
                          ),
                          const SizedBox(height: 12),
                          _ProfileInfoTile(
                            title: "البريد الإلكتروني",
                            value: email,
                            icon: Icons.mail_outline,
                            gold: _gold,
                          ),

                          const SizedBox(height: 22),

                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: _savingName ? null : _editNameDialog,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _gold,
                                foregroundColor: _deepGreen,
                                elevation: 10,
                                shadowColor: Colors.black.withOpacity(0.35),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              icon: _savingName
                                  ? SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: _deepGreen,
                                      ),
                                    )
                                  : const Icon(Icons.edit),
                              label: Text(
                                _savingName ? "جارٍ الحفظ..." : "تعديل الاسم",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: OutlinedButton.icon(
                              onPressed: _changingPassword
                                  ? null
                                  : _changePasswordDialog,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _gold,
                                side: BorderSide(color: _gold.withOpacity(0.55)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              icon: _changingPassword
                                  ? SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: _gold,
                                      ),
                                    )
                                  : const Icon(Icons.lock_reset),
                              label: Text(
                                _changingPassword
                                    ? "جارٍ التغيير..."
                                    : "تغيير كلمة المرور",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileInfoTile extends StatelessWidget {
  const _ProfileInfoTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.gold,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            offset: const Offset(0, 8),
            color: Colors.black.withOpacity(0.16),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: gold.withOpacity(0.14),
              border: Border.all(color: gold.withOpacity(0.25)),
            ),
            child: Icon(icon, color: gold, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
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
