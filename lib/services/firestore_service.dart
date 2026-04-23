// firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pro_todolist_app/models/category_model.dart';
import 'package:pro_todolist_app/models/task_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String? _userId = FirebaseAuth.instance.currentUser?.uid;

  // ==========================================
  // قسم الفئات (Categories)
  // ==========================================

  Future<String?> addCategory(CategoryModel category) async {
    if (_userId == null) return null;
    
    try {
     final docRef = await _db
          .collection('users')
          .doc(_userId)
          .collection('categories')
          .add(category.toMap());
          return docRef.id;
    } catch (e) {
      // print("❌ خطأ في إضافة الفئة: $e");
      throw Exception('فشلت اضافة الفئة، يرجى المحاولة مرة أخرى');
    }
  }

  Stream<List<CategoryModel>> getCategories() {
    if (_userId == null) return const Stream.empty();

    return _db
        .collection('users')
        .doc(_userId)
        .collection('categories')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CategoryModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // ==========================================
  // قسم المهام (Tasks)
  // ==========================================

  Stream<List<TaskModel>> getTasks(String categoryId) {
    if (_userId == null) return const Stream.empty();

    return _db
        .collection('users')
        .doc(_userId)
        .collection('categories')
        .doc(categoryId)
        .collection('tasks')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TaskModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> addTask(String categoryId, TaskModel task) async {
    if (_userId == null) return;
    
    try {
      final batch = _db.batch(); 
      final categoryRef = _db.collection('users').doc(_userId).collection('categories').doc(categoryId);
      final newTaskRef = categoryRef.collection('tasks').doc(); 
      
      task.id = newTaskRef.id; 
      batch.set(newTaskRef, task.toMap());

      batch.update(categoryRef, {
        'totalTasks': FieldValue.increment(1),
      });

      await batch.commit();
    } catch (e) {
      // print("❌ خطأ في إضافة المهمة: $e");
      throw Exception('فشلت اضافة المهمة، يرجى المحاولة مرة أخرى');
    }
  }

  Future<void> updateTask(String categoryId, TaskModel task) async {
    if (_userId == null || task.id.isEmpty) return;

    try {
      await _db
          .collection('users')
          .doc(_userId)
          .collection('categories')
          .doc(categoryId)
          .collection('tasks')
          .doc(task.id)
          .update(task.toMap()); 
    } catch (e) {
      // print("❌ خطأ في تحديث المهمة: $e");
      throw Exception('فشلت عملية تحديث المهمة، يرجى المحاولة مرة أخرى');
    }
  }

  Future<void> updateTaskStatus(String categoryId, String taskId, bool isCompleted) async {
    if (_userId == null || taskId.isEmpty) return;

    try {
      final batch = _db.batch();
      final categoryRef = _db.collection('users').doc(_userId).collection('categories').doc(categoryId);
      final taskRef = categoryRef.collection('tasks').doc(taskId);

      batch.update(taskRef, {'isCompleted': isCompleted});

      batch.update(categoryRef, {
        'completedTasks': FieldValue.increment(isCompleted ? 1 : -1),
      });

      await batch.commit();
    } catch (e) {
      // print("❌ خطأ في تحديث حالة المهمة: $e");
      throw Exception('فشلت تحديث حالة العملية، يرجى المحاولة مرة أخرى');
    }
  }

  Future<void> deleteTask(String categoryId, TaskModel task) async {
    if (_userId == null || task.id.isEmpty) return;

    try {
      final batch = _db.batch();
      final categoryRef = _db.collection('users').doc(_userId).collection('categories').doc(categoryId);
      final taskRef = categoryRef.collection('tasks').doc(task.id);

      batch.delete(taskRef);

      batch.update(categoryRef, {
        'totalTasks': FieldValue.increment(-1),
        if (task.isCompleted) 'completedTasks': FieldValue.increment(-1), 
      });

      await batch.commit();
    } catch (e) {
      // print("❌ خطأ في حذف المهمة: $e");
      throw Exception('فشلت حذف المهمة، يرجى المحاولة مرة أخرى');
    }
  }
}