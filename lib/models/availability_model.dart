class Availability {
  final String id;
  final String userId;
  final String email;
  final String day;
  final String startTime;
  final String endTime;

  Availability({
    required this.id,
    required this.userId,
    required this.email,
    required this.day,
    required this.startTime,
    required this.endTime,
  });

  factory Availability.fromFirestore(Map<String, dynamic> data, String id) {
    return Availability(
      id: id,
      userId: data['userId'],
      email: data['email'] ?? '',
      day: data['day'],
      startTime: data['startTime'],
      endTime: data['endTime'],
    );
  }



  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'email': email,
      'day': day,
      'startTime': startTime,
      'endTime': endTime,
    };
  }
}
