import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/availability_service.dart';
import '../services/meeting_service.dart';
import '../models/availability_model.dart';
import '../models/meeting_model.dart';

class ScheduleMeetingScreen extends StatefulWidget {
  @override
  _ScheduleMeetingScreenState createState() => _ScheduleMeetingScreenState();
}

class _ScheduleMeetingScreenState extends State<ScheduleMeetingScreen> {
  final AvailabilityService _availabilityService = AvailabilityService();
  final MeetingService _meetingService = MeetingService();

  final _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  String _selectedDay = 'Monday';
  String _startTime = '';
  String _endTime = '';
  String _meetingTitle = '';

  String _searchEmail = '';
  List<Availability> _searchResults = [];
  List<String> _participants = [];
  List<String> _participantsEmails = [];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(body: Center(child: Text("User not logged in")));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Schedule Meeting'),
        backgroundColor: Color(0xFFFFE0B2),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Scheduled meetings
            Expanded(
              child: StreamBuilder<List<Meeting>>(
                stream: _meetingService.getUserMeetings(user.uid),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                  final meetings = snapshot.data!;
                  if (meetings.isEmpty) return Text('No scheduled meetings');

                  return ListView(
                    children: meetings.map((m) => Card(
                      child: ListTile(
                        title: Text(m.title),
                        subtitle: Text('${m.startTime}-${m.endTime}\nParticipants: ${m.participantsEmails.join(', ')}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: Colors.blueGrey),
                              onPressed: () => _showEditDialog(m),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await _meetingService.deleteMeeting(m.id);
                              },
                            ),
                          ],
                        ),
                      ),
                    )).toList(),
                  );
                },
              ),
            ),

            Divider(),

            // Lookup availability section
            TextField(
              decoration: InputDecoration(labelText: 'Search User Email'),
              onChanged: (val) => _searchEmail = val,
            ),
            ElevatedButton(
              onPressed: _searchUser,
              child: Text('Lookup Availability'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFFE0B2),
                foregroundColor: Colors.black,
              ),
            ),

            // Show available slots from lookup
            if (_searchResults.isNotEmpty)
              Container(
                height: 150,
                margin: EdgeInsets.symmetric(vertical: 8),
                child: ListView.builder(
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final slot = _searchResults[index];
                    return ListTile(
                      title: Text('${slot.day}: ${slot.startTime}-${slot.endTime}'),
                      subtitle: Text('User: ${slot.email}'),
                      trailing: IconButton(
                        icon: Icon(Icons.add, color: Colors.green),
                        onPressed: () {
                          if (!_participants.contains(slot.userId)) {
                            setState(() {
                              _participants.add(slot.userId);
                              _participantsEmails.add(slot.email);
                            });
                          }
                        },
                      ),
                    );
                  },
                ),
              ),

            Divider(),

            // 🔹 Schedule meeting form
            TextField(
              decoration: InputDecoration(labelText: 'Meeting Title'),
              onChanged: (val) => _meetingTitle = val,
            ),
            DropdownButton<String>(
              value: _selectedDay,
              items: _days.map((day) => DropdownMenuItem(value: day, child: Text(day))).toList(),
              onChanged: (val) => setState(() => _selectedDay = val!),
            ),
            TextField(
              decoration: InputDecoration(labelText: 'Start Time'),
              onChanged: (val) => _startTime = val,
            ),
            TextField(
              decoration: InputDecoration(labelText: 'End Time'),
              onChanged: (val) => _endTime = val,
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: _scheduleMeeting,
              child: Text('Schedule Meeting'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFFE0B2),
                foregroundColor: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _searchUser() async {
    if (_searchEmail.isEmpty) return;
    final avail = await _availabilityService.getAvailabilities().first;
    setState(() {
      _searchResults = avail.where((a) => a.email == _searchEmail).toList();
    });
  }

  void _scheduleMeeting() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (!_participants.contains(user.uid)) {
      _participants.add(user.uid);
      _participantsEmails.add(user.email ?? '');
    }

    final meeting = Meeting(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _meetingTitle,
      participants: _participants,
      participantsEmails: _participantsEmails,
      date: DateTime.now(),
      startTime: _startTime,
      endTime: _endTime,
    );

    await _meetingService.addMeeting(meeting);

    //  search results
    setState(() {
      _meetingTitle = '';
      _participants = [];
      _participantsEmails = [];
      _searchResults = [];
      _searchEmail = '';
      _startTime = '';
      _endTime = '';
      _selectedDay = 'Monday';
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Meeting scheduled')));
  }

  void _showEditDialog(Meeting meeting) {
    _meetingTitle = meeting.title;
    _selectedDay = _selectedDay;
    _startTime = meeting.startTime;
    _endTime = meeting.endTime;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Edit Meeting"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: TextEditingController(text: _meetingTitle),
              decoration: InputDecoration(labelText: 'Meeting Title'),
              onChanged: (val) => _meetingTitle = val,
            ),
            TextField(
              controller: TextEditingController(text: _startTime),
              decoration: InputDecoration(labelText: 'Start Time'),
              onChanged: (val) => _startTime = val,
            ),
            TextField(
              controller: TextEditingController(text: _endTime),
              decoration: InputDecoration(labelText: 'End Time'),
              onChanged: (val) => _endTime = val,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final updatedMeeting = Meeting(
                id: meeting.id,
                title: _meetingTitle,
                participants: meeting.participants,
                participantsEmails: meeting.participantsEmails,
                date: meeting.date,
                startTime: _startTime,
                endTime: _endTime,
              );
              await _meetingService.updateMeeting(meeting.id, updatedMeeting);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFFFE0B2),
              foregroundColor: Colors.black,
            ),
            child: Text('Update'),
          ),
        ],
      ),
    );
  }
}
