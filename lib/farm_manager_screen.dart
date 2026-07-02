import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'farm_models.dart';
import 'notification_helper.dart';

class FarmManagerScreen extends StatefulWidget {
  const FarmManagerScreen({super.key});

  @override
  State<FarmManagerScreen> createState() => _FarmManagerScreenState();
}

class _FarmManagerScreenState extends State<FarmManagerScreen> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
  
  @override
  void initState() {
    super.initState() ;
    NotificationHelper.init();
    _checkAndConsumeFeed(); // فحص واحتساب استهلاك الأعلاف تلقائياً عند فتح البرنامج
  }

  // --- 1. منطق احتساب استهلاك الأعلاف تلقائياً والتنبيه ---
  void _checkAndConsumeFeed() async {
    final snapshot = await _dbRef.child('inventory/feed_stock').get();
    if (snapshot.exists) {
      final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
      InventoryModel inventory = InventoryModel.fromMap(data);
      
      // خصم الاستهلاك اليومي (يمكن ربطه بتوقيت الـ 24 ساعة أو يدوياً عبر المهام)
      double newQuantity = inventory.currentQuantityKg - inventory.dailyConsumptionKg;
      if (newQuantity < 0) newQuantity = 0;

      await _dbRef.child('inventory/feed_stock').update({
        'currentQuantityKg': newQuantity,
      });

      // إطلاق تنبيه فوري إذا وصلت الكمية لحد الأمان
      if (newQuantity <= inventory.minimumAlertLimitKg) {
        NotificationHelper.scheduleNotification(
          id: 999,
          title: '⚠️ تنبيه نقص الأعلاف',
          body: 'مخزون الأعلاف الحالي ($newQuantity كجم) شارف على الانتهاء أو وصل للحد الحرِج!',
          scheduledDate: DateTime.now().add(const Duration(seconds: 2)),
        );
      }
    }
  }

  // --- 2. نافذة التعديل أو الإضافة المرنة للعين (BottomSheet) ---
  void _showCageDialog(CageModel? cage) {
    final numController = TextEditingController(text: cage?.cageNumber ?? '');
    final pairController = TextEditingController(text: cage?.pairDetails ?? '');
    String currentStatus = cage?.status ?? 'مستقر';
    DateTime? selectedDate = cage?.eggLayingDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(cage == null ? 'إضافة عين جديدة' : 'تعديل بيانات العين', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextField(controller: numController, decoration: const InputDecoration(labelText: 'رقم العين')),
              TextField(controller: pairController, decoration: const InputDecoration(labelText: 'تفاصيل الزوج')),
              DropdownButton<String>(
                value: currentStatus,
                isExpanded: true,
                items: ['مستقر', 'تحته بيض', 'فقس حديث'].map((String value) {
                  return DropdownMenuItem<String>(value: value, child: Text(value));
                }).toList(),
                onChanged: (val) => setModalState(() => currentStatus = val!),
              ),
              ListTile(
                title: Text(selectedDate == null ? 'تحديد تاريخ وضع البيض' : 'تاريخ البيض: ${selectedDate.toString().split(' ')[0]}'),
                trailing: const Icon(Icons.calendar_month),
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2025),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setModalState(() => selectedDate = picked);
                },
              ),
              ElevatedButton(
                onPressed: () async {
                  final id = cage?.id ?? _dbRef.child('cages').push().key!;
                  final newCage = CageModel(
                    id: id,
                    cageNumber: numController.text,
                    pairDetails: pairController.text,
                    status: currentStatus,
                    eggLayingDate: selectedDate,
                    weights: cage?.weights,
                  );

                  // حفظ أو تحديث البيانات دون حذف كلي للفرع
                  await _dbRef.child('cages/$id').update(newCage.toMap());

                  // جدولة التنبيهات تلقائياً في حال وجود تاريخ وضع البيض
                  if (selectedDate != null) {
                    NotificationHelper.scheduleNotification(
                      id: id.hashCode + 1,
                      title: '🔍 فحص بيض العين رقم ${newCage.cageNumber}',
                      body: 'حان ميعاد فحص تخصيب البيض للزوج (${newCage.pairDetails})',
                      scheduledDate: newCage.expectedCheckDate!,
                    );
                    NotificationHelper.scheduleNotification(
                      id: id.hashCode + 2,
                      title: '🐣 ميعاد فقس العين رقم ${newCage.cageNumber}',
                      body: 'تاريخ الفقس المتوقع لإنتاج اللاحم الفرنسي في هذه العين',
                      scheduledDate: newCage.expectedHatchDate!,
                    );
                    NotificationHelper.scheduleNotification(
                      id: id.hashCode + 3,
                      title: '⚖️ وزن فروخ العين رقم ${newCage.cageNumber}',
                      body: 'حان ميعاد أخذ الأوزان الدورية للفروخ لمتابعة التحويل الغذائي',
                      scheduledDate: newCage.nextWeightDate!,
                    );
                  }
                  Navigator.pop(context);
                },
                child: const Text('حفظ البيانات'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // --- 3. نافذة تسجيل الوزن الدوري للفروخ ---
  void _showWeightDialog(CageModel cage) {
    final weightController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('تسجيل وزن جديد - عين ${cage.cageNumber}'),
        content: TextField(
          controller: weightController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'الوزن بالجرام (g)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              if (weightController.text.isNotEmpty) {
                String todayStr = DateTime.now().toString().split(' ')[0];
                Map<String, dynamic> updatedWeights = Map<String, dynamic>.from(cage.weights ?? {});
                updatedWeights[todayStr] = int.parse(weightController.text);

                await _dbRef.child('cages/${cage.id}/weights').update(updatedWeights);
                Navigator.pop(context);
              }
            },
            child: const Text('حفظ الوزن'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة مزرعة الحمام اللاحم'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.grid_view), text: 'العيون والإنتاج'),
              Tab(icon: Icon(Icons.assignment_turned_in), text: 'مهام العامل اليومية'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // تبويب العيون
            StreamBuilder(
              stream: _dbRef.child('cages').onValue,
              builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
                if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                  return const Center(child: Text('لا توجد عيون مسجلة حالياً'));
                }
                Map<dynamic, dynamic> values = snapshot.data!.snapshot.value as Map;
                List<CageModel> cages = [];
                values.forEach((key, value) {
                  cages.add(CageModel.fromMap(key, Map<dynamic, dynamic>.from(value)));
                });

                return ListView.builder(
                  itemCount: cages.length,
                  itemBuilder: (context, index) {
                    final cage = cages[index];
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        title: Text('عين رقم: ${cage.cageNumber} (${cage.pairDetails})'),
                        subtitle: Text('الحالة: ${cage.status}\nتاريخ البيض: ${cage.eggLayingDate?.toString().split(' ')[0] ?? "لا يوجد"}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.scale, color: Colors.blue), onPressed: () => _showWeightDialog(cage)),
                            IconButton(icon: const Icon(Icons.edit, color: Colors.orange), onPressed: () => _showCageDialog(cage)),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _dbRef.child('cages/${cage.id}').remove()),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            
            // تبويب المهام اليومية للعامل
            StreamBuilder(
              stream: _dbRef.child('daily_tasks').onValue,
              builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
                if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                  return const Center(child: Text('لا توجد مهام يومية مجدولة للعامل'));
                }
                Map<dynamic, dynamic> values = snapshot.data!.snapshot.value as Map;
                List<TaskModel> tasks = [];
                values.forEach((key, value) {
                  tasks.add(TaskModel.fromMap(key, Map<dynamic, dynamic>.from(value)));
                });

                return ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return CheckboxListTile(
                      title: Text(task.taskName),
                      subtitle: Text('موعد التنبيه: ${task.scheduledTime}'),
                      value: task.isCompleted,
                      onChanged: (bool? val) async {
                        await _dbRef.child('daily_tasks/${task.id}').update({'isCompleted': val});
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showCageDialog(null),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}