const String tableTasks = 'tasks';

enum Priority { Low, Medium, High }

class TaskFields {
  static final List<String> values = [
    id, title, description, dueDate, priority, isCompleted, categoryId, reminderEnabled
  ];

  static const String id = '_id';
  static const String title = 'title';
  static const String description = 'description';
  static const String dueDate = 'dueDate';
  static const String priority = 'priority';
  static const String isCompleted = 'isCompleted';
  static const String categoryId = 'categoryId';
  static const String reminderEnabled = 'reminderEnabled';
}

class Task {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final Priority priority;
  final bool isCompleted;
  final int? categoryId;
  final bool reminderEnabled;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.priority = Priority.Medium,
    this.isCompleted = false,
    this.categoryId,
    this.reminderEnabled = false,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    Priority? priority,
    bool? isCompleted,
    int? categoryId,
    bool? reminderEnabled,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      categoryId: categoryId ?? this.categoryId,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      TaskFields.id: id,
      TaskFields.title: title,
      TaskFields.description: description,
      TaskFields.dueDate: dueDate.toIso8601String(),
      TaskFields.priority: priority.index,
      TaskFields.isCompleted: isCompleted ? 1 : 0,
      TaskFields.categoryId: categoryId,
      TaskFields.reminderEnabled: reminderEnabled ? 1 : 0,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map[TaskFields.id] as String,
      title: map[TaskFields.title] as String,
      description: map[TaskFields.description] as String? ?? '',
      dueDate: DateTime.parse(map[TaskFields.dueDate] as String),
      priority: Priority.values[map[TaskFields.priority] as int],
      isCompleted: map[TaskFields.isCompleted] == 1,
      categoryId: map[TaskFields.categoryId] as int?,
      // Handles the case where the column might be null in older DB versions before it was added
      reminderEnabled: (map[TaskFields.reminderEnabled] as int? ?? 0) == 1,
    );
  }
}