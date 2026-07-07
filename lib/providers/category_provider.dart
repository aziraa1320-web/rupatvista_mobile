import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/api_service.dart';

class CategoryProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Category> _categories = [];
  bool _isLoading = false;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;

  Future<void> fetchCategories() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.get('/categories');
      if (response['success'] == true) {
        _categories = (response['data'] as List)
            .map((json) => Category.fromJson(json))
            .toList();
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Admin methods
  Future<void> createCategory(Map<String, dynamic> data) async {
    try {
      await _apiService.post('/categories', data, requiresAuth: true);
      await fetchCategories();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateCategory(int id, Map<String, dynamic> data) async {
    try {
      await _apiService.put('/categories/$id', data, requiresAuth: true);
      await fetchCategories();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _apiService.delete('/categories/$id', requiresAuth: true);
      await fetchCategories();
    } catch (e) {
      rethrow;
    }
  }
}
