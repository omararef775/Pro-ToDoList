// edit_task_bottom_sheet.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:pro_todolist_app/providers/settings_provider.dart';
import 'package:pro_todolist_app/models/task_model.dart';
import 'package:pro_todolist_app/services/firestore_service.dart';

class EditTaskBottomSheet extends StatefulWidget {
  final TaskModel task;
  final String categoryId;
  final FirestoreService firestoreService;

  const EditTaskBottomSheet({
    super.key,
    required this.task,
    required this.categoryId,
    required this.firestoreService,
  });

  @override
  State<EditTaskBottomSheet> createState() => _EditTaskBottomSheetState();
}

class _EditTaskBottomSheetState extends State<EditTaskBottomSheet> {
  late TextEditingController _titleController;
  late String _selectedPriority;
  DateTime? _selectedDeadline;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _selectedPriority = widget.task.priority;
    _selectedDeadline = widget.task.deadline;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final isArabic = settings.isArabic;
    final isDarkMode = settings.isDarkMode;

    final Color bgColor = Theme.of(context).scaffoldBackgroundColor;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF1E293B);
    final Color hintColor = isDarkMode ? Colors.white54 : Colors.grey.shade600;
    final Color borderColor = isDarkMode ? const Color(0xFF334155) : Colors.grey.shade300;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 12,
        left: 20,
        right: 20,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.white24 : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isArabic ? 'تعديل المهمة' : 'Edit Task',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 24),
            
            TextField(
              controller: _titleController,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: isArabic ? 'اسم المهمة' : 'Task Name',
                labelStyle: TextStyle(color: hintColor),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
                ),
                prefixIcon: Icon(Icons.edit, color: Theme.of(context).primaryColor),
              ),
            ),
            const SizedBox(height: 16),
            
            Text(
              isArabic ? 'مستوى الأهمية:' : 'Priority Level:',
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: borderColor),
                borderRadius: BorderRadius.circular(16),
                color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedPriority,
                  isExpanded: true,
                  dropdownColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                  iconEnabledColor: textColor,
                  items: ['عادي', 'متوسط', 'عالي'].map((priority) {
                    return DropdownMenuItem<String>(
                      value: priority,
                      child: Row(
                        children: [
                          Icon(
                            priority == 'عالي' ? Icons.keyboard_double_arrow_up : 
                            priority == 'متوسط' ? Icons.keyboard_arrow_up : Icons.remove,
                            color: priority == 'عالي' ? Colors.redAccent : 
                                   priority == 'متوسط' ? Colors.orangeAccent : Colors.grey,
                          ),
                          const SizedBox(width: 10),
                          Text(priority, style: TextStyle(color: textColor)),
                        ],
                      ), 
                    );
                  }).toList(), 
                  onChanged: (String? newValue) {
                    setState(() { _selectedPriority = newValue!; });
                  }
                ),
              ),
            ),
            const SizedBox(height: 16),

            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: borderColor),
              ),
              tileColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
              leading: Icon(Icons.date_range, color: Theme.of(context).primaryColor),
              title: Text(
                _selectedDeadline == null 
                    ? (isArabic ? 'حدد تاريخ الانتهاء (اختياري)' : 'Set Deadline (Optional)')
                    : '${_selectedDeadline!.year}-${_selectedDeadline!.month}-${_selectedDeadline!.day}',
                style: TextStyle(color: _selectedDeadline == null ? hintColor : textColor, fontSize: 14),
              ),
              trailing: _selectedDeadline != null 
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.redAccent),
                      onPressed: () {
                        setState(() { _selectedDeadline = null; });
                      },
                    )
                  : null,
              onTap: () {
                showDatePicker(
                  context: context,
                  initialDate: _selectedDeadline ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2030),
                  builder: (context, child) {
                    return Theme(data: Theme.of(context), child: child!);
                  },
                ).then((pickedDate) {
                  if (pickedDate != null) {
                    setState(() { _selectedDeadline = pickedDate; });
                  }
                });
              },
            ),
            const SizedBox(height: 28),
            
            ElevatedButton(
              onPressed: _isLoading ? null : () async {
                if (_titleController.text.trim().isEmpty) return;

                setState(() { _isLoading = true; });

                try {
                  TaskModel updatedTask = TaskModel(
                    id: widget.task.id,
                    title: _titleController.text.trim(),
                    priority: _selectedPriority,
                    deadline: _selectedDeadline,
                    isCompleted: widget.task.isCompleted,
                  );

                  await widget.firestoreService.updateTask(widget.categoryId, updatedTask);

                  if (!context.mounted) return;
                  Navigator.pop(context); 

                } catch (e) {
                   AwesomeDialog(
                    context: context,
                    dialogType: DialogType.error,
                    title: isArabic ? 'خطأ' : 'Error',
                    desc: isArabic ? 'فشل التحديث' : 'Update failed',
                    btnOkOnPress: () {}, 
                  ).show();
                } finally {
                  if (mounted) setState(() { _isLoading = false; });
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                backgroundColor: Theme.of(context).primaryColor,
                elevation: isDarkMode ? 0 : 4,
              ),
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(
                    isArabic ? 'تحديث المهمة' : 'Update Task',
                    style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}