class DailyTaskModel {
  final String name;
  final String keyName;
  bool isDone;

  DailyTaskModel({
    required this.name,
    required this.keyName,
    this.isDone = false,
  });

}
