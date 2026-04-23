// home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pro_todolist_app/providers/settings_provider.dart';
import 'package:pro_todolist_app/models/category_model.dart';
import 'package:pro_todolist_app/models/task_model.dart';
import 'package:pro_todolist_app/screens/tasks_screen.dart';
import 'package:pro_todolist_app/screens/widgets/add_task_bottom_sheet.dart';
import 'package:pro_todolist_app/screens/login_screen.dart';
import 'package:pro_todolist_app/services/firestore_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
        context, 
        MaterialPageRoute(builder: (context) => const LoginScreen()), 
        (route) => false
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final isArabic = settings.isArabic;
    final isDarkMode = settings.isDarkMode; 
    
    final String userName = FirebaseAuth.instance.currentUser?.displayName ?? 'عمر';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo1.png', 
                height: 36, 
                width: 36, 
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(Icons.code, color: Theme.of(context).primaryColor, size: 36),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Pro ToDo',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
                color: Theme.of(context).appBarTheme.titleTextStyle?.color,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.wb_sunny_rounded : Icons.nightlight_round, 
              color: isDarkMode ? Colors.amber : const Color(0xFF1E293B)
            ),
            onPressed: () {
              settings.toggleTheme();
            },
          ),
          IconButton(
            icon: Icon(Icons.language, color: Theme.of(context).appBarTheme.iconTheme?.color),
            onPressed: () {
              settings.toggleLanguage();
            },
          ),
          IconButton(
            onPressed: _logout, 
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            tooltip: isArabic ? 'تسجيل الخروج' : 'Logout',
          )
        ],
      ),
      
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'مرحباً بك،' : 'Welcome back,', 
                  style: const TextStyle(fontSize: 16, color: Colors.grey)
                ),
                const SizedBox(height: 4),
                Text(
                  'المهندس $userName 👋', 
                  style: TextStyle(
                    fontSize: 26, 
                    fontWeight: FontWeight.bold, 
                    color: isDarkMode ? Colors.white : const Color(0xFF1E293B)
                  )
                ),
              ],
            ),
          ),

          Expanded(
             child: StreamBuilder<List<CategoryModel>>(
              stream: _firestoreService.getCategories(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor));
                }

                if (snapshot.hasError) {
                  return Center(child: Text(isArabic ? 'حدث خطأ في جلب البيانات' : 'Error fetching data'));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                   return Center(
                    child: Text(
                      isArabic ? 'لا توجد فئات حالياً. أضف فئة جديدة!' : 'No categories yet. Add a new one!', 
                      style: const TextStyle(fontSize: 18, color: Colors.grey)
                     )
                  );
                }

                final myCategories = snapshot.data!;
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.85,
                  ),
                  itemCount: myCategories.length,
                  itemBuilder: (context, index) {
                    final category = myCategories[index];
                    return _buildCategoryCard(category, isDarkMode); 
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final categories = await _firestoreService.getCategories().first;
          if (!context.mounted) return; 

          showModalBottomSheet(
            context: context,
            isScrollControlled: true, 
            backgroundColor: Colors.transparent, 
            builder: (bottomSheetContext) {
              return AddTaskBottomSheet(
                categories: categories, 
                onSave: (taskName, selectedCat, newCatName, newCatColor, priority, deadline, icon) async {
                  
                  TaskModel newTask = TaskModel(
                    title: taskName, 
                    priority: priority, 
                    deadline: deadline
                  );

                  if (newCatName != null) {
                    CategoryModel newCategory = CategoryModel(
                      userId: FirebaseAuth.instance.currentUser!.uid,
                      name: newCatName, 
                      color: newCatColor!, 
                      icon: icon ?? Icons.folder,
                    );
                    // 🌟 الانتظار حتى الانتهاء من رفع الفئة والمهمة
                    String? newCategoryId = await _firestoreService.addCategory(newCategory);
                    if (newCategoryId != null) {
                      await _firestoreService.addTask(newCategoryId, newTask);
                    }
                    
                  } else if (selectedCat != null) {
                    await _firestoreService.addTask(selectedCat.id, newTask);
                  }
                  
                  // 🌟 تم مسح كود الإغلاق (Navigator.pop) من هنا، لأنه انتقل لرسالة النجاح
                },
              );
            },
          );
        },
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildCategoryCard(CategoryModel category, bool isDarkMode) {
    double progress = category.progressPercentage;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TasksScreen(category: category),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor, 
          borderRadius: BorderRadius.circular(24), 
          boxShadow: isDarkMode 
              ? [] 
              : [
                  BoxShadow(
                    color: category.color.withValues(alpha: 0.15), 
                    blurRadius: 20, 
                    offset: const Offset(0, 10)
                  ),
                ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: category.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(category.icon, color: category.color, size: 26)
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDarkMode ? const Color(0xFF334155) : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${category.completedTasks} / ${category.totalTasks}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold, 
                      fontSize: 13,
                      color: category.totalTasks == category.completedTasks && category.totalTasks > 0 
                          ? Colors.greenAccent.shade700
                          : (isDarkMode ? Colors.white70 : Colors.blueGrey),
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              category.name, 
              style: TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : const Color(0xFF1E293B)
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress, 
                backgroundColor: isDarkMode ? const Color(0xFF334155) : Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  progress == 1.0 && category.totalTasks > 0 ? Colors.greenAccent.shade700 : category.color
                ),
                minHeight: 8, 
              ),
            ),
          ],
        ),
      ),
    );
  }
}