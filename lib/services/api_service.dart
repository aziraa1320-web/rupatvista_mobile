import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants.dart';
import 'auth_service.dart';

class ApiService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _getHeaders({bool requiresAuth = false}) async {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requiresAuth) {
      final token = await _authService.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      String errorMessage = 'Terjadi kesalahan pada server.';
      try {
        final body = jsonDecode(response.body);
        if (body['message'] != null) {
          errorMessage = body['message'];
        }
        
        // Handle Laravel Sanctum Unauthenticated message
        if (response.statusCode == 401 && errorMessage == 'Unauthenticated.') {
          _authService.clearAll();
          errorMessage = 'Sesi telah berakhir. Silakan login kembali.';
        } else if (response.statusCode == 401 && errorMessage == 'Terjadi kesalahan pada server.') {
          _authService.clearAll();
          errorMessage = 'Sesi telah berakhir. Silakan login kembali.';
        }
      } catch (e) {
         if (response.statusCode == 401) {
           _authService.clearAll();
           errorMessage = 'Sesi telah berakhir. Silakan login kembali.';
         } else {
           errorMessage = 'Gagal memproses data. Status code: ${response.statusCode}';
         }
      }
      throw Exception(errorMessage);
    }
  }

  Future<dynamic> get(String endpoint, {bool requiresAuth = false}) async {
    try {
      final headers = await _getHeaders(requiresAuth: requiresAuth);
      final response = await http
          .get(Uri.parse('${AppConstants.baseUrl}$endpoint'), headers: headers)
          .timeout(const Duration(seconds: 15));
      return _handleResponse(response);
    } on TimeoutException {
      throw Exception('Koneksi timeout. Periksa server dan jaringan Anda.');
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> data, {bool requiresAuth = false}) async {
    try {
      final headers = await _getHeaders(requiresAuth: requiresAuth);
      final response = await http
          .post(
            Uri.parse('${AppConstants.baseUrl}$endpoint'),
            headers: headers,
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 15));
      return _handleResponse(response);
    } on TimeoutException {
      throw Exception('Koneksi timeout. Periksa server dan jaringan Anda.');
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> data, {bool requiresAuth = false}) async {
    try {
      final headers = await _getHeaders(requiresAuth: requiresAuth);
      final response = await http
          .put(
            Uri.parse('${AppConstants.baseUrl}$endpoint'),
            headers: headers,
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 15));
      return _handleResponse(response);
    } on TimeoutException {
      throw Exception('Koneksi timeout. Periksa server dan jaringan Anda.');
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<dynamic> delete(String endpoint, {bool requiresAuth = false}) async {
    try {
      final headers = await _getHeaders(requiresAuth: requiresAuth);
      final response = await http
          .delete(Uri.parse('${AppConstants.baseUrl}$endpoint'), headers: headers)
          .timeout(const Duration(seconds: 15));
      return _handleResponse(response);
    } on TimeoutException {
      throw Exception('Koneksi timeout. Periksa server dan jaringan Anda.');
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<dynamic> postMultipart(
    String endpoint,
    Map<String, dynamic> data, {
    String? filePath,
    String fileKey = 'image',
    bool requiresAuth = false,
  }) async {
    try {
      final headers = await _getHeaders(requiresAuth: requiresAuth);
      // Remove content-type header because http.MultipartRequest handles it automatically with a boundary
      headers.remove('Content-Type');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConstants.baseUrl}$endpoint'),
      );

      request.headers.addAll(headers);

      // Add fields
      data.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      // Add file if it exists
      if (filePath != null && filePath.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath(fileKey, filePath));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      return _handleResponse(response);
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }
}
