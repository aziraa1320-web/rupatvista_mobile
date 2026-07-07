import 'package:flutter/material.dart';
import '../models/destination.dart';
import '../services/api_service.dart';

class DestinationProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Destination> _destinations = [];
  Destination? _selectedDestination;
  bool _isLoading = false;

  List<Destination> get destinations => _destinations;
  Destination? get selectedDestination => _selectedDestination;
  bool get isLoading => _isLoading;

  List<Destination> get popularDestinations {
    // Basic mock logic: return top 5 by average rating or just first 5
    var sorted = List<Destination>.from(_destinations);
    sorted.sort((a, b) => b.averageRating.compareTo(a.averageRating));
    return sorted.take(5).toList();
  }

  Future<void> fetchDestinations() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.get('/destinations');
      if (response['success'] == true) {
        _destinations = (response['data'] as List)
            .map((json) => Destination.fromJson(json))
            .toList();
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchDestinationDetail(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.get('/destinations/$id');
      if (response['success'] == true) {
        _selectedDestination = Destination.fromJson(response['data']);
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Admin methods
  Future<void> createDestination(Map<String, dynamic> data, {String? imagePath}) async {
    try {
      await _apiService.postMultipart(
        '/destinations',
        data,
        filePath: imagePath,
        fileKey: 'image',
        requiresAuth: true,
      );
      await fetchDestinations();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateDestination(int id, Map<String, dynamic> data, {String? imagePath}) async {
    try {
      if (imagePath != null && imagePath.isNotEmpty) {
        final multipartData = Map<String, dynamic>.from(data);
        multipartData['_method'] = 'PUT';
        await _apiService.postMultipart(
          '/destinations/$id',
          multipartData,
          filePath: imagePath,
          fileKey: 'image',
          requiresAuth: true,
        );
      } else {
        await _apiService.put('/destinations/$id', data, requiresAuth: true);
      }
      await fetchDestinations();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteDestination(int id) async {
    try {
      await _apiService.delete('/destinations/$id', requiresAuth: true);
      await fetchDestinations();
    } catch (e) {
      rethrow;
    }
  }
}
