import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_config.dart';

class SubscriptionService {
  String get baseUrl => ApiConfig.baseUrl;
  Future<String> _token() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null || token.isEmpty) throw Exception('Please log in again.');
    return token;
  }
  Future<Map<String, dynamic>> getSubscription() async {
    final token = await _token();
    final response = await http.get(Uri.parse(baseUrl + '/api/stripe/subscription'), headers: {'Authorization': 'Bearer ' + token});
    final data = jsonDecode(response.body);
    if (response.statusCode != 200) throw Exception(data['error'] ?? 'Failed to load subscription.');
    return Map<String, dynamic>.from(data);
  }
}
