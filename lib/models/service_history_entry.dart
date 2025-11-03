
class ServiceHistoryEntry {
  final String mealType;
  final bool foodNeeded;
  final String? reason;
  final DateTime date;

  ServiceHistoryEntry({
    required this.mealType,
    required this.foodNeeded,
    this.reason,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'mealType': mealType,
      'foodNeeded': foodNeeded,
      'reason': reason,
      'date': date.toIso8601String(),
    };
  }

  factory ServiceHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ServiceHistoryEntry(
      mealType: json['mealType'],
      foodNeeded: json['foodNeeded'],
      reason: json['reason'],
      date: DateTime.parse(json['date']),
    );
  }
}
