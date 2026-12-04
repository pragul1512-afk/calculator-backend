import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

import '../controllers/auth_controller.dart';
import '../utils/api_config.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel =
      AndroidNotificationChannel(
    'admin_messages',
    'Admin Messages',
    description: 'Notifications sent by the calculator administrator.',
    importance: Importance.max,
  );

  static Future<void> initialize() async {
    await Firebase.initializeApp();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(android: androidSettings);

    await _local.initialize(settings);

    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    final token = await _messaging.getToken();
    if (token != null) {
      await AuthController().updateFcmToken(token);
    }

    _messaging.onTokenRefresh.listen((newToken) async {
      await AuthController().updateFcmToken(newToken);
    });
  }

  static Future<void> _showForegroundNotification(
    RemoteMessage message,
  ) async {
    final notification = message.notification;

    final title =
        notification?.title ?? message.data['title'] ?? 'New message';
    final body =
        notification?.body ?? message.data['body'] ?? 'You have a new message';

    await _local.show(
      message.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'admin_messages',
          'Admin Messages',
          channelDescription:
              'Notifications sent by the calculator administrator.',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }
}

class MessageService {
  final AuthController authController = AuthController();

  Future<List<Map<String, dynamic>>> getMessages() async {
    final token = await authController.getToken();

    final response = await http.get(
      Uri.parse(ApiConfig.baseUrl + '/api/messages'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['error'] ?? 'Failed to load messages');
    }

    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> sendAdminMessage(String title, String body) async {
    final token = await authController.getToken();

    final response = await http.post(
      Uri.parse(ApiConfig.baseUrl + '/api/admin/messages'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'title': title,
        'body': body,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 201) {
      throw Exception(data['error'] ?? 'Failed to send notification');
    }
  }

  Future<List<Map<String, dynamic>>> getAdminMessages() async {
    final token = await authController.getToken();

    final response = await http.get(
      Uri.parse(ApiConfig.baseUrl + '/api/admin/messages'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['error'] ?? 'Failed to load admin messages');
    }

    return List<Map<String, dynamic>>.from(data);
  }
}
