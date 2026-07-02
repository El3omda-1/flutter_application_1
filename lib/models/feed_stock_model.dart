class FeedStock {
  final String id;
  final String feedType;       // نوع العلف (مثال: كلفة خشنة، علف بادي، بادئ تسمين)
  final double totalWeightKg;  // الكمية الإجمالية الحالية بالمخزن (بالكيلوجرام)
  final double dailyConsumptionKg; // المستهلك اليومي التقريبي للعنبر (بالكيلوجرام)
  final DateTime lastUpdated;  // تاريخ آخر تحديث أو توريد للمخزن

  FeedStock({
    required this.id,
    required this.feedType,
    required this.totalWeightKg,
    required this.dailyConsumptionKg,
    required this.lastUpdated,
  });

  factory FeedStock.fromMap(String id, Map<dynamic, dynamic> data) {
    return FeedStock(
      id: id,
      feedType: data['feedType'] ?? '',
      totalWeightKg: (data['totalWeightKg'] ?? 0.0).toDouble(),
      dailyConsumptionKg: (data['dailyConsumptionKg'] ?? 0.0).toDouble(),
      lastUpdated: DateTime.parse(data['lastUpdated'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'feedType': feedType,
      'totalWeightKg': totalWeightKg,
      'dailyConsumptionKg': dailyConsumptionKg,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }
}