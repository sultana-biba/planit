import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/availability_model.dart';

class AvailabilityService {
  final CollectionReference _availabilityCollection =
  FirebaseFirestore.instance.collection('availability');

  //add
  Future<void> addAvailability(Availability availability) async {
    final docRef = _availabilityCollection.doc();
    final newAvailability = Availability(
      id: docRef.id,
      userId: availability.userId,
      email: availability.email,
      day: availability.day,
      startTime: availability.startTime,
      endTime: availability.endTime,
    );
    await docRef.set(newAvailability.toMap());
  }

  //all availabilities
  Stream<List<Availability>> getAvailabilities() {
    return _availabilityCollection.snapshots().map(
          (snapshot) => snapshot.docs
          .map((doc) => Availability.fromFirestore(
          doc.data() as Map<String, dynamic>, doc.id))
          .toList(),
    );
  }

  //all availabilities for a specific user
  Future<List<Availability>> getAvailability(String userId) async {
    final querySnapshot =
    await _availabilityCollection.where('userId', isEqualTo: userId).get();

    return querySnapshot.docs
        .map((doc) => Availability.fromFirestore(
      doc.data() as Map<String, dynamic>,
      doc.id,
    ))
        .toList();
  }

  //Update availability
  Future<void> updateAvailability(String id, Availability availability) async {
    await _availabilityCollection.doc(id).update(availability.toMap());
  }

  //Delete availability
  Future<void> deleteAvailability(String id) async {
    await _availabilityCollection.doc(id).delete();
  }
}
