import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/booking.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

/// WorkerBookingsScreen
///
/// Shows a worker all their bookings split into 3 tabs:
///   Pending   → bookings in "requested" state — can Accept or Reject
///   Active    → accepted bookings — can mark as Completed
///   History   → completed, rejected, cancelled bookings (read-only)

class WorkerBookingsScreen extends StatefulWidget {
  const WorkerBookingsScreen({super.key});

  @override
  State<WorkerBookingsScreen> createState() => _WorkerBookingsScreenState();
}

class _WorkerBookingsScreenState extends State<WorkerBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _tabs.addListener(_handleTabChange);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _handleTabChange() {
    if (_tabs.index == 1) {
      // Active tab selected — mark as viewed by worker
      final token = context.read<AuthProvider>().token;
      if (token != null) {
        context.read<BookingProvider>().markWorkerActiveBookingsAsViewed(token);
      }
    }
  }

  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  void _load({bool force = false}) {
    final token = context.read<AuthProvider>().token;
    final p = context.read<BookingProvider>();
    if (token != null && (force || (p.bookings.isEmpty && !p.isLoading))) {
      p.fetchMyBookings(token);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Consumer<BookingProvider>(
          builder: (_, p, __) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('My Jobs'),
              if (p.unseenWorkerActiveCount > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                      color: Colors.red, shape: BoxShape.circle),
                  child: Text(
                    '${p.unseenWorkerActiveCount}',
                    style: const TextStyle(fontSize: 10, color: Colors.white),
                  ),
                ),
              ],
            ],
          ),
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _load(force: true),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: [
            const Tab(text: 'Pending', icon: Icon(Icons.hourglass_empty, size: 18)),
            Tab(
              child: Consumer<BookingProvider>(
                builder: (_, p, __) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.engineering, size: 18),
                    const SizedBox(width: 8),
                    const Text('Active'),
                    if (p.unseenWorkerActiveCount > 0) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Text(
                          '${p.unseenWorkerActiveCount}',
                          style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Tab(text: 'History', icon: Icon(Icons.history, size: 18)),
          ],
        ),
      ),
      body: Consumer<BookingProvider>(builder: (_, p, __) {
        if (p.isLoading && p.bookings.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final pending   = p.bookings.where((b) => b.status == BookingStatus.requested).toList();
        final active    = p.bookings.where((b) => b.status == BookingStatus.accepted).toList();
        final history   = p.bookings.where((b) =>
            b.status == BookingStatus.completed ||
            b.status == BookingStatus.rejected ||
            b.status == BookingStatus.cancelled).toList();

        return TabBarView(
          controller: _tabs,
          children: [
            _BookingTabList(
              bookings: pending,
              emptyIcon: Icons.inbox_outlined,
              emptyTitle: 'No pending requests',
              emptySubtitle: 'New booking requests will appear here',
              onRefresh: () async => _load(force: true),
              cardBuilder: (b) => _WorkerBookingCard(booking: b, onAction: _handleAction),
            ),
            _BookingTabList(
              bookings: active,
              emptyIcon: Icons.engineering_outlined,
              emptyTitle: 'No active jobs',
              emptySubtitle: 'Jobs you accept will show here',
              onRefresh: () async => _load(force: true),
              cardBuilder: (b) => _WorkerBookingCard(booking: b, onAction: _handleAction),
            ),
            _BookingTabList(
              bookings: history,
              emptyIcon: Icons.history_outlined,
              emptyTitle: 'No job history yet',
              emptySubtitle: 'Completed and closed jobs appear here',
              onRefresh: () async => _load(force: true),
              cardBuilder: (b) => _WorkerBookingCard(booking: b, onAction: null),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _handleAction(int bookingId, String newStatus, {String? code}) async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;

    bool ok;
    if (newStatus == 'completed' && code != null) {
      ok = await context.read<BookingProvider>().completeBooking(token, bookingId, code);
    } else {
      ok = await context.read<BookingProvider>().updateStatus(token, bookingId, newStatus);
    }

    if (mounted) {
      String label;
      if (newStatus == 'completed') {
        label = ok ? 'Job Completed ✓' : (context.read<BookingProvider>().errorMessage ?? 'Invalid Code');
      } else {
        label = ok ? 'Booking ${newStatus[0].toUpperCase()}${newStatus.substring(1)} ✓' : (context.read<BookingProvider>().errorMessage ?? 'Failed');
      }

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(label),
        backgroundColor: ok ? Colors.green : Colors.red,
      ));
    }
  }
}

// ── Tab list wrapper ──────────────────────────────────────────────────────────

class _BookingTabList extends StatelessWidget {
  final List<Booking> bookings;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;
  final Future<void> Function() onRefresh;
  final Widget Function(Booking) cardBuilder;

  const _BookingTabList({
    required this.bookings,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onRefresh,
    required this.cardBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(emptyIcon, size: 72, color: Colors.grey.shade300),
        const SizedBox(height: 16),
        Text(emptyTitle, style: const TextStyle(fontSize: 18,
            fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        Text(emptySubtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            textAlign: TextAlign.center),
      ]));
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: bookings.length,
        itemBuilder: (_, i) => cardBuilder(bookings[i]),
      ),
    );
  }
}

// ── Worker Booking Card ───────────────────────────────────────────────────────

class _WorkerBookingCard extends StatelessWidget {
  final Booking booking;
  final Future<void> Function(int bookingId, String status, {String? code})? onAction;

  const _WorkerBookingCard({required this.booking, required this.onAction});

  @override
  Widget build(BuildContext context) {
    final statusColor = BookingStatusHelper.getColor(booking.status);
    final statusLabel = BookingStatusHelper.getLabel(booking.status);
    final statusIcon  = BookingStatusHelper.getIcon(booking.status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── Header: booking ID + status ──────────────────────
          Row(children: [
            Expanded(child: Text('Booking #${booking.id}',
                style: const TextStyle(fontWeight: FontWeight.bold,
                    fontSize: 15, color: AppColors.textPrimary))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(statusIcon, size: 13, color: statusColor),
                const SizedBox(width: 4),
                Text(statusLabel, style: TextStyle(fontSize: 11,
                    fontWeight: FontWeight.bold, color: statusColor)),
              ]),
            ),
          ]),

          const Divider(height: 20),

          // ── Service + Date ───────────────────────────────────
          _row(Icons.build_outlined, booking.serviceName ?? 'Service'),
          const SizedBox(height: 8),
          _row(Icons.calendar_today_outlined, Helpers.formatDate(booking.startDate)),
          if (booking.scheduledTime != null) ...[
            const SizedBox(height: 4),
            _row(Icons.access_time_outlined, booking.scheduledTime!),
          ],
          const SizedBox(height: 8),
          _row(Icons.location_on_outlined, booking.address),

          // ── Notes ────────────────────────────────────────────
          if (booking.notes != null && booking.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _row(Icons.note_outlined, booking.notes!, maxLines: 3),
          ],

          // ── Price ────────────────────────────────────────────
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Agreed Price',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            Text(booking.price != null ? '₹${booking.price}' : 'Rate pending',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold,
                    color: booking.price != null ? AppColors.secondary : AppColors.textSecondary)),
          ]),

          // ── Action Buttons ───────────────────────────────────
          if (onAction != null) ...[
            const SizedBox(height: 16),
            _buildActions(context),
          ],
        ]),
      ),
    );
  }

  Widget _row(IconData icon, String text, {int maxLines = 1}) => Row(
    crossAxisAlignment: maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
    children: [
      Icon(icon, size: 15, color: AppColors.textSecondary),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          maxLines: maxLines, overflow: TextOverflow.ellipsis)),
    ],
  );

  Widget _buildActions(BuildContext context) {
    if (booking.status == BookingStatus.requested) {
      return Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => onAction!(booking.id, 'rejected'),
            icon: const Icon(Icons.close, size: 18, color: Colors.red),
            label: const Text('Decline', style: TextStyle(color: Colors.red)),
            style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => onAction!(booking.id, 'accepted'),
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Accept'),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          ),
        ),
      ]);
    }

    if (booking.status == BookingStatus.accepted) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _confirmComplete(context),
          icon: const Icon(Icons.task_alt),
          label: const Text('Mark as Completed'),
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  void _confirmComplete(BuildContext context) {
    final codeCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Complete Job'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'To complete this job, please enter the 5-digit verification code provided by the customer.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: codeCtrl,
              keyboardType: TextInputType.number,
              maxLength: 5,
              decoration: const InputDecoration(
                labelText: 'Verification Code',
                hintText: 'e.g. 12345',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_person_outlined),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final val = codeCtrl.text.trim();
              if (val.length != 5) return;
              Navigator.pop(ctx);
              onAction!(booking.id, 'completed', code: val);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
            child: const Text('Verify & Complete'),
          ),
        ],
      ),
    );
  }
}