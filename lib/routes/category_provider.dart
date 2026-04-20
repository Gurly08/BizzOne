// category_provider.dart
import 'package:flutter/material.dart';
import '../models/category_model.dart';

class CategoryProvider with ChangeNotifier {
  List<Category> _categories = [
    Category(label: 'Makanan', value: 'makanan', icon: '🍱', color: 0xFFE57373),
    Category(label: 'Minuman', value: 'minuman', icon: '🥤', color: 0xFF64B5F6),
    Category(label: 'Sayuran', value: 'sayuran', icon: '🥦', color: 0xFF81C784),
    Category(label: 'Buah', value: 'buah', icon: '🍎', color: 0xFFFFB74D),
  ];

  List<Category> get categories => _categories;

  void addCategory(Category newCategory) {
    _categories.add(newCategory);
    notifyListeners();
  }

  void updateCategory(String value, Category updatedCategory) {
    final index = _categories.indexWhere((cat) => cat.value == value);
    if (index != -1) {
      _categories[index] = updatedCategory;
      notifyListeners();
    }
  }

  void deleteCategory(String value) {
    _categories.removeWhere((cat) => cat.value == value);
    notifyListeners();
  }

  Category? getCategoryByValue(String value) {
    return _categories.firstWhere((cat) => cat.value == value);
  }
}