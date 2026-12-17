import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:zekra_app/Widgets/islamic_pattern_painter.dart';
import 'package:zekra_app/network/dio_helper.dart';

class CreateNewPasswordScreen extends StatefulWidget {
  const CreateNewPasswordScreen({super.key});

  static const String routeName = '/create-new-password';

  @override
  State<CreateNewPasswordScreen> createState() => _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState extends State<CreateNewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _passController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _loading = false;
  bool _obscure1 = true;
  bool _obscure2 = true;

  final Color _gold = const Color(0xFFD7B46A);
  final Color _deepGreen = const Color(0xFF0B3B2E);

  @override
  void dispose() {
    _passController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await DioHelper.post(
        path: '/user-auth/change-password',
        data: {
          'newPassword': _passController.text.trim(),
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _deepGreen,
          content: const Text('تم تغيير كلمة المرور بنجاح'),
          duration: const Duration(seconds: 2),
        ),
      );

      // go to login
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
    } on DioException catch (e) {
      final msg = e.response?.data?['message']?.toString() ??
          'حدث خطأ أثناء تغيير كلمة المرور';
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _deepGreen,
          content: Text(msg),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _passwordValidator(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'من فضلك أدخل كلمة المرور الجديدة';
    if (value.length < 6) return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    return null;
  }

  String? _confirmValidator(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'من فضلك أعد إدخال كلمة المرور';
    if (value != _passController.text.trim()) return 'كلمتا المرور غير متطابقتين';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _deepGreen,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'إنشاء كلمة مرور جديدة',
            style: TextStyle(
              color: _gold,
              fontWeight: FontWeight.w900,
            ),
          ),
          iconTheme: IconThemeData(color: _gold),
        ),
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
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
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              "أدخل كلمة مرور جديدة",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _gold,
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 18),
                            _buildPasswordField(
                              controller: _passController,
                              label: 'كلمة المرور الجديدة',
                              obscure: _obscure1,
                              onToggle: () => setState(() => _obscure1 = !_obscure1),
                              validator: _passwordValidator,
                            ),
                            const SizedBox(height: 14),
                            _buildPasswordField(
                              controller: _confirmController,
                              label: 'تأكيد كلمة المرور',
                              obscure: _obscure2,
                              onToggle: () => setState(() => _obscure2 = !_obscure2),
                              validator: _confirmValidator,
                            ),
                            const SizedBox(height: 22),
                            SizedBox(
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _loading ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _gold,
                                  foregroundColor: _deepGreen,
                                  elevation: 10,
                                  shadowColor: Colors.black.withOpacity(0.35),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: _loading
                                    ? SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: _deepGreen,
                                        ),
                                      )
                                    : const Text(
                                        'تغيير كلمة المرور',
                                        style: TextStyle(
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
                    const SizedBox(height: 16),
                    Text(
                      "Zekra • ذكرى",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.55),
                        fontWeight: FontWeight.w700,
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

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: TextInputType.visiblePassword,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
      cursorColor: _gold,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.75)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: _gold.withOpacity(0.35)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: _gold.withOpacity(0.22)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: _gold.withOpacity(0.65), width: 1.2),
        ),
        errorStyle: const TextStyle(color: Colors.redAccent),
        prefixIcon: Icon(Icons.lock_outline, color: _gold),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: _gold.withOpacity(0.9),
          ),
        ),
      ),
    );
  }
}
