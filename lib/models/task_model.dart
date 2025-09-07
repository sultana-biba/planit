import 'package:cloud_firestore/cloud_firestore.dart';

class Task {
  final String id;
  final String title;
  final String category;
  final DateTime timestamp;
  final String? userId;

  Task({
    required this.id,
    required this.title,
    required this.category,
    required this.timestamp,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'timestamp': timestamp,
      'userId': userId,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map, String docId) {
    return Task(
      id: docId,
      title: map['title'],
      category: map['category'],
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      userId: map['userId'],
    );
  }
}
