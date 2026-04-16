import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../models/client.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final StorageService _storage = StorageService();
  Client? _currentUser;
  bool _isLoading = false;

  Client? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  Future<bool> register(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    final response = await _api.register(data);
    _isLoading = false;
    if (response.success && response.data != null) {
      _currentUser = response.data;
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    final response = await _api.login(email, password);
    _isLoading = false;
    if (response.success && response.data != null) {
      _currentUser = response.data;
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  Future<void> loadUser() async {
    final userId = await _storage.getUserId();
    if (userId != null) {
      final response = await _api.getProfile(userId);
      if (response.success && response.data != null) {
        _currentUser = response.data;
        notifyListeners();
      }
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    final response = await _api.updateProfile(data);
    _isLoading = false;
    if (response.success && response.data != null) {
      _currentUser = response.data;
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    await _api.logout();
    _currentUser = null;
    notifyListeners();
  }
}
