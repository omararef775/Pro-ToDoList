// main.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:pro_todolist_app/providers/settings_provider.dart';
import 'package:pro_todolist_app/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // تفعيل التخزين المحلي بشكل صريح
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  
  runApp(
    ChangeNotifierProvider(
      create: (context) => SettingsProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // الاستماع لغرفة التحكم لمعرفة المظهر واللغة
    final settings = Provider.of<SettingsProvider>(context);

    // ==========================================
    // 🎨 الألوان الاحترافية (UI/UX Design System)
    // ==========================================
    
    // ☀️ الثيم النهاري (Light Theme)
    final lightTheme = ThemeData(
      brightness: Brightness.light,
      primaryColor: const Color(0xFF4F46E5), // لون نيلي احترافي
      scaffoldBackgroundColor: const Color(0xFFF8FAFC), // خلفية مريحة جداً للعين
      fontFamily: 'Cairo', // خط التطبيق
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Color(0xFF1E293B)), // أيقونات داكنة
        titleTextStyle: TextStyle(
          color: Color(0xFF1E293B), 
          fontSize: 22, 
          fontWeight: FontWeight.bold, 
          fontFamily: 'Cairo'
        ),
      ),
      cardColor: Colors.white,
      dividerColor: Colors.grey.shade200,
    );

    // 🌙 الثيم الليلي (Dark Theme)
    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      primaryColor: const Color(0xFF6366F1), // نيلي فاتح ليناسب الظلام
      scaffoldBackgroundColor: const Color(0xFF0F172A), // كحلي داكن (فخم ومريح ليلاً)
      fontFamily: 'Cairo',
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Colors.white), // أيقونات بيضاء
        titleTextStyle: TextStyle(
          color: Colors.white, 
          fontSize: 22, 
          fontWeight: FontWeight.bold, 
          fontFamily: 'Cairo'
        ),
      ),
      cardColor: const Color(0xFF1E293B), // لون الكروت في الوضع الليلي
      dividerColor: const Color(0xFF334155),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // 🔄 السحر هنا: فلاتر سيختار الثيم تلقائياً بناءً على إعداداتك!
      theme: settings.isDarkMode ? darkTheme : lightTheme,
      
      builder: (context, child) {
        return Directionality(
          textDirection: settings.isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
      home: const SplashScreen(), 
    );
  }
}