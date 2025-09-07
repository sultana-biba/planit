import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/availability_model.dart';
import '../services/availability_service.dart';

class AvailabilityScreen extends StatefulWidget {
  @override
  _AvailabilityScreenState createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  final AvailabilityService _service = AvailabilityService();

  final List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];
  String _selectedDay = 'Monday';
  String _startTime = '';
  String _endTime = '';

  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    _currentUserId = user?.uid;
  }

  Future<void> _submitAvailability() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final availability = Availability(
      id: '', 
      userId: _currentUserId!,
      email: user.email ?? 'unknown',
      day: _selectedDay,
      startTime: _startTime,
      endTime: _endTime,
    );

    await _service.addAvailability(availability);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Availability added')),
    );
  }

  Future<void> _updateAvailability(Availability availability) async {
    final updated = Availability(
      id: availability.id,
      userId: availability.userId,
      email: availability.email,
      day: _selectedDay,
      startTime: _startTime,
      endTime: _endTime,
    );

    await _service.updateAvailability(updated.id, updated);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Availability updated')),
    );
  }

  Future<void> _deleteAvailability(String id) async {
    await _service.deleteAvailability(id);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Availability deleted')),
    );
  }

  void _showEditDialog(Availability availability) {
    _selectedDay = availability.day;
    _startTime = availability.startTime;
    _endTime = availability.endTime;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Edit Availability"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButton<String>(
              value: _selectedDay,
              items: _days
                  .map((day) => DropdownMenuItem(value: day, child: Text(day)))
                  .toList(),
              onChanged: (value) => setState(() => _selectedDay = value!),
            ),
            TextField(
              controller: TextEditingController(text: _startTime),
              decoration: InputDecoration(labelText: 'Start Time'),
              onChanged: (value) => _startTime = value,
            ),
            TextField(
              controller: TextEditingController(text: _endTime),
              decoration: InputDecoration(labelText: 'End Time'),
              onChanged: (value) => _endTime = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await _updateAvailability(availability);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFFFE0B2),
              foregroundColor: Colors.black,
            ),
            child: Text("Update"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUserId == null) {
      return Scaffold(
        body: Center(child: Text("User not logged in")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Set Availability'),
        backgroundColor: Color(0xFFFFE0B2),
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButton<String>(
              value: _selectedDay,
              items: _days
                  .map((day) => DropdownMenuItem(value: day, child: Text(day)))
                  .toList(),
              onChanged: (value) => setState(() => _selectedDay = value!),
            ),
            TextField(
              decoration:
              InputDecoration(labelText: 'Start Time (e.g., 10:00 AM)'),
              onChanged: (value) => _startTime = value,
            ),
            TextField(
              decoration:
              InputDecoration(labelText: 'End Time (e.g., 11:30 AM)'),
              onChanged: (value) => _endTime = value,
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _submitAvailability,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFFE0B2),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Text('Submit'),
            ),
            SizedBox(height: 24),
            Text('Free slots:', style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: StreamBuilder<List<Availability>>(
                stream: _service.getAvailabilities(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }

                  final slots = snapshot.data!
                      .where((slot) => slot.userId == _currentUserId)
                      .toList();

                  if (slots.isEmpty) {
                    return Center(child: Text('No tasks available'));
                  }

                  return ListView.builder(
                    itemCount: slots.length,
                    itemBuilder: (context, index) {
                      final slot = slots[index];
                      return ListTile(
                        leading: Icon(Icons.calendar_today),
                        title: Text(
                            "${slot.day}: ${slot.startTime} - ${slot.endTime}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: Colors.blueGrey),
                              onPressed: () => _showEditDialog(slot),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  _deleteAvailability(slot.id),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
