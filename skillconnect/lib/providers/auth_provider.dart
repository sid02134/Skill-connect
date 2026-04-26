import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../utils/helpers.dart';

/// SkillConnect — Auth Provider
///
/// Manages authentication state: user, token, login/signup/logout.

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _token != null && _user != null;
  String get homeRoute => _user?.role == 'worker' ? '/worker-home' : '/home';

  /// Try to auto-login using stored token on app startup.
  Future<bool> tryAutoLogin() async {
    final storedToken = await Helpers.getToken();
    if (storedToken == null) return false;

    try {
      final user = await _authService.getProfile(storedToken);
      _token = storedToken;
      _user = user;
      notifyListeners();
      return true;
    } catch (_) {
      await Helpers.clearToken();
      return false;
    }
  }

  /// Login with email and password.
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _authService.login(email, password);
      await Helpers.saveToken(token);
      _token = token;

      // Fetch user profile
      _user = await _authService.getProfile(token);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Register a new user.
  Future<bool> signup(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signup(data);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout and clear stored token.
  Future<void> logout() async {
    _user = null;
    _token = null;
    await Helpers.clearToken();
    notifyListeners();
  }

  /// Clear error message (e.g., after showing a snackbar).
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
