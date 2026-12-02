import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/history_model.dart';
import 'auth_controller.dart';
import '../utils/api_config.dart';

class CalculatorController {
  String get baseUrl => ApiConfig.baseUrl;
  final AuthController authController = AuthController();
  static const Duration requestTimeout = Duration(seconds: 20);

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await authController.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer ' + token,
    };
  }

  dynamic _decodeResponse(http.Response response) {
    try {
      return jsonDecode(response.body);
    } catch (_) {
      return {
        'error':
            'Server returned HTTP ' +
            response.statusCode.toString() +
            ' with a non-JSON response.'
      };
    }
  }

  String _serverError(dynamic data, String fallback) {
    if (data is Map && data['error'] != null) {
      return data['error'].toString();
    }
    return fallback;
  }

  double _parseResult(dynamic value) {
    if (value is num) return value.toDouble();
    final parsed = double.tryParse(value?.toString() ?? '');
    if (parsed != null) return parsed;
    throw Exception('Invalid numeric result returned by the server.');
  }

  Future<double> calculate(double num1, double num2, String operator) async {
    try {
      final response = await http
          .post(
            Uri.parse(baseUrl + '/api/calculate'),
            headers: await _getAuthHeaders(),
            body: jsonEncode({
              'num1': num1,
              'num2': num2,
              'operator': operator,
            }),
          )
          .timeout(requestTimeout);

      final data = _decodeResponse(response);

      if (response.statusCode == 200 && data is Map) {
        return _parseResult(data['result']);
      }

      throw Exception(
        _serverError(
          data,
          'Calculation failed (' + response.statusCode.toString() + ')',
        ),
      );
    } on TimeoutException {
      throw Exception('Connection timed out. Check the backend URL and network connection.');
    } on http.ClientException catch (e) {
      throw Exception('Unable to connect to backend: ' + e.message);
    }
  }

  Future<List<HistoryModel>> getHistory() async {
    try {
      final response = await http
          .get(
            Uri.parse(baseUrl + '/api/history'),
            headers: await _getAuthHeaders(),
          )
          .timeout(requestTimeout);

      final data = _decodeResponse(response);

      if (response.statusCode == 200 && data is List) {
        return data
            .map((item) => HistoryModel.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList();
      }

      throw Exception(
        _serverError(
          data,
          'Failed to load history (' + response.statusCode.toString() + ')',
        ),
      );
    } on TimeoutException {
      throw Exception('Connection timed out while loading history.');
    } on http.ClientException catch (e) {
      throw Exception('Unable to connect to backend: ' + e.message);
    }
  }

  Future<HistoryModel> updateHistory(
    int id,
    double num1,
    double num2,
    String operator,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse(baseUrl + '/api/history/' + id.toString()),
            headers: await _getAuthHeaders(),
            body: jsonEncode({
              'num1': num1,
              'num2': num2,
              'operator': operator,
            }),
          )
          .timeout(requestTimeout);

      final data = _decodeResponse(response);

      if (response.statusCode == 200 && data is Map) {
        return HistoryModel.fromJson(Map<String, dynamic>.from(data));
      }

      throw Exception(
        _serverError(
          data,
          'Failed to update history (' + response.statusCode.toString() + ')',
        ),
      );
    } on TimeoutException {
      throw Exception('Connection timed out while updating history.');
    } on http.ClientException catch (e) {
      throw Exception('Unable to connect to backend: ' + e.message);
    }
  }

  Future<void> deleteHistory(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse(baseUrl + '/api/history/' + id.toString()),
            headers: await _getAuthHeaders(),
          )
          .timeout(requestTimeout);

      if (response.statusCode != 200) {
        final data = _decodeResponse(response);
        throw Exception(
          _serverError(
            data,
            'Failed to delete history (' + response.statusCode.toString() + ')',
          ),
        );
      }
    } on TimeoutException {
      throw Exception('Connection timed out while deleting history.');
    } on http.ClientException catch (e) {
      throw Exception('Unable to connect to backend: ' + e.message);
    }
  }
}
