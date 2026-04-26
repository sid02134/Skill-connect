import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/booking.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onTap;

  const BookingCard({super.key, required this.booking, this.onTap});

  bool get _showContact =>
      booking.status == BookingStatus.accepted ||
      booking.status == BookingStatus.completed;

  @override
  Widget build(BuildContext context) {
    final statusColor = BookingStatusHelper.getColor(booking.status);
    final statusIcon  = BookingStatusHelper.getIcon(booking.status);
    final statusLabel = BookingStatusHelper.getLabel(booking.status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // ── Header ────────────────────────────────────────────
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                backgroundImage: booking.workerImageUrl != null
                    ? NetworkImage(booking.workerImageUrl!) : null,
                child: booking.workerImageUrl == null
                    ? const Icon(Icons.person, color: AppColors.primary, size: 28) : null,
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(booking.workerName ?? 'Worker',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(booking.serviceName ?? 'Service',
                    style: TextStyle(fontSize: 13,
                        color: AppColors.primary.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w600)),
              ])),
              // Status chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(statusIcon, size: 13, color: statusColor),
                  const SizedBox(width: 4),
                  Text(statusLabel, style: TextStyle(fontSize: 11,
                      fontWeight: FontWeight.bold, color: statusColor)),
                ]),
              ),
            ]),

            const Divider(height: 24, thickness: 0.5),

            // ── Date / time / type ─────────────────────────────
            Wrap(spacing: 16, runSpacing: 8, children: [
              _pill(Icons.calendar_today_outlined, Helpers.formatDate(booking.startDate)),
              if (booking.scheduledTime != null)
                _pill(Icons.access_time_outlined, booking.scheduledTime!),
              _pill(Icons.repeat, booking.bookingType.replaceAll('_', ' ').toUpperCase()),
            ]),

            const SizedBox(height: 10),

            // ── Address ────────────────────────────────────────
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.location_on_outlined, size: 15, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Expanded(child: Text(booking.address,
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),

            // ── Notes ──────────────────────────────────────────
            if (booking.notes != null && booking.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.note_outlined, size: 15, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Expanded(child: Text(booking.notes!,
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    maxLines: 2, overflow: TextOverflow.ellipsis)),
              ]),
            ],

            // ── Contact details (only when accepted / completed) ─
            if (_showContact) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(Icons.contact_phone_outlined, size: 16, color: Colors.green.shade700),
                    const SizedBox(width: 6),
                    Text('Worker Contact Details',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                            color: Colors.green.shade800)),
                  ]),
                  const SizedBox(height: 8),
                  if (booking.workerPhone != null)
                    _contactRow(
                      icon: Icons.phone_outlined,
                      label: booking.workerPhone!,
                      color: Colors.green.shade700,
                      onTap: () => _launch('tel:${booking.workerPhone}'),
                    ),
                  if (booking.workerEmail != null) ...[
                    const SizedBox(height: 6),
                    _contactRow(
                      icon: Icons.email_outlined,
                      label: booking.workerEmail!,
                      color: Colors.blue.shade700,
                      onTap: () => _launch('mailto:${booking.workerEmail}'),
                    ),
                  ],
                ]),
              ),
            ],

            // ── Completion Code (Only for Customers on active jobs) ──
            if (booking.completionCode != null && booking.status == BookingStatus.accepted) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_user_outlined, color: AppColors.secondary, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Verification Code',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                          Text(booking.completionCode!,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 4, color: AppColors.secondary)),
                        ],
                      ),
                    ),
                    const Tooltip(
                      message: 'Share this code with the worker only after the job is completed.',
                      child: Icon(Icons.info_outline, size: 16, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // ── Price & Review Action ──────────────────────────
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text('Total Price',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  Text(
                    booking.price != null ? '₹${booking.price}' : 'Rate pending',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
                        color: booking.price != null ? AppColors.secondary : AppColors.textSecondary),
                  ),
                ],
              ),

              if (booking.status == BookingStatus.completed && !booking.isReviewed)
                ElevatedButton.icon(
                  onPressed: () => _showReviewDialog(context),
                  icon: const Icon(Icons.star_outline, size: 18),
                  label: const Text('Rate & Review'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              
              if (booking.isReviewed)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.star, size: 14, color: Colors.amber.shade700),
                      const SizedBox(width: 4),
                      Text('Reviewed', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.amber.shade800)),
                    ],
                  ),
                ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _showReviewDialog(BuildContext context) {
    int rating = 5;
    final commentCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Rate Worker'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('How was your experience with the worker?'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                    onPressed: () => setState(() => rating = index + 1),
                  );
                }),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add a comment (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final token = ctx.read<AuthProvider>().token;
                if (token == null) return;

                final ok = await ctx.read<BookingProvider>().submitReview(
                  token,
                  booking.id,
                  rating,
                  commentCtrl.text.trim().isEmpty ? null : commentCtrl.text.trim(),
                );

                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  if (ok) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('Thank you for your feedback!'), backgroundColor: Colors.green),
                    );
                  } else {
                    final err = ctx.read<BookingProvider>().errorMessage;
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text(err ?? 'Failed to submit review'), backgroundColor: Colors.red),
                    );
                    ctx.read<BookingProvider>().clearError();
                  }
                }
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(IconData icon, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 14, color: AppColors.textSecondary),
    const SizedBox(width: 4),
    Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary,
        fontWeight: FontWeight.w500)),
  ]);

  Widget _contactRow({required IconData icon, required String label,
      required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Row(children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(fontSize: 13, color: color,
            decoration: TextDecoration.underline, fontWeight: FontWeight.w500)),
      ]),
    );
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }
}