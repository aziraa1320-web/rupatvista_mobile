import 'package:flutter/material.dart';
import '../models/favorite.dart';
import '../services/api_service.dart';

class FavoriteProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Favorite> _favorites = [];
  bool _isLoading = false;

  List<Favorite> get favorites => _favorites;
  bool get isLoading => _isLoading;

  Future<void> fetchFavorites() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.get('/favorites', requiresAuth: true);
      if (response['success'] == true) {
        _favorites = (response['data'] as List)
            .map((json) => Favorite.fromJson(json))
            .toList();
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isFavorite(int destinationId) {
    return _favorites.any((fav) => fav.destinationId == destinationId);
  }

  Favorite? getFavorite(int destinationId) {
    try {
      return _favorites.firstWhere((fav) => fav.destinationId == destinationId);
    } catch (e) {
      return null;
    }
  }

  Future<void> toggleFavorite(int destinationId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final existingFavorite = getFavorite(destinationId);
      
      if (existingFavorite != null) {
        // Remove favorite
        await _apiService.delete('/favorites/${existingFavorite.id}', requiresAuth: true);
      } else {
        // Add favorite
        await _apiService.post('/favorites', {
          'destination_id': destinationId,
        }, requiresAuth: true);
      }
      
      // Refresh list
      await fetchFavorites();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}
