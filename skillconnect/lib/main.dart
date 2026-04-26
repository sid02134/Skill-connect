import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/job_post_provider.dart';
import 'providers/language_provider.dart';
import 'providers/worker_provider.dart';

import 'screens/booking_screen.dart';
import 'screens/chat_list_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/job_posting_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'screens/profile_edit_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/worker_list_screen.dart';
// FIX: WorkerProfileScreen is the WORKER'S OWN profile management screen (no workerId).
//      WorkerDetailScreen is the CUSTOMER-FACING worker profile page (requires workerId).
//      They were previously both pointing to the same class, causing a compile error.
import 'screens/worker_detail_screen.dart';
import 'screens/worker/worker_main_screen.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final languageProvider = LanguageProvider();
  await languageProvider.loadSavedLanguage();
  runApp(SkillConnectApp(languageProvider: languageProvider));
}

class SkillConnectApp extends StatelessWidget {
  final LanguageProvider languageProvider;
  const SkillConnectApp({super.key, required this.languageProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => WorkerProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => JobPostProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider.value(value: languageProvider),
      ],
      child: Consumer<LanguageProvider>(
        builder: (ctx, langProvider, _) {
          return MaterialApp(
            title: 'SkillConnect',
            debugShowCheckedModeBanner: false,
            theme: _buildTheme(),
            locale: langProvider.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const AuthGate(),
            routes: {
              '/login':       (_) => const LoginScreen(),
              '/signup':      (_) => const SignupScreen(),
              '/home':        (_) => const MainScreen(),
              '/worker-home': (_) => const WorkerMainScreen(),
              '/search':      (_) => const SearchScreen(),
              '/workers':     (_) => const WorkerListScreen(),

              // FIX: Was WorkerProfileScreen(workerId: workerId) which failed to compile
              // because WorkerProfileScreen is the worker's OWN profile (no workerId param).
              // Now correctly routes to WorkerDetailScreen which accepts workerId.
              '/worker-profile': (ctx) {
                final args = ModalRoute.of(ctx)?.settings.arguments;
                final workerId = args is int ? args : 0;
                return WorkerDetailScreen(workerId: workerId);
              },

              '/booking':   (_) => const BookingScreen(),
              '/dashboard': (_) => const DashboardScreen(),
              '/job-posting': (_) => const JobPostingScreen(),
              '/messages':  (_) => const ChatListScreen(),
              '/profile':   (_) => const ProfileEditScreen(),
              '/settings':  (_) => const SettingsScreen(),
            },
          );
        },
      ),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.error)),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

// ── AuthGate ──────────────────────────────────────────────────────────────────

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final auth = context.read<AuthProvider>();
    final loggedIn = await auth.tryAutoLogin();
    if (!mounted) return;
    final route = loggedIn ? auth.homeRoute : '/login';
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.handyman, size: 64, color: AppColors.primary),
          SizedBox(height: 16),
          Text('SkillConnect',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold,
                  color: AppColors.primary)),
          SizedBox(height: 24),
          CircularProgressIndicator(),
        ]),
      ),
    );
  }
}
