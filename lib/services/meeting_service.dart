import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meeting_model.dart';

class MeetingService {
  final CollectionReference _meetingCollection =
  FirebaseFirestore.instance.collection('meetings');

  // Add a meeting
  Future<void> addMeeting(Meeting meeting) async {
    await _meetingCollection.doc(meeting.id).set(meeting.toMap());
  }

  // read meetings
  Stream<List<Meeting>> getUserMeetings(String userId) {
    return _meetingCollection
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        Meeting.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  // Update meeting
  Future<void> updateMeeting(String id, Meeting meeting) async {
    await _meetingCollection.doc(id).update(meeting.toMap());
  }

  //Delete meeting
  Future<void> deleteMeeting(String id) async {
    await _meetingCollection.doc(id).delete();
  }
}
