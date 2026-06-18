import 'dart:convert';

class Task {
  final String id;
  String title;
  String description;
  bool isCompleted;
  final DateTime createdAt;
  String category;
  String priority;
  DateTime? deadline;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    this.category = 'personal',
    this.priority = 'medium',
    this.deadline,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    String? title,
    String? description,
    bool? isCompleted,
    String? category,
    String? priority,
    DateTime? deadline,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      deadline: deadline ?? this.deadline,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'category': category,
      'priority': priority,
      'deadline': deadline?.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
      category: json['category'] ?? 'personal',
      priority: json['priority'] ?? 'medium',
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  static String encodeList(List<Task> tasks) {
    return jsonEncode(tasks.map((t) => t.toJson()).toList());
  }

  static List<Task> decodeList(String jsonString) {
    final List<dynamic> list = jsonDecode(jsonString);
    return list.map((item) => Task.fromJson(item)).toList();
  }
}
