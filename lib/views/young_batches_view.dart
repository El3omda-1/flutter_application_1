import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/pigeon_pair_model.dart';

class YouthLoftView extends StatefulWidget {
  const YouthLoftView({super.key});

  @override
  State<YouthLoftView> createState() => _YouthLoftViewState();
}

class _YouthLoftViewState extends State<YouthLoftView> {
  final DatabaseService _db = DatabaseService();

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
                'لا توجد طيور في عنبر الشبابات حالياً.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          // تصفية الطيور التي تكون في حالة تحت التجهيز أو تنتمي لعنبر الشبابات
          final youthPairs = snapshot.data!.where((pair) {
            return pair.status == 'تحت التجهيز' || pair.loftId.contains('شبابات');
          }).toList();

          if (youthPairs.isEmpty) {
            return const Center(
              child: Text(
                'لا توجد بيانات مطابقة في عنبر الشبابات.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView.builder(
            itemCount: youthPairs.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final pair = youthPairs[index];
              
              // حساب افتراضي أو مخصص بناءً على حقل الملاحظات أو البنية التحتية
              int malesCount = pair.notes.contains('ذكور:') ? _extractCount(pair.notes, 'ذكور:') : 1;
              int femalesCount = pair.notes.contains('إناث:') ? _extractCount(pair.notes, 'إناث:') : 1;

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
                              const Icon(Icons.star_outline, color: Colors.orangeAccent, size: 20),
                              const SizedBox(width: 6),
                              Text(
                                '${pair.loftId} - عين #${pair.cageNumber}', 
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.orange.withOpacity(0.5), width: 1),
                            ),
                            child: const Text(
                              'تحت التجهيز',
                              style: TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 16, color: Colors.white10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('السلالة: ${pair.breed}', style: const TextStyle(fontSize: 13, color: Colors.white70)),
                          Text(
                            'تاريخ النقل: ${pair.pairDate.toIso8601String().split('T')[0]}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      
                      // الفرز حسب الجنس (ذكور وإناث) داخل الكارت
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                              decoration: BoxDecoration(color: Colors.blue.withOpacity(0.08), borderRadius: BorderRadius.circular(6)),
                              child: Row(
                                children: [
                                  const Icon(Icons.male, color: Colors.blue, size: 18),
                                  const SizedBox(width: 4),
                                  Text('الذكور: $malesCount', style: const TextStyle(color: Colors.white, fontSize: 13)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                              decoration: BoxDecoration(color: Colors.pink.withOpacity(0.08), borderRadius: BorderRadius.circular(6)),
                              child: Row(
                                children: [
                                  const Icon(Icons.female, color: Colors.pink, size: 18),
                                  const SizedBox(width: 4),
                                  Text('الإناث: $femalesCount', style: const TextStyle(color: Colors.white, fontSize: 13)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      if (pair.notes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'ملاحظات التشغيل: ${pair.notes}', 
                          style: TextStyle(color: Colors.grey[400], fontSize: 12, fontStyle: FontStyle.italic),
                        ),
                      ],
                      const Divider(height: 12, color: Colors.white10),
                      
                      // إضافة صف التحكم الخاص بزري التعديل والحذف
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_note, color: Color(0xFFD4AF37), size: 24),
                            onPressed: () => _showYouthFormDialog(context, existingPair: pair),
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
                                  content: const Text('هل أنت متأكد من رغبتك في حذف سجل هذه العين من عنبر الشبابات؟', textAlign: TextAlign.right, style: TextStyle(color: Colors.white70, fontSize: 14)),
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
    );
  }

  int _extractCount(String text, String key) {
    try {
      final regExp = RegExp('$key\\s*(\\d+)');
      final match = regExp.firstMatch(text);
      if (match != null) {
        return int.parse(match.group(1)!);
      }
    } catch (_) {}
    return 1;
  }

  void _showYouthFormDialog(BuildContext context, {required PigeonPair existingPair}) {
    final formKey = GlobalKey<FormState>();
    final loftController = TextEditingController(text: existingPair.loftId);
    final cageController = TextEditingController(text: existingPair.cageNumber.toString());
    final breedController = TextEditingController(text: existingPair.breed);
    final notesController = TextEditingController(text: existingPair.notes);
    
    int males = _extractCount(existingPair.notes, 'ذكور:');
    int females = _extractCount(existingPair.notes, 'إناث:');

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF242B35),
          title: const Text('تعديل بيانات الشبابات', textAlign: TextAlign.right, style: TextStyle(color: Colors.white, fontSize: 16)),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: loftController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'العنبر / السلاكة'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: cageController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'رقم العين'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Text('ذكور: ', style: TextStyle(color: Colors.white)),
                            IconButton(
                              icon: const Icon(Icons.remove, color: Colors.red),
                              onPressed: () => setDialogState(() {if (males > 0) males--;}),
                            ),
                            Text('$males', style: const TextStyle(color: Colors.white)),
                            IconButton(
                              icon: const Icon(Icons.add, color: Colors.green),
                              onPressed: () => setDialogState(() => males++),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            const Text('إناث: ', style: TextStyle(color: Colors.white)),
                            IconButton(
                              icon: const Icon(Icons.remove, color: Colors.red),
                              onPressed: () => setDialogState(() {if (females > 0) females--;}),
                            ),
                            Text('$females', style: const TextStyle(color: Colors.white)),
                            IconButton(
                              icon: const Icon(Icons.add, color: Colors.green),
                              onPressed: () => setDialogState(() => females++),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'ملاحظات إضافية'),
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
                final updatedNotes = 'ذكور: $males | إناث: $females | ${notesController.text.replaceAll(RegExp(r'ذكور:\s*\d+\s*\|\s*إناث:\s*\d+\s*\|'), '').trim()}';
                
                final updatedPair = PigeonPair(
                  id: existingPair.id,
                  loftId: loftController.text.trim(),
                  cageNumber: int.parse(cageController.text.trim()),
                  breed: breedController.text.trim(),
                  status: 'تحت التجهيز',
                  squabsCount: existingPair.squabsCount,
                  pairDate: existingPair.pairDate,
                  notes: updatedNotes,
                );

                await _db.updatePigeonPair(updatedPair);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('تحديث الكارت', style: TextStyle(color: Color(0xFF1A1F26))),
            ),
          ],
        ),
      ),
    );
  }
}