// tasks_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:pro_todolist_app/providers/settings_provider.dart';
import 'package:pro_todolist_app/models/category_model.dart';
import 'package:pro_todolist_app/models/task_model.dart';
import 'package:pro_todolist_app/services/firestore_service.dart';
import 'package:pro_todolist_app/screens/widgets/task_card.dart'; 
// 🌟 استيراد ملف التعديل المستقل الذي قمنا بإنشائه
import 'package:pro_todolist_app/screens/widgets/edit_task_bottom_sheet.dart'; 

class TasksScreen extends StatefulWidget {
  final CategoryModel category;

  const TasksScreen({super.key, required this.category});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  // 🌟 استدعاء نافذة التعديل من الملف المستقل
  void _showEditTaskSheet(BuildContext context, TaskModel task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return EditTaskBottomSheet( // 👈 استدعاء الكلاس من الملف الجديد
          task: task,
          categoryId: widget.category.id,
          firestoreService: _firestoreService,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final isArabic = settings.isArabic;
    final isDarkMode = settings.isDarkMode;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.category.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: widget.category.color,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<List<TaskModel>>(
        stream: _firestoreService.getTasks(widget.category.id),
        builder: (context, snapshot) {
          
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: widget.category.color));
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                isArabic ? 'حدث خطأ في جلب المهام' : 'Error fetching tasks',
                style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)
              )
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.task_alt, size: 80, color: isDarkMode ? Colors.white24 : Colors.grey.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text(
                    isArabic ? 'لا توجد مهام هنا بعد' : 'No tasks here yet',
                    style: TextStyle(fontSize: 18, color: isDarkMode ? Colors.white54 : Colors.grey),
                  ),
                ],
              ),
            );
          }

          final tasks = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];

              return Dismissible(
                key: Key(task.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(16)),
                  alignment: isArabic ? Alignment.centerLeft : Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete_sweep, color: Colors.white, size: 30),
                ),
                confirmDismiss: (direction) async {
                  bool isDeleted = false;
                  await AwesomeDialog(
                    context: context,
                    dialogType: DialogType.warning,
                    animType: AnimType.bottomSlide,
                    dialogBackgroundColor: Theme.of(context).cardColor, 
                    titleTextStyle: TextStyle(color: isDarkMode ? Colors.white : Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
                    descTextStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87),
                    title: isArabic ? 'تأكيد الحذف' : 'Confirm Delete',
                    desc: isArabic ? 'هل أنت متأكد أنك تريد حذف "${task.title}" نهائياً؟' : 'Are you sure you want to permanently delete "${task.title}"?',
                    btnCancelText: isArabic ? 'إلغاء' : 'Cancel',
                    btnOkText: isArabic ? 'حذف' : 'Delete',
                    btnOkColor: Colors.redAccent,
                    btnCancelOnPress: () {},
                    btnOkOnPress: () { isDeleted = true; },
                  ).show();
                  return isDeleted;
                },
                onDismissed: (direction) async {
                  await _firestoreService.deleteTask(widget.category.id, task);
                },
                child: TaskCard(
                  task: task,
                  onChanged: (bool? newValue) async {
                    if (newValue != null) {
                      await _firestoreService.updateTaskStatus(widget.category.id, task.id, newValue);
                    }
                  },
                  onEdit: () => _showEditTaskSheet(context, task),
                ),
              );
            },
          );
        },
      ),
    );
  }
}