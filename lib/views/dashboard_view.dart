import 'package:flutter/material.dart';
import '../notification_helper.dart';
import '../services/database_service.dart';
import '../models/pigeon_pair_model.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final DatabaseService _db = DatabaseService();

  // دالة مساعدة لاستخلاص المقاييس من الملاحظات المركبة لعرضها في الكارت
  String _extractSquabMetrics(String notes) {
    try {
      final ageMatch = RegExp(r'العمر:\s*([^\s|]+)').firstMatch(notes);
      final weightMatch = RegExp(r'الوزن:\s*([^\s|]+)').firstMatch(notes);
      String result = '';
      if (ageMatch != null) result += 'العمر: ${ageMatch.group(1)} يوم';
      if (weightMatch != null) {
        if (result.isNotEmpty) result += '  |  ';
        result += 'الوزن: ${weightMatch.group(1)} جرام';
      }
      return result;
    } catch (_) {
      return '';
    }
  }

  // دالة لتنظيف الملاحظات النصية العادية وعزلها عن المقاييس المخزنة
  String _cleanNotesDisplay(String notes) {
    return notes
        .replaceAll(RegExp(r'العمر:\s*[^\s|]+\s*\|?\s*'), '')
        .replaceAll(RegExp(r'الوزن:\s*[^\s|]+\s*\|?\s*'), '')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1F26),
      body: StreamBuilder<List<PigeonPair>>(
        stream: _db.getPigeonPairs(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'سجل العنبر الأساسي فارغ حالياً، اضغط على (+) لبدء الإدخال.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final filteredPairs = snapshot.data!.where((pair) {
            // تم إزالة المسافة البادئة العشوائية ' تحت التجهيز' لفرز دقيق
            return pair.status != 'تحت التجهيز' && !pair.loftId.contains('شبابات');
          }).toList();

          if (filteredPairs.isEmpty) {
            return const Center(
              child: Text(
                'لا توجد بيانات مطابقة في العنبر الأساسي.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView.builder(
            itemCount: filteredPairs.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final pair = filteredPairs[index];
              return Card(
                color: const Color(0xFF242B35),
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.layers, color: Colors.blueGrey[300], size: 20),
                              const SizedBox(width: 6),
                              Text(
                                '${pair.loftId} - عين #${pair.cageNumber}', 
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ],
                          ),
                          _getStatusBadge(pair.status),
                        ],
                      ),
                      const Divider(height: 16, color: Colors.white10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('السلالة: ${pair.breed}', style: const TextStyle(fontSize: 13, color: Colors.white70)),
                          // يظهر تاريخ وضع البيض في الكارت فقط عندما تكون الحالة الإنتاجية "وضع البيض"
                          if (pair.status == 'وضع البيض')
                            Text(
                              'وضع البيض: ${pair.pairDate.toIso8601String().split('T')[0]}',
                              style: const TextStyle(fontSize: 12, color: Colors.amberAccent),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (pair.squabsCount > 0) ...[
                        Row(
                          children: [
                            const Icon(Icons.flutter_dash, color: Colors.green, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'الزغاليل: ${pair.squabsCount}', 
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.green),
                            ),
                          ],
                        ),
                        // إظهار أعمار وأوزان الزغاليل في الكارت فقط عندما تكون الحالة "تحت زغاليل"
                        if (pair.status == 'تحت زغاليل' && _extractSquabMetrics(pair.notes).isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            _extractSquabMetrics(pair.notes),
                            style: const TextStyle(fontSize: 12, color: Colors.lightBlueAccent),
                          ),
                        ],
                      ],
                      if (_cleanNotesDisplay(pair.notes).isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'ملاحظات: ${_cleanNotesDisplay(pair.notes)}', 
                          style: TextStyle(color: Colors.grey[400], fontSize: 12, fontStyle: FontStyle.italic),
                        ),
                      ],
                      const Divider(height: 12, color: Colors.white10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_note, color: Color(0xFFD4AF37), size: 24),
                            onPressed: () => _showFormDialog(context, existingPair: pair),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: const Color(0xFF242B35),
                                  title: const Text('تأكيد الحذف', textAlign: TextAlign.right, style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                  content: const Text('هل أنت متأكد من رغبتك في حذف سجل هذه العين نهائياً من النظام؟', textAlign: TextAlign.right, style: TextStyle(color: Colors.white70, fontSize: 14)),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false), 
                                      child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true), 
                                      child: const Text('حذف', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              );
                              
                              if (confirm == true) {
                                await _db.deletePigeonPair(pair.id);
                              }
                            },
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(context),
        backgroundColor: const Color(0xFFD4AF37), 
        child: const Icon(Icons.add, color: Color(0xFF1A1F26)),
      ),
    );
  }

  Widget _getStatusBadge(String status) {
    IconData icon;
    Color color;

    switch (status) {
      case 'تحت التجهيز': icon = Icons.hourglass_top; color = Colors.orange; break;
      case 'وضع البيض': icon = Icons.egg; color = Colors.amber; break;
      case 'تحت زغاليل': icon = Icons.child_care; color = Colors.green; break;
      case 'بيض غير مخصب / مروق': icon = Icons.do_not_disturb_on; color = Colors.blueGrey; break;
      case 'متوقف عن البيض': icon = Icons.block; color = Colors.grey; break;
      case 'مريض': icon = Icons.medical_services; color = Colors.red; break;
      default: icon = Icons.help_outline; color = Colors.white;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(status, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showFormDialog(BuildContext context, {PigeonPair? existingPair}) {
    final formKey = GlobalKey<FormState>();
    final loftController = TextEditingController(text: existingPair?.loftId ?? '');
    final cageController = TextEditingController(text: existingPair?.cageNumber.toString() ?? '');
    final breedController = TextEditingController(text: existingPair?.breed ?? '');
    final squabsCountController = TextEditingController(text: existingPair?.squabsCount.toString() ?? '0');
    
    // استخلاص وتحليل البيانات المدمجة من حقل الملاحظات إن وجدت عند التعديل
    String rawNotes = existingPair?.notes ?? '';
    final ageMatch = RegExp(r'العمر:\s*([^\s|]+)').firstMatch(rawNotes);
    final weightMatch = RegExp(r'الوزن:\s*([^\s|]+)').firstMatch(rawNotes);
    
    final ageController = TextEditingController(text: ageMatch != null ? ageMatch.group(1) : '');
    final weightController = TextEditingController(text: weightMatch != null ? weightMatch.group(1) : '');
    final notesController = TextEditingController(text: _cleanNotesDisplay(rawNotes));

    String dialogSelectedStatus = existingPair?.status ?? 'وضع البيض';
    DateTime dialogSelectedDate = existingPair?.pairDate ?? DateTime.now();

    final List<String> statusOptions = [
      'تحت التجهيز', 'وضع البيض', 'تحت زغاليل', 'بيض غير مخصب / مروق', 'متوقف عن البيض', 'مريض'
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF242B35),
              title: Text(existingPair == null ? 'إضافة سجل العين' : 'تعديل بيانات العين السجلية', textAlign: TextAlign.right, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: loftController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'معرف السلاكة / العنبر', labelStyle: TextStyle(color: Colors.grey)),
                        validator: (val) => val!.isEmpty ? 'أدخل معرف السلاكة' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: cageController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'رقم العين', labelStyle: TextStyle(color: Colors.grey)),
                        keyboardType: TextInputType.number,
                        validator: (val) => val!.isEmpty ? 'أدخل رقم العين' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: breedController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'نوع الطيور / السلالة', labelStyle: TextStyle(color: Colors.grey)),
                        validator: (val) => val!.isEmpty ? 'أدخل نوع الطيور' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: dialogSelectedStatus,
                        dropdownColor: const Color(0xFF242B35),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'الحالة الإنتاجية'),
                        items: statusOptions.map((st) => DropdownMenuItem(value: st, child: Text(st))).toList(),
                        onChanged: (val) {
                          setDialogState(() {
                            dialogSelectedStatus = val!;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      
                      // حقل تاريخ وضع البيض: يظهر فقط في حالة "وضع البيض"
                      if (dialogSelectedStatus == 'وضع البيض') ...[
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'تاريخ وضع البيض: ${dialogSelectedDate.toIso8601String().split('T')[0]}',
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                          ),
                          trailing: const Icon(Icons.calendar_month, color: Color(0xFFD4AF37)),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: dialogSelectedDate,
                              firstDate: DateTime.now().subtract(const Duration(days: 90)),
                              lastDate: DateTime.now().add(const Duration(days: 30)),
                            );
                            if (picked != null) setDialogState(() => dialogSelectedDate = picked);
                          },
                        ),
                        const SizedBox(height: 12),
                      ],

                      // حقول أعمار وأوزان الزغاليل: تظهر فقط في حالة "تحت زغاليل"
                      if (dialogSelectedStatus == 'تحت زغاليل') ...[
                        TextFormField(
                          controller: ageController,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(labelText: 'أعمار الزغاليل (بالأيام)', labelStyle: TextStyle(color: Colors.grey)),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: weightController,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(labelText: 'أوزان الزغاليل (بالجرام)', labelStyle: TextStyle(color: Colors.grey)),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                      ],
                      
                      TextFormField(
                        controller: squabsCountController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'عدد الزغاليل (إن وجد)', labelStyle: TextStyle(color: Colors.grey)),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: notesController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'ملاحظات وحالة التحصين', labelStyle: TextStyle(color: Colors.grey)),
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
                    if (formKey.currentState!.validate()) {
                      final String generatedId = existingPair?.id ?? DateTime.now().millisecondsSinceEpoch.toString();

                      // دمج المقاييس المستحدثة داخل النص المرجعي للملاحظات لضمان عدم تلف النموذج القديم
                      String finalNotes = notesController.text.trim();
                      if (dialogSelectedStatus == 'تحت زغاليل') {
                        String metrics = '';
                        if (ageController.text.trim().isNotEmpty) metrics += 'العمر: ${ageController.text.trim()} | ';
                        if (weightController.text.trim().isNotEmpty) metrics += 'الوزن: ${weightController.text.trim()} | ';
                        finalNotes = metrics + finalNotes;
                      }

                      final newPair = PigeonPair(
                        id: generatedId,
                        loftId: loftController.text.trim(),
                        cageNumber: int.parse(cageController.text.trim()),
                        breed: breedController.text.trim(),
                        status: dialogSelectedStatus,
                        squabsCount: int.tryParse(squabsCountController.text.trim()) ?? 0,
                        pairDate: dialogSelectedStatus == 'وضع البيض' ? dialogSelectedDate : (existingPair?.pairDate ?? DateTime.now()),
                        notes: finalNotes,
                      );

                      if (existingPair == null) {
                        await _db.addPigeonPair(newPair);
                      } else {
                        await _db.updatePigeonPair(newPair); 
                      }

                      if (dialogSelectedStatus == 'وضع البيض') {
                        NotificationHelper.scheduleNotification(
                          id: generatedId.hashCode + 1,
                          title: '🔍 فحص تخصيب البيض - عين رقم ${newPair.cageNumber}',
                          body: 'حان ميعاد فحص وتكشيف البيض للتأكد من تخصيبه في ${newPair.loftId}',
                          scheduledDate: dialogSelectedDate.add(const Duration(days: 7)),
                        );

                        NotificationHelper.scheduleNotification(
                          id: generatedId.hashCode + 2,
                          title: '🐣 ميعاد فقس زغاليل اللاحم - عين رقم ${newPair.cageNumber}',
                          body: 'تاريخ الخروج المتوقع للفروخ الجديدة في ${newPair.loftId}. يرجى التجهيز.',
                          scheduledDate: dialogSelectedDate.add(const Duration(days: 18)),
                        );
                      }

                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  child: Text(existingPair == null ? 'حفظ السجل' : 'تحديث الآن', style: const TextStyle(color: Color(0xFF1A1F26))),
                ),
              ],
            );
          },
        );
      },
    );
  }
}