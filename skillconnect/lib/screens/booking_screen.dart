import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';

/// BookingScreen — form to create a new booking for a worker + service.
///
/// FIXES APPLIED:
///   1. Navigation: was pushing '/dashboard' (a standalone screen with no
///      bottom navigation bar, leaving the user stuck).  Now calls
///      Navigator.pushNamedAndRemoveUntil(context, '/home', ...) and passes
///      {initialIndex: 1} so MainScreen opens directly on the Bookings tab.
///   2. Guard: navigation only happens AFTER provider.createBooking() returns
///      true — the booking object is already in the provider list so the
///      Bookings tab shows it instantly without a backend re-fetch.

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _startDate;
  TimeOfDay? _scheduledTime;
  String _bookingType = 'one_time';

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // ── Date / Time pickers ────────────────────────────────────

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null) setState(() => _scheduledTime = picked);
  }

  // ── Submit ─────────────────────────────────────────────────

  Future<void> _handleBooking() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;

    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pleaseSelectDate),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Route arguments are set by WorkerProfileScreen._navigateToBooking().
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final token = context.read<AuthProvider>().token;

    if (token == null || args == null) {
      // Should never happen if navigation is set up correctly, but guard anyway.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Missing booking details. Please go back and try again.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final data = <String, dynamic>{
      'worker_id': args['workerId'],
      'service_id': args['serviceId'],
      'booking_type': _bookingType,
      'start_date': _startDate!.toIso8601String().split('T')[0],
      'address': _addressController.text.trim(),
      'notes': _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    };

    if (_scheduledTime != null) {
      data['scheduled_time'] =
          '${_scheduledTime!.hour.toString().padLeft(2, '0')}:'
          '${_scheduledTime!.minute.toString().padLeft(2, '0')}:00';
    }

    final bookingProvider = context.read<BookingProvider>();
    final success = await bookingProvider.createBooking(token, data);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.bookingCreated),
          backgroundColor: Colors.green,
        ),
      );

      // FIX: Navigate back to MainScreen and open the Bookings tab (index 1).
      //
      // Why pushNamedAndRemoveUntil instead of pushReplacementNamed('/dashboard')?
      //   • '/dashboard' renders a standalone DashboardScreen that has no bottom
      //     navigation bar — the user gets stuck with no way to go home.
      //   • Clearing the back-stack back to '/home' restores the full shell
      //     (MainScreen with NavigationBar).
      //   • Passing {initialIndex: 1} tells MainScreen to start on the
      //     Bookings tab.  The booking is already in the provider list (inserted
      //     in createBooking), so it appears instantly — no extra API call.
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/home',
        (route) => false,
        arguments: {'initialIndex': 1},
      );
    } else if (bookingProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bookingProvider.errorMessage!),
          backgroundColor: AppColors.error,
        ),
      );
      bookingProvider.clearError();
    }
  }

  // ── Build ──────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final workerName = args?['workerName'] ?? '';
    final serviceName = args?['serviceName'] ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('${l10n.bookNow} — $workerName')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Service summary banner
              if (serviceName.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.build_outlined,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Booking: $serviceName',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Date picker
              Text(l10n.selectDate,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          color: AppColors.textSecondary),
                      const SizedBox(width: 12),
                      Text(
                        _startDate != null
                            ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                            : l10n.tapToSelectDate,
                        style: TextStyle(
                          color: _startDate != null
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Time picker
              Text(l10n.preferredTime,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickTime,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time,
                          color: AppColors.textSecondary),
                      const SizedBox(width: 12),
                      Text(
                        _scheduledTime != null
                            ? _scheduledTime!.format(context)
                            : l10n.tapToSelectTime,
                        style: TextStyle(
                          color: _scheduledTime != null
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Booking type
              DropdownButtonFormField<String>(
                initialValue: _bookingType,
                decoration: InputDecoration(
                  labelText: l10n.bookingType,
                  prefixIcon: const Icon(Icons.repeat),
                ),
                items: [
                  DropdownMenuItem(
                      value: 'one_time', child: Text(l10n.oneTime)),
                  DropdownMenuItem(
                      value: 'weekly', child: Text(l10n.weekly)),
                  DropdownMenuItem(
                      value: 'monthly', child: Text(l10n.monthly)),
                ],
                onChanged: (v) => setState(() => _bookingType = v!),
              ),
              const SizedBox(height: 16),

              // Address
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                validator: Validators.validateAddress,
                decoration: InputDecoration(
                  labelText: l10n.serviceAddress,
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 16),

              // Notes / job description
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.notesOptional,
                  prefixIcon: const Icon(Icons.note_outlined),
                ),
              ),
              const SizedBox(height: 24),

              // Submit button
              Consumer<BookingProvider>(
                builder: (ctx, provider, _) {
                  return ElevatedButton.icon(
                    onPressed: provider.isLoading ? null : _handleBooking,
                    icon: provider.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                      provider.isLoading
                          ? l10n.creating
                          : l10n.confirmBooking,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}