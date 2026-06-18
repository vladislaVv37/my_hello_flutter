class Task {
  final String id;
  final String title;
  final String description;
  bool isCompleted;
  final String category;
  final DateTime date;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    this.category = 'personal',
    DateTime? date,
  }) : date = date ?? DateTime.now();
}
