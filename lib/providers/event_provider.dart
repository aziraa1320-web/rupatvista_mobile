import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/api_service.dart';

class EventProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Event> _events = [];
  bool _isLoading = false;

  List<Event> get events => _events;
  bool get isLoading => _isLoading;

  Future<void> fetchEvents() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.get('/events');
      if (response['success'] == true) {
        _events = (response['data'] as List)
            .map((json) => Event.fromJson(json))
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
  Future<void> createEvent(Map<String, dynamic> data, {String? imagePath}) async {
    try {
      await _apiService.postMultipart(
        '/events',
        data,
        filePath: imagePath,
        fileKey: 'image',
        requiresAuth: true,
      );
      await fetchEvents();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateEvent(int id, Map<String, dynamic> data, {String? imagePath}) async {
    try {
      if (imagePath != null && imagePath.isNotEmpty) {
        final multipartData = Map<String, dynamic>.from(data);
        multipartData['_method'] = 'PUT';
        await _apiService.postMultipart(
          '/events/$id',
          multipartData,
          filePath: imagePath,
          fileKey: 'image',
          requiresAuth: true,
        );
      } else {
        await _apiService.put('/events/$id', data, requiresAuth: true);
      }
      await fetchEvents();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteEvent(int id) async {
    try {
      await _apiService.delete('/events/$id', requiresAuth: true);
      await fetchEvents();
    } catch (e) {
      rethrow;
    }
  }
}
