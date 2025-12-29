import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'tasks_screen.dart';
import 'categories_screen.dart';

// Provider to manage the selected index of the BottomNavigationBar
final navIndexProvider = StateProvider<int>((ref) => 0);

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  final List<Widget> _screens = const [
    TasksScreen(),
    CategoriesScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navIndexProvider);

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) => ref.read(navIndexProvider.notifier).state = index,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category_outlined),
            label: 'Categories',
          ),
        ],
        // --- FIX: The hardcoded colors below were removed ---
        // backgroundColor: Colors.black, <-- REMOVED
        // selectedItemColor: Colors.white, <-- REMOVED
        // unselectedItemColor: Colors.grey.shade600, <-- REMOVED
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
