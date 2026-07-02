import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_application_1/models/feed_stock_model.dart';
import 'package:flutter_application_1/models/vaccine_model.dart';
import '../models/pigeon_pair_model.dart';
import '../models/young_batch_model.dart';
import '../models/farm_models.dart';
class DatabaseService {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  // 1. إضافة زوج حمام جديد إلى عين معينة
  Future<void> addPigeonPair(PigeonPair pair) async {
    try {
      await _dbRef.child('pigeon_pairs').push().set(pair.toMap());
    } catch (e) {
      print('خطأ أثناء إضافة البيانات: ${e.toString()}');
      rethrow;
    }
  }

  // 2. جلب قائمة أزواج الحمام بالكامل ومراقبتها حياً (Stream)
  Stream<List<PigeonPair>> getPigeonPairs() {
    return _dbRef.child('pigeon_pairs').onValue.map((event) {
      final List<PigeonPair> pairsList = [];
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data != null) {
        data.forEach((key, value) {
          final map = Map<dynamic, dynamic>.from(value);
          pairsList.add(PigeonPair.fromMap(key, map));
        });
      }
      return pairsList;
    });
  }

  // 3. حذف سجل زوج حمام
  Future<void> deletePair(String id) async {
    try {
      await _dbRef.child('pigeon_pairs').child(id).remove();
    } catch (e) {
      print('خطأ أثناء حذف السجل: ${e.toString()}');
      rethrow;
    }
  }

  // 4. إضافة دفعة شبابات جديدة
  Future<void> addYoungBatch(YoungBatch batch) async {
    try {
      await _dbRef.child('young_batches').push().set(batch.toMap());
    } catch (e) {
      print('خطأ أثناء إضافة دفعة الشبابات: ${e.toString()}');
      rethrow;
    }
  }

  // 5. جلب دفعات الشبابات حياً (Stream)
  Stream<List<YoungBatch>> getYoungBatches() {
    return _dbRef.child('young_batches').onValue.map((event) {
      final List<YoungBatch> batchesList = [];
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data != null) {
        data.forEach((key, value) {
          final map = Map<dynamic, dynamic>.from(value);
          batchesList.add(YoungBatch.fromMap(key, map));
        });
      }
      return batchesList;
    });
  }

  // 6. حذف دفعة شبابات
  Future<void> deleteYoungBatch(String id) async {
    try {
      await _dbRef.child('young_batches').child(id).remove();
    } catch (e) {
      print('خطأ أثناء حذف دفعة الشبابات: ${e.toString()}');
      rethrow;
    }
  }

  // 7. إضافة جدول تحصين جديد
  Future<void> addVaccineSchedule(VaccineSchedule schedule) async {
    try {
      await _dbRef.child('vaccine_schedules').push().set(schedule.toMap());
    } catch (e) {
      print('خطأ أثناء إضافة جدول التحصين: ${e.toString()}');
      rethrow;
    }
  }

  // 8. جلب جداول التحصينات حياً (Stream)
  Stream<List<VaccineSchedule>> getVaccineSchedules() {
    return _dbRef.child('vaccine_schedules').onValue.map((event) {
      final List<VaccineSchedule> schedulesList = [];
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data != null) {
        data.forEach((key, value) {
          final map = Map<dynamic, dynamic>.from(value);
          schedulesList.add(VaccineSchedule.fromMap(key, map));
        });
      }
      return schedulesList;
    });
  }

  // 9. تحديث حالة إتمام التحصين
  Future<void> toggleVaccineStatus(String id, bool currentStatus) async {
    try {
      await _dbRef.child('vaccine_schedules').child(id).update({
        'isCompleted': !currentStatus,
      });
    } catch (e) {
      print('خطأ أثناء تحديث حالة التحصين: ${e.toString()}');
      rethrow;
    }
  }

  // 10. إضافة أو تحديث شحنة علف بالمخزن
  Future<void> updateFeedStock(FeedStock stock) async {
    try {
      if (stock.id.isEmpty) {
        await _dbRef.child('feed_stock').push().set(stock.toMap());
      } else {
        await _dbRef.child('feed_stock').child(stock.id).set(stock.toMap());
      }
    } catch (e) {
      print('خطأ أثناء تحديث مخزون الأعلاف: ${e.toString()}');
      rethrow;
    }
  }

  // 11. جلب بيانات المخزن حياً (Stream)
  Stream<List<FeedStock>> getFeedStock() {
    return _dbRef.child('feed_stock').onValue.map((event) {
      final List<FeedStock> stockList = [];
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data != null) {
        data.forEach((key, value) {
          final map = Map<dynamic, dynamic>.from(value);
          stockList.add(FeedStock.fromMap(key, map));
        });
      }
      return stockList;
    });
  }

 // جلب قائمة مهام العمال اليومية حياً (Stream)
  Stream<List<TaskModel>> getDailyTasks() {
    return _dbRef.child('daily_tasks').onValue.map((event) {
      final List<TaskModel> tasksList = [];
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data != null) {
        data.forEach((key, value) {
          final map = Map<dynamic, dynamic>.from(value);
          tasksList.add(TaskModel.fromMap(key, map));
        });
      }
      return tasksList;
    });
  }

  // إضافة مهمة جديدة للعمال مع حفظ الـ id الممرر أو توليده
  Future<void> addDailyTask(TaskModel task) async {
    try {
      await _dbRef.child('daily_tasks').push().set({
        'taskName': task.taskName,
        'scheduledTime': task.scheduledTime,
        'isCompleted': task.isCompleted,
        'lastResetDate': DateTime.now().toIso8601String().split('T')[0],
      });
    } catch (e) {
      print('خطأ أثناء إضافة المهمة: ${e.toString()}');
      rethrow;
    }
  }

  // تحديث بيانات المهمة بالكامل (الاسم أو التوقيت) دون تكرار السجل
  Future<void> updateDailyTask(TaskModel task) async {
    try {
      await _dbRef.child('daily_tasks').child(task.id).set({
        'taskName': task.taskName,
        'scheduledTime': task.scheduledTime,
        'isCompleted': task.isCompleted,
        'lastResetDate': DateTime.now().toIso8601String().split('T')[0],
      });
    } catch (e) {
      print('خطأ أثناء تعديل المهمة: ${e.toString()}');
      rethrow;
    }
  }

  // تحديث حالة إتمام المهمة للعامل (تغيير الـ Checkbox)
  Future<void> updateTaskStatus(String taskId, bool isCompleted) async {
    try {
      await _dbRef.child('daily_tasks').child(taskId).update({
        'isCompleted': isCompleted,
      });
    } catch (e) {
      print('خطأ أثناء تحديث حالة المهمة: ${e.toString()}');
      rethrow;
    }
  }

  // حذف مهمة مسندة للعمال
  Future<void> deleteDailyTask(String taskId) async {
    try {
      await _dbRef.child('daily_tasks').child(taskId).remove();
    } catch (e) {
      print('خطأ أثناء حذف المهمة: ${e.toString()}');
      rethrow;
    }
  }

  // فحص وتجديد المهام تلقائياً إذا تغير تاريخ اليوم
  Future<void> checkAndResetDailyTasks() async {
    try {
      final todayStr = DateTime.now().toIso8601String().split('T')[0];
      final snapshot = await _dbRef.child('daily_tasks').get();
      
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        for (var entry in data.entries) {
          final taskId = entry.key;
          final taskData = Map<dynamic, dynamic>.from(entry.value);
          final lastReset = taskData['lastResetDate'] ?? '';
          
          if (lastReset != todayStr) {
            // تجديد المهمة لليوم الجديد وإرجاع حالة الإنجاز لـ false
            await _dbRef.child('daily_tasks').child(taskId).update({
              'isCompleted': false,
              'lastResetDate': todayStr,
            });
          }
        }
      }
    } catch (e) {
      print('خطأ أثناء فحص وإعادة تعيين المهام: $e');
    }
  }
Future<void> updatePigeonPair(PigeonPair pair) async {
    try {
      await _dbRef.child('pigeon_pairs').child(pair.id).set(pair.toMap());
    } catch (e) {
      print('خطأ أثناء تحديث البيانات: ${e.toString()}');
      rethrow;
    }
  }
  // أضف هذه الدالة داخل كلاس DatabaseService لتعديل أو إضافة التحصين
  Future<void> updateVaccineSchedule(VaccineSchedule schedule) async {
    try {
      await _dbRef.child('vaccine_schedules').child(schedule.id).set(schedule.toMap());
    } catch (e) {
      print('خطأ أثناء تحديث التحصين: ${e.toString()}');
      rethrow;
    }
  }
Future<void> deletePigeonPair(String pairId) async {
  try {
    await _dbRef.child('pigeon_pairs').child(pairId).remove();
  } catch (e) {
    print('خطأ أثناء حذف العين: ${e.toString()}');
    rethrow;
  }
}
}