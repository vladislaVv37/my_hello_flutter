import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/calendar_service.dart';

class CalendarScreen extends StatefulWidget {
  final CalendarService calendarService;
  final List<Task> tasks;

  const CalendarScreen({
    super.key,
    required this.calendarService,
    required this.tasks,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  List<CalendarEvent> _events = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.calendarService.isAuthorized) {
      _loadEvents();
    }
  }

  Future<void> _loadEvents() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final events = await widget.calendarService.getEvents();
      setState(() { _events = events; _isLoading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  Future<void> _addTaskToCalendar(Task task) async {
    final success = await widget.calendarService.addTaskToCalendar(task);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success
              ? 'Завдання "${task.title}" додано до календаря'
              : 'Помилка додавання до календаря'),
        ),
      );
      if (success) _loadEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Calendar'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: !widget.calendarService.isAuthorized
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_month, size: 80, color: Colors.blue),
                    const SizedBox(height: 24),
                    const Text(
                      'Google Calendar API',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Для інтеграції з Google Calendar необхідно:\n\n'
                      '1. Створити OAuth клієнт у Google Cloud Console\n'
                      '2. Налаштувати OAuth Consent Screen\n'
                      '3. Додати пакети googleapis та google_sign_in\n'
                      '4. Авторизуватися через Google Sign-In',
                      style: TextStyle(fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Потрібен OAuth Client ID з Google Cloud Console'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.login),
                      label: const Text('Увійти через Google'),
                    ),
                    const SizedBox(height: 32),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text(
                      'Завдання для додавання в календар:',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: widget.tasks.length,
                        itemBuilder: (context, index) {
                          final task = widget.tasks[index];
                          return ListTile(
                            leading: Icon(
                              task.isCompleted
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: task.isCompleted ? Colors.green : Colors.grey,
                            ),
                            title: Text(task.title),
                            subtitle: Text(task.description),
                            trailing: IconButton(
                              icon: const Icon(Icons.calendar_today, color: Colors.blue),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Авторизуйтеся для додавання в календар'),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            )
          : _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(child: Text('Помилка: $_error'))
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.event, color: Colors.blue),
                              const SizedBox(width: 8),
                              Text(
                                'Подій: ${_events.length}',
                                style: const TextStyle(fontSize: 18),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.refresh),
                                onPressed: _loadEvents,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: _events.isEmpty
                              ? const Center(child: Text('Немає подій'))
                              : ListView.builder(
                                  itemCount: _events.length,
                                  itemBuilder: (context, index) {
                                    final event = _events[index];
                                    return Card(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 4),
                                      child: ListTile(
                                        leading: const Icon(Icons.event,
                                            color: Colors.blue),
                                        title: Text(event.summary),
                                        subtitle: Text(
                                          '${event.start.day}.${event.start.month}.${event.start.year} '
                                          '${event.start.hour}:${event.start.minute.toString().padLeft(2, '0')}',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
    );
  }
}
