import 'package:flutter/material.dart';
import 'package:zekra_app/Cache_Helper/cache_helper.dart';
import 'package:zekra_app/Screens/forget_password_screen.dart';
import 'package:zekra_app/Screens/sign_up_screen.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';
import 'package:zekra_app/network/constants_and_endpoints.dart';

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

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: ZekraBackground.gold.withOpacity(0.85)),
        prefixIcon: Icon(icon, color: ZekraBackground.gold),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      );

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    final name = email.split('@').first;
    accessToken = 'local_user_token';
    await CacheHelper.putData(key: 'token', value: accessToken);
    await CacheHelper.putData(key: 'user_email', value: email);
    await CacheHelper.putData(key: 'user_name', value: name);
    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.pushReplacementNamed(context, '/daily-tasks');
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ZekraBackground.deepGreen,
        body: ZekraBackground(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Icon(Icons.mosque_rounded, color: ZekraBackground.gold, size: 50),
                      const SizedBox(height: 8),
                      const Text('ذِكرى', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: ZekraBackground.gold, fontFamily: 'Amiri')),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _emailController,
                        style: const TextStyle(color: Colors.white),
                        decoration: _dec('البريد الإلكتروني', Icons.email_outlined),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل البريد الإلكتروني' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        style: const TextStyle(color: Colors.white),
                        decoration: _dec('كلمة المرور', Icons.lock_outline).copyWith(
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => _obscure = !_obscure),
                            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: ZekraBackground.gold),
                          ),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل كلمة المرور' : null,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.pushNamed(context, ForgotPasswordScreen.routeName),
                          child: const Text('نسيت كلمة المرور؟', style: TextStyle(color: ZekraBackground.gold)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: ZekraBackground.gold, foregroundColor: ZekraBackground.deepGreen),
                          onPressed: _isLoading ? null : _login,
                          child: _isLoading ? const CircularProgressIndicator() : const Text('تسجيل الدخول', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, SignupScreen.routeName),
                        child: const Text('ليس لديك حساب؟ إنشاء حساب', style: TextStyle(color: ZekraBackground.gold)),
                      ),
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
}
