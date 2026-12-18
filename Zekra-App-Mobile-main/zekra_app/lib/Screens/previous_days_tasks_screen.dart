import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zekra_app/Models/daily_task_zekr_model.dart';
import 'package:zekra_app/Widgets/custom_app_bar.dart';
import 'package:zekra_app/Widgets/custom_drawer.dart';
import 'package:zekra_app/Widgets/daily_task_widget.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';

class PreviousDaysScreen extends StatefulWidget {
  const PreviousDaysScreen({super.key});

  static const String routeName = '/previous-days';

  @override
  State<PreviousDaysScreen> createState() => _PreviousDaysScreenState();
}

class _PreviousDaysScreenState extends State<PreviousDaysScreen> {
  final List<DailyTaskModel> _tasks = [];
  bool _isLoading = false;

  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime(now.year, now.month, now.day);
    _loadTasksForDay(_selectedDay);
  }

  String _formatDay(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  String _labelDay(DateTime d) => 'التاريخ: ${_formatDay(d)}';

  Future<void> _pickPreviousDay() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay.isAfter(today) ? today : _selectedDay,
      firstDate: DateTime(2000, 1, 1),
      lastDate: today,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: ZekraBackground.gold,
              surface: const Color(0xFF0D2E26),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF0D2E26),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    final normalized = DateTime(picked.year, picked.month, picked.day);
    if (normalized == _selectedDay) return;

    setState(() => _selectedDay = normalized);
    await _loadTasksForDay(_selectedDay);
  }

  Future<void> _loadTasksForDay(DateTime day) async {
    setState(() {
      _isLoading = true;
      _tasks.clear();
    });

    final prefs = await SharedPreferences.getInstance();
    final dateKey = 'tasks_${_formatDay(day)}';
    final savedJson = prefs.getString(dateKey);

    Map<String, dynamic> savedFlags = {};
    if (savedJson != null) {
      savedFlags = Map<String, dynamic>.from(jsonDecode(savedJson));
    }

    final defaultItems = [
      {'key': 'fajr', 'title': 'صلاة الفجر'},
      {'key': 'duha', 'title': 'صلاة الضحى'},
      {'key': 'azkarAlSabah', 'title': 'أذكار الصباح'},
      {'key': 'duhr', 'title': 'صلاة الظهر'},
      {'key': 'asr', 'title': 'صلاة العصر'},
      {'key': 'azkarAlMasaa', 'title': 'أذكار المساء'},
      {'key': 'maghrib', 'title': 'صلاة المغرب'},
      {'key': 'ishaa', 'title': 'صلاة العشاء'},
      {'key': 'wetr', 'title': 'صلاة الوتر'},
      {'key': 'quran', 'title': 'ورد القرآن اليومي'},
    ];

    final tasks = defaultItems.map((item) {
      final key = item['key']!;
      final title = item['title']!;
      final isDone = savedFlags[key] == true || savedFlags[key] == 1;
      return DailyTaskModel(
        name: title,
        keyName: key,
        isDone: isDone,
      );
    }).toList();

    if (mounted) {
      setState(() {
        _tasks
          ..clear()
          ..addAll(tasks);
        _isLoading = false;
      });
    }
  }

  Future<void> _onToggleDone(int index, bool value) async {
    setState(() {
      _tasks[index].isDone = value;
    });

    final prefs = await SharedPreferences.getInstance();
    final dateKey = 'tasks_${_formatDay(_selectedDay)}';

    final Map<String, bool> flagsToSave = {
      for (var t in _tasks) t.keyName: t.isDone,
    };

    await prefs.setString(dateKey, jsonEncode(flagsToSave));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: ZekraBackground.deepGreen,
        content: Text(value ? 'تم التحديث' : 'تم الإلغاء'),
        duration: const Duration(milliseconds: 900),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ZekraBackground.deepGreen,
        appBar: const ZekraAppBar(title: 'الأيام السابقة'),
        drawer: const CustomDrawer(),
        body: ZekraBackground(
          child: SafeArea(
            child: RefreshIndicator(
              color: ZekraBackground.gold,
              onRefresh: () => _loadTasksForDay(_selectedDay),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _ZekraCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _labelDay(_selectedDay),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _isLoading ? null : _pickPreviousDay,
                            icon: Icon(
                              Icons.calendar_month_rounded,
                              color: ZekraBackground.gold.withOpacity(0.9),
                            ),
                            label: Text(
                              'اختيار يوم',
                              style: TextStyle(
                                color: ZekraBackground.gold,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: _isLoading
                          ? Center(
                              child: CircularProgressIndicator(
                                color: ZekraBackground.gold,
                              ),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: _tasks.length,
                              itemBuilder: (context, index) {
                                return _ZekraCard(
                                  child: DailyTask(
                                    task: _tasks[index],
                                    onChanged: (value) {
                                      _onToggleDone(index, value ?? false);
                                    },
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZekraCard extends StatelessWidget {
  const _ZekraCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ZekraBackground.gold.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            offset: const Offset(0, 8),
            color: Colors.black.withOpacity(0.16),
          ),
        ],
      ),
      child: child,
    );
  }
}
