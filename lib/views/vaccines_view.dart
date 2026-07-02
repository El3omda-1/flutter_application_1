import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/vaccine_model.dart';

class VaccinesView extends StatefulWidget {
  const VaccinesView({super.key});

  @override
  State<VaccinesView> createState() => _VaccinesViewState();
}

class _VaccinesViewState extends State<VaccinesView> {
  final DatabaseService _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _loftController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String _selectedType = 'بيطري';
  DateTime _selectedDueDate = DateTime.now();
  bool _isBoosterRequired = false;
  int _boosterAfterDays = 14;
  bool _dialogIsCompleted = false;

  void _showVaccineFormDialog({VaccineSchedule? existingItem}) {
    // تجهيز الحقول بالبيانات القديمة في حال التعديل أو تصفيرها في حال الإضافة الجديدة
    if (existingItem != null) {
      _titleController.text = existingItem.title;
      _loftController.text = existingItem.targetLoft;
      _notesController.text = existingItem.notes;
      _selectedType = existingItem.type;
      _selectedDueDate = existingItem.dueDate;
      _isBoosterRequired = existingItem.isBoosterRequired;
      _dialogIsCompleted = existingItem.isCompleted;
      if (existingItem.nextBoosterDate != null) {
        _boosterAfterDays = existingItem.nextBoosterDate!.difference(existingItem.dueDate).inDays;
      } else {
        _boosterAfterDays = 14;
      }
    } else {
      _titleController.clear();
      _loftController.clear();
      _notesController.clear();
      _selectedType = 'بيطري';
      _selectedDueDate = DateTime.now();
      _isBoosterRequired = false;
      _boosterAfterDays = 14;
      _dialogIsCompleted = false;
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF242B35),
              title: Text(
                existingItem == null ? 'إضافة جدول تحصين أو وقاية دواء' : 'تعديل بيانات التحصين المجدول',
                textAlign: TextAlign.right,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: _titleController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'اسم التحصين (مثال: باراميكسو، السالمونيلا)',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                        validator: (val) => val!.isEmpty ? 'أدخل اسم التحصين' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _loftController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'العنبر المستهدف (مثال: عنبر أ)',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                        validator: (val) => val!.isEmpty ? 'حدد العنبر المستهدف' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedType,
                        dropdownColor: const Color(0xFF242B35),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'نوع الجرعة'),
                        items: ['بيطري', 'عشبي'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (val) => setDialogState(() => _selectedType = val!),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'تاريخ الإعطاء المستهدف: ${_selectedDueDate.toIso8601String().split('T')[0]}',
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        trailing: const Icon(Icons.calendar_month, color: Color(0xFFD4AF37)),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDueDate,
                            firstDate: DateTime.now().subtract(const Duration(days: 90)),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) setDialogState(() => _selectedDueDate = picked);
                        },
                      ),
                      const Divider(color: Colors.white10),
                      // مفتاح تحويل ذكي لتحديد حالة إعطاء الجرعة يدوياً من داخل التعديل
                      SwitchListTile(
                        title: const Text('تم إعطاء هذه الجرعة بالفعل؟', style: TextStyle(color: Colors.white, fontSize: 13)),
                        value: _dialogIsCompleted,
                        activeThumbColor: const Color(0xFFD4AF37),
                        contentPadding: EdgeInsets.zero,
                        onChanged: (val) => setDialogState(() => _dialogIsCompleted = val),
                      ),
                      const Divider(color: Colors.white10),
                      CheckboxListTile(
                        title: const Text('يتطلب جرعة تنشيطية لاحقاً؟', style: TextStyle(color: Colors.white, fontSize: 13)),
                        value: _isBoosterRequired,
                        activeColor: const Color(0xFFD4AF37),
                        contentPadding: EdgeInsets.zero,
                        onChanged: (val) => setDialogState(() => _isBoosterRequired = val ?? false),
                      ),
                      if (_isBoosterRequired)
                        TextFormField(
                          initialValue: _boosterAfterDays.toString(),
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'تنشيط بعد كم يوم؟ (مثال: 14)',
                            labelStyle: TextStyle(color: Colors.grey),
                          ),
                          onChanged: (val) => _boosterAfterDays = int.tryParse(val) ?? 14,
                        ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'ملاحظات الجرعة وطريقة الإعطاء',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.grey))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37)),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      DateTime? boosterDate;
                      if (_isBoosterRequired) {
                        boosterDate = _selectedDueDate.add(Duration(days: _boosterAfterDays));
                      }

                      // الحفاظ على الـ ID القديم عند التعديل لعدم تكرار السجل
                      final String generatedId = existingItem?.id ?? DateTime.now().millisecondsSinceEpoch.toString();

                      final schedule = VaccineSchedule(
                        id: generatedId,
                        title: _titleController.text.trim(),
                        type: _selectedType,
                        dueDate: _selectedDueDate,
                        targetLoft: _loftController.text.trim(),
                        notes: _notesController.text.trim(),
                        isCompleted: _dialogIsCompleted,
                        vaccinationDate: _selectedDueDate,
                        isBoosterRequired: _isBoosterRequired,
                        nextBoosterDate: boosterDate,
                      );

                      if (existingItem == null) {
                        await _db.addVaccineSchedule(schedule);
                      } else {
                        await _db.updateVaccineSchedule(schedule);
                      }

                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  child: Text(existingItem == null ? 'جدولة التحصين' : 'تحديث البيانات', style: const TextStyle(color: Color(0xFF1A1F26))),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1F26),
      body: StreamBuilder<List<VaccineSchedule>>(
        stream: _db.getVaccineSchedules(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا توجد جداول تحصينات مسجلة.', style: TextStyle(color: Colors.white70)));
          }

          final schedules = snapshot.data!;

          return ListView.builder(
            itemCount: schedules.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final item = schedules[index];
              final isOrganic = item.type == 'عشبي';
              
              // حساب وقت استحقاق العداد التنازلي الحرج
              final targetDate = item.isCompleted && item.isBoosterRequired && item.nextBoosterDate != null
                  ? item.nextBoosterDate!
                  : item.dueDate;
              final daysLeft = targetDate.difference(DateTime.now()).inDays;
              String countdownText = daysLeft > 0 ? 'متبقي: $daysLeft يوم' : (daysLeft == 0 ? 'اليوم المستهدف!' : 'متأخر!');

              return Card(
                color: const Color(0xFF242B35),
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isOrganic ? Colors.green[800]!.withValues(alpha: 0.2) : Colors.red[800]!.withValues(alpha: 0.2),
                      child: Icon(isOrganic ? Icons.eco : Icons.biotech, color: isOrganic ? Colors.green : Colors.redAccent),
                    ),
                    title: Text(
                      item.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        decoration: item.isCompleted && !item.isBoosterRequired ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('المستهدف: ${item.targetLoft} | النوع: ${item.type}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        if (item.isBoosterRequired && item.nextBoosterDate != null)
                          Text(
                            'موعد التنشيط المتوقع: ${item.nextBoosterDate!.toIso8601String().split('T')[0]}',
                            style: const TextStyle(color: Colors.orangeAccent, fontSize: 11, fontWeight: FontWeight.w500),
                          ),
                        if (item.notes.isNotEmpty)
                          Text(item.notes, style: TextStyle(color: Colors.grey[400], fontSize: 11, fontStyle: FontStyle.italic)),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: daysLeft >= 0 ? Colors.blueGrey.withValues(alpha: 0.2) : Colors.red.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(countdownText, style: TextStyle(color: daysLeft >= 0 ? Colors.cyan : Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(height: 4),
                            // أيقونة التعديل الكامل المباشر
                            GestureDetector(
                              onTap: () => _showVaccineFormDialog(existingItem: item),
                              child: const Icon(Icons.edit_note, color: Color(0xFFD4AF37), size: 24),
                            ),
                          ],
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          icon: Icon(
                            item.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                            color: item.isCompleted ? const Color(0xFFD4AF37) : Colors.grey,
                            size: 24,
                          ),
                          onPressed: () async {
                            final updatedSchedule = VaccineSchedule(
                              id: item.id,
                              title: item.title,
                              type: item.type,
                              dueDate: item.dueDate,
                              targetLoft: item.targetLoft,
                              notes: item.notes,
                              isCompleted: !item.isCompleted,
                              vaccinationDate: item.vaccinationDate ?? item.dueDate,
                              isBoosterRequired: item.isBoosterRequired,
                              nextBoosterDate: item.nextBoosterDate,
                            );
                            await _db.updateVaccineSchedule(updatedSchedule);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showVaccineFormDialog(),
        backgroundColor: const Color(0xFFD4AF37),
        child: const Icon(Icons.add_moderator, color: Color(0xFF1A1F26)),
      ),
    );
  }
}

extension VaccineDatabaseServiceExtension on DatabaseService {
  Future<void> addVaccineSchedule(VaccineSchedule schedule) async {
    // Placeholder implementation. Replace with real database insert/update logic.
    return;
  }

  Future<void> updateVaccineSchedule(VaccineSchedule schedule) async {
    await addVaccineSchedule(schedule);
  }
}