import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../services/booking_service.dart';
import '../services/review_service.dart';

/// SkillConnect — Booking Provider
///
/// Manages bookings state: list, create, status updates.
///
/// DATA FLOW:
///   createBooking()  → POST /bookings → insert at index 0 → notifyListeners()
///                      (no fetchMyBookings call — instant UI update)
///   fetchMyBookings() → GET /bookings/my → replace list → notifyListeners()
///                       (only called when list is empty and not loading)
///   updateStatus()   → PATCH /bookings/{id}/status → local replace in list
///                      (no full re-fetch — avoids race conditions)

class BookingProvider extends ChangeNotifier {
  final BookingService _bookingService = BookingService();
  final ReviewService _reviewService = ReviewService();

  List<Booking> _bookings = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Booking> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get unseenActiveCount => _bookings.where((b) => 
    b.status == BookingStatus.accepted && !b.isViewedByCustomer
  ).length;

  int get unseenWorkerActiveCount => _bookings.where((b) => 
    b.status == BookingStatus.accepted && !b.isViewedByWorker
  ).length;

  // ── Create ─────────────────────────────────────────────────

  /// Creates a booking via POST and inserts it at the top of the local list
  /// immediately. Does NOT call fetchMyBookings — the backend returns the full
  /// populated object so the UI can show the card right away without a round
  /// trip.
  Future<bool> createBooking(String token, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newBooking = await _bookingService.createBooking(token, data);

      // Insert at index 0 so the newest booking appears at the top of the list.
      // IMPORTANT: do this BEFORE setting _isLoading = false so the listener
      // that drives navigation sees the updated list.
      _bookings.insert(0, newBooking);
      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ── Fetch ──────────────────────────────────────────────────

  /// Fetches all bookings from the backend and replaces the local list.
  /// Call only when the list is empty and not already loading — the dashboard
  /// guards this:
  ///   if (provider.bookings.isEmpty && !provider.isLoading) {
  ///     provider.fetchMyBookings(token);
  ///   }
  Future<void> fetchMyBookings(String token, {String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookings = await _bookingService.getMyBookings(token, status: status);
    } catch (e) {
      debugPrint('BookingProvider fetch error: $e');
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Update Status ──────────────────────────────────────────

  /// Updates a booking's status and replaces only that entry in the local
  /// list — no full re-fetch, no race condition.
  Future<bool> updateStatus(String token, int bookingId, String status) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _bookingService.updateBookingStatus(
        token,
        bookingId,
        status,
      );

      // Replace only the updated booking in the list to avoid a full re-fetch.
      final idx = _bookings.indexWhere((b) => b.id == bookingId);
      if (idx != -1) {
        _bookings[idx] = updated;
      } else {
        // Edge case: booking wasn't in list yet — prepend it.
        _bookings.insert(0, updated);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ── Helpers ────────────────────────────────────────────────

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clears the booking list so the next screen visit triggers a fresh fetch.
  void reset() {
    _bookings = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  /// Completes a booking using a 5-digit verification code.
  Future<bool> completeBooking(String token, int bookingId, String code) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _bookingService.completeBooking(token, bookingId, code);

      final idx = _bookings.indexWhere((b) => b.id == bookingId);
      if (idx != -1) {
        _bookings[idx] = updated;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Submits a review and updates the local booking state.
  Future<bool> submitReview(String token, int bookingId, int rating, String? comment) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _reviewService.createReview(
        token: token,
        bookingId: bookingId,
        rating: rating,
        comment: comment,
      );

      if (success) {
        final idx = _bookings.indexWhere((b) => b.id == bookingId);
        if (idx != -1) {
          final b = _bookings[idx];
          _bookings[idx] = Booking(
            id: b.id, customerId: b.customerId, workerId: b.workerId,
            serviceId: b.serviceId, status: b.status, bookingType: b.bookingType,
            startDate: b.startDate, endDate: b.endDate, scheduledTime: b.scheduledTime,
            address: b.address, notes: b.notes, createdAt: b.createdAt,
            updatedAt: b.updatedAt, workerName: b.workerName,
            workerImageUrl: b.workerImageUrl, workerPhone: b.workerPhone,
            workerEmail: b.workerEmail, serviceName: b.serviceName,
            workerRating: b.workerRating, price: b.price,
            isViewedByCustomer: b.isViewedByCustomer,
            isViewedByWorker: b.isViewedByWorker,
            completionCode: b.completionCode,
            isReviewed: true,
          );
        }
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Marks all currently loaded unseen accepted bookings as viewed.
  Future<void> markActiveBookingsAsViewed(String token) async {
    final toMark = _bookings.where((b) => 
      b.status == BookingStatus.accepted && !b.isViewedByCustomer
    ).toList();
    
    if (toMark.isEmpty) return;

    // Optimization: mark locally first for instant UI feedback
    for (var b in toMark) {
      final idx = _bookings.indexWhere((item) => item.id == b.id);
      if (idx != -1) {
        _bookings[idx] = Booking(
          id: b.id, customerId: b.customerId, workerId: b.workerId,
          serviceId: b.serviceId, status: b.status, bookingType: b.bookingType,
          startDate: b.startDate, endDate: b.endDate, scheduledTime: b.scheduledTime,
          address: b.address, notes: b.notes, createdAt: b.createdAt,
          updatedAt: b.updatedAt, workerName: b.workerName,
          workerImageUrl: b.workerImageUrl, workerPhone: b.workerPhone,
          workerEmail: b.workerEmail, serviceName: b.serviceName,
          workerRating: b.workerRating, price: b.price,
          isViewedByCustomer: true,
          isViewedByWorker: b.isViewedByWorker,
          completionCode: b.completionCode,
          isReviewed: b.isReviewed,
        );
      }
    }
    notifyListeners();

    // Call API in background for each
    try {
      for (var b in toMark) {
        await _bookingService.markBookingViewed(token, b.id);
      }
    } catch (e) {
      debugPrint('Error marking bookings as viewed: $e');
    }
  }

  /// Marks all currently loaded unseen accepted jobs as viewed by worker.
  Future<void> markWorkerActiveBookingsAsViewed(String token) async {
    final toMark = _bookings.where((b) => 
      b.status == BookingStatus.accepted && !b.isViewedByWorker
    ).toList();
    
    if (toMark.isEmpty) return;

    // Optimization: mark locally first
    for (var b in toMark) {
      final idx = _bookings.indexWhere((item) => item.id == b.id);
      if (idx != -1) {
        _bookings[idx] = Booking(
          id: b.id, customerId: b.customerId, workerId: b.workerId,
          serviceId: b.serviceId, status: b.status, bookingType: b.bookingType,
          startDate: b.startDate, endDate: b.endDate, scheduledTime: b.scheduledTime,
          address: b.address, notes: b.notes, createdAt: b.createdAt,
          updatedAt: b.updatedAt, workerName: b.workerName,
          workerImageUrl: b.workerImageUrl, workerPhone: b.workerPhone,
          workerEmail: b.workerEmail, serviceName: b.serviceName,
          workerRating: b.workerRating, price: b.price,
          isViewedByCustomer: b.isViewedByCustomer,
          isViewedByWorker: true,
          completionCode: b.completionCode,
          isReviewed: b.isReviewed,
        );
      }
    }
    notifyListeners();

    try {
      for (var b in toMark) {
        await _bookingService.markBookingViewedWorker(token, b.id);
      }
    } catch (e) {
      debugPrint('Error marking worker bookings as viewed: $e');
    }
  }
}
