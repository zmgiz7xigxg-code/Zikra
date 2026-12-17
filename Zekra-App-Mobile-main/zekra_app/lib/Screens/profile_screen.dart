import 'package:flutter/material.dart';
import 'package:zekra_app/Cache_Helper/cache_helper.dart';
import 'package:zekra_app/Widgets/custom_app_bar.dart';
import 'package:zekra_app/Widgets/custom_drawer.dart';
import 'package:zekra_app/Widgets/islamic_pattern_painter.dart';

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

  final Color _gold = const Color(0xFFD7B46A);
  final Color _deepGreen = const Color(0xFF0B3B2E);

  @override
  void initState() {
    super.initState();
    _loadLocalUser();
  }

  void _loadLocalUser() {
    final savedName = CacheHelper.getData(key: 'user_name')?.toString();
    final savedEmail = CacheHelper.getData(key: 'user_email')?.toString();
    final savedGender = CacheHelper.getData(key: 'user_gender')?.toString();
    setState(() {
      name = (savedName != null && savedName.isNotEmpty) ? savedName : "مستخدم ذكرى";
      email = (savedEmail != null && savedEmail.isNotEmpty) ? savedEmail : "—";
      gender = (savedGender != null && savedGender.isNotEmpty) ? savedGender : "—";
      _loading = false;
    });
  }

  Future<void> _editNameDialog() async {
    final controller = TextEditingController(text: name == "—" ? "" : name);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF0D2E26),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text("تعديل الاسم", style: TextStyle(color: _gold, fontWeight: FontWeight.w800)),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(hintText: "اكتب الاسم الجديد", hintStyle: TextStyle(color: Colors.white.withOpacity(0.6))),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء", style: TextStyle(color: Colors.white70))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _gold, foregroundColor: _deepGreen),
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text("حفظ"),
            ),
          ],
        ),
      ),
    );
    if (newName != null && newName.isNotEmpty) {
      await CacheHelper.putData(key: 'user_name', value: newName);
      setState(() => name = newName);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: _deepGreen, content: const Text('تم تحديث الاسم بنجاح')));
    }
  }

  Future<void> _changePasswordDialog() async {
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF0D2E26),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text("تغيير كلمة المرور", style: TextStyle(color: _gold, fontWeight: FontWeight.w800)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: passCtrl,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(hintText: "كلمة المرور الجديدة", hintStyle: TextStyle(color: Colors.white.withOpacity(0.6))),
                  validator: (v) => (v == null || v.trim().length < 6) ? 'يجب أن تكون 6 أحرف على الأقل' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(hintText: "تأكيد كلمة المرور", hintStyle: TextStyle(color: Colors.white.withOpacity(0.6))),
                  validator: (v) => (v != passCtrl.text) ? 'كلمتا المرور غير متطابقتين' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("إلغاء", style: TextStyle(color: Colors.white70))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _gold, foregroundColor: _deepGreen),
              onPressed: () { if (formKey.currentState!.validate()) Navigator.pop(context, true); },
              child: const Text("حفظ"),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      await CacheHelper.putData(key: 'user_password', value: passCtrl.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: _deepGreen, content: const Text('تم تغيير كلمة المرور بنجاح')));
    }
  }

  Widget _tile(String title, String value, IconData icon) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(18), border: Border.all(color: _gold.withOpacity(0.18))),
        child: Row(
          children: [
            Icon(icon, color: _gold, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _deepGreen,
        appBar: ZekraAppBar(title: "الملف الشخصي"),
        drawer: const CustomDrawer(),
        body: Stack(
          children: [
            Positioned.fill(child: Opacity(opacity: 0.10, child: CustomPaint(painter: IslamicPatternPainter(color: _gold)))),
            SafeArea(
              child: _loading
                  ? Center(child: CircularProgressIndicator(color: _gold))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          _tile("الاسم", name, Icons.badge_outlined),
                          _tile("النوع", gender, Icons.wc_outlined),
                          _tile("البريد الإلكتروني", email, Icons.mail_outline),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: _editNameDialog,
                              style: ElevatedButton.styleFrom(backgroundColor: _gold, foregroundColor: _deepGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                              icon: const Icon(Icons.edit),
                              label: const Text("تعديل الاسم", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: _changePasswordDialog,
                              style: OutlinedButton.styleFrom(foregroundColor: _gold, side: BorderSide(color: _gold.withOpacity(0.55)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                              icon: const Icon(Icons.lock_reset),
                              label: const Text("تغيير كلمة المرور", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
