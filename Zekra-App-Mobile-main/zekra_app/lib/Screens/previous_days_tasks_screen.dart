import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:zekra_app/Models/daily_task_zekr_model.dart';
import 'package:zekra_app/Widgets/custom_app_bar.dart';
import 'package:zekra_app/Widgets/custom_drawer.dart';
import 'package:zekra_app/Widgets/daily_task_widget.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';
import 'package:zekra_app/network/dio_helper.dart';

class PreviousDaysScreen extends StatefulWidget {
  const PreviousDaysScreen({super.key});

  static const String routeName = '/previous-days';

  @override
  State<PreviousDaysScreen> createState() => _PreviousDaysScreenState();
}

class _PreviousDaysScreenState extends State<PreviousDaysScreen> {
  final List<DailyTaskModel> _tasks = [];
  bool _isLoading = false;
  String? _error;

  late DateTime _selectedDay;

  /// prevent multi-taps / show per-row loading
  final Set<String> _updatingKeys = <String>{};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime(now.year, now.month, now.day); // today (no time)
    _loadTasksForDay(_selectedDay);
  }

  // yyyy-MM-dd without intl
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
      lastDate: today, // ✅ prevents selecting after today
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
      _error = null;
      _tasks.clear();
    });

    try {
      final date = _formatDay(day);

      final res = await DioHelper.get(
        path: '/tasks',
        query: {'date': date},
      );

      final body = res.data;
      final data = body?['data'];

      // data is expected like:
      // { userId, date, flags: { fajr: {done,title} ... } }
      // OR flags could be { fajr: 0, duhr: 1, ... } depending on endpoint version.
      final Map<String, dynamic>? dataMap =
          (data is Map) ? Map<String, dynamic>.from(data as Map) : null;

      final Map<String, dynamic>? flags =
          (dataMap?['flags'] is Map) ? Map<String, dynamic>.from(dataMap!['flags'] as Map) : null;

      if (flags == null) {
        setState(() => _tasks.clear());
        return;
      }

      final tasks = <DailyTaskModel>[];

      flags.forEach((key, value) {
        String title = key;
        bool isDone = false;

        // Case A: value is object {done,title}
        if (value is Map) {
          final v = Map<String, dynamic>.from(value as Map);
          title = (v['title'] ?? key).toString();
          final doneRaw = v['done'];
          isDone = doneRaw == 1 || doneRaw == true || doneRaw == '1';
        }
        // Case B: value is 0/1 directly
        else {
          final doneRaw = value;
          isDone = doneRaw == 1 || doneRaw == true || doneRaw == '1';
          title = key; // if server sends only numeric flags, show key or map it to Arabic yourself
        }

        tasks.add(
          DailyTaskModel(
            name: title,
            keyName: key, // IMPORTANT: store the flag key to use in PATCH
            isDone: isDone,
          ),
        );
      });

      // Optional stable order
      const order = <String>[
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
        final ia = order.indexOf(a.keyName ?? '');
        final ib = order.indexOf(b.keyName ?? '');
        if (ia == -1 && ib == -1) return (a.name).compareTo(b.name);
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
      final msg = e.response?.data?['message']?.toString() ?? 'حدث خطأ أثناء تحميل مهام اليوم';
      setState(() => _error = msg);
    } catch (_) {
      setState(() => _error = 'حدث خطأ غير متوقع');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _patchOneFlag({
    required String date,
    required String key,
    required bool value,
  }) async {
    await DioHelper.patch(
      path: '/tasks',
      data: {
        'date': date,
        'flags': {key: value ? 1 : 0},
      },
    );
  }

  Future<void> _onToggleDone(int index, bool value) async {
    final task = _tasks[index];
    final key = task.keyName;

    if (key == null || key.isEmpty) {
      // Without keyName you can't PATCH the correct flag
      setState(() => _tasks[index].isDone = value);
      return;
    }

    if (_updatingKeys.contains(key)) return;

    final date = _formatDay(_selectedDay);

    // optimistic UI
    final old = task.isDone;
    setState(() {
      _updatingKeys.add(key);
      _tasks[index].isDone = value;
    });

    try {
      await _patchOneFlag(date: date, key: key, value: value);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: ZekraBackground.deepGreen,
          content: Text(value ? 'تم التحديث' : 'تم الإلغاء'),
          duration: const Duration(milliseconds: 900),
        ),
      );
    } on DioException catch (e) {
      // revert on error
      setState(() => _tasks[index].isDone = old);

      final msg = e.response?.data?['message']?.toString() ??
          'فشل تحديث المهمة (قد تحتاج لتسجيل الدخول مرة أخرى)';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: ZekraBackground.deepGreen,
          content: Text(msg),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (_) {
      setState(() => _tasks[index].isDone = old);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: ZekraBackground.deepGreen,
          content: const Text('حدث خطأ غير متوقع أثناء التحديث'),
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _updatingKeys.remove(key));
      }
    }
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
                          : (_error != null)
                              ? ListView(
                                  padding: EdgeInsets.zero,
                                  children: [
                                    _ZekraCard(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'تعذر تحميل المهام',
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
                                              onPressed: () => _loadTasksForDay(_selectedDay),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: ZekraBackground.gold,
                                                foregroundColor: ZekraBackground.deepGreen,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(16),
                                                ),
                                              ),
                                              icon: const Icon(Icons.refresh),
                                              label: const Text(
                                                'إعادة المحاولة',
                                                style: TextStyle(fontWeight: FontWeight.w900),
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
                                      padding: EdgeInsets.zero,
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
                                      padding: EdgeInsets.zero,
                                      itemCount: _tasks.length,
                                      itemBuilder: (context, index) {
                                        final t = _tasks[index];
                                        final key = t.keyName ?? '';
                                        final rowLoading = _updatingKeys.contains(key);

                                        return _ZekraCard(
                                          child: Stack(
                                            children: [
                                              DailyTask(
                                                task: t,
                                                onChanged:(value) {
                                                  if (rowLoading) return;
                                                  _onToggleDone(index, value ?? false);

                                                },
                                                
                                              ),
                                              if (rowLoading)
                                                Positioned.fill(
                                                  child: Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: Padding(
                                                      padding: const EdgeInsets.only(left: 6),
                                                      child: SizedBox(
                                                        width: 18,
                                                        height: 18,
                                                        child: CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color: ZekraBackground.gold,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                            ],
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
