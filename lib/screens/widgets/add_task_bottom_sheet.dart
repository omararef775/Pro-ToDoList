// add_task_bottom_sheet.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pro_todolist_app/providers/settings_provider.dart';
import 'package:pro_todolist_app/models/category_model.dart';
import 'package:awesome_dialog/awesome_dialog.dart';

class AddTaskBottomSheet extends StatefulWidget {
  final List<CategoryModel> categories;
  // 🌟 التعديل الأول: تحويل الدالة إلى Future<void>
  final Future<void> Function(String, CategoryModel?, String?, Color?, String, DateTime?, IconData?) onSave;

  const AddTaskBottomSheet({
    super.key,
    required this.categories,
    required this.onSave,
  });

  @override
  State<AddTaskBottomSheet> createState() => _AddTaskBottomSheetState();
}

class _AddTaskBottomSheetState extends State<AddTaskBottomSheet> {
  final TextEditingController _taskTitleController = TextEditingController();
  final TextEditingController _newCategoryNameController = TextEditingController();
  
  CategoryModel? _selectedCategory;
  bool _isCreatingNewCategory = false;
  String _selectedPriority = 'عادي';
  DateTime? _selectedDeadline;
  
  Color _newCategoryColor = const Color(0xFF4F46E5);
  IconData _selectedIcon = Icons.folder;

  @override
  void dispose() {
    _taskTitleController.dispose();
    _newCategoryNameController.dispose();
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
              isArabic ? 'إضافة مهمة جديدة' : 'Add New Task',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 24),
            
            TextField(
              controller: _taskTitleController,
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
                prefixIcon: Icon(Icons.task_alt, color: Theme.of(context).primaryColor),
              ),
            ),
            const SizedBox(height: 16),
            
            // 🌟 التعديل الثاني: إضافة عنوان لمستوى الأهمية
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
                  items: ['عادي','متوسط','عالي'].map((priority) {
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
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: borderColor),
                borderRadius: BorderRadius.circular(16),
                color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<CategoryModel?>(
                  value: _selectedCategory,
                  isExpanded: true,
                  dropdownColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                  iconEnabledColor: textColor,
                  hint: Text(isArabic ? 'اختر الفئة' : 'Select Category', style: TextStyle(color: hintColor)),
                  items: [
                    ...widget.categories.map((category) {
                      return DropdownMenuItem<CategoryModel?>(
                        value: category,
                        child: Row(
                          children: [
                            Icon(category.icon, color: category.color),
                            const SizedBox(width: 10),
                            Text(category.name, style: TextStyle(color: textColor)),
                          ],
                        ),
                      );
                    }),
                    DropdownMenuItem<CategoryModel?>(
                      value: null,
                      child: Row(
                        children: [
                          const Icon(Icons.add_circle, color: Colors.greenAccent),
                          const SizedBox(width: 10),
                          Text(
                            isArabic ? 'إضافة فئة جديدة...' : 'Add new category...',
                            style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (CategoryModel? newValue) {
                    setState(() {
                      if (newValue == null) {
                        _isCreatingNewCategory = true;
                        _selectedCategory = null;
                      } else {
                        _isCreatingNewCategory = false;
                        _selectedCategory = newValue;
                      }
                    });
                  },
                ),
              ),
            ),
            
            if (_isCreatingNewCategory) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _newCategoryNameController,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: isArabic ? 'اسم الفئة الجديدة' : 'New Category Name',
                  labelStyle: TextStyle(color: hintColor),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.greenAccent, width: 2),
                  ),
                  prefixIcon: const Icon(Icons.folder_special, color: Colors.greenAccent),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const Color(0xFF4F46E5), Colors.orangeAccent, Colors.purpleAccent, Colors.tealAccent
                ].map((color) {
                  return GestureDetector(
                    onTap: () {
                      setState(() { _newCategoryColor = color; });
                    },
                    child: CircleAvatar(
                      backgroundColor: color,
                      radius: _newCategoryColor == color ? 22 : 16,
                      child: _newCategoryColor == color 
                           ? const Icon(Icons.check, color: Colors.white, size: 20) 
                           : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(isArabic ? 'اختر أيقونة للفئة:' : 'Select Category Icon:', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Icons.folder, Icons.work, Icons.home, Icons.school, Icons.favorite
                ].map((iconData) {
                  return GestureDetector(
                    onTap: () {
                      setState(() { _selectedIcon = iconData; });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _selectedIcon == iconData ? Colors.greenAccent.withValues(alpha: 0.2) : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        iconData, 
                        color: _selectedIcon == iconData ? Colors.greenAccent : hintColor,
                        size: _selectedIcon == iconData ? 32 : 26,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            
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
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2030),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context),
                      child: child!,
                    );
                  },
                ).then((pickedDate) {
                  if (pickedDate != null) {
                    setState(() { _selectedDeadline = pickedDate; });
                  }
                });
              },
            ),
            const SizedBox(height: 28),
            
            // 🌟 التعديل الثالث: جعل الحفظ async وإضافة الانتظار وإغلاق النافذة من هنا
            ElevatedButton(
              onPressed: () async {
                if (_taskTitleController.text.trim().isEmpty) {
                  AwesomeDialog(
                    context: context,
                    dialogType: DialogType.error,
                    animType: AnimType.rightSlide,
                    dialogBackgroundColor: bgColor,
                    titleTextStyle: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold),
                    descTextStyle: TextStyle(color: hintColor),
                    title: isArabic ? 'تنبيه' : 'Warning',
                    desc: isArabic ? 'الرجاء كتابة اسم المهمة' : 'Please enter task name',
                    btnOkOnPress: () {},
                  ).show();
                  return; 
                }
                
                String taskName = _taskTitleController.text.trim();
                String? newCatName = _isCreatingNewCategory ? _newCategoryNameController.text.trim() : null;
                
                try {
                  // ننتظر حتى ينتهي الحفظ في قاعدة البيانات
                  await widget.onSave(
                    taskName, _selectedCategory, newCatName, 
                    _isCreatingNewCategory ? _newCategoryColor : null,
                    _selectedPriority, _selectedDeadline,
                    _isCreatingNewCategory ? _selectedIcon : null
                  );
                  
                  if (!context.mounted) return;

                  AwesomeDialog(
                    context: context,
                    dialogType: DialogType.success,
                    animType: AnimType.rightSlide,
                    dialogBackgroundColor: bgColor,
                    titleTextStyle: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold),
                    descTextStyle: TextStyle(color: hintColor),
                    title: isArabic ? 'نجاح' : 'Success',
                    desc: isArabic ? 'تم حفظ المهمة بنجاح' : 'Task saved successfully',
                    btnOkOnPress: () { Navigator.pop(context); }, // إغلاق الصندوق بعد النجاح
                  ).show();

                } catch (e) {
                   AwesomeDialog(
                    context: context,
                    dialogType: DialogType.error,
                    title: isArabic ? 'خطأ' : 'Error',
                    desc: isArabic ? 'حدث خطأ أثناء الحفظ تأكد من الإنترنت' : 'Error saving task',
                    btnOkOnPress: () {}, 
                  ).show();
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                backgroundColor: Theme.of(context).primaryColor,
                elevation: isDarkMode ? 0 : 4,
              ),
              child: Text(
                isArabic ? 'حفظ المهمة' : 'Save Task',
                style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}