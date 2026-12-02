class HistoryModel {
  final int id;
  final double num1;
  final double num2;
  final String operator;
  final double result;
  final String? createdAt;
  final Map<String, dynamic>? firebaseNotification;

  HistoryModel({
    required this.id,
    required this.num1,
    required this.num2,
    required this.operator,
    required this.result,
    this.createdAt,
    this.firebaseNotification,
  });

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    double parseToDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    int parseToInt(dynamic val) {
      if (val == null) return 0;
      if (val is int) return val;
      return int.tryParse(val.toString()) ?? 0;
    }

    return HistoryModel(
      id: parseToInt(json["id"]),
      num1: parseToDouble(json["num1"]),
      num2: parseToDouble(json["num2"]),
      operator: json["operator"]?.toString() ?? "",
      result: parseToDouble(json["result"]),
      createdAt: json["created_at"]?.toString(),
      firebaseNotification: json["firebaseNotification"] != null
          ? Map<String, dynamic>.from(json["firebaseNotification"])
          : null,
    );
  }
}
