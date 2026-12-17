import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
import 'package:zekra_app/Models/daily_task_zekr_model.dart';
import 'package:zekra_app/Widgets/custom_app_bar.dart';
import 'package:zekra_app/Widgets/custom_drawer.dart';
import 'package:zekra_app/Widgets/daily_task_widget.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';
import 'package:zekra_app/network/dio_helper.dart';

class DailyTasksScreen extends StatefulWidget {
  const DailyTasksScreen({super.key});

  static const String routeName = '/daily-tasks';

  @override
  State<DailyTasksScreen> createState() => _DailyTasksScreenState();
}

class _DailyTasksScreenState extends State<DailyTasksScreen> {
  final List<DailyTaskModel> _tasks = [];

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchTodayTasks();
  }

  String _todayYyyyMmDd() => DateTime.now().toIso8601String().split('T').first;
Future<void> _fetchTodayTasks() async {
  setState(() {
    _loading = true;
    _error = null;
  });

  try {
    final date = _todayYyyyMmDd();
    print('Fetching tasks for date: $date');

    final res = await DioHelper.get(
      path: '/tasks',
      query: {'date': date},
    );

    final body = res.data;
    final data = body?['data'];
    print('Fetched tasks data: $data');

    // Your API returns an OBJECT not a LIST:
    // { userId, date, flags: { key: {done, title}, ... } }
    final Map<String, dynamic>? dataMap =
        (data is Map) ? Map<String, dynamic>.from(data as Map) : null;

    final Map<String, dynamic>? flags =
        (dataMap?['flags'] is Map) ? Map<String, dynamic>.from(dataMap!['flags'] as Map) : null;

    if (flags == null) {
      setState(() => _tasks..clear());
      return;
    }

    final tasks = <DailyTaskModel>[];

    flags.forEach((key, value) {
      if (value is Map) {
        final v = Map<String, dynamic>.from(value as Map);

        final title = (v['title'] ?? key).toString();
        final doneRaw = v['done'];
        final isDone = doneRaw == 1 || doneRaw == true || doneRaw == '1';

        // Adjust these field names to match your DailyTaskModel
        final t = DailyTaskModel(
          name: title,
          keyName: key,
          isDone: isDone,
          // If you have an id/key field in the model, store it:
          // id: key,
        );
        print(t.keyName); 
        tasks.add(t);
      }
    });

    // Optional: keep a stable order in UI
    const order = [
      'fajr',
      'duha',
      'azkarAlSabah',
      'duhr',
      'asr',
      'azkarAlMasaa',
      'maghrib',
      'ishaa',
      'wetr',
      'quran',
    ];

    tasks.sort((a, b) {
      final ia = order.indexOf(_taskKeyFromNameOrFallback(a.name));
      final ib = order.indexOf(_taskKeyFromNameOrFallback(b.name));
      if (ia == -1 && ib == -1) return a.name.compareTo(b.name);
      if (ia == -1) return 1;
      if (ib == -1) return -1;
      return ia.compareTo(ib);
    });

    setState(() {
      _tasks
        ..clear()
        ..addAll(tasks);
    });
  } on DioException catch (e) {
    final msg =
        e.response?.data?['message']?.toString() ?? 'حدث خطأ أثناء تحميل أذكار اليوم';
    setState(() => _error = msg);
  } catch (e) {
    print('Unexpected error: $e');
    setState(() => _error = 'حدث خطأ غير متوقع');
  } finally {
    if (mounted) setState(() => _loading = false);
  }
}

/// If you don’t have a taskKey field in the model, sorting by key becomes hard.
/// You can REMOVE sorting completely, or keep a helper like this if names are Arabic.
/// For now it returns a value that forces alphabetical fallback.
String _taskKeyFromNameOrFallback(String name) => name;

  Future<void> _onToggleDone(int index, bool value) async {
    // If you have an API for marking done, call it here.
    // For now: local state only.
    // setState(() => _tasks[index].isDone = value);
    print('Toggling task at index $index to isDone=$value');

    // call DioHelper.patch 
    try {
      final task = _tasks[index];
      final date = _todayYyyyMmDd();
      print('Updating task "${task.keyName}" to isDone=$value for date: $date');

      final res = await DioHelper.patch(
        path: '/tasks',
        data: {
          'date': date,
          'flags': {
            task.keyName: value ? 1 : 0,
          },
        },
      );
      print('Update response: ${res.data}');  
    } catch (e) {
      print('Failed to update task: $e');
    }
    setState(() => _tasks[index].isDone = value);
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
                  : (_error != null)
                      ? ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            _ZekraCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'تعذر تحميل أذكار اليوم',
                                    style: TextStyle(
                                      color: ZekraBackground.gold,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _error!,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.8),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 48,
                                    child: ElevatedButton.icon(
                                      onPressed: _fetchTodayTasks,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: ZekraBackground.gold,
                                        foregroundColor:
                                            ZekraBackground.deepGreen,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                      ),
                                      icon: const Icon(Icons.refresh),
                                      label: const Text(
                                        'إعادة المحاولة',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : (_tasks.isEmpty)
                          ? ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                _ZekraCard(
                                  child: Text(
                                    'لا توجد مهام لهذا اليوم',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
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
