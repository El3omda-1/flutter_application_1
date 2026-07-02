class YoungBatch {
  final String id;
  final String batchName;     // اسم أو رقم المجموعة (مثال: دفعة مايو 2026)
  final String breed;         // السلالة
  final int initialCount;     // العدد عند الدخول
  final int currentCount;     // العدد الحالي
  final DateTime entryDate;   // تاريخ دخول العنبر الجماعي
  final String healthStatus;  // الحالة الصحية العامة (ممتازة، مستقرة، تحتاج عزل)
  final String notes;

  YoungBatch({
    required this.id,
    required this.batchName,
    required this.breed,
    required this.initialCount,
    required this.currentCount,
    required this.entryDate,
    required this.healthStatus,
    this.notes = '',
  });

  factory YoungBatch.fromMap(String id, Map<dynamic, dynamic> data) {
    return YoungBatch(
      id: id,
      batchName: data['batchName'] ?? '',
      breed: data['breed'] ?? '',
      initialCount: data['initialCount'] ?? 0,
      currentCount: data['currentCount'] ?? 0,
      entryDate: DateTime.parse(data['entryDate'] ?? DateTime.now().toIso8601String()),
      healthStatus: data['healthStatus'] ?? 'مستقرة',
      notes: data['notes'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'batchName': batchName,
      'breed': breed,
      'initialCount': initialCount,
      'currentCount': currentCount,
      'entryDate': entryDate.toIso8601String(),
      'healthStatus': healthStatus,
      'notes': notes,
    };
  }
}