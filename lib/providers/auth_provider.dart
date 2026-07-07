import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.role == 'admin';

  Future<void> checkToken() async {
    _isLoading = true;
    notifyListeners();

    try {
      final isTokenValid = await _authService.isLoggedIn();
      if (isTokenValid) {
        // Load local user data first for fast startup
        _user = await _authService.getUser();
        // Validate token with API and sync latest role/data from server
        await fetchProfile();
      }
    } catch (e) {
      // Token is invalid or expired — clear all local data
      await _authService.clearAll();
      _user = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.post('/login', {
        'email': email,
        'password': password,
      });

      if (response['success'] == true) {
        final userData = response['data']['user'];
        final token = response['data']['access_token'];

        _user = User.fromJson(userData);
        await _authService.saveToken(token);
        await _authService.saveUser(_user!);
      } else {
        throw Exception(response['message'] ?? 'Login gagal');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> register(String name, String email, String password, String passwordConfirmation) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.post('/register', {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Registrasi gagal');
      }
      // Tidak simpan token/session — pengguna harus login manual
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    // Langsung clear local data tanpa menunggu API (hindari spinner yang tidak berhenti)
    try {
      await _apiService
          .post('/logout', {}, requiresAuth: true)
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      // Abaikan error — local data tetap dihapus
    }

    await _authService.clearAll();
    _user = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchProfile() async {
    try {
      final response = await _apiService.get('/profile', requiresAuth: true);
      if (response['success'] == true) {
        _user = User.fromJson(response['data']);
        await _authService.saveUser(_user!);
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProfile(String name, String email) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.put('/profile', {
        'name': name,
        'email': email,
      }, requiresAuth: true);

      if (response['success'] == true) {
        _user = User.fromJson(response['data']);
        await _authService.saveUser(_user!);
      } else {
         throw Exception(response['message'] ?? 'Update profil gagal');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }
}
