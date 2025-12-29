// lib/screens/tasks_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category.dart';
import '../providers/task_provider.dart';
import '../providers/category_provider.dart';
import '../widgets/task_list_item.dart';
import 'add_edit_task_screen.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredTasks = ref.watch(filteredTasksProvider);
    final categories = ref.watch(categoryProvider);
    final selectedCategoryId = ref.watch(taskCategoryFilterProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Task Manager'),
          bottom: TabBar(
            onTap: (index) => ref
                .read(taskStatusFilterProvider.notifier)
                .state = TaskFilter.values[index],
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Pending'),
              Tab(text: 'Completed')
            ],
            indicatorColor: Colors.white,
            indicatorWeight: 1.0,
          ),
        ),
        body: Column(
          children: [
            // Category Filter Bar
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: categories.length + 1,
                itemBuilder: (context, index) {
                  final bool isAllCategory = index == 0;
                  final Category? category =
                      isAllCategory ? null : categories[index - 1];
                  final bool isSelected = selectedCategoryId == category?.id;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Text(isAllCategory ? 'All' : category!.name),
                      selected: isSelected,
                      onSelected: (selected) {
                        ref.read(taskCategoryFilterProvider.notifier).state =
                            category?.id;
                      },
                      selectedColor: Colors.white,
                      labelStyle: TextStyle(
                          color: isSelected ? Colors.black : Colors.white),
                    ),
                  );
                },
              ),
            ),
            // Task List
            Expanded(
              child: filteredTasks.isEmpty
                  ? const Center(child: Text('No tasks here!'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      itemCount: filteredTasks.length,
                      itemBuilder: (context, index) =>
                          TaskListItem(task: filteredTasks[index]),
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'fab_tasks_screen', // <-- FIX: Added unique Hero tag
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
          ),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
