class VaccineSchedule {
  final String id;
  final String title;         // اسم التحصين أو الإضافة (مثال: تحصين الروتا، فيتامينات)
  final String type;          // النوع (بيطري / عشبي)
  final DateTime dueDate;     // تاريخ الاستحقاق القديم / أو المستهدف الحالي
  final bool isCompleted;     // هل تم إعطاء الجرعة أم لا
  final String targetLoft;    // العنبر المستهدف (مثال: عنبر أ، عنبر الشبابات)
  final String notes;
  final DateTime? vaccinationDate;   // تاريخ إعطاء الجرعة الحالية
  final bool isBoosterRequired;      // هل يتطلب جرعة تنشيطية؟
  final DateTime? nextBoosterDate;   // موعد الجرعة التنشيطية القادمة

  VaccineSchedule({
    required this.id,
    required this.title,
    required this.type,
    required this.dueDate,
    this.isCompleted = false,
    required this.targetLoft,
    this.notes = '',
    this.vaccinationDate,
    this.isBoosterRequired = false,
    this.nextBoosterDate,
  });

  factory VaccineSchedule.fromMap(String id, Map<dynamic, dynamic> data) {
    return VaccineSchedule(
      id: id,
      title: data['title'] ?? '',
      type: data['type'] ?? 'بيطري',
      dueDate: DateTime.parse(data['dueDate'] ?? DateTime.now().toIso8601String()),
      isCompleted: data['isCompleted'] ?? false,
      targetLoft: data['targetLoft'] ?? 'الكل',
      notes: data['notes'] ?? '',
      vaccinationDate: data['vaccinationDate'] != null ? DateTime.parse(data['vaccinationDate']) : null,
      isBoosterRequired: data['isBoosterRequired'] ?? false,
      nextBoosterDate: data['nextBoosterDate'] != null ? DateTime.parse(data['nextBoosterDate']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'type': type,
      'dueDate': dueDate.toIso8601String(),
      'isCompleted': isCompleted,
      'targetLoft': targetLoft,
      'notes': notes,
      'vaccinationDate': vaccinationDate?.toIso8601String(),
      'isBoosterRequired': isBoosterRequired,
      'nextBoosterDate': nextBoosterDate?.toIso8601String(),
    };
  }
}