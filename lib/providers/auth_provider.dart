// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoggedIn  = false;
  bool _isLoading   = false;
  String? _errorMessage;

  bool get isLoggedIn    => _isLoggedIn;
  bool get isLoading     => _isLoading;
  String? get errorMessage => _errorMessage;

  // ── Check session on app start ─────────────────────────────────
  Future<void> checkSession() async {
    _isLoggedIn = await _authService.isLoggedIn();
    notifyListeners();
  }

  // ── Login ──────────────────────────────────────────────────────
  Future<bool> login(String username, String password) async {
    _errorMessage = null;
    _isLoading    = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600)); // slight delay for UX

    final success = await _authService.login(username, password);

    _isLoading  = false;
    _isLoggedIn = success;

    if (!success) {
      _errorMessage = 'Incorrect username or password.\n'
          'Username: admin   Password: admin123';
    }

    notifyListeners();
    return success;
  }

  // ── Logout ─────────────────────────────────────────────────────
  Future<void> logout() async {
    await _authService.logout();
    _isLoggedIn   = false;
    _errorMessage = null;
    notifyListeners();
  }
}
