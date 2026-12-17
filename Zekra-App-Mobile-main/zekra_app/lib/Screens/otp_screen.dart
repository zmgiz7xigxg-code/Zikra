import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:zekra_app/Cache_Helper/cache_helper.dart';
import 'package:zekra_app/Screens/create_new_password.dart';
import 'package:zekra_app/Widgets/custom_app_bar.dart';
import 'package:zekra_app/network/constants_and_endpoints.dart';
import 'package:zekra_app/network/dio_helper.dart';

class OtpResetPasswordScreen extends StatefulWidget {
  const OtpResetPasswordScreen({super.key, required this.email});

  static const String routeName = '/otp-reset-password';

  final String email; // passed from ForgotPasswordScreen when statusCode is OK

  @override
  State<OtpResetPasswordScreen> createState() => _OtpResetPasswordScreenState();
}

class _OtpResetPasswordScreenState extends State<OtpResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _c1 = TextEditingController();
  final _c2 = TextEditingController();
  final _c3 = TextEditingController();
  final _c4 = TextEditingController();

  final _f1 = FocusNode();
  final _f2 = FocusNode();
  final _f3 = FocusNode();
  final _f4 = FocusNode();

  bool _loading = false;

  final Color _gold = const Color(0xFFD7B46A);
  final Color _deepGreen = const Color(0xFF0B3B2E);

  @override
  void dispose() {
    _c1.dispose();
    _c2.dispose();
    _c3.dispose();
    _c4.dispose();
    _f1.dispose();
    _f2.dispose();
    _f3.dispose();
    _f4.dispose();
    super.dispose();
  }

  String _otp() => (_c1.text + _c2.text + _c3.text + _c4.text).trim();

  bool _isDigit(String s) => RegExp(r'^\d$').hasMatch(s);

  void _onChangedDigit({
    required String v,
    required FocusNode current,
    FocusNode? next,
  }) {
    if (v.isEmpty) return;

    // keep 1 digit only
    if (v.length > 1) {
      final last = v.characters.last;
      final controller = _controllerOf(current);
      if (controller != null) controller.text = last;
    }

    // move forward
    if (next != null)
      next.requestFocus();
    else
      current.unfocus();

    // auto submit when complete
    if (_otp().length == 4) {
      _submit();
    }
  }

  TextEditingController? _controllerOf(FocusNode node) {
    if (node == _f1) return _c1;
    if (node == _f2) return _c2;
    if (node == _f3) return _c3;
    if (node == _f4) return _c4;
    return null;
  }

  void _onBackspace({
    required String v,
    required FocusNode current,
    FocusNode? prev,
  }) {
    // If user deletes current digit and it becomes empty -> go back
    if (v.isEmpty && prev != null) {
      prev.requestFocus();
      final prevController = _controllerOf(prev);
      prevController?.selection = TextSelection.fromPosition(
        TextPosition(offset: prevController.text.length),
      );
    }
  }

  String? _validateOtp(_) {
    final o = _otp();
    if (o.length != 4) return 'من فضلك أدخل كود مكوّن من 4 أرقام';
    if (!RegExp(r'^\d{4}$').hasMatch(o)) return 'الكود يجب أن يكون أرقام فقط';
    return null;
  }

  Future<void> _submit() async {
    if (_loading) return;

    // validate once (single error message)
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final res = await DioHelper.post(
        path: '/user-auth/reset-password',
        data: {'email': widget.email, 'otp': _otp()},
      );

      final msg = res.data?['message']?.toString().trim();
      accessToken = res.data?['data']?['accessToken'] as String;
      CacheHelper.putData(key: 'token', value: accessToken);
      print('Access Token after OTP verification: $accessToken');
      final showMsg = (msg != null && msg.isNotEmpty)
          ? msg
          : 'تم التحقق من الكود بنجاح';

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _deepGreen,
          content: Text(showMsg),
          duration: const Duration(seconds: 2),
        ),
      );

      // TODO: navigate to "new password" screen if your flow requires it
      // Navigator.pushReplacementNamed(context, '/set-new-password', arguments: widget.email);
      Navigator.pushNamed(context, CreateNewPasswordScreen.routeName);
    } on DioException catch (e) {
      final serverMsg =
          e.response?.data?['message']?.toString().trim() ??
          'فشل التحقق من الكود';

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

  InputDecoration _digitDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white.withOpacity(0.06),
      counterText: '',
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: _gold.withOpacity(0.22)),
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

  Widget _digitBox({
    required TextEditingController c,
    required FocusNode f,
    FocusNode? next,
    FocusNode? prev,
  }) {
    return SizedBox(
      width: 62,
      child: TextFormField(
        controller: c,
        focusNode: f,
        maxLength: 1,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 22,
        ),
        cursorColor: _gold,
        decoration: _digitDecoration(),
        validator: (_) => null, // validate in one place (below)
        onChanged: (v) {
          // reject non-digit
          if (v.isNotEmpty && !_isDigit(v.characters.last)) {
            c.clear();
            return;
          }

          _onChangedDigit(v: v, current: f, next: next);
          _onBackspace(v: v, current: f, prev: prev);
          setState(() {}); // refresh submit button state
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _deepGreen,
        appBar: ZekraAppBar(title: "رمز التحقق"),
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
                  painter: _IslamicPatternPainter(color: _gold),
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
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              const SizedBox(height: 18),

                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: _gold.withOpacity(0.18),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "أدخل رمز التحقق (4 أرقام)",
                                      style: TextStyle(
                                        color: _gold,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 18,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "تم إرسال الكود إلى: ${widget.email}",
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.75),
                                        fontWeight: FontWeight.w700,
                                        height: 1.4,
                                      ),
                                    ),
                                    const SizedBox(height: 18),

                                    Directionality(
                                      textDirection: TextDirection
                                          .ltr, // OTP boxes order: left -> right
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          _digitBox(c: _c1, f: _f1, next: _f2),
                                          _digitBox(
                                            c: _c2,
                                            f: _f2,
                                            prev: _f1,
                                            next: _f3,
                                          ),
                                          _digitBox(
                                            c: _c3,
                                            f: _f3,
                                            prev: _f2,
                                            next: _f4,
                                          ),
                                          _digitBox(c: _c4, f: _f4, prev: _f3),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    Builder(
                                      builder: (_) {
                                        final err = _validateOtp(null);
                                        if (err == null)
                                          return const SizedBox.shrink();
                                        return Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                            err,
                                            style: TextStyle(
                                              color: Colors.redAccent
                                                  .withOpacity(0.9),
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        );
                                      },
                                    ),

                                    const SizedBox(height: 16),

                                    SizedBox(
                                      width: double.infinity,
                                      height: 52,
                                      child: ElevatedButton.icon(
                                        onPressed:
                                            (_otp().length == 4 && !_loading)
                                            ? _submit
                                            : null,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: _gold,
                                          foregroundColor: _deepGreen,
                                          elevation: 10,
                                          shadowColor: Colors.black.withOpacity(
                                            0.35,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              18,
                                            ),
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
                                            : const Icon(
                                                Icons.verified_outlined,
                                              ),
                                        label: Text(
                                          _loading ? "جارٍ التحقق..." : "تأكيد",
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

/// Very light geometric "Islamic-ish" pattern (simple + fast)
class _IslamicPatternPainter extends CustomPainter {
  _IslamicPatternPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const step = 42.0;
    for (double y = -step; y < size.height + step; y += step) {
      for (double x = -step; x < size.width + step; x += step) {
        final cx = x + step / 2;
        final cy = y + step / 2;

        final r = step * 0.22;
        final path = Path()
          ..moveTo(cx, cy - r)
          ..lineTo(cx + r * 0.7, cy - r * 0.3)
          ..lineTo(cx + r, cy)
          ..lineTo(cx + r * 0.7, cy + r * 0.3)
          ..lineTo(cx, cy + r)
          ..lineTo(cx - r * 0.7, cy + r * 0.3)
          ..lineTo(cx - r, cy)
          ..lineTo(cx - r * 0.7, cy - r * 0.3)
          ..close();

        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
