// category_model.dart
import 'package:flutter/material.dart';

class CategoryModel {
  String id;
  String userId;
  String name;
  Color color;
  IconData icon;
  
  // 1. 🧠 إضافة العدادات الذكية
  int totalTasks; 
  int completedTasks;

  CategoryModel({
    this.id = '',
    required this.userId,
    required this.name,
    required this.color,
    required this.icon, 
    this.totalTasks = 0, // القيمة الافتراضية للفئة الجديدة هي صفر مهام
    this.completedTasks = 0,
  });

  // 2. 📥 تحديث دالة الإرسال للسحابة
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'color': color.toARGB32(), 
      'icon': icon.codePoint, 
      'totalTasks': totalTasks, // إرسال العداد
      'completedTasks': completedTasks, // إرسال العداد
    };
  }

  // 3. 📤 تحديث دالة الاستقبال من السحابة
  factory CategoryModel.fromMap(Map<String, dynamic> map, String documentId) {
    return CategoryModel(
      id: documentId,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      color: Color(map['color'] ?? 0xFF2196F3), 
      icon: IconData(map['icon'] ?? 0xe2a3, fontFamily: 'MaterialIcons'), 
      totalTasks: map['totalTasks'] ?? 0, // استقبال العداد
      completedTasks: map['completedTasks'] ?? 0, // استقبال العداد
    );
  }

  // 4. ⚡ الدالة الرياضية الخفيفة لحساب نسبة الإنجاز
  // لم نعد بحاجة لجلب قائمة المهام (List<TaskModel>) لحساب النسبة!
  double get progressPercentage {
    if (totalTasks == 0) return 0.0;
    return completedTasks / totalTasks;
  }
}