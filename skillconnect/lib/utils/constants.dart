import 'package:flutter/material.dart';

import '../models/booking.dart';

/// SkillConnect — App Constants
///
/// Centralized colors, strings, and booking status mappings.

class AppColors {
  static const Color primary = Color(0xFF1565C0); // Deep Blue
  static const Color primaryLight = Color(0xFF42A5F5);
  static const Color secondary = Color(0xFF00897B); // Teal
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color error = Color(0xFFD32F2F);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
}

class BookingStatusHelper {
  static Color getColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.requested:
        return Colors.orange.shade700; // Yellow-ish orange for visibility
      case BookingStatus.accepted:
        return Colors.blue.shade700;
      case BookingStatus.completed:
        return Colors.green.shade700;
      case BookingStatus.cancelled:
      case BookingStatus.rejected:
        return Colors.red.shade700;
    }
  }

  static IconData getIcon(BookingStatus status) {
    switch (status) {
      case BookingStatus.requested:
        return Icons.hourglass_empty;
      case BookingStatus.accepted:
        return Icons.check_circle_outline;
      case BookingStatus.completed:
        return Icons.task_alt;
      case BookingStatus.cancelled:
      case BookingStatus.rejected:
        return Icons.cancel_outlined;
    }
  }

  static String getLabel(BookingStatus status) {
    return status.name[0].toUpperCase() + status.name.substring(1);
  }
}
