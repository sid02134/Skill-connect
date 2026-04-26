import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/booking.dart';
import '../utils/helpers.dart';

/// SkillConnect — Booking Service
///
/// HTTP calls for booking creation, listing, and status updates.

class BookingService {
  /// POST /bookings/ → creates a new booking
  Future<Booking> createBooking(
      String token, Map<String, dynamic> data) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.bookings}/'),
            headers: Helpers.getAuthHeaders(token),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        return Booking.fromJson(jsonDecode(response.body));
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Failed to create booking');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed');
    }
  }

  /// GET /bookings/my?booking_status=X → returns user's bookings
  Future<List<Booking>> getMyBookings(String token, {String? status}) async {
    try {
      final queryString = (status != null && status.isNotEmpty)
          ? '?booking_status=$status'
          : '';
      final url = '${ApiConfig.bookings}/my$queryString';

      final response = await http
          .get(
            Uri.parse(url),
            headers: Helpers.getAuthHeaders(token),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((b) => Booking.fromJson(b)).toList();
      } else {
        throw Exception('Failed to fetch bookings');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed');
    }
  }

  /// PATCH /bookings/{id}/status → updates booking status
  Future<Booking> updateBookingStatus(
      String token, int bookingId, String status) async {
    try {
      final response = await http
          .patch(
            Uri.parse('${ApiConfig.bookings}/$bookingId/status'),
            headers: Helpers.getAuthHeaders(token),
            body: jsonEncode({'status': status}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Booking.fromJson(jsonDecode(response.body));
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Failed to update booking status');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed');
    }
  }

  /// PATCH /bookings/{id}/viewed → marks booking as viewed by customer
  Future<Booking> markBookingViewed(String token, int bookingId) async {
    try {
      final response = await http
          .patch(
            Uri.parse('${ApiConfig.bookings}/$bookingId/viewed'),
            headers: Helpers.getAuthHeaders(token),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Booking.fromJson(jsonDecode(response.body));
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Failed to mark as viewed');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed');
    }
  }

  /// PATCH /bookings/{id}/viewed-worker → marks booking as viewed by worker
  Future<Booking> markBookingViewedWorker(String token, int bookingId) async {
    try {
      final response = await http
          .patch(
            Uri.parse('${ApiConfig.bookings}/$bookingId/viewed-worker'),
            headers: Helpers.getAuthHeaders(token),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Booking.fromJson(jsonDecode(response.body));
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Failed to mark job as viewed');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed');
    }
  }

  /// PATCH /bookings/{id}/complete → completes booking with verification code
  Future<Booking> completeBooking(String token, int bookingId, String code) async {
    try {
      final response = await http
          .patch(
            Uri.parse('${ApiConfig.bookings}/$bookingId/complete'),
            headers: Helpers.getAuthHeaders(token),
            body: jsonEncode({'code': code}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Booking.fromJson(jsonDecode(response.body));
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Invalid verification code');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed');
    }
  }
}
