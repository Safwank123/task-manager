import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  CollectionReference get _taskRef => _db.collection('users').doc(uid).collection('tasks');

  Stream<List<TaskModel>> getTasks() {
    return _taskRef.orderBy('date', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList();
    });
  }

  Future<void> addTask(TaskModel task) async {
    await _taskRef.add(task.toFirestore());
  }

  Future<void> updateTask(TaskModel task) async {
    if (task.id != null) {
      await _taskRef.doc(task.id).update(task.toFirestore());
    }
  }

  Future<void> deleteTask(String taskId) async {
    await _taskRef.doc(taskId).delete();
  }

  Future<void> toggleTaskStatus(String taskId, bool isCompleted) async {
    await _taskRef.doc(taskId).update({'isCompleted': isCompleted});
  }
}
