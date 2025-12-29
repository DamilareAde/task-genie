// lib/providers/task_filter_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import 'task_provider.dart';

enum TaskFilter { all, pending, completed }

// Provider to hold the current filter state
final taskFilterProvider = StateProvider<TaskFilter>((ref) => TaskFilter.all);

// Provider that returns the filtered list of tasks based on the current filter
final filteredTasksProvider = Provider<List<Task>>((ref) {
  final filter = ref.watch(taskFilterProvider);
  final tasks = ref.watch(taskProvider);

  switch (filter) {
    case TaskFilter.pending:
      return tasks.where((task) => !task.isCompleted).toList();
    case TaskFilter.completed:
      return tasks.where((task) => task.isCompleted).toList();
    case TaskFilter.all:
      return tasks;
  }
});
