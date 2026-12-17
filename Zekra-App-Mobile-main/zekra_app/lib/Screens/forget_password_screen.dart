import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:zekra_app/Screens/otp_screen.dart';
import 'package:zekra_app/Widgets/custom_app_bar.dart';
import 'package:zekra_app/Widgets/islamic_pattern_painter.dart';
import 'package:zekra_app/network/dio_helper.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  static const String routeName = '/forgot-password';

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _loading = false;
  bool _obscure = false;

  final Color _gold = const Color(0xFFD7B46A);
  final Color _deepGreen = const Color(0xFF0B3B2E);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'من فضلك أدخل البريد الإلكتروني';

    // Basic email format: smth@sth.sth
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(s)) return 'من فضلك أدخل بريد إلكتروني صحيح';
    return null;
  }

  Future<void> _submit() async {
    print('Forgot Password Submit Pressed'); 
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    try {
      final res = await DioHelper.post(
        path: '/user-auth/forgot-password',
        data: {'email': _emailController.text.trim()},
      );

      // Expected: { statusCode: 200/201, message: "...", data: ... }
      final msg = res.data?['message']?.toString().trim();
      final showMsg = (msg != null && msg.isNotEmpty)
          ? msg
          : 'تم إرسال رسالة استعادة كلمة المرور (إن كان البريد مسجّلًا)';

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _deepGreen,
          content: Text(showMsg),
          duration: const Duration(seconds: 3),
        ),
      );

      // Optional: go back to login
      // Navigator.pop(context);
      Navigator.of(context).pushReplacementNamed(OtpResetPasswordScreen.routeName, arguments: {
        'email': _emailController.text.trim(),
      });

      // Optional: clear input
      // _emailController.clear();
    } on DioException catch (e) {
      final serverMsg =
          e.response?.data?['message']?.toString().trim() ??
              'حدث خطأ أثناء إرسال الطلب';

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _deepGreen,
          content: Text(serverMsg),
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white.withOpacity(0.60)),
      prefixIcon: Icon(icon, color: _gold),
      filled: true,
      fillColor: Colors.white.withOpacity(0.06),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: _gold.withOpacity(0.25)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: _gold.withOpacity(0.18)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: _gold.withOpacity(0.60), width: 1.2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _deepGreen,
        appBar: ZekraAppBar(title: "نسيت كلمة المرور"),
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            // Background gradient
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

            // Pattern overlay
            Positioned.fill(
              child: Opacity(
                opacity: 0.10,
                child: CustomPaint(
                  painter: IslamicPatternPainter(color: _gold),
                ),
              ),
            ),

            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bottomInset = MediaQuery.of(context).viewInsets.bottom;

                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(18, 18, 18, 18 + bottomInset),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            const SizedBox(height: 18),

                            // Card
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: _gold.withOpacity(0.18)),
                                boxShadow: [
                                  BoxShadow(
                                    blurRadius: 18,
                                    offset: const Offset(0, 10),
                                    color: Colors.black.withOpacity(0.18),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "استعادة كلمة المرور",
                                    style: TextStyle(
                                      color: _gold,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "اكتب بريدك الإلكتروني وسنرسل لك تعليمات إعادة تعيين كلمة المرور.",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.75),
                                      fontWeight: FontWeight.w700,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 18),

                                  Form(
                                    key: _formKey,
                                    child: Column(
                                      children: [
                                        TextFormField(
                                          controller: _emailController,
                                          keyboardType: TextInputType.emailAddress,
                                          textInputAction: TextInputAction.done,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                          ),
                                          cursorColor: _gold,
                                          validator: _validateEmail,
                                          onFieldSubmitted: (_) => _submit(),
                                          decoration: _fieldDecoration(
                                            hint: "البريد الإلكتروني",
                                            icon: Icons.mail_outline,
                                          ),
                                        ),
                                        const SizedBox(height: 16),

                                        SizedBox(
                                          width: double.infinity,
                                          height: 52,
                                          child: ElevatedButton.icon(
                                            onPressed: _loading ? null : _submit,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: _gold,
                                              foregroundColor: _deepGreen,
                                              elevation: 10,
                                              shadowColor:
                                                  Colors.black.withOpacity(0.35),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(18),
                                              ),
                                            ),
                                            icon: _loading
                                                ? SizedBox(
                                                    width: 18,
                                                    height: 18,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: _deepGreen,
                                                    ),
                                                  )
                                                : const Icon(Icons.send),
                                            label: Text(
                                              _loading
                                                  ? "جارٍ الإرسال..."
                                                  : "إرسال",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 10),

                                        TextButton(
                                          onPressed: _loading
                                              ? null
                                              : () => Navigator.pop(context),
                                          child: Text(
                                            "رجوع لتسجيل الدخول",
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.75),
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Spacer(),

                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                "ذكرى • Zekra",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.55),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
