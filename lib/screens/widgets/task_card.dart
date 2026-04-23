// task_card.dart
import 'package:flutter/material.dart';
import 'package:pro_todolist_app/models/task_model.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final Function(bool?)? onChanged;
  // 🌟 إضافة دالة التعديل
  final VoidCallback? onEdit; 

  const TaskCard({
    super.key, 
    required this.task, 
    required this.onChanged,
    this.onEdit, // 🌟 استقبال الدالة
  });

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'عالي':
        return Colors.redAccent;
      case 'متوسط':
        return Colors.orangeAccent;
      case 'عادي':
        return Colors.blueAccent;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: isDarkMode ? [] : [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border(
          left: BorderSide(
            color: _getPriorityColor(task.priority),
            width: 5, 
          ),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: onChanged,
          activeColor: Colors.green,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted ? Colors.grey : (isDarkMode ? Colors.white : Colors.black87),
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Row(
            children: [
              Icon(Icons.flag, size: 16, color: _getPriorityColor(task.priority)),
              const SizedBox(width: 4),
              Text(
                task.priority,
                style: TextStyle(
                  color: _getPriorityColor(task.priority),
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
              if (task.deadline != null) ...[
                const SizedBox(width: 12), // مسافة صغيرة
                Icon(Icons.calendar_today, size: 14, color: isDarkMode ? Colors.white54 : Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${task.deadline!.year}-${task.deadline!.month}-${task.deadline!.day}',
                  style: TextStyle(fontSize: 12, color: isDarkMode ? Colors.white54 : Colors.grey),
                ),
              ],
            ],
          ),
        ),
        // 🌟 زر التعديل المضاف هنا
        trailing: IconButton(
          icon: Icon(Icons.edit_note, size: 28, color: isDarkMode ? Colors.white54 : Colors.blueGrey),
          onPressed: onEdit,
        ),
      ),
    );
  }
}