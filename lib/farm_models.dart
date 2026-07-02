// 1. نموذج بيانات العين والإنتاج
class CageModel {
  final String id;
  final String cageNumber;
  final String pairDetails;
  final String status;
  final DateTime? eggLayingDate;
  final Map<String, int>? weights; // تاريخ الفحص : الوزن بالجرام

  CageModel({
    required this.id,
    required this.cageNumber,
    required this.pairDetails,
    required this.status,
    this.eggLayingDate,
    this.weights,
  });

  // حساب التواريخ تلقائياً بناءً على تاريخ وضع البيض
  DateTime? get expectedCheckDate => eggLayingDate?.add(const Duration(days: 7));
  DateTime? get expectedHatchDate => eggLayingDate?.add(const Duration(days: 18));
  DateTime? get nextWeightDate => eggLayingDate?.add(const Duration(days: 25)); // بعد 7 أيام من الفقس الافتراضي

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cageNumber': cageNumber,
      'pairDetails': pairDetails,
      'status': status,
      'eggLayingDate': eggLayingDate?.toIso8601String(),
      'weights': weights,
    };
  }

  factory CageModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return CageModel(
      id: id,
      cageNumber: map['cageNumber'] ?? '',
      pairDetails: map['pairDetails'] ?? '',
      status: map['status'] ?? '',
      eggLayingDate: map['eggLayingDate'] != null ? DateTime.parse(map['eggLayingDate']) : null,
      weights: map['weights'] != null ? Map<String, int>.from(map['weights']) : null,
    );
  }
}

// 2. نموذج بيانات المخزن والأعلاف
class InventoryModel {
  final double currentQuantityKg;
  final double dailyConsumptionKg;
  final double minimumAlertLimitKg;

  InventoryModel({
    required this.currentQuantityKg,
    required this.dailyConsumptionKg,
    required this.minimumAlertLimitKg,
  });

  Map<String, dynamic> toMap() {
    return {
      'currentQuantityKg': currentQuantityKg,
      'dailyConsumptionKg': dailyConsumptionKg,
      'minimumAlertLimitKg': minimumAlertLimitKg,
    };
  }

  factory InventoryModel.fromMap(Map<dynamic, dynamic> map) {
    return InventoryModel(
      currentQuantityKg: (map['currentQuantityKg'] ?? 0.0).toDouble(),
      dailyConsumptionKg: (map['dailyConsumptionKg'] ?? 0.0).toDouble(),
      minimumAlertLimitKg: (map['minimumAlertLimitKg'] ?? 0.0).toDouble(),
    );
  }
}

// 3. نموذج بيانات المهام اليومية للعامل
class TaskModel {
  final String id;
  final String taskName;
  final String scheduledTime; // صيغة HH:MM
  final bool isCompleted;

  TaskModel({
    required this.id,
    required this.taskName,
    required this.scheduledTime,
    required this.isCompleted,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskName': taskName,
      'scheduledTime': scheduledTime,
      'isCompleted': isCompleted,
    };
  }

  factory TaskModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return TaskModel(
      id: id,
      taskName: map['taskName'] ?? '',
      scheduledTime: map['scheduledTime'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}