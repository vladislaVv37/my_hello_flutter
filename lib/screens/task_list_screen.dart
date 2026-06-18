import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import '../services/weather_service.dart';
import '../services/calendar_service.dart';
import 'add_task_screen.dart';
import 'task_detail_screen.dart';
import 'calendar_screen.dart';

class TaskListScreen extends StatefulWidget {
  final bool isDarkTheme;
  final ValueChanged<bool> onThemeChanged;
  final String initialCity;

  const TaskListScreen({
    super.key,
    required this.isDarkTheme,
    required this.onThemeChanged,
    required this.initialCity,
  });

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  List<Task> _tasks = [];
  bool _isLoading = true;
  WeatherData? _weather;
  bool _weatherLoading = true;
  late String _selectedCity;
  final CalendarService _calendarService = CalendarService();

  @override
  void initState() {
    super.initState();
    _selectedCity = widget.initialCity;
    _loadTasks();
    _loadWeather();
  }

  Future<void> _loadTasks() async {
    final tasks = await StorageService.loadTasks();
    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
    if (_tasks.isEmpty) {
      setState(() {
        _tasks = [
          Task(
            id: '1',
            title: 'Зробити домашнє завдання',
            description: 'Виконати практичну роботу з Flutter',
            category: 'school',
            priority: 'high',
            createdAt: DateTime(2026, 6, 15),
          ),
          Task(
            id: '2',
            title: 'Купити продукти',
            description: 'Молоко, хліб, яйця',
            category: 'personal',
            priority: 'low',
            isCompleted: true,
            createdAt: DateTime(2026, 6, 14),
          ),
          Task(
            id: '3',
            title: 'Зустріч з командою',
            description: 'Обговорити план проєкту',
            category: 'work',
            priority: 'medium',
            createdAt: DateTime(2026, 6, 16),
          ),
        ];
      });
      _saveTasks();
    }
  }

  Future<void> _loadWeather() async {
    setState(() { _weatherLoading = true; });
    try {
      final weather = await WeatherService.fetchWeather(_selectedCity);
      setState(() {
        _weather = weather;
        _weatherLoading = false;
      });
    } catch (e) {
      setState(() { _weatherLoading = false; });
    }
  }

  void _changeCity(String city) {
    setState(() { _selectedCity = city; });
    StorageService.saveCity(city);
    _loadWeather();
  }

  Future<void> _saveTasks() async {
    await StorageService.saveTasks(_tasks);
  }

  void _toggleTaskStatus(String id) {
    setState(() {
      final task = _tasks.firstWhere((t) => t.id == id);
      task.isCompleted = !task.isCompleted;
    });
    _saveTasks();
  }

  void _deleteTask(String id) {
    setState(() {
      _tasks.removeWhere((t) => t.id == id);
    });
    _saveTasks();
  }

  void _addTask(Task task) {
    setState(() {
      _tasks.add(task);
    });
    _saveTasks();
  }

  void _updateTask(Task updatedTask) {
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
      if (index != -1) {
        _tasks[index] = updatedTask;
      }
    });
    _saveTasks();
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

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  Future<void> _navigateToAddTask() async {
    final newTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );
    if (newTask != null) {
      _addTask(newTask);
    }
  }

  Future<void> _navigateToDetail(Task task) async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(task: task),
      ),
    );

    if (result == null) {
      _deleteTask(task.id);
    } else if (result is Task) {
      _updateTask(result);
    }
  }

  Future<void> _navigateToCalendar() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CalendarScreen(
          calendarService: _calendarService,
          tasks: _tasks,
        ),
      ),
    );
  }

  Future<void> _showDeleteDialog(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Видалити завдання?'),
        content: Text('Ви дійсно хочете видалити "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _deleteTask(task.id);
    }
  }

  void _showCityPicker() {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Оберіть місто'),
        children: WeatherService.cities.keys.map((city) {
          return SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
              _changeCity(city);
            },
            child: Text(
              city,
              style: TextStyle(
                fontWeight: city == _selectedCity ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildWeatherHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.isDarkTheme
              ? [Colors.blueGrey[800]!, Colors.blueGrey[900]!]
              : [Colors.blue[300]!, Colors.blue[500]!],
        ),
      ),
      child: _weatherLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _weather == null
              ? const Text('Помилка завантаження погоди',
                  style: TextStyle(color: Colors.white))
              : GestureDetector(
                  onTap: _showCityPicker,
                  child: Row(
                    children: [
                      Text(
                        _weather!.icon,
                        style: const TextStyle(fontSize: 32),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$_selectedCity: ${_weather!.temperature.round()}°C',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${_weather!.description}, вітер ${_weather!.windSpeed} км/г',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.location_on, color: Colors.white70, size: 20),
                    ],
                  ),
                ),
    );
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
            icon: const Icon(Icons.calendar_month),
            tooltip: 'Google Calendar',
            onPressed: _navigateToCalendar,
          ),
          IconButton(
            icon: Icon(widget.isDarkTheme ? Icons.light_mode : Icons.dark_mode),
            tooltip: widget.isDarkTheme ? 'Світла тема' : 'Темна тема',
            onPressed: () {
              widget.onThemeChanged(!widget.isDarkTheme);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildWeatherHeader(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _tasks.isEmpty
                    ? const Center(
                        child: Text(
                          'Немає завдань. Натисніть + щоб додати.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(8.0),
                        itemCount: _tasks.length,
                        itemBuilder: (context, index) {
                          final task = _tasks[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                vertical: 4.0, horizontal: 8.0),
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
                                'Створено: ${task.createdAt.day.toString().padLeft(2, '0')}.${task.createdAt.month.toString().padLeft(2, '0')}.${task.createdAt.year}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: _getPriorityColor(task.priority),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    _getCategoryIcon(task.category),
                                    color: Colors.blue,
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _showDeleteDialog(task),
                                  ),
                                ],
                              ),
                              onTap: () => _navigateToDetail(task),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddTask,
        child: const Icon(Icons.add),
      ),
    );
  }
}
