import 'package:cloud_firestore/cloud_firestore.dart';

class Meeting {
  final String id;
  final String title;
  final List<String> participants;
  final List<String> participantsEmails;
  final DateTime date;
  final String startTime;
  final String endTime;

  Meeting({
    required this.id,
    required this.title,
    required this.participants,
    required this.participantsEmails,
    required this.date,
    required this.startTime,
    required this.endTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'participants': participants,
      'participantsEmails': participantsEmails,
      'date': Timestamp.fromDate(date),
      'startTime': startTime,
      'endTime': endTime,
    };
  }

  factory Meeting.fromFirestore(Map<String, dynamic> data, String id) {
    return Meeting(
      id: id,
      title: data['title'] ?? '',
      participants: List<String>.from(data['participants'] ?? []),
      participantsEmails: List<String>.from(data['participantsEmails'] ?? []),
      date: (data['date'] as Timestamp).toDate(),
      startTime: data['startTime'] ?? '',
      endTime: data['endTime'] ?? '',
    );
  }
}

