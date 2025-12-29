// DEVELOPER NOTE: How to fix the "Multiple heroes share the same tag" error.
//
// This exception is almost always caused by having multiple FloatingActionButtons (FABs)
// visible in the widget tree at the same time without unique heroTags. For example, during a
// page transition from a screen with a FAB to another screen with a FAB.
//
// While this error might appear when this TaskListItem is on screen, the fix is NOT in this file.
// The fix is to find every Scaffold that uses a FloatingActionButton in your app and give it a
// unique heroTag.
//
// EXAMPLE FIX:
//
// 1. In your `tasks_screen.dart` file:
//    floatingActionButton: FloatingActionButton(
//      heroTag: 'fab_tasks', // <-- Add this unique tag
//      onPressed: () { /* ... */ },
//      child: const Icon(Icons.add),
//    ),
//
// 2. In your `categories_screen.dart` file:
//    floatingActionButton: FloatingActionButton(
//      heroTag: 'fab_categories', // <-- Add a DIFFERENT unique tag
//      onPressed: () { /* ... */ },
//      child: const Icon(Icons.add),
//    ),
//
// 3. If `add_edit_task_screen.dart` has a FAB, give it a unique tag too.
//
// Applying this change to all your FABs will resolve the exception.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../models/category.dart';
import '../providers/category_provider.dart';
import '../providers/task_provider.dart';
import '../screens/add_edit_task_screen.dart';

class TaskListItem extends ConsumerWidget {
  final Task task;

  const TaskListItem({super.key, required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final isCompleted = task.isCompleted;

    // Find the category name for the task
    final categories = ref.watch(categoryProvider);
    final category = categories.firstWhere(
      (c) => c.id == task.categoryId,
      orElse: () => Category(id: null, name: 'Uncategorized'),
    );

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        ref.read(taskProvider.notifier).deleteTask(task.id);
        ScaffoldMessenger.of(context)
          ..removeCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Task deleted.')));
      },
      background: Container(
        color: Colors.red.shade900,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: ListTile(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => AddEditTaskScreen(task: task)),
        ),
        leading: Checkbox(
          value: isCompleted,
          onChanged: (value) =>
              ref.read(taskProvider.notifier).toggleTaskStatus(task.id),
        ),
        title: Text(
          task.title,
          style: textTheme.bodyLarge?.copyWith(
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: isCompleted ? Colors.grey : Colors.white,
          ),
        ),
        subtitle: Row(
          children: [
            Text('Due: ${DateFormat.yMMMd().format(task.dueDate)}',
                style: textTheme.bodySmall),
            const SizedBox(width: 8),
            // Category Chip
            if (task.categoryId != null)
              Chip(
                label: Text(category.name),
                padding: EdgeInsets.zero,
                labelStyle:
                    const TextStyle(fontSize: 10, color: Colors.white70),
                backgroundColor: Colors.white.withOpacity(0.1),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        trailing: Icon(
          Icons.circle,
          size: 12,
          color: task.priority == Priority.High
              ? Colors.red.shade400
              : task.priority == Priority.Medium
                  ? Colors.yellow.shade600
                  : Colors.green.shade400,
        ),
      ),
    );
  }
}
