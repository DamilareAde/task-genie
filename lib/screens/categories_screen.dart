import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category.dart';
import '../providers/category_provider.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  // --- UI UPGRADE: Replaced the old dialog with a modern Bottom Sheet ---
  void _showCategoryBottomSheet(BuildContext context, WidgetRef ref,
      {Category? category}) {
    final controller = TextEditingController(text: category?.name ?? '');
    final isEditing = category != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows the sheet to resize for the keyboard
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        // This padding moves the sheet up when the keyboard appears
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 24,
          left: 24,
          right: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEditing ? 'Edit Category' : 'New Category',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Category Name'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              child: const Text('Save'),
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  if (isEditing) {
                    ref
                        .read(categoryProvider.notifier)
                        .updateCategory(category.copyWith(name: name));
                  } else {
                    ref.read(categoryProvider.notifier).addCategory(name);
                  }
                  Navigator.of(context).pop();
                }
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Categories')),
      body: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return ListTile(
            title: Text(category.name),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => ref
                  .read(categoryProvider.notifier)
                  .deleteCategory(category.id!),
            ),
            onTap: () =>
                _showCategoryBottomSheet(context, ref, category: category),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_categories_screen', // <-- FIX: Added unique Hero tag
        onPressed: () => _showCategoryBottomSheet(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}
