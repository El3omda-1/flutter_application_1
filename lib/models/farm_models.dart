// 1. نموذج بيانات المهام اليومية للعامل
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

// 2. نموذج بيانات المخزن واستهلاك الأعلاف الاحتياطي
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