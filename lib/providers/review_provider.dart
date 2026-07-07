import 'package:flutter/material.dart';
import '../models/review.dart';
import '../services/api_service.dart';

class ReviewProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Review> _reviews = [];
  bool _isLoading = false;

  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;

  Future<void> fetchReviews(int destinationId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.get('/destinations/$destinationId/reviews');
      if (response['success'] == true) {
        _reviews = (response['data'] as List)
            .map((json) => Review.fromJson(json))
            .toList();
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createReview(int destinationId, double rating, String comment) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.post('/reviews', {
        'destination_id': destinationId,
        'rating': rating,
        'comment': comment,
      }, requiresAuth: true);
      
      // Refresh reviews after adding
      await fetchReviews(destinationId);
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteReview(int reviewId, int destinationId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.delete('/reviews/$reviewId', requiresAuth: true);
      await fetchReviews(destinationId);
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}
