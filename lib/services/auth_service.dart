import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tiny local-auth service using SharedPreferences.
/// Stores:
/// - users_db: {"email":"sha256(password)", ...}
/// - current_user: "email"
class AuthService {
  static const _usersKey = 'users_db';
  static const _currentUserKey = 'current_user';

  // Load entire user map from storage
  static Future<Map<String, String>> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_usersKey);
    if (data == null || data.isEmpty) return {};
    final Map<String, dynamic> raw = json.decode(data);
    return raw.map((k, v) => MapEntry(k, v.toString()));
  }

  // Save entire user map
  static Future<void> _saveUsers(Map<String, String> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, json.encode(users));
  }

  static String _hash(String input) =>
      sha256.convert(utf8.encode(input)).toString();

  /// Create a new user and log them in.
  /// Returns null on success; otherwise an error string.
  static Future<String?> signup(String email, String password) async {
    final e = email.trim().toLowerCase();
    final users = await _loadUsers();
    if (users.containsKey(e)) {
      return 'User already exists';
    }
    users[e] = _hash(password);
    await _saveUsers(users);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, e);
    return null;
  }

  /// Validate credentials and log in.
  /// Returns null on success; otherwise an error string.
  static Future<String?> login(String email, String password) async {
    final e = email.trim().toLowerCase();
    final users = await _loadUsers();
    if (!users.containsKey(e)) {
      return 'User not found';
    }
    if (users[e] != _hash(password)) {
      return 'Invalid password';
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, e);
    return null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  static Future<String?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }
}
