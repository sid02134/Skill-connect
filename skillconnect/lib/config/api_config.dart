import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _overrideBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_overrideBaseUrl.isNotEmpty) {
      return _overrideBaseUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:8000';
    }
    return defaultTargetPlatform == TargetPlatform.android
        ? 'https://bouquet-miles-straight-tray.trycloudflare.com' // Public tunnel to local backend
        : 'http://127.0.0.1:8000';
  }

  static String get login => '$baseUrl/auth/login';
  static String get signup => '$baseUrl/auth/signup';
  static String get me => '$baseUrl/auth/me';
  static String get profile => '$baseUrl/auth/profile';
  static String get search => '$baseUrl/auth/search';

  static String get workers => '$baseUrl/workers';
  static String get services => '$baseUrl/services';
  static String get bookings => '$baseUrl/bookings';
  static String get jobPosts => '$baseUrl/job-posts';
  static String get conversations => '$baseUrl/messages/conversations';
}
