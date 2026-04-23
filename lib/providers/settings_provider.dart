// settings_provider.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// نستخدم ChangeNotifier لكي يستطيع هذا الكلاس تنبيه كل الشاشات عند حدوث أي تغيير
class SettingsProvider extends ChangeNotifier {
  // 1. المتغيرات الأساسية (الحالة الافتراضية)
  bool _isArabic = true; 
  bool _isDarkMode = false; // سنقوم بتخصيص الألوان لاحقاً

  // 2. بوابات القراءة (Getters) لكي تقرأ الشاشات هذه المتغيرات بأمان
  bool get isArabic => _isArabic;
  bool get isDarkMode => _isDarkMode;

  // 3. دالة البناء (Constructor): تعمل فور تشغيل التطبيق لقراءة الذاكرة
  SettingsProvider() {
    _loadSettings();
  }

  // 4. دالة تغيير اللغة وحفظها في الذاكرة
  void toggleLanguage() async {
    _isArabic = !_isArabic;
    notifyListeners(); // إطلاق جرس التنبيه لكل الشاشات لتحديث نفسها فوراً

    // فتح ذاكرة الهاتف وحفظ الاختيار الجديد للأبد
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('isArabic', _isArabic); 
  }

  // 5. دالة تغيير المظهر وحفظه في الذاكرة
  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();

    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('isDarkMode', _isDarkMode);
  }

  // 6. العقل الباطن: دالة خفية تقرأ الذاكرة عند فتح التطبيق
  Future<void> _loadSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    
    // نقرأ القيمة من الذاكرة، وإذا كان التطبيق يفتح لأول مرة (null)، نضع قيمة افتراضية
    _isArabic = prefs.getBool('isArabic') ?? true; 
    _isDarkMode = prefs.getBool('isDarkMode') ?? false; 
    
    notifyListeners(); // نحدث الواجهة بعد جلب البيانات من الذاكرة
  }
}