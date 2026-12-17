import 'dart:math';
import 'package:dio/dio.dart';
import 'package:zekra_app/Models/statistics_items_model.dart';

class StatisticsService {
  final Dio dio;

  StatisticsService({Dio? dio}) : dio = dio ?? Dio();

  /// Dummy for now: returns fake monthly stats using yyyyMm + token
  /// Later: replace body with real dio.get/post.
  Future<List<StatisticsItemModel>> fetchMonthlyStats({
    required String yyyyMm, // "2026-01"
    required String token,
  }) async {
    // simulate network delay
    await Future.delayed(const Duration(milliseconds: 650));

    // Use month as seed so data is stable per month (nice for testing)
    final seed = yyyyMm.hashCode;
    final rnd = Random(seed);

    // Fake list like your backend response: fieldName, count, percentage
    final fields = [
      'أذكار الصباح',
      'أذكار المساء',
      'قيام الليل',
      'صلاة الضحى',
      'السنن الرواتب',
      'ورد القرآن',
      'الاستغفار',
    ];

    const assumedDays = 30;

    return fields.map((name) {
      final count = rnd.nextInt(assumedDays + 1); // 0..30
      final percentage = (count / assumedDays) * 100.0;
      return StatisticsItemModel(
        fieldName: name,
        count: count,
        percentage: double.parse(percentage.toStringAsFixed(1)),
      );
    }).toList();

    // ✅ Later (real backend) example:
    /*
    final res = await dio.get(
      '/statistics',
      queryParameters: {'date': yyyyMm},
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    final List data = res.data is List ? res.data : (res.data['data'] as List);
    return data.map((e) => StatisticsItemModel.fromJson(e)).toList();
    */
  }
}
