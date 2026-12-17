import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:zekra_app/Cache_Helper/cache_helper.dart';
import 'package:zekra_app/Models/sign_in_model.dart';
import 'package:zekra_app/Screens/forget_password_screen.dart';
import 'package:zekra_app/Screens/sign_up_screen.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';
import 'package:zekra_app/network/constants_and_endpoints.dart';
import 'package:zekra_app/network/dio_helper.dart';
// import 'package:zekra_app/Screens/daily_tasks_screen.dart'; // use routeName in navigation

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  static const String routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: ZekraBackground.gold.withOpacity(0.85)),
      prefixIcon: Icon(icon, color: ZekraBackground.gold.withOpacity(0.9)),
      filled: true,
      fillColor: Colors.white.withOpacity(0.06),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: ZekraBackground.gold.withOpacity(0.25)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: ZekraBackground.gold.withOpacity(0.18)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: ZekraBackground.gold.withOpacity(0.65),
          width: 1.2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.redAccent.withOpacity(0.7)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: Colors.redAccent.withOpacity(0.9),
          width: 1.2,
        ),
      ),
    );
  }

  void _goToForgotPassword() {
    // If you already have a screen, navigate to it:
    Navigator.pushNamed(context, ForgotPasswordScreen.routeName);

    // Temporary placeholder:
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(
    //     content: const Text('سيتم إضافة صفحة "نسيت كلمة المرور" قريبًا'),
    //     backgroundColor: ZekraBackground.deepGreen,
    //   ),
    // );

  }

  Future<void> _confirmGoToSignup() async {
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF0D2E26),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            'إنشاء حساب جديد',
            style: TextStyle(
              color: ZekraBackground.gold,
              fontWeight: FontWeight.w900,
              fontFamily: 'Amiri',
            ),
          ),
          content: Text(
            'هل أنت متأكد أنك لا تملك حسابًا بالفعل؟',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'لدي حساب',
                style: TextStyle(color: Colors.white.withOpacity(0.75)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ZekraBackground.gold,
                foregroundColor: ZekraBackground.deepGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                SignupScreen.routeName,
              ),
              child: const Text('متابعة'),
            ),
          ],
        ),
      ),
    );

    if (go == true) {
      // Use your real signup routeName:
      Navigator.pushNamed(context, '/signup');
      // or: Navigator.pushNamed(context, SignupScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ZekraBackground.deepGreen,
        body: ZekraBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),

                      // Header (Logo + Title)
                      _HeaderCard(),

                      const SizedBox(height: 16),

                      // Form Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: ZekraBackground.gold.withOpacity(0.22),
                          ),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 18,
                              offset: const Offset(0, 10),
                              color: Colors.black.withOpacity(0.22),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              Text(
                                "تسجيل الدخول",
                                style: TextStyle(
                                  color: ZekraBackground.gold,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                  fontFamily: 'Amiri',
                                ),
                              ),
                              const SizedBox(height: 14),

                              // Email
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                                cursorColor: ZekraBackground.gold,
                                decoration: _fieldDecoration(
                                  label: 'البريد الإلكتروني',
                                  icon: Icons.email_outlined,
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'من فضلك أدخل البريد الإلكتروني';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 12),

                              // Password
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscure,
                                textInputAction: TextInputAction.done,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                                cursorColor: ZekraBackground.gold,
                                decoration:
                                    _fieldDecoration(
                                      label: 'كلمة المرور',
                                      icon: Icons.lock_outline_rounded,
                                    ).copyWith(
                                      suffixIcon: IconButton(
                                        onPressed: () => setState(
                                          () => _obscure = !_obscure,
                                        ),
                                        icon: Icon(
                                          _obscure
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: ZekraBackground.gold
                                              .withOpacity(0.75),
                                        ),
                                      ),
                                    ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'من فضلك أدخل كلمة المرور';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 10),

                              // Forgot password
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: _isLoading
                                      ? null
                                      : _goToForgotPassword,
                                  icon: Icon(
                                    Icons.help_outline_rounded,
                                    size: 18,
                                    color: ZekraBackground.gold.withOpacity(
                                      0.9,
                                    ),
                                  ),
                                  label: Text(
                                    'نسيت كلمة المرور؟',
                                    style: TextStyle(
                                      color: ZekraBackground.gold.withOpacity(
                                        0.95,
                                      ),
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: ZekraBackground.gold,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 18),
                              // Login button
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: ZekraBackground.gold,
                                    foregroundColor: ZekraBackground.deepGreen,
                                    elevation: 10,
                                    shadowColor: Colors.black.withOpacity(0.35),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                  onPressed: _isLoading ? null : _login,
                                  child: _isLoading
                                      ? SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.4,
                                            color: ZekraBackground.deepGreen,
                                          ),
                                        )
                                      : const Text(
                                          'تسجيل الدخول',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 6),

                              // Don't have account? -> Sign up
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'ليس لديك حساب؟',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.75),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _isLoading
                                        ? null
                                        : _confirmGoToSignup,
                                    child: Text(
                                      'إنشاء حساب',
                                      style: TextStyle(
                                        color: ZekraBackground.gold,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // Optional hint / ayah
                              Text(
                                "﴿ وَاذْكُر رَّبَّكَ كَثِيرًا ﴾",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.65),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Bottom small text
                      Text(
                        "ذكرى • Zekra",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.55),
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final model = SignInModel(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    try {
      // POST {{base_mobile_url}}/auth/login
      final res = await DioHelper.post(
        path: signInEndPoint,
        data: model.toJson(),
      );
      print(res.data);
      // Expected response:
      // { data: { accessToken: "...", user: { name: "...", ... } }, statusCode: 201, message: "" }
      final data = res.data?['data'] as Map<String, dynamic>?;
      final user = data?['user'] as Map<String, dynamic>?;
      final name = (user?['name'] ?? '').toString();

      accessToken = data?['accessToken'] as String;
      await CacheHelper.putData(key: 'token', value: accessToken);

      if (!mounted) return;

      // show welcome snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: ZekraBackground.deepGreen,
          content: Text('مرحبا $name'),
          duration: const Duration(seconds: 2),
        ),
      );

      setState(() => _isLoading = false);

      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;

      // navigate to home
      Navigator.pushReplacementNamed(context, '/daily-tasks');
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      // backend error message (if provided)
      final msg =
          e.response?.data?['message']?.toString() ??
          e.response?.data?.toString() ??
          'خطأ في تسجيل الدخول';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: ZekraBackground.deepGreen,
          content: Text(msg),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: ZekraBackground.deepGreen,
          content: const Text('حدث خطأ غير متوقع'),
        ),
      );
    }
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ZekraBackground.gold.withOpacity(0.22)),
        boxShadow: [
          BoxShadow(
            blurRadius: 18,
            offset: const Offset(0, 10),
            color: Colors.black.withOpacity(0.18),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: ZekraBackground.gold.withOpacity(0.35)),
              color: ZekraBackground.gold.withOpacity(0.12),
            ),
            child: Icon(
              Icons.mosque_rounded,
              color: ZekraBackground.gold.withOpacity(0.9),
              size: 30,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'ذِكرى',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: ZekraBackground.gold,
              fontFamily: 'Amiri',
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
