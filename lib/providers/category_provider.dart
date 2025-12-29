// lib/providers/category_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category.dart';
import '../services/database_service.dart';

class CategoryNotifier extends StateNotifier<List<Category>> {
  final DatabaseService _dbService = DatabaseService.instance;

  CategoryNotifier() : super([]) {
    loadCategories();
  }

  Future<void> loadCategories() async {
    state = await _dbService.readAllCategories();
  }

  Future<void> addCategory(String name) async {
    final newCategory = Category(name: name);
    await _dbService.createCategory(newCategory);
    await loadCategories(); // Reload to get the new list with ID
  }

  Future<void> updateCategory(Category category) async {
    await _dbService.updateCategory(category);
    await loadCategories();
  }

  Future<void> deleteCategory(int id) async {
    await _dbService.deleteCategory(id);
    await loadCategories();
  }
}

final categoryProvider =
    StateNotifierProvider<CategoryNotifier, List<Category>>((ref) {
  return CategoryNotifier();
});
