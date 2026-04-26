import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/constants.dart';
import 'package:provider/provider.dart';
import '../../providers/booking_provider.dart';
import '../worker_home_screen.dart';
import '../worker_bookings_screen.dart';
import '../chat_list_screen.dart';
import '../worker_profile_screen.dart';

/// WorkerMainScreen — shown to users with role == 'worker'.
/// Has 4 tabs: Browse Jobs | My Bookings | Messages | Profile
class WorkerMainScreen extends StatefulWidget {
  const WorkerMainScreen({super.key});
  @override State<WorkerMainScreen> createState() => _WorkerMainScreenState();
}

class _WorkerMainScreenState extends State<WorkerMainScreen> {
  int _idx = 0;

  final _screens = const [
    WorkerHomeScreen(),     // 0 — Browse job posts
    WorkerBookingsScreen(), // 1 — My booked jobs
    ChatListScreen(),       // 2 — Messages (shared)
    WorkerProfileScreen(),  // 3 — Worker profile / settings
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(index: _idx, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primary.withValues(alpha: 0.12),
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.work_outline),
            selectedIcon: const Icon(Icons.work, color: AppColors.primary),
            label: l10n.jobPosting,
          ),
          Consumer<BookingProvider>(
            builder: (_, p, __) => NavigationDestination(
              icon: Badge.count(
                count: p.unseenWorkerActiveCount,
                isLabelVisible: p.unseenWorkerActiveCount > 0,
                child: const Icon(Icons.calendar_today_outlined),
              ),
              selectedIcon: const Icon(Icons.calendar_today, color: AppColors.primary),
              label: l10n.myBookings,
            ),
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline),
            selectedIcon: const Icon(Icons.chat_bubble, color: AppColors.primary),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person, color: AppColors.primary),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}