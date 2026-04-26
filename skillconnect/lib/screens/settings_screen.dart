import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/job_post_provider.dart';
import '../utils/constants.dart';

/// SettingsScreen — User profile, language, and app settings.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showLanguageDialog(BuildContext context) {
    final langProvider = context.read<LanguageProvider>();
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.selectLanguage),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: LanguageProvider.supportedLanguages.length,
              itemBuilder: (ctx, i) {
                final lang = LanguageProvider.supportedLanguages[i];
                final isSelected =
                    langProvider.locale.languageCode == lang.code;
                return ListTile(
                  leading: isSelected
                      ? const Icon(Icons.check_circle,
                          color: AppColors.primary)
                      : const Icon(Icons.circle_outlined),
                  title:
                      Text(lang.nativeName, style: const TextStyle(fontSize: 16)),
                  subtitle:
                      Text(lang.englishName, style: const TextStyle(fontSize: 12)),
                  onTap: () {
                    langProvider.setLocale(lang.code);
                    Navigator.pop(ctx);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.settings),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<AuthProvider>(
        builder: (ctx, auth, _) {
          final user = auth.user;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── Profile card ──────────────────────────────
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor:
                            AppColors.primaryLight.withValues(alpha: 0.2),
                        backgroundImage: user?.profileImageUrl != null
                            ? NetworkImage(user!.profileImageUrl!)
                            : null,
                        child: user?.profileImageUrl == null
                            ? const Icon(Icons.person,
                                size: 32, color: AppColors.primary)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.fullName ?? '—',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user?.email ?? '',
                              style: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Settings options ──────────────────────────
              _SettingsTile(
                icon: Icons.person_outline,
                title: l10n.profile,
                onTap: () => Navigator.pushNamed(context, '/profile'),
              ),
              _SettingsTile(
                icon: Icons.translate,
                title: l10n.changeLanguage,
                onTap: () => _showLanguageDialog(context),
              ),
              _SettingsTile(
                icon: Icons.info_outline,
                title: l10n.about,
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'SkillConnect',
                    applicationVersion: '1.0.0',
                    applicationLegalese: '© 2026 SkillConnect',
                  );
                },
              ),

              const SizedBox(height: 32),

              // ── Logout ────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    
                    // Clear other providers state across the app
                    context.read<BookingProvider>().reset();
                    context.read<JobPostProvider>().reset();
                    
                    await auth.logout();
                    navigator.pushNamedAndRemoveUntil('/login', (_) => false);
                  },
                  icon: const Icon(Icons.logout, color: AppColors.error),
                  label: Text(l10n.logout,
                      style: const TextStyle(color: AppColors.error)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Reusable settings row widget.
class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title),
        trailing:
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
