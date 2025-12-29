import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

enum TaskFilter { all, pending, completed }
final taskStatusFilterProvider = StateProvider<TaskFilter>((ref) => TaskFilter.all);
final taskCategoryFilterProvider = StateProvider<int?>((ref) => null);

class TaskNotifier extends StateNotifier<List<Task>> {
  final DatabaseService _dbService = DatabaseService.instance;
  final NotificationService _notificationService = NotificationService();

  TaskNotifier() : super([]) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    state = await _dbService.readAllTasks();
  }

  Future<void> addTask(Task task) async {
    await _dbService.createTask(task);
    if (task.reminderEnabled && task.dueDate.isAfter(DateTime.now())) {
      _notificationService.scheduleNotification(
        id: task.id.hashCode,
        title: 'Task Due: ${task.title}',
        body: task.description.isNotEmpty ? task.description : 'Your task is due now!',
        scheduledTime: task.dueDate,
      );
    }
    await loadTasks();
  }

  Future<void> updateTask(Task task) async {
    await _dbService.updateTask(task);
    await _notificationService.cancelNotification(task.id.hashCode);
    if (task.reminderEnabled && task.dueDate.isAfter(DateTime.now())) {
      _notificationService.scheduleNotification(
        id: task.id.hashCode,
        title: 'Task Due: ${task.title}',
        body: task.description.isNotEmpty ? task.description : 'Your task is due now!',
        scheduledTime: task.dueDate,
      );
    }
    await loadTasks();
  }

  Future<void> deleteTask(String id) async {
    await _notificationService.cancelNotification(id.hashCode);
    await _dbService.deleteTask(id);
    await loadTasks();
  }

  Future<void> toggleTaskStatus(String id) async {
    final task = state.firstWhere((t) => t.id == id);
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
    // When a task is marked complete, cancel its pending notification
    if (updatedTask.isCompleted) {
       await _notificationService.cancelNotification(updatedTask.id.hashCode);
    }
    await _dbService.updateTask(updatedTask);
    await loadTasks();
  }
}

final taskProvider = StateNotifierProvider<TaskNotifier, List<Task>>((ref) {
  return TaskNotifier();
});

final filteredTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(taskProvider);
  final statusFilter = ref.watch(taskStatusFilterProvider);
  final categoryFilter = ref.watch(taskCategoryFilterProvider);

  List<Task> categoryFilteredTasks = (categoryFilter == null)
      ? tasks
      : tasks.where((task) => task.categoryId == categoryFilter).toList();

  switch (statusFilter) {
    case TaskFilter.pending:
      return categoryFilteredTasks.where((task) => !task.isCompleted).toList();
    case TaskFilter.completed:
      return categoryFilteredTasks.where((task) => task.isCompleted).toList();
    case TaskFilter.all:
    return categoryFilteredTasks;
  }
});