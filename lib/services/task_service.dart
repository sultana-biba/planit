import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TaskService {
  final CollectionReference tasksCollection =
  FirebaseFirestore.instance.collection('tasks');

  // function for Creating task
  Future<void> addTask(Task task) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("No logged-in user");

    await tasksCollection.add({
      'title': task.title,
      'category': task.category,
      'timestamp': task.timestamp,
      'userId': user.uid,
    });
  }


  // function for fetching a task
  Stream<List<Task>> getTasks() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Stream.value([]);
    }

    return tasksCollection
        .where('userId', isEqualTo: user.uid)
        .orderBy('timestamp')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Task.fromMap(data, doc.id);
      }).toList();
    });
  }

  // Update Task
  Future<void> updateTask(Task task) async {
    await tasksCollection.doc(task.id).update({
      'title': task.title,
      'category': task.category,
      'timestamp': task.timestamp,
    });
  }

  // Delete Task
  Future<void> deleteTask(String taskId) async {
    await tasksCollection.doc(taskId).delete();
  }
}


