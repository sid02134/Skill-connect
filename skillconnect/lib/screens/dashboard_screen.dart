import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../widgets/booking_card.dart';
import '../utils/constants.dart';
import '../models/booking.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadBookings());
  }

  void _loadBookings({bool force = false}) {
    final token = context.read<AuthProvider>().token;
    final provider = context.read<BookingProvider>();

    if (token == null) return;

    if (force || !provider.isLoading) {
      provider.fetchMyBookings(token);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<BookingProvider>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.myBookings),
              if (provider.unseenActiveCount > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                      color: Colors.red, shape: BoxShape.circle),
                  child: Text(
                    '${provider.unseenActiveCount}',
                    style: const TextStyle(fontSize: 10, color: Colors.white),
                  ),
                ),
              ],
            ],
          ),
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh',
              onPressed: () => _loadBookings(force: true),
            ),
          ],
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            onTap: (index) {
              if (index == 0) {
                final token = context.read<AuthProvider>().token;
                if (token != null) {
                  context.read<BookingProvider>().markActiveBookingsAsViewed(token);
                }
              }
            },
            tabs: [
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Active'),
                    if (provider.unseenActiveCount > 0) ...[
                      const SizedBox(width: 4),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                            color: Colors.red, shape: BoxShape.circle),
                      ),
                    ],
                  ],
                ),
              ),
              const Tab(text: 'Pending'),
              const Tab(text: 'History'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildFilteredList(l10n, [BookingStatus.accepted]),
            _buildFilteredList(l10n, [BookingStatus.requested]),
            _buildFilteredList(l10n, [
              BookingStatus.completed,
              BookingStatus.cancelled,
              BookingStatus.rejected
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildFilteredList(AppLocalizations l10n, List<BookingStatus> statuses) {
    return Consumer<BookingProvider>(
      builder: (ctx, provider, _) {
        if (provider.isLoading && provider.bookings.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final filtered = provider.bookings
            .where((b) => statuses.contains(b.status))
            .toList();

        if (filtered.isEmpty) {
          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${provider.errorMessage}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  TextButton(
                    onPressed: () => _loadBookings(force: true),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_note_outlined,
                    size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text(
                  'No ${statuses.first.name} bookings',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _loadBookings(force: true),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: filtered.length,
            itemBuilder: (ctx, i) => BookingCard(booking: filtered[i]),
          ),
        );
      },
    );
  }
}