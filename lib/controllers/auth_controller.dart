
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
// ============================================================
// API CONFIGURATION
// ============================================================

// Get the backend URL from ApiConfig.
String get baseUrl => ApiConfig.baseUrl;

// SharedPreferences key used to store JWT token.
static const String tokenKey = 'auth_token';

// SharedPreferences key used to store user information.
static const String userKey = 'user_info';

// Maximum time allowed for an HTTP request.
static const Duration requestTimeout = Duration(seconds: 20);

// ============================================================
// GET JWT TOKEN
// ============================================================

Future<String?> getToken() async {
// Open SharedPreferences.
final prefs = await SharedPreferences.getInstance();

// Return the saved JWT token.
return prefs.getString(tokenKey);
}

// ============================================================
// GET CURRENT USER
// ============================================================

Future<UserModel?> getUser() async {
// Open SharedPreferences.
final prefs = await SharedPreferences.getInstance();

// Get saved user information.
final userInfoStr = prefs.getString(userKey);

// Check whether user information exists.
if (userInfoStr != null && userInfoStr.isNotEmpty) {
try {
// Convert JSON string into Dart object.
final data = jsonDecode(userInfoStr);

// Convert data into UserModel.
return UserModel.fromJson(
Map<String, dynamic>.from(data),
);
} catch (e) {
// Print error if saved user data is invalid.
print('GET USER ERROR: $e');
}
}

// No valid user found.
return null;
}

// ============================================================
// GET USERNAME
// ============================================================

Future<String?> getUsername() async {
// Get current user.
final user = await getUser();

// Return username.
return user?.username;
}

// ============================================================
// GET USER ROLE
// ============================================================

Future<String> getRole() async {
// Get current user.
final user = await getUser();

// Return role.
// If role is missing, use normal user role.
return user?.role ?? 'user';
}

// ============================================================
// CHECK ADMIN
// ============================================================

Future<bool> isAdmin() async {
// Get current user's role.
final role = await getRole();

// Return true only when role is admin.
return role.toLowerCase() == 'admin';
}

// ============================================================
// CHECK LOGIN STATUS
// ============================================================

Future<bool> isLoggedIn() async {
// Get JWT token.
final token = await getToken();

// User is logged in if token exists.
return token != null && token.isNotEmpty;
}

// ============================================================
// SAVE LOGIN / REGISTER SESSION
// ============================================================

Future<void> saveSession(
String token,
Map<String, dynamic> user,
) async {
// Open SharedPreferences.
final prefs = await SharedPreferences.getInstance();

// ----------------------------------------------------------
// SAVE JWT TOKEN FIRST
// ----------------------------------------------------------

await prefs.setString(
tokenKey,
token,
);

// ----------------------------------------------------------
// SAVE USER INFORMATION
// ----------------------------------------------------------

await prefs.setString(
userKey,
jsonEncode(user),
);

print('LOGIN SESSION SAVED');

// ----------------------------------------------------------
// GET FCM TOKEN
// ----------------------------------------------------------

try {
// Get Firebase Cloud Messaging token.
final fcmToken = await _getFcmToken();

// Check whether Firebase returned a token.
if (fcmToken != null && fcmToken.isNotEmpty) {
print('FCM TOKEN RECEIVED');
print('FCM TOKEN: $fcmToken');

// Send FCM token to backend.
await updateFcmToken(fcmToken);
} else {
print('FCM TOKEN IS NULL OR EMPTY');
}
} catch (e) {
// FCM failure should not stop login.
print('FCM TOKEN REGISTRATION ERROR: $e');
}
}

// ============================================================
// GET FCM TOKEN
// ============================================================

Future<String?> _getFcmToken() async {
try {
// Get FCM token from NotificationService.
final token = await NotificationService.getToken();

// Print token for debugging.
print('GET FCM TOKEN RESULT: $token');

return token;
} catch (e) {
// Print FCM error.
print('GET FCM TOKEN ERROR: $e');

return null;
}
}

// ============================================================
// DECODE SERVER RESPONSE
// ============================================================

dynamic _decodeResponse(http.Response response) {
try {
// Convert JSON response into Dart object.
return jsonDecode(response.body);
} catch (e) {
// Return a readable error when server does not return JSON.
return {
'error':
'Server returned HTTP '
'${response.statusCode} with a non-JSON response.',
};
}
}

// ============================================================
// GET SERVER ERROR
// ============================================================

String _serverError(
dynamic data,
String fallback,
) {
// Check whether backend returned an error.
if (data is Map && data['error'] != null) {
return data['error'].toString();
}

// Return default error.
return fallback;
}

// ============================================================
// UPDATE FCM TOKEN
// ============================================================

Future<void> updateFcmToken(
String fcmToken,
) async {
// Get JWT token.
final token = await getToken();

// Check whether JWT token exists.
if (token == null || token.isEmpty) {
print('FCM TOKEN UPDATE FAILED: AUTH TOKEN NOT FOUND');
return;
}

// Check whether FCM token is valid.
if (fcmToken.isEmpty) {
print('FCM TOKEN UPDATE FAILED: FCM TOKEN IS EMPTY');
return;
}

try {
// Send FCM token to backend.
final response = await http
    .post(
Uri.parse(
'$baseUrl/api/auth/fcm-token',
),
headers: {
'Content-Type': 'application/json',
'Authorization': 'Bearer $token',
},
body: jsonEncode({
'fcmToken': fcmToken,
}),
)
    .timeout(requestTimeout);

// Print HTTP status.
print(
'FCM TOKEN UPDATE STATUS: ${response.statusCode}',
);

// Print backend response.
print(
'FCM TOKEN UPDATE RESPONSE: ${response.body}',
);

// Check successful update.
if (response.statusCode == 200) {
print('========================================');
print('FCM TOKEN SAVED TO DATABASE SUCCESSFULLY');
print('========================================');
} else {
print('========================================');
print('FCM TOKEN DATABASE UPDATE FAILED');
print('========================================');
}
} on TimeoutException {
// Handle timeout.
print('FCM TOKEN UPDATE TIMEOUT');
} on http.ClientException catch (e) {
// Handle connection error.
print(
'FCM TOKEN CONNECTION ERROR: ${e.message}',
);
} catch (e) {
// Handle other errors.
print(
'FCM TOKEN UPDATE ERROR: $e',
);
}
}

// ============================================================
// CLEAR FCM TOKEN
// ============================================================

Future<void> clearFcmToken() async {
// Get JWT token.
final token = await getToken();

// If there is no token, nothing to clear.
if (token == null || token.isEmpty) {
return;
}

try {
// Tell backend to remove FCM token.
final response = await http
    .post(
Uri.parse(
'$baseUrl/api/auth/clear-fcm-token',
),
headers: {
'Content-Type': 'application/json',
'Authorization': 'Bearer $token',
},
)
    .timeout(requestTimeout);

// Print result.
print(
'CLEAR FCM TOKEN STATUS: ${response.statusCode}',
);
} on TimeoutException {
// Ignore timeout during logout.
print('CLEAR FCM TOKEN TIMEOUT');
} on http.ClientException catch (e) {
// Ignore connection errors during logout.
print(
'CLEAR FCM TOKEN CONNECTION ERROR: ${e.message}',
);
} catch (e) {
// Ignore other errors during logout.
print(
'CLEAR FCM TOKEN ERROR: $e',
);
}
}

// ============================================================
// LOGOUT
// ============================================================

Future<void> logout() async {
// Clear FCM token from backend first.
await clearFcmToken();

// Open SharedPreferences.
final prefs = await SharedPreferences.getInstance();

// Remove JWT token.
await prefs.remove(tokenKey);

// Remove saved user information.
await prefs.remove(userKey);

print('USER LOGGED OUT');
}

// ============================================================
// REGISTER
// ============================================================

Future<AuthResponseModel> register(
RegisterModel registerModel,
) async {
try {
// Send registration request.
final response = await http
    .post(
Uri.parse(
'$baseUrl/api/auth/register',
),
headers: {
'Content-Type': 'application/json',
},
body: jsonEncode(
registerModel.toJson(),
),
)
    .timeout(requestTimeout);

// Decode server response.
final data = _decodeResponse(response);

// Print registration response.
print(
'REGISTER STATUS: ${response.statusCode}',
);

print(
'REGISTER RESPONSE: ${response.body}',
);

// HTTP 201 means registration succeeded.
if (response.statusCode == 201) {
// Convert response into AuthResponseModel.
final authResponse =
AuthResponseModel.fromJson(
Map<String, dynamic>.from(data),
);

// Save JWT, user information,
// and FCM token.
await saveSession(
authResponse.token,
authResponse.user.toJson(),
);

// Return successful response.
return authResponse;
}

// Get backend error.
throw Exception(
_serverError(
data,
'Registration failed '
'(${response.statusCode})',
),
);
} on TimeoutException {
// Handle timeout.
throw Exception(
'Connection timed out. '
'Check the backend or Render URL.',
);
} on http.ClientException catch (e) {
// Handle connection error.
throw Exception(
'Unable to connect to backend: ${e.message}',
);
} catch (e) {
// Re-throw other errors.
rethrow;
}
}

// ============================================================
// LOGIN
// ============================================================

Future<AuthResponseModel> login(
LoginModel loginModel,
) async {
try {
// Send login request.
final response = await http
    .post(
Uri.parse(
'$baseUrl/api/auth/login',
),
headers: {
'Content-Type': 'application/json',
},
body: jsonEncode(
loginModel.toJson(),
),
)
    .timeout(requestTimeout);

// Decode server response.
final data = _decodeResponse(response);

// Print login response.
print(
'LOGIN STATUS: ${response.statusCode}',
);

print(
'LOGIN RESPONSE: ${response.body}',
);

// HTTP 200 means login succeeded.
if (response.statusCode == 200) {
// Convert response into AuthResponseModel.
final authResponse =
AuthResponseModel.fromJson(
Map<String, dynamic>.from(data),
);

// Print logged-in role.
print(
'LOGGED-IN USER ROLE: '
'${authResponse.user.role}',
);

// Save JWT, user information,
// and FCM token.
await saveSession(
authResponse.token,
authResponse.user.toJson(),
);

// Return successful login response.
return authResponse;
}

// Get backend error.
throw Exception(
_serverError(
data,
'Login failed '
'(${response.statusCode})',
),
);
} on TimeoutException {
// Handle timeout.
throw Exception(
'Connection timed out. '
'Check the backend or Render URL.',
);
} on http.ClientException catch (e) {
// Handle connection error.
throw Exception(
'Unable to connect to backend: ${e.message}',
);
} catch (e) {
// Re-throw other errors.
rethrow;
}
}
}
