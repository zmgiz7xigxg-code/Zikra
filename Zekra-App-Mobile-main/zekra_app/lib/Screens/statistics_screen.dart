import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zekra_app/Models/statistics_items_model.dart';
import 'package:zekra_app/Services/statistics_service.dart';
import 'package:zekra_app/Widgets/custom_app_bar.dart';
import 'package:zekra_app/Widgets/custom_drawer.dart';
import 'package:zekra_app/Widgets/zekra_background.dart';
import 'package:zekra_app/network/dio_helper.dart';

/// ===============================
/// StatisticsScreen (FULL FILE)
/// - Month+Year picker (no days)
/// - Calls GET /tasks/month-stats?date=YYYY-MM
/// - Forbids future months
/// ===============================
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});
  static const String routeName = '/statistics';

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final _service = StatisticsService();

  bool _loading = false;

  String _selectedMonth = _formatMonthStatic(DateTime.now());
  List<StatisticsItemModel> _items = [];
  int _monthDays = 30; // fallback if API doesn't return monthDays

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  static String _formatMonthStatic(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    return '$y-$m';
  }

  String _formatMonth(DateTime d) => _formatMonthStatic(d);

  Future<void> _loadStats() async {
    setState(() => _loading = true);
    try {
      final result = await _service.fetchMonthlyStats(yyyyMm: _selectedMonth);
      if (!mounted) return;
      setState(() {
        _items = result.items;
        _monthDays = result.monthDays;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: ZekraBackground.deepGreen,
          content: Text('حدث خطأ أثناء تحميل الإحصائيات: $e'),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickMonth() async {
    final parts = _selectedMonth.split('-');
    final initYear = int.tryParse(parts[0]) ?? DateTime.now().year;
    final initMonth = int.tryParse(parts[1]) ?? DateTime.now().month;

    final picked = await showDialog<DateTime>(
      context: context,
      builder: (_) => MonthYearPickerDialog(
        initialYear: initYear,
        initialMonth: initMonth,
      ),
    );

    if (picked == null) return;

    final month = _formatMonth(DateTime(picked.year, picked.month, 1)); // yyyy-MM
    if (month == _selectedMonth) return;

    setState(() => _selectedMonth = month);
    await _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ZekraBackground.deepGreen,
        appBar: const ZekraAppBar(title: 'الإحصائيات'),
        drawer: const CustomDrawer(),
        body: ZekraBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _TopControls(
                    monthText: _selectedMonth,
                    onPickMonth: _pickMonth,
                    onRefresh: _loadStats,
                    loading: _loading,
                  ),
                  const SizedBox(height: 12),
                  if (_loading)
                    Expanded(
                      child: Center(
                        child: CircularProgressIndicator(color: ZekraBackground.gold),
                      ),
                    )
                  else if (_items.isEmpty)
                    Expanded(
                      child: _EmptyState(month: _selectedMonth),
                    )
                  else
                    Expanded(
                      child: ListView(
                        children: [
                          _ZekraCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'ملخص الشهر (من $_monthDays يوم)',
                                  style: TextStyle(
                                    color: ZekraBackground.gold,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Amiri',
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _MonthlyBarChart(items: _items),
                                const SizedBox(height: 10),
                                Text(
                                  'كل عمود يمثل نسبة التنفيذ خلال الشهر.',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.65),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._items.map(
                            (it) => _StatItemCard(
                              item: it,
                              assumedDays: _monthDays,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ===============================
/// Top controls card
/// ===============================
class _TopControls extends StatelessWidget {
  const _TopControls({
    required this.monthText,
    required this.onPickMonth,
    required this.onRefresh,
    required this.loading,
  });

  final String monthText;
  final VoidCallback onPickMonth;
  final VoidCallback onRefresh;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return _ZekraCard(
      child: Row(
        children: [
          Expanded(
            child: Text(
              'الشهر: $monthText',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: loading ? null : onPickMonth,
            icon: Icon(
              Icons.calendar_month_rounded,
              color: ZekraBackground.gold.withOpacity(0.9),
            ),
            label: Text(
              'تغيير',
              style: TextStyle(
                color: ZekraBackground.gold,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          IconButton(
            onPressed: loading ? null : onRefresh,
            icon: Icon(
              Icons.refresh_rounded,
              color: ZekraBackground.gold.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }
}

/// ===============================
/// Bar chart
/// ===============================
class _MonthlyBarChart extends StatelessWidget {
  const _MonthlyBarChart({required this.items});
  final List<StatisticsItemModel> items;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: CustomPaint(
        painter: _BarChartPainter(
          items: items,
          gold: ZekraBackground.gold,
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.items,
    required this.gold,
  });

  final List<StatisticsItemModel> items;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = gold.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(18),
    );
    canvas.drawRRect(rect, bgPaint);
    canvas.drawRRect(rect, borderPaint);

    if (items.isEmpty) return;

    final padding = 14.0;
    final chartW = size.width - padding * 2;
    final chartH = size.height - padding * 2;

    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..strokeWidth = 1;

    for (final p in [0.25, 0.5, 0.75, 1.0]) {
      final y = padding + chartH * (1 - p);
      canvas.drawLine(Offset(padding, y), Offset(padding + chartW, y), gridPaint);
    }

    final barCount = items.length;
    final gap = 10.0;
    final barW = (chartW - gap * (barCount - 1)) / barCount;

    final barPaint = Paint()..color = gold.withOpacity(0.85);
    final barBgPaint = Paint()..color = gold.withOpacity(0.10);

    final textPainter = TextPainter(
      textDirection: TextDirection.rtl,
      maxLines: 1,
      ellipsis: '…',
    );

    for (int i = 0; i < barCount; i++) {
      final item = items[i];
      final x = padding + i * (barW + gap);

      final bg = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, padding, barW, chartH),
        const Radius.circular(10),
      );
      canvas.drawRRect(bg, barBgPaint);

      final percent = item.percentage.clamp(0.0, 100.0) / 100.0;
      final h = chartH * percent;
      final y = padding + (chartH - h);

      final bar = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barW, h),
        const Radius.circular(10),
      );
      canvas.drawRRect(bar, barPaint);

      textPainter.text = TextSpan(
        text: item.fieldName,
        style: TextStyle(
          color: Colors.white.withOpacity(0.75),
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
        ),
      );
      textPainter.layout(maxWidth: barW);
      textPainter.paint(
        canvas,
        Offset(x + (barW - textPainter.width) / 2, padding + chartH + 6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// ===============================
/// Item card
/// ===============================
class _StatItemCard extends StatelessWidget {
  const _StatItemCard({
    required this.item,
    required this.assumedDays,
  });

  final StatisticsItemModel item;
  final int assumedDays;

  @override
  Widget build(BuildContext context) {
    final percent = item.percentage.clamp(0.0, 100.0);
    final progress = percent / 100.0;

    return _ZekraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.fieldName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: ZekraBackground.gold.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: ZekraBackground.gold.withOpacity(0.20)),
                ),
                child: Text(
                  '${item.count}/$assumedDays',
                  style: TextStyle(
                    color: ZekraBackground.gold,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${percent.toStringAsFixed(0)}%',
                style: TextStyle(
                  color: ZekraBackground.gold.withOpacity(0.95),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.08),
              valueColor: AlwaysStoppedAnimation(ZekraBackground.gold.withOpacity(0.85)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'تم تنفيذ هذا الذكر في ${item.count} يوم خلال الشهر.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// ===============================
/// Empty state
/// ===============================
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.month});
  final String month;

  @override
  Widget build(BuildContext context) {
    return _ZekraCard(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.query_stats_rounded, color: ZekraBackground.gold.withOpacity(0.9), size: 38),
              const SizedBox(height: 10),
              Text(
                'لا توجد بيانات لهذا الشهر',
                style: TextStyle(
                  color: ZekraBackground.gold,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Amiri',
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'جرّب اختيار شهر مختلف: $month',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.65),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ===============================
/// Card wrapper
/// ===============================
class _ZekraCard extends StatelessWidget {
  const _ZekraCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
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

/// ===============================
/// Month+Year Picker Dialog (NO DAYS)
/// - forbids future months
/// ===============================
class MonthYearPickerDialog extends StatefulWidget {
  const MonthYearPickerDialog({
    super.key,
    required this.initialYear,
    required this.initialMonth,
  });

  final int initialYear;
  final int initialMonth;

  @override
  State<MonthYearPickerDialog> createState() => _MonthYearPickerDialogState();
}

class _MonthYearPickerDialogState extends State<MonthYearPickerDialog> {
  static const _months = <String>[
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  late int _year;
  late int _month; // 1..12

  @override
  void initState() {
    super.initState();
    _year = widget.initialYear;
    _month = widget.initialMonth;
  }

  bool _isFuture(int y, int m) {
    final now = DateTime.now();
    final current = DateTime(now.year, now.month, 1);
    final candidate = DateTime(y, m, 1);
    return candidate.isAfter(current);
  }

  @override
  Widget build(BuildContext context) {
    final gold = ZekraBackground.gold;
    final deep = const Color(0xFF0D2E26);

    return Dialog(
      backgroundColor: deep,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.date_range_rounded, color: gold.withOpacity(0.9)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'اختر الشهر والسنة',
                    style: TextStyle(
                      color: gold,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Amiri',
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: gold.withOpacity(0.18)),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() => _year -= 1),
                    icon: Icon(Icons.chevron_left_rounded, color: gold.withOpacity(0.9)),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        '$_year',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      final now = DateTime.now();
                      if (_year >= now.year) return;
                      setState(() => _year += 1);
                    },
                    icon: Icon(Icons.chevron_right_rounded, color: gold.withOpacity(0.9)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            GridView.builder(
              shrinkWrap: true,
              itemCount: 12,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.2,
              ),
              itemBuilder: (context, i) {
                final m = i + 1;
                final selected = (m == _month);
                final disabled = _isFuture(_year, m);

                return InkWell(
                  onTap: disabled ? null : () => setState(() => _month = m),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? gold.withOpacity(0.18)
                          : Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? gold.withOpacity(0.55) : gold.withOpacity(0.18),
                      ),
                    ),
                    child: Text(
                      _months[i],
                      style: TextStyle(
                        color: disabled
                            ? Colors.white.withOpacity(0.35)
                            : (selected ? gold : Colors.white.withOpacity(0.85)),
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'إلغاء',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: ZekraBackground.deepGreen,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _isFuture(_year, _month)
                        ? null
                        : () => Navigator.pop(context, DateTime(_year, _month, 1)),
                    child: const Text('موافق', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ===============================
/// Service + Response model (FULL)
/// ===============================
class StatisticsService {
  Future<MonthlyStatsResult> fetchMonthlyStats({
    required String yyyyMm,
  }) async {
    final parts = yyyyMm.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);

    final now = DateTime.now();
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final lastDay = (year == now.year && month == now.month)
        ? now.day
        : daysInMonth;

    final Map<String, int> counts = {};
    final Map<String, String> titles = {};

    final futures = <Future<dynamic>>[];
    for (int d = 1; d <= lastDay; d++) {
      final dateStr =
          '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
      futures.add(
        DioHelper.get(
          path: '/tasks',
          query: {'date': dateStr},
        ).catchError((_) => null),
      );
    }

    final responses = await Future.wait(futures);

    for (final res in responses) {
      if (res == null) continue;
      final body = res.data;
      final data = body?['data'];
      final List list = (data is List)
          ? data
          : (data is Map && data['tasks'] is List)
              ? data['tasks']
              : (body is List)
                  ? body
                  : [];

      for (final raw in list) {
        if (raw is Map) {
          final key = (raw['fieldName'] ?? raw['name'] ?? raw['key'] ?? raw['title'] ?? '').toString();
          final title = (raw['title'] ?? raw['arabicName'] ?? raw['fieldName'] ?? key).toString();
          final done = raw['done'] == true || raw['isDone'] == true || raw['completed'] == true || raw['status'] == true;

          if (key.isEmpty) continue;
          titles.putIfAbsent(key, () => title);
          counts.putIfAbsent(key, () => 0);
          if (done) {
            counts[key] = (counts[key] ?? 0) + 1;
          }
        }
      }
    }

    final items = <StatisticsItemModel>[];
    counts.forEach((key, count) {
      final pct = daysInMonth > 0 ? (count / daysInMonth) * 100.0 : 0.0;
      items.add(
        StatisticsItemModel(
          fieldName: titles[key] ?? key,
          count: count,
          percentage: pct,
        ),
      );
    });

    return MonthlyStatsResult(items: items, monthDays: daysInMonth);
  }
}

class MonthlyStatsResult {
  MonthlyStatsResult({
    required this.items,
    required this.monthDays,
  });

  final List<StatisticsItemModel> items;
  final int monthDays;
}
