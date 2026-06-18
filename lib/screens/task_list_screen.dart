import 'package:flutter/material.dart';
import '../models/task.dart';
import 'add_task_screen.dart';
import 'task_detail_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _tasks = [
      Task(
        id: '1',
        title: 'Зробити домашнє завдання',
        description: 'Виконати практичну роботу з Flutter',
        category: 'school',
        date: DateTime(2026, 6, 15),
      ),
      Task(
        id: '2',
        title: 'Купити продукти',
        description: 'Молоко, хліб, яйця',
        category: 'personal',
        isCompleted: true,
        date: DateTime(2026, 6, 14),
      ),
      Task(
        id: '3',
        title: 'Зустріч з командою',
        description: 'Обговорити план проєкту',
        category: 'work',
        date: DateTime(2026, 6, 16),
      ),
    ];
  }

  void _toggleTaskStatus(String id) {
    setState(() {
      final task = _tasks.firstWhere((t) => t.id == id);
      task.isCompleted = !task.isCompleted;
      debugPrint('Task "${task.title}" isCompleted: ${task.isCompleted}');
    });
  }

  void _deleteTask(String id) {
    setState(() {
      final task = _tasks.firstWhere((t) => t.id == id);
      debugPrint('Deleted task: "${task.title}"');
      _tasks.removeWhere((t) => t.id == id);
    });
  }

  void _addTask(Task task) {
    setState(() {
      _tasks.add(task);
      debugPrint('Added task: "${task.title}"');
    });
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'work':
        return Icons.work;
      case 'school':
        return Icons.school;
      default:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мої завдання'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          final task = _tasks[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
            child: ListTile(
              leading: Checkbox(
                value: task.isCompleted,
                onChanged: (value) {
                  _toggleTaskStatus(task.id);
                },
              ),
              title: Text(
                task.title,
                style: TextStyle(
                  decoration: task.isCompleted
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
              subtitle: Text(
                'Створено: ${task.date.day.toString().padLeft(2, '0')}.${task.date.month.toString().padLeft(2, '0')}.${task.date.year}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getCategoryIcon(task.category),
                    color: Colors.blue,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      _deleteTask(task.id);
                    },
                  ),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TaskDetailScreen(task: task),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newTask = await Navigator.push<Task>(
            context,
            MaterialPageRoute(builder: (context) => const AddTaskScreen()),
          );
          if (newTask != null) {
            _addTask(newTask);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
