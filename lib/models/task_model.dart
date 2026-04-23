// task_model.dart
class TaskModel {
  String id; // 👈 ضروري جداً لكي نعرف أي مهمة نريد حذفها أو تعديلها لاحقاً
  String title;
  bool isCompleted;
  DateTime? deadline;
  String priority;

  TaskModel({
    this.id = '', // نعطيه قيمة افتراضية فارغة حتى نجلبه من الفايربيس
    required this.title,
    this.isCompleted = false, 
    this.deadline, 
    required this.priority
  });

  // 📥 دالة الترجمة للإرسال (من التطبيق إلى الفايربيس)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isCompleted': isCompleted,
      // الفايربيس لا يقبل نوع DateTime، لذلك نحوله إلى نص
      'deadline': deadline?.toIso8601String(), 
      'priority': priority,
    };
  }

  // 📤 دالة الترجمة للاستقبال (من الفايربيس إلى التطبيق)
  factory TaskModel.fromMap(Map<String, dynamic> map, String documentId) {
    return TaskModel(
      id: documentId, // نأخذ الـ ID المولد من السيرفر
      title: map['title'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
      deadline: map['deadline'] != null ? DateTime.parse(map['deadline']) : null,
      priority: map['priority'] ?? 'عادي',
    );
  }
}