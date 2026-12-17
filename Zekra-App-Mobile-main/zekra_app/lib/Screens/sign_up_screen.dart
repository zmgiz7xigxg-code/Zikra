import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:zekra_app/Cache_Helper/cache_helper.dart';
import 'package:zekra_app/Models/sign_up_model.dart';
import 'package:zekra_app/Screens/daily_task_screen.dart';
import 'package:zekra_app/Screens/sign_in_screen.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';
import 'package:zekra_app/network/constants_and_endpoints.dart';
import 'package:zekra_app/network/dio_helper.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  static const String routeName = '/signup';

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isLoading = false;
  bool _obscure1 = true;
  bool _obscure2 = true;

  String? _gender; // "male" or "female"

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: ZekraBackground.gold.withOpacity(0.85)),
      prefixIcon: Icon(icon, color: ZekraBackground.gold.withOpacity(0.9)),
      suffixIcon: suffixIcon,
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

  String? validateEmail(String? v) {
    final email = (v ?? '').trim();
    if (email.isEmpty) return 'من فضلك أدخل البريد الإلكتروني';

    // basic format: local@domain.tld (tld >= 2 chars)
    final re = RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');

    if (!re.hasMatch(email)) return 'اكتب بريدًا صحيحًا مثل: name@example.com';
    return null;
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
                      const SizedBox(height: 10),

                      // Header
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
                                border: Border.all(
                                  color: ZekraBackground.gold.withOpacity(0.35),
                                ),
                                color: ZekraBackground.gold.withOpacity(0.12),
                              ),
                              child: Icon(
                                Icons.person_add_alt_1_rounded,
                                color: ZekraBackground.gold.withOpacity(0.9),
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'إنشاء حساب جديد',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: ZekraBackground.gold,
                                fontFamily: 'Amiri',
                                height: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),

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
                              // Name
                              TextFormField(
                                controller: _nameController,
                                textInputAction: TextInputAction.next,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                                cursorColor: ZekraBackground.gold,
                                decoration: _fieldDecoration(
                                  label: 'الاسم',
                                  icon: Icons.person_outline_rounded,
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'من فضلك أدخل الاسم';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 12),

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
                                validator: validateEmail,
                                // (value) {
                                //   if (value == null || value.trim().isEmpty) {
                                //     return 'من فضلك أدخل البريد الإلكتروني';
                                //   }
                                //   return null;
                                // },
                              ),

                              const SizedBox(height: 12),

                              // Password
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscure1,
                                textInputAction: TextInputAction.next,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                                cursorColor: ZekraBackground.gold,
                                decoration: _fieldDecoration(
                                  label: 'كلمة المرور',
                                  icon: Icons.lock_outline_rounded,
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure1 = !_obscure1),
                                    icon: Icon(
                                      _obscure1
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: ZekraBackground.gold.withOpacity(
                                        0.75,
                                      ),
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'من فضلك أدخل كلمة المرور';
                                  }
                                  if (value.trim().length < 6) {
                                    return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 12),

                              // Confirm password
                              TextFormField(
                                controller: _confirmController,
                                obscureText: _obscure2,
                                textInputAction: TextInputAction.done,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                                cursorColor: ZekraBackground.gold,
                                decoration: _fieldDecoration(
                                  label: 'تأكيد كلمة المرور',
                                  icon: Icons.lock_reset_rounded,
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure2 = !_obscure2),
                                    icon: Icon(
                                      _obscure2
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: ZekraBackground.gold.withOpacity(
                                        0.75,
                                      ),
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'من فضلك أكد كلمة المرور';
                                  }
                                  if (value.trim() !=
                                      _passwordController.text.trim()) {
                                    return 'كلمة المرور غير متطابقة';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 18),

                              // Gender selector
                              _GenderSelector(
                                value: _gender,
                                onChanged: (v) => setState(() => _gender = v),
                              ),

                              const SizedBox(height: 12),

                              // Signup button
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
                                  onPressed: _isLoading ? null : _signup,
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
                                          'إنشاء الحساب',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Have an account -> Login
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'لديك حساب بالفعل؟',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.75),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () {
                                            Navigator.pushReplacementNamed(
                                              context,
                                              LoginScreen.routeName,
                                            );
                                          },
                                    child: Text(
                                      'تسجيل الدخول',
                                      style: TextStyle(
                                        color: ZekraBackground.gold,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      Text(
                        "ذكرى • Zekra",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.55),
                          fontWeight: FontWeight.w700,
                        ),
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

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    if (_gender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: ZekraBackground.deepGreen,
          content: const Text('من فضلك اختر النوع (ذكر أو أنثى)'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final model = SignUpModel(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
      gender: _gender, // "male" / "female"
    );

    print(model.toJson());
    try {
      final res = await DioHelper.post(
        path: signUpEndPoint,
        data: model.toJson(),
      );

      // Your backend response (Postman):
      // { data: { accessToken: "...", user: {...} }, statusCode: 201, message: "" }
      final body = res.data;
      print(body);
      accessToken = body?['data']?['accessToken'] as String;
      final name = (body?['data']?['user']?['name'] ?? '').toString();
      if (accessToken != noToken && accessToken.isNotEmpty) {
        await CacheHelper.putData(key: 'token', value: accessToken);
      }

      if (!mounted) return;

      setState(() => _isLoading = false);

      
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('مرحبا $name'),
        backgroundColor: ZekraBackground.deepGreen,
        duration: const Duration(seconds: 2),
      ),
    );

    if (!mounted) return;

      // go to home or login
      Navigator.pushReplacementNamed(context, DailyTasksScreen.routeName);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      final msg =
          e.response?.data?['message']?.toString() ??
          e.message ??
          'حدث خطأ، حاول مرة أخرى';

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

class _GenderSelector extends StatelessWidget {
  const _GenderSelector({required this.value, required this.onChanged});

  final String? value; // "male" or "female"
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final gold = ZekraBackground.gold;

    Widget chip({
      required String id,
      required String label,
      required IconData icon,
    }) {
      final selected = value == id;

      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onChanged(id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: selected
                  ? gold.withOpacity(0.20)
                  : Colors.white.withOpacity(0.06),
              border: Border.all(
                color: selected
                    ? gold.withOpacity(0.65)
                    : gold.withOpacity(0.18),
                width: selected ? 1.2 : 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? gold : gold.withOpacity(0.85),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : Colors.white.withOpacity(0.85),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'النوع',
          style: TextStyle(
            color: gold.withOpacity(0.85),
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            chip(id: 'male', label: 'ذكر', icon: Icons.male_rounded),
            const SizedBox(width: 10),
            chip(id: 'female', label: 'أنثى', icon: Icons.female_rounded),
          ],
        ),
      ],
    );
  }
}
