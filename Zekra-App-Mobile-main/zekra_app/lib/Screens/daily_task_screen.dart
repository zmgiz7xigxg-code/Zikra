import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zekra_app/Models/daily_task_zekr_model.dart';
import 'package:zekra_app/Widgets/custom_app_bar.dart';
import 'package:zekra_app/Widgets/custom_drawer.dart';
import 'package:zekra_app/Widgets/daily_task_widget.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';

class DailyTasksScreen extends StatefulWidget {
  const DailyTasksScreen({super.key});

  static const String routeName = '/daily-tasks';

  @override
  State<DailyTasksScreen> createState() => _DailyTasksScreenState();
}

class _DailyTasksScreenState extends State<DailyTasksScreen> {
  final List<DailyTaskModel> _tasks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchTodayTasks();
  }

  String _todayYyyyMmDd() => DateTime.now().toIso8601String().split('T').first;

  Future<void> _fetchTodayTasks() async {
    setState(() {
      _loading = true;
    });

    final prefs = await SharedPreferences.getInstance();
    final dateKey = 'tasks_${_todayYyyyMmDd()}';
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
        _loading = false;
      });
    }
  }

  Future<void> _onToggleDone(int index, bool value) async {
    setState(() {
      _tasks[index].isDone = value;
    });

    final prefs = await SharedPreferences.getInstance();
    final dateKey = 'tasks_${_todayYyyyMmDd()}';

    final Map<String, bool> flagsToSave = {
      for (var t in _tasks) t.keyName: t.isDone,
    };

    await prefs.setString(dateKey, jsonEncode(flagsToSave));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ZekraBackground.deepGreen,
        appBar: const ZekraAppBar(),
        drawer: const CustomDrawer(),
        body: ZekraBackground(
          child: SafeArea(
            child: RefreshIndicator(
              color: ZekraBackground.gold,
              onRefresh: _fetchTodayTasks,
              child: _loading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: ZekraBackground.gold,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(14),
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
          ),
        ),
      ),
    );
  }
}

class _ZekraCard extends StatelessWidget {
  const _ZekraCard({required this.child});

  final Widget child;

  static const Color gold = Color(0xFFD7B46A);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            offset: const Offset(0, 8),
            color: Colors.black.withOpacity(0.16),
          )
        ],
      ),
      child: child,
    );
  }
}
