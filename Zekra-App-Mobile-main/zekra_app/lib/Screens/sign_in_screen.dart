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
    Navigator.pushNamed(context, ForgotPasswordScreen.routeName);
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

    if (go == true && mounted) {
      Navigator.pushNamed(context, '/signup');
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
                      const _HeaderCard(),
                      const SizedBox(height: 16),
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
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscure,
                                textInputAction: TextInputAction.done,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                                cursorColor: ZekraBackground.gold,
                                decoration: _fieldDecoration(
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
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: _isLoading
                                      ? null
                                      : _goToForgotPassword,
                                  icon: Icon(
                                    Icons.help_outline_rounded,
                                    size: 18,
                                    color: ZekraBackground.gold.withOpacity(0.9),
                                  ),
                                  label: Text(
                                    
