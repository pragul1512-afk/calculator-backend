// Import Dart's built-in JSON encoding and decoding functionality.
import 'dart:convert';

// Import the HTTP package to communicate with the Node.js backend.
import 'package:http/http.dart' as http;

// Import SharedPreferences to store login information locally on the device.
import 'package:shared_preferences/shared_preferences.dart';

// Import models for user, login, registration, and auth response.
import '../models/user_model.dart';
import '../models/login_model.dart';
import '../models/register_model.dart';
import '../models/auth_response_model.dart';

// Import ApiConfig for automatic backend URL selection.
import '../utils/api_config.dart';

// Create the AuthController class.
// This class contains all authentication-related functions.
class AuthController {

  // Dynamically get the base URL of the Node.js backend server.
  String get baseUrl => ApiConfig.baseUrl;

  // Key used to store the JWT authentication token in SharedPreferences.
  static const String tokenKey = "auth_token";

  // Key used to store the user's information in SharedPreferences.
  static const String userKey = "user_info";

  // Function to get the JWT token saved on the device.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  // Function to get the current UserModel saved on the device.
  Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userInfoStr = prefs.getString(userKey);

    if (userInfoStr != null) {
      try {
        final data = jsonDecode(userInfoStr);
        return UserModel.fromJson(data);
      } catch (_) {}
    }
    return null;
  }

  // Function to get the username saved on the device.
  Future<String?> getUsername() async {
    final user = await getUser();
    return user?.username;
  }

  // Function to check whether the user is currently logged in.
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Function to save the user's login session.
  Future<void> saveSession(
      String token,
      Map<String, dynamic> user,
      ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
    await prefs.setString(userKey, jsonEncode(user));
  }

  // Function to clear user's FCM token on the backend when logging out.
  Future<void> clearFcmToken() async {
    final token = await getToken();
    if (token == null) return;

    try {
      await http.post(
        Uri.parse("$baseUrl/api/auth/clear-fcm-token"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );
    } catch (_) {}
  }

  // Function to log the user out of the application.
  Future<void> logout() async {
    await clearFcmToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(userKey);
  }

  // Function to register a new user using RegisterModel.
  Future<AuthResponseModel> register(RegisterModel registerModel) async {
    final response = await http.post(
      Uri.parse("$baseUrl/api/auth/register"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode(registerModel.toJson()),
    );

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(response.body);
    } catch (_) {
      throw Exception("Server unavailable (${response.statusCode}). Check backend URL: $baseUrl");
    }

    if (response.statusCode == 201) {
      final authResponse = AuthResponseModel.fromJson(data);
      await saveSession(authResponse.token, authResponse.user.toJson());
      return authResponse;
    } else {
      throw Exception(data["error"] ?? "Failed to register");
    }
  }

  // Function to log in an existing user using LoginModel.
  Future<AuthResponseModel> login(LoginModel loginModel) async {
    final response = await http.post(
      Uri.parse("$baseUrl/api/auth/login"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode(loginModel.toJson()),
    );

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(response.body);
    } catch (_) {
      throw Exception("Server unavailable (${response.statusCode}). Check backend URL: $baseUrl");
    }

    if (response.statusCode == 200) {
      final authResponse = AuthResponseModel.fromJson(data);
      await saveSession(authResponse.token, authResponse.user.toJson());
      return authResponse;
    } else {
      throw Exception(data["error"] ?? "Failed to log in");
    }
  }

  // Function to register/update user's Firebase Cloud Messaging (FCM) token on the backend.
  Future<void> updateFcmToken(String fcmToken) async {
    final token = await getToken();
    if (token == null) return;

    try {
      await http.post(
        Uri.parse("$baseUrl/api/auth/fcm-token"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"fcmToken": fcmToken}),
      );
    } catch (_) {}
  }
}
