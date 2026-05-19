// lib/auth_service.dart
//
// ─────────────────────────────────────────────────────────────────
//  PREDEFINED CREDENTIALS  — no sign-up needed, no internet needed
// ─────────────────────────────────────────────────────────────────
//  Username : admin
//  Password : admin123
// ─────────────────────────────────────────────────────────────────
//  To change them, just edit the two constants below.
// ─────────────────────────────────────────────────────────────────

import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // ── Predefined credentials ─────────────────────────────────────
  static const String _validUsername = 'admin';
  static const String _validPassword = 'admin123';

  // SharedPreferences key to persist login session
  static const String _sessionKey = 'is_logged_in';

  // ── Login ──────────────────────────────────────────────────────
  Future<bool> login(String username, String password) async {
    final trimUser = username.trim().toLowerCase();
    final trimPass = password.trim();

    if (trimUser == _validUsername && trimPass == _validPassword) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_sessionKey, true);
      return true;
    }
    return false;
  }

  // ── Logout ─────────────────────────────────────────────────────
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sessionKey, false);
  }

  // ── Check if already logged in (auto-login on restart) ─────────
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_sessionKey) ?? false;
  }

  // ── Expose credentials for display (for MAD demo) ──────────────
  static String get defaultUsername => _validUsername;
  static String get defaultPassword => _validPassword;
}
