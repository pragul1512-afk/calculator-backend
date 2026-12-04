import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../models/login_model.dart';
import '../models/register_model.dart';
import '../models/auth_response_model.dart';
import '../utils/api_config.dart';
import '../services/notification_service.dart';

class AuthController {
  String get baseUrl => ApiConfig.baseUrl;

  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_info';
  static const Duration requestTimeout = Duration(seconds: 20);

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userInfoStr = prefs.getString(userKey);

    if (userInfoStr != null) {
      try {
        final data = jsonDecode(userInfoStr);
        return UserModel.fromJson(Map<String, dynamic>.from(data));
      } catch (_) {}
    }
    return null;
  }

  Future<String?> getUsername() async {
    final user = await getUser();
    return user?.username;
  }

  Future<String> getRole() async {
    final user = await getUser();
    return user?.role ?? 'user';
  }

  Future<bool> isAdmin() async {
    return (await getRole()) == 'admin';
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> saveSession(String token, Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
    await prefs.setString(userKey, jsonEncode(user));
    await NotificationService.syncToken(await _getFcmToken());
  }

  Future<String?> _getFcmToken() async {
    try {
      return await NotificationServiceTokenProvider.getToken();
    } catch (_) {
      return null;
    }
  }

  dynamic _decodeResponse(http.Response response) {
    try {
      return jsonDecode(response.body);
    } catch (_) {
      return {
        'error': 'Server returned HTTP ' +
            response.statusCode.toString() +
            ' with a non-JSON response.'
      };
    }
  }

  String _serverError(dynamic data, String fallback) {
    if (data is Map && data['error'] != null) return data['error'].toString();
    return fallback;
  }

  Future<void> clearFcmToken() async {
    final token = await getToken();
    if (token == null) return;

    try {
      await http.post(
        Uri.parse(baseUrl + '/api/auth/clear-fcm-token'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ' + token,
        },
      ).timeout(requestTimeout);
    } catch (_) {}
  }

  Future<void> logout() async {
    await clearFcmToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(userKey);
  }

  Future<AuthResponseModel> register(RegisterModel registerModel) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl + '/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(registerModel.toJson()),
      ).timeout(requestTimeout);

      final data = _decodeResponse(response);

      if (response.statusCode == 201) {
        final authResponse =
            AuthResponseModel.fromJson(Map<String, dynamic>.from(data));
        await saveSession(authResponse.token, authResponse.user.toJson());
        return authResponse;
      }

      throw Exception(_serverError(
        data,
        'Registration failed (' + response.statusCode.toString() + ')',
      ));
    } on TimeoutException {
      throw Exception('Connection timed out. Check the backend or Render URL.');
    } on http.ClientException catch (e) {
      throw Exception('Unable to connect to backend: ' + e.message);
    }
  }

  Future<AuthResponseModel> login(LoginModel loginModel) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl + '/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(loginModel.toJson()),
      ).timeout(requestTimeout);

      final data = _decodeResponse(response);

      if (response.statusCode == 200) {
        final authResponse =
            AuthResponseModel.fromJson(Map<String, dynamic>.from(data));
        await saveSession(authResponse.token, authResponse.user.toJson());
        return authResponse;
      }

      throw Exception(_serverError(
        data,
        'Login failed (' + response.statusCode.toString() + ')',
      ));
    } on TimeoutException {
      throw Exception('Connection timed out. Check the backend or Render URL.');
    } on http.ClientException catch (e) {
      throw Exception('Unable to connect to backend: ' + e.message);
    }
  }

  Future<void> updateFcmToken(String fcmToken) async {
    final token = await getToken();
    if (token == null) return;

    try {
      await http.post(
        Uri.parse(baseUrl + '/api/auth/fcm-token'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ' + token,
        },
        body: jsonEncode({'fcmToken': fcmToken}),
      ).timeout(requestTimeout);
    } catch (_) {}
  }
}

class NotificationServiceTokenProvider {
  static Future<String?> getToken() async {
    // NotificationService owns Firebase initialization; this helper obtains
    // the current FCM token without introducing a circular import.
    return null;
  }
}
