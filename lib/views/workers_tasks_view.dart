import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/farm_models.dart';
import '../notification_helper.dart';

class WorkersTasksView extends StatefulWidget {
  const WorkersTasksView({super.key});

  @override
  State<WorkersTasksView> createState() => _WorkersTasksViewState();
}

class _WorkersTasksViewState extends State<WorkersTasksView> {
  final DatabaseService _db = DatabaseService();

  @override
  void initState() {
    super.initState();
    _db.checkAndResetDailyTasks();
  }

  void _showTaskDialog({TaskModel? existingTask}) {
    final taskNameController = TextEditingController(text: existingTask?.taskName ?? '');
    TimeOfDay selectedTime = TimeOfDay.now();

    if (existingTask != null) {
      final parts = existingTask.scheduledTime.split(':');
      if (parts.length == 2) {
        selectedTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      }
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF242B35),
          title: Text(
            existingTask == null ? 'إسناد مهمة جديدة للعامل' : 'تعديل المهمة المجدولة',
            textAlign: TextAlign.right,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: taskNameController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'وصف المهمة (مثال: تعليف اللاحم الفرنسي)',
                  labelStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.assignment, color: Color(0xFFD4AF37)),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'موعد التنبيه الحرج: ${selectedTime.format(context)}',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                trailing: const Icon(Icons.access_time, color: Color(0xFFD4AF37)),
                onTap: () async {
                  final TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: selectedTime,
                  );
                  if (picked != null) {
                    setDialogState(() => selectedTime = picked);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37)),
              onPressed: () async {
                if (taskNameController.text.trim().isNotEmpty) {
                  final String timeString = '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
                  final String generatedId = existingTask?.id ?? DateTime.now().millisecondsSinceEpoch.toString();

                  final task = TaskModel(
                    id: generatedId,
                    taskName: taskNameController.text.trim(),
                    scheduledTime: timeString,
                    isCompleted: existingTask?.isCompleted ?? false,
                  );

                  if (existingTask == null) {
                    await _db.addDailyTask(task);
                  } else {
                    await _db.updateDailyTask(task);
                  }

                  final now = DateTime.now();
                  final scheduleDateTime = DateTime(now.year, now.month, now.day, selectedTime.hour, selectedTime.minute);
                  
                  NotificationHelper.scheduleNotification(
                    id: generatedId.hashCode,
                    title: '⏰ مهمة عمل عاجلة',
                    body: 'تذكير للعامل: حان ميعاد تنفيذ مهمة [${task.taskName}] الآن.',
                    scheduledDate: scheduleDateTime.isBefore(DateTime.now()) 
                        ? scheduleDateTime.add(const Duration(days: 1)) 
                        : scheduleDateTime,
                  );

                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: Text(
                existingTask == null ? 'إسناد الآن' : 'تحديث وتعديل',
                style: const TextStyle(color: Color(0xFF1A1F26)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1F26),
      body: StreamBuilder<List<TaskModel>>(
        stream: _db.getDailyTasks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('لا توجد مهام يومية مجدولة حالياً.', style: TextStyle(color: Colors.white70)),
            );
          }

          final tasks = snapshot.data!;

          return ListView.builder(
            itemCount: tasks.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final task = tasks[index];
              return Card(
                color: const Color(0xFF242B35),
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            task.taskName,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                              decorationColor: Colors.red,
                            ),
                          ),
                          subtitle: Text(
                            'توقيت المرور الحرج: ${task.scheduledTime}',
                            style: TextStyle(color: Colors.grey[400], fontSize: 12),
                          ),
                          activeColor: const Color(0xFFD4AF37),
                          checkColor: const Color(0xFF1A1F26),
                          value: task.isCompleted,
                          onChanged: (bool? val) async {
                            if (val != null && task.id.isNotEmpty) {
                              await _db.updateTaskStatus(task.id, val);
                            }
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_note, color: Color(0xFFD4AF37), size: 24),
                        onPressed: () => _showTaskDialog(existingTask: task),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                        onPressed: () async => await _db.deleteDailyTask(task.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskDialog(),
        backgroundColor: const Color(0xFFD4AF37),
        child: const Icon(Icons.playlist_add, color: Color(0xFF1A1F26)),
      ),
    );
  }
}