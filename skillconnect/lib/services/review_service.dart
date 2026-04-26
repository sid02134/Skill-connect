import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../utils/helpers.dart';

/// SkillConnect — Review Service
class ReviewService {
  /// POST /reviews/ → submits a new review
  Future<bool> createReview({
    required String token,
    required int bookingId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/reviews/'),
        headers: Helpers.getAuthHeaders(token),
        body: jsonEncode({
          'booking_id': bookingId,
          'rating': rating,
          'comment': comment,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        return true;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Failed to submit review');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed');
    }
  }
}
