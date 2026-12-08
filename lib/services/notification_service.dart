import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/api_config.dart';

// ============================================================
// FIREBASE BACKGROUND MESSAGE HANDLER
// ============================================================

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
    ) async {
  // Initialize Firebase for background messages.
  await Firebase.initializeApp();
}

// ============================================================
// NOTIFICATION SERVICE
// ============================================================

class NotificationService {
  // Firebase Messaging instance.
  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  // Local notification plugin.
  static final FlutterLocalNotificationsPlugin _local =
  FlutterLocalNotificationsPlugin();

  // ==========================================================
  // ANDROID NOTIFICATION CHANNEL
  // ==========================================================

  static const AndroidNotificationChannel _channel =
  AndroidNotificationChannel(
    'admin_messages',
    'Admin Messages',
    description:
    'Notifications sent by the calculator administrator.',

    // Maximum importance allows heads-up popup.
    importance: Importance.max,

    // Play notification sound.
    playSound: true,

    // Enable vibration.
    enableVibration: true,
  );

  // Prevent Firebase from being initialized more than once.
  static bool _initialized = false;

  // ==========================================================
  // INITIALIZE NOTIFICATION SERVICE
  // ==========================================================

  static Future<void> initialize() async {
    // Stop if already initialized.
    if (_initialized) return;

    // Initialize Firebase.
    await Firebase.initializeApp();

    // Android notification settings.
    const androidSettings =
    AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // General notification settings.
    const settings = InitializationSettings(
      android: androidSettings,
    );

    // Initialize local notifications.
    await _local.initialize(
      settings,
    );

    // Create/update Android notification channel.
    await _local
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
      _channel,
    );

    // Request Firebase notification permission.
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    // Request Android 13+ notification permission.
    await _local
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Listen for notifications when the app is open.
    FirebaseMessaging.onMessage.listen(
      _showForegroundNotification,
    );

    // Register background message handler.
    FirebaseMessaging.onBackgroundMessage(
      firebaseMessagingBackgroundHandler,
    );

    // Listen for FCM token changes.
    _messaging.onTokenRefresh.listen(
          (newToken) async {
        await syncToken(newToken);
      },
    );

    // Mark notification service as initialized.
    _initialized = true;
  }

  // ==========================================================
  // GET FCM TOKEN
  // ==========================================================

  static Future<String?> getToken() async {
    try {
      return await _messaging.getToken();
    } catch (_) {
      return null;
    }
  }

  // ==========================================================
  // SEND FCM TOKEN TO BACKEND
  // ==========================================================

  static Future<void> syncToken(
      String? token,
      ) async {
    // Do nothing if token is empty.
    if (token == null || token.isEmpty) {
      return;
    }

    // Get SharedPreferences.
    final prefs =
    await SharedPreferences.getInstance();

    // Get logged-in user's JWT token.
    final authToken =
    prefs.getString('auth_token');

    // User is not logged in.
    if (authToken == null ||
        authToken.isEmpty) {
      return;
    }

    try {
      // Send FCM token to Node.js backend.
      await http.post(
        Uri.parse(
          '${ApiConfig.baseUrl}/api/auth/fcm-token',
        ),
        headers: {
          'Authorization':
          'Bearer $authToken',
          'Content-Type':
          'application/json',
        },
        body: jsonEncode({
          'fcmToken': token,
        }),
      );
    } catch (_) {
      // Ignore network errors here.
    }
  }

  // ==========================================================
  // SHOW FOREGROUND NOTIFICATION
  // ==========================================================

  static Future<void> _showForegroundNotification(
      RemoteMessage message,
      ) async {
    // Get Firebase notification information.
    final notification =
        message.notification;

    // Get notification title.
    final title =
        notification?.title ??
            message.data['title'] ??
            'New message';

    // Get notification body.
    final body =
        notification?.body ??
            message.data['body'] ??
            'You have a new message';

    // Show local Android notification.
    await _local.show(
      message.hashCode,

      // Notification title.
      title,

      // Notification message.
      body,

      // Android notification details.
      const NotificationDetails(
        android: AndroidNotificationDetails(
          // Channel ID.
          'admin_messages',

          // Channel name.
          'Admin Messages',

          // Channel description.
          channelDescription:
          'Notifications sent by the calculator administrator.',

          // Maximum importance.
          // This is required for heads-up notifications.
          importance: Importance.max,

          // High priority.
          priority: Priority.high,

          // Play notification sound.
          playSound: true,

          // Vibrate the phone.
          enableVibration: true,

          // Automatically remove notification
          // after the user taps it.
          autoCancel: true,

          // Application icon.
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }
}

// ============================================================
// MESSAGE SERVICE
// ============================================================

class MessageService {
  // Backend URL.
  final String baseUrl =
      ApiConfig.baseUrl;

  // ==========================================================
  // GET AUTH TOKEN
  // ==========================================================

  Future<String?> _token() async {
    // Get SharedPreferences.
    final prefs =
    await SharedPreferences.getInstance();

    // Return logged-in user's JWT token.
    return prefs.getString(
      'auth_token',
    );
  }

  // ==========================================================
  // GET MESSAGES - NORMAL USERS
  // ==========================================================

  Future<List<Map<String, dynamic>>>
  getMessages() async {
    // Get JWT token.
    final token = await _token();

    // Send GET request to backend.
    final response = await http.get(
      Uri.parse(
        '$baseUrl/api/messages',
      ),
      headers: {
        'Authorization':
        'Bearer ${token ?? ''}',
        'Content-Type':
        'application/json',
      },
    );

    // Convert JSON response to Dart object.
    final data =
    jsonDecode(response.body);

    // Check for backend error.
    if (response.statusCode != 200) {
      throw Exception(
        data['error'] ??
            'Failed to load messages',
      );
    }

    // Return messages.
    return List<Map<String, dynamic>>.from(
      data,
    );
  }

  // ==========================================================
  // SEND MESSAGE - ADMIN ONLY
  // ==========================================================

  Future<void> sendAdminMessage(
      String title,
      String body,
      ) async {
    // Get JWT token.
    final token = await _token();

    // Send POST request to backend.
    final response = await http.post(
      Uri.parse(
        '$baseUrl/api/admin/messages',
      ),
      headers: {
        'Authorization':
        'Bearer ${token ?? ''}',
        'Content-Type':
        'application/json',
      },
      body: jsonEncode({
        'title': title,
        'body': body,
      }),
    );

    // Convert response to Dart object.
    final data =
    jsonDecode(response.body);

    // Check whether notification was sent.
    if (response.statusCode != 201) {
      throw Exception(
        data['error'] ??
            'Failed to send notification',
      );
    }
  }

  // ==========================================================
  // GET ADMIN MESSAGE HISTORY
  // ==========================================================

  Future<List<Map<String, dynamic>>>
  getAdminMessages() async {
    // Get JWT token.
    final token = await _token();

    // Send GET request to backend.
    final response = await http.get(
      Uri.parse(
        '$baseUrl/api/admin/messages',
      ),
      headers: {
        'Authorization':
        'Bearer ${token ?? ''}',
        'Content-Type':
        'application/json',
      },
    );

    // Convert response to Dart object.
    final data =
    jsonDecode(response.body);

    // Check for backend error.
    if (response.statusCode != 200) {
      throw Exception(
        data['error'] ??
            'Failed to load admin messages',
      );
    }

    // Return admin message history.
    return List<Map<String, dynamic>>.from(
      data,
    );
  }
}