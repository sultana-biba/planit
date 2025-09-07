import 'package:flutter/material.dart';
import '../services/task_service.dart';
import '../models/task_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';


class TaskListScreen extends StatefulWidget {
  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TaskService taskService = TaskService();

  final List<String> _categories = ['Personal', 'Work', 'Study', 'Health'];
  final Map<String, IconData> _categoryIcons = {
    'Personal': Icons.person,
    'Work': Icons.work,
    'Study': Icons.school,
    'Health': Icons.favorite,
  };
  final Map<String, Color> _categoryColors = {
    'Personal': Color(0xFFFFF59D),
    'Work': Color(0xFF80DEEA),
    'Study': Color(0xFFA5D6A7),
    'Health': Color(0xFFFFAB91),
  };

  void _showTaskDialog({Task? task}) {
    String title = task?.title ?? '';
    String selectedCategory = task?.category ?? _categories[0];

    final titleController = TextEditingController(text: title);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(task == null ? 'Add New Task' : 'Edit Task'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    onChanged: (value) => title = value,
                    decoration: InputDecoration(labelText: 'Task Title'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButton<String>(
                    value: selectedCategory,
                    isExpanded: true,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedCategory = value);
                      }
                    },
                    items: _categories.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Row(
                          children: [
                            Icon(_categoryIcons[cat], color: Colors.teal),
                            SizedBox(width: 8),
                            Text(cat),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (title.trim().isEmpty) return;
                    final newTask = Task(
                      id: task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                      title: title.trim(),
                      category: selectedCategory,
                      timestamp: task?.timestamp ?? DateTime.now(),
                    );

                    if (task == null) {
                      taskService.addTask(newTask);
                    } else {
                      taskService.updateTask(newTask);
                    }

                    Navigator.pop(context);
                  },
                  child: Text(task == null ? 'Add' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDelete(Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              taskService.deleteTask(task.id);
              Navigator.pop(context);
            },
            child: Text('Delete'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFE0B2)),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime dateTime) {
    final formatter = DateFormat('MMM d, yyyy • h:mm a');
    return formatter.format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Responsive columns: 1 for narrow screens, 2 for tablets, 3 for wide screens
    int crossAxisCount = 1;
    if (screenWidth >= 900) {
      crossAxisCount = 3;
    } else if (screenWidth >= 600) {
      crossAxisCount = 2;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFE0B2),
        title: Text('My Tasks'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'availability') {
                Navigator.pushNamed(context, '/availability');
              } else if (value == 'meeting') {
                Navigator.pushNamed(context, '/schedule-meeting');
              }
            },
            icon: Icon(Icons.schedule),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'availability',
                child: Text('My Availability'),
              ),
              PopupMenuItem(
                value: 'meeting',
                child: Text('Schedule Meeting'),
              ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/auth');
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Task>>(
        stream: taskService.getTasks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            {return Center(child: CircularProgressIndicator());}
          if (snapshot.hasError)
            {return Center(child: Text('Something went wrong'));}

          final tasks = snapshot.data ?? [];

          if (tasks.isEmpty) {
            return Center(
              child: Text(
                'No tasks available',
                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              ),
            );
          }


          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 3 / 2.2,
              ),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final icon = _categoryIcons[task.category] ?? Icons.label;
                final bgColor = _categoryColors[task.category] ?? Colors.grey.shade200;

                return GestureDetector(
                  onTap: () => _showTaskDialog(task: task),
                  onLongPress: () => _confirmDelete(task),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    color: bgColor,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(icon, color: Colors.teal[700]),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  task.category,
                                  style: TextStyle(
                                    color: Colors.teal[900],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _formatTimestamp(task.timestamp),
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFFE0B2),
        onPressed: () => _showTaskDialog(),
        child: Icon(Icons.add),
      ),
    );
  }
}

