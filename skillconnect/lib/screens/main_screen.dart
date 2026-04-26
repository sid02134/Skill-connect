import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/booking_provider.dart';
import '../providers/job_post_provider.dart';
import '../utils/constants.dart';

import 'home_screen.dart';
import 'dashboard_screen.dart';
import 'job_posting_screen.dart';
import 'settings_screen.dart';

/// MainScreen — Root shell that hosts the four primary tabs via
/// [NavigationBar] + [IndexedStack].
///
/// FIXES APPLIED:
///   • Reads an optional `initialIndex` int from route arguments.
///     BookingScreen now navigates here with `arguments: {initialIndex: 1}`
///     after a successful booking, so the user lands directly on the Bookings
///     tab and sees their new booking instantly (already in the provider list).
///
/// IndexedStack keeps every child alive so scroll position, form input,
/// and other ephemeral state are preserved when the user switches tabs.

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  /// The four top-level tab screens.
  /// Declared as a field so they are created once and kept alive.
  final List<Widget> _screens = const [
    HomeScreen(),       // 0 — Home
    DashboardScreen(),  // 1 — Bookings
    JobPostingScreen(), // 2 — Job Posting
    SettingsScreen(),   // 3 — Settings
  ];

  bool _argumentsProcessed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    if (_argumentsProcessed) return;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      final idx = args['initialIndex'];
      if (idx is int && idx >= 0 && idx < _screens.length) {
        _selectedIndex = idx;
        _argumentsProcessed = true;
      }
    } else {
      // If no arguments, we still consider the initial state processed
      _argumentsProcessed = true;
    }
  }

  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onTabSelected,
        animationDuration: const Duration(milliseconds: 400),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primary.withValues(alpha: 0.12),
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home, color: AppColors.primary),
            label: l10n.home,
          ),
          Consumer<BookingProvider>(
            builder: (_, p, __) => NavigationDestination(
              icon: Badge.count(
                count: p.unseenActiveCount,
                isLabelVisible: p.unseenActiveCount > 0,
                child: const Icon(Icons.calendar_today_outlined),
              ),
              selectedIcon: const Icon(Icons.calendar_today, color: AppColors.primary),
              label: l10n.myBookings,
            ),
          ),
          Consumer<JobPostProvider>(
            builder: (_, p, __) => NavigationDestination(
              icon: Badge.count(
                count: p.totalPendingApplications,
                isLabelVisible: p.totalPendingApplications > 0,
                child: const Icon(Icons.work_outline),
              ),
              selectedIcon: const Icon(Icons.work, color: AppColors.primary),
              label: l10n.jobPosting,
            ),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings, color: AppColors.primary),
            label: l10n.settings,
          ),
        ],
      ),
    );
  }
}