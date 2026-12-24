import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/api_config.dart';

class PaymentService {
  static Future<void> createCheckoutSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null || token.isEmpty) throw Exception('Please log in again.');
    final response = await http.post(
      Uri.parse(ApiConfig.baseUrl + '/api/stripe/create-checkout'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ' + token,
        'X-Client-Platform': defaultTargetPlatform == TargetPlatform.android ? 'android' : 'web',
      },
    );
    final data = jsonDecode(response.body);
    if (response.statusCode != 200 || data['url'] == null) {
      throw Exception(data['error'] ?? 'Unable to start checkout.');
    }
    final launched = await launchUrl(Uri.parse(data['url'].toString()), mode: LaunchMode.externalApplication);
    if (!launched) throw Exception('Could not open Stripe Checkout.');
  }
}
