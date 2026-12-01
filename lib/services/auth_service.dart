import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthResult {
  final bool success;
  final String message;

  const AuthResult({required this.success, required this.message});
}

class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';

  Future<Map<String, String>> _getUsersMap(SharedPreferences prefs) async {
    final String? usersJson = prefs.getString(_usersKey);
    if (usersJson == null || usersJson.isEmpty) {
      return {};
    }
    try {
      final Map<String, dynamic> decoded = jsonDecode(usersJson);
      return decoded.map((key, value) => MapEntry(key, value.toString()));
    } catch (_) {
      return {};
    }
  }

  Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null && user.isNotEmpty;
  }

  Future<AuthResult> signUp(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _getUsersMap(prefs);

    final cleanUsername = username.trim();
    if (users.containsKey(cleanUsername)) {
      return const AuthResult(
        success: false,
        message: "Username already exists",
      );
    }

    users[cleanUsername] = password;
    await prefs.setString(_usersKey, jsonEncode(users));
    await prefs.setString(_currentUserKey, cleanUsername);
    return const AuthResult(
      success: true,
      message: "Account created",
    );
  }

  Future<AuthResult> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _getUsersMap(prefs);

    final cleanUsername = username.trim();
    if (users.containsKey(cleanUsername) && users[cleanUsername] == password) {
      await prefs.setString(_currentUserKey, cleanUsername);
      return const AuthResult(
        success: true,
        message: "Login successful",
      );
    }

    return const AuthResult(
      success: false,
      message: "Wrong username or password",
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }
}
