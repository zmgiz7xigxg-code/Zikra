class StatisticsItemModel {
  final String fieldName;
  final int count; // times done in the month
  final double percentage; // 0..100

  StatisticsItemModel({
    required this.fieldName,
    required this.count,
    required this.percentage,
  });

  factory StatisticsItemModel.fromJson(Map<String, dynamic> json) {
    return StatisticsItemModel(
      fieldName: (json['fieldName'] ?? json['field_name'] ?? '').toString(),
      count: int.tryParse((json['count'] ?? 0).toString()) ?? 0,
      percentage: double.tryParse((json['percentage'] ?? 0).toString()) ?? 0.0,
    );
  }
}
