import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/feed_stock_model.dart';

class FeedStockView extends StatefulWidget {
  const FeedStockView({super.key});

  @override
  State<FeedStockView> createState() => _FeedStockViewState();
}

class _FeedStockViewState extends State<FeedStockView> {
  final DatabaseService _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _typeController = TextEditingController();
  final TextEditingController _totalWeightController = TextEditingController();
  final TextEditingController _dailyConsumptionController = TextEditingController();

  void _showAddStockDialog({FeedStock? existingStock}) {
    if (existingStock != null) {
      _typeController.text = existingStock.feedType;
      _totalWeightController.text = existingStock.totalWeightKg.toString();
      _dailyConsumptionController.text = existingStock.dailyConsumptionKg.toString();
    } else {
      _typeController.clear();
      _totalWeightController.clear();
      _dailyConsumptionController.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existingStock == null ? 'إضافة صنف علف جديد' : 'تعديل كميات المخزن', textAlign: TextAlign.right),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _typeController,
                  decoration: const InputDecoration(labelText: 'نوع العلف / التركيبة'),
                  enabled: existingStock == null,
                  validator: (val) => val!.isEmpty ? 'أدخل نوع العلف' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _totalWeightController,
                  decoration: const InputDecoration(labelText: 'الوزن الإجمالي بالمخزن (كجم)'),
                  keyboardType: TextInputType.number,
                  validator: (val) => val!.isEmpty ? 'أدخل الوزن الحالي' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dailyConsumptionController,
                  decoration: const InputDecoration(labelText: 'المعدل المستهلك يومياً (كجم)'),
                  keyboardType: TextInputType.number,
                  validator: (val) => val!.isEmpty ? 'أدخل معدل الاستهلاك' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final stock = FeedStock(
                    id: existingStock?.id ?? '',
                    feedType: _typeController.text.trim(),
                    totalWeightKg: double.parse(_totalWeightController.text.trim()),
                    dailyConsumptionKg: double.parse(_dailyConsumptionController.text.trim()),
                    lastUpdated: DateTime.now(),
                  );
                  await _db.updateFeedStock(stock);
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('حفظ التعديلات'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مخازن الأعلاف والاستهلاك اليومي')),
      body: StreamBuilder<List<FeedStock>>(
        stream: _db.getFeedStock(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('المخازن فارغة حالياً.'));
          }

          final stockList = snapshot.data!;

          return ListView.builder(
            itemCount: stockList.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final stock = stockList[index];
              // حساب عدد الأيام التقريبية المتبقية لنفاد المخزون
              final daysLeft = stock.dailyConsumptionKg > 0 ? (stock.totalWeightKg / stock.dailyConsumptionKg).floor() : 0;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: Colors.brown, child: Icon(Icons.grain, color: Colors.white)),
                  title: Text(stock.feedType, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('المخزون: ${stock.totalWeightKg} كجم | الاستهلاك: ${stock.dailyConsumptionKg} كجم/يوم\nيكفي تقريباً: $daysLeft يوم'),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: Colors.brown),
                    onPressed: () => _showAddStockDialog(existingStock: stock),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddStockDialog(),
        backgroundColor: Colors.brown[700],
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}