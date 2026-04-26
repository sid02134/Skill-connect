import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/user.dart';
import '../utils/helpers.dart';

class AuthService {
  String _extractErrorMessage(http.Response response, String fallback) {
    final body = response.body.trim();
    if (body.isEmpty) return fallback;

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        if (detail is String && detail.isNotEmpty) return detail;

        final message = decoded['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } catch (_) {
      // Some backend failures are returned as plain text instead of JSON.
    }

    return body;
  }

  Future<String> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.login),
            headers: Helpers.jsonHeaders,
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['access_token'];
      }

      throw Exception(_extractErrorMessage(response, 'Login failed'));
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed. Is the server running?');
    }
  }

  Future<User> signup(Map<String, dynamic> data) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.signup),
            headers: Helpers.jsonHeaders,
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        return User.fromJson(jsonDecode(response.body));
      }

      throw Exception(_extractErrorMessage(response, 'Signup failed'));
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed. Is the server running?');
    }
  }

  Future<User> getProfile(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.me),
            headers: Helpers.getAuthHeaders(token),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return User.fromJson(jsonDecode(response.body));
      }

      throw Exception('Failed to fetch profile');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed');
    }
  }
}
