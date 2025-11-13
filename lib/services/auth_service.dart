import 'dart:convert';
import 'dart:developer' as developer;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import '../models/user.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  final ApiService _apiService = ApiService();

  // Authentication methods
  Future<Map<String, dynamic>> login(String email, String password) async {
    developer.log('AuthService login attempt for: $email', name: 'AuthService');
    try {
      final response = await _apiService.login(email, password);

      developer.log('AuthService login response: $response', name: 'AuthService');

      if (response['success'] == true) {
        final token = response['token'];
        final userData = response['user'];

        developer.log('Saving token and user data', name: 'AuthService');

        // Save token and user data
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, token);
        await prefs.setString(_userKey, jsonEncode(userData));

        return response;
      } else {
        throw Exception(response['message'] ?? 'Login failed');
      }
    } catch (e) {
      developer.log('AuthService login error: $e', name: 'AuthService', error: e);
      throw Exception('Login failed: $e');
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final response = await _apiService.register(userData);

      if (response['success'] == true) {
        return response;
      } else {
        throw Exception(response['message'] ?? 'Registration failed');
      }
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  // Session management
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);

    if (userJson != null) {
      try {
        final userData = jsonDecode(userJson);
        return User.fromJson(userData);
      } catch (e) {
        // Invalid user data, clear it
        await logout();
        return null;
      }
    }
    return null;
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    final user = await getCurrentUser();
    return token != null && user != null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  // Token validation (optional - for future use)
  Future<bool> validateToken() async {
    try {
      final token = await getToken();
      if (token == null) return false;

      // You could add a token validation endpoint here
      // For now, just check if token exists and user data is valid
      final user = await getCurrentUser();
      return user != null;
    } catch (e) {
      return false;
    }
  }

  // User role helpers
  Future<bool> isGuardian() async {
    final user = await getCurrentUser();
    return user?.isGuardian ?? false;
  }

  Future<bool> isManager() async {
    final user = await getCurrentUser();
    return user?.isManager ?? false;
  }

  Future<bool> isAdmin() async {
    final user = await getCurrentUser();
    return user?.isAdmin ?? false;
  }
}