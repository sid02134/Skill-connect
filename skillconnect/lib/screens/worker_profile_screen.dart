import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../config/api_config.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/language_provider.dart';
import '../models/booking.dart';
import '../services/user_service.dart';
import '../utils/constants.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/helpers.dart';

/// WorkerProfileScreen
///
/// The worker's own profile page — shows their stats, lets them:
///   • Toggle availability on/off
///   • Edit bio, experience, service area
///   • Manage services they offer
///   • Change app language
///   • View their job history stats
///   • Logout

class WorkerProfileScreen extends StatefulWidget {
  const WorkerProfileScreen({super.key});

  @override
  State<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends State<WorkerProfileScreen> {
  Map<String, dynamic>? _workerDetail;
  bool _loadingProfile = false;
  bool _savingToggle = false;
  bool _uploadingImage = false;
  final _userService = UserService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
      _loadBookings();
    });
  }

  Future<void> _pickAndUploadImage() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile == null) return;

    setState(() => _uploadingImage = true);

    try {
      await _userService.uploadProfileImage(token, pickedFile.path);
      await context.read<AuthProvider>().tryAutoLogin();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile image updated ✓'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingImage = false);
    }
  }

  Future<void> _loadProfile() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    setState(() => _loadingProfile = true);
    try {
      final res = await http
          .get(
            Uri.parse('${ApiConfig.workers}/me'),
            headers: Helpers.getAuthHeaders(token),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200 && mounted) {
        setState(() => _workerDetail = jsonDecode(res.body));
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingProfile = false);
  }

  void _loadBookings() {
    final token = context.read<AuthProvider>().token;
    final p = context.read<BookingProvider>();
    if (token != null && p.bookings.isEmpty && !p.isLoading) {
      p.fetchMyBookings(token);
    }
  }

  Future<void> _toggleAvailability() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || _workerDetail == null) return;
    setState(() => _savingToggle = true);
    final newVal = !(_workerDetail!['is_available'] as bool? ?? true);
    try {
      final res = await http
          .patch(
            Uri.parse('${ApiConfig.workers}/me'),
            headers: Helpers.getAuthHeaders(token),
            body: jsonEncode({'is_available': newVal}),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200 && mounted) {
        setState(() => _workerDetail = jsonDecode(res.body));
      }
    } catch (_) {}
    if (mounted) setState(() => _savingToggle = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Gradient header ─────────────────────────────────────
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, Color(0xFF0D3D6B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 16),
                      // Avatar
                      Stack(
                        children: [
                          GestureDetector(
                            onTap: _uploadingImage ? null : _pickAndUploadImage,
                            child: Container(
                              width: 104,
                              height: 104,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: ClipOval(
                                      child: user?.profileImageUrl != null && user!.profileImageUrl!.isNotEmpty
                                          ? Image.network(
                                              user.profileImageUrl!,
                                              width: 104,
                                              height: 104,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Center(
                                                child: Icon(
                                                  Icons.person,
                                                  size: 52,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            )
                                          : const Center(
                                              child: Icon(
                                                Icons.person,
                                                size: 52,
                                                color: Colors.white,
                                              ),
                                            ),
                                    ),
                                  ),
                                  if (_uploadingImage)
                                    Positioned.fill(
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          color: Colors.black26,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Center(
                                          child: CircularProgressIndicator(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _pickAndUploadImage,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: AppColors.secondary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        user?.fullName ?? 'Worker',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? '',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Availability toggle pill
                      GestureDetector(
                        onTap: _savingToggle ? null : _toggleAvailability,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: (_workerDetail?['is_available'] == true)
                                ? Colors.green.withValues(alpha: 0.85)
                                : Colors.red.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_savingToggle)
                                const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              else
                                Icon(
                                  (_workerDetail?['is_available'] == true)
                                      ? Icons.circle
                                      : Icons.circle_outlined,
                                  size: 10,
                                  color: Colors.white,
                                ),
                              const SizedBox(width: 6),
                              Text(
                                (_workerDetail?['is_available'] == true)
                                    ? 'Available'
                                    : 'Unavailable',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.swap_horiz,
                                size: 14,
                                color: Colors.white70,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ── Stats row ─────────────────────────────────────────
                  Consumer<BookingProvider>(
                    builder: (_, bp, __) {
                      final completed = bp.bookings
                          .where((b) => b.status == BookingStatus.completed)
                          .length;
                      final pending = bp.bookings
                          .where((b) => b.status == BookingStatus.requested)
                          .length;
                      final dynamic ratingValue = _workerDetail?['rating_avg'];
                      final double rating = (ratingValue is num)
                          ? ratingValue.toDouble()
                          : double.tryParse(ratingValue?.toString() ?? '0.0') ??
                                0.0;
                      return _StatsRow(
                        completed: completed,
                        pending: pending,
                        rating: rating,
                        reviews: (_workerDetail?['total_reviews'] as int?) ?? 0,
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // ── Profile info card ─────────────────────────────────
                  _SectionCard(
                    title: 'Professional Info',
                    icon: Icons.badge_outlined,
                    onEdit: _editProfessionalInfo,
                    children: [
                      if (_loadingProfile)
                        const Center(child: CircularProgressIndicator())
                      else ...[
                        _infoRow(
                          'Bio',
                          _workerDetail?['bio'] ?? 'Not set',
                          icon: Icons.info_outline,
                        ),
                        _infoRow(
                          'Experience',
                          '${_workerDetail?['experience_years'] ?? 0} years',
                          icon: Icons.work_history_outlined,
                        ),
                        _infoRow(
                          'Service Area',
                          _workerDetail?['service_area'] ?? 'Not set',
                          icon: Icons.location_on_outlined,
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ── Services card ─────────────────────────────────────
                  _SectionCard(
                    title: 'Services Offered',
                    icon: Icons.build_outlined,
                    onEdit: _editServices,
                    children: [
                      if (_workerDetail?['services'] == null ||
                          (_workerDetail!['services'] as List).isEmpty)
                        const Text(
                          'No services added yet.',
                          style: TextStyle(color: AppColors.textSecondary),
                        )
                      else
                        ...(_workerDetail!['services'] as List).map(
                          (s) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_outline,
                                  size: 18,
                                  color: AppColors.secondary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    s['service_name'] ?? '',
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                ),
                                if (s['hourly_rate'] != null)
                                  Text(
                                    '₹${s['hourly_rate']}/hr',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ── Settings card ─────────────────────────────────────
                  _SectionCard(
                    title: 'Settings',
                    icon: Icons.settings_outlined,
                    children: [
                      Consumer<LanguageProvider>(
                        builder: (_, lang, __) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.language,
                            color: AppColors.primary,
                          ),
                          title: const Text('Language'),
                          subtitle: Text(
                            LanguageProvider.supportedLanguages
                                .firstWhere(
                                  (l) => l.code == lang.locale.languageCode,
                                  orElse: () =>
                                      LanguageProvider.supportedLanguages.first,
                                )
                                .nativeName,
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _showLangPicker(context),
                        ),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.person_outline,
                          color: AppColors.primary,
                        ),
                        title: const Text('Edit Personal Info'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: _editBasicInfo,
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.logout, color: Colors.red),
                        title: const Text(
                          'Sign Out',
                          style: TextStyle(color: Colors.red),
                        ),
                        onTap: () async {
                          await context.read<AuthProvider>().logout();
                          if (mounted) {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/login',
                              (_) => false,
                            );
                          }
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {required IconData icon}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  // ── Edit sheets ────────────────────────────────────────────

  void _editBasicInfo() {
    final user = context.read<AuthProvider>().user;
    final nameCtrl = TextEditingController(text: user?.fullName ?? '');
    final phoneCtrl = TextEditingController(text: user?.phone ?? '');

    _showEditSheet(
      'Personal Info',
      [
        TextFormField(
          controller: nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Full Name',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone',
            prefixIcon: Icon(Icons.phone_outlined),
          ),
        ),
      ],
      onSave: () async {
        final token = context.read<AuthProvider>().token;
        if (token == null) return;
        await http.patch(
          Uri.parse(ApiConfig.profile),
          headers: Helpers.getAuthHeaders(token),
          body: jsonEncode({
            'full_name': nameCtrl.text.trim(),
            'phone': phoneCtrl.text.trim(),
          }),
        );
        await context.read<AuthProvider>().tryAutoLogin();
      },
    );
  }

  void _editProfessionalInfo() {
    final bioCtrl = TextEditingController(text: _workerDetail?['bio'] ?? '');
    final expCtrl = TextEditingController(
      text: (_workerDetail?['experience_years'] ?? 0).toString(),
    );
    final areaCtrl = TextEditingController(
      text: _workerDetail?['service_area'] ?? '',
    );

    _showEditSheet(
      'Professional Info',
      [
        TextFormField(
          controller: bioCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Bio / About You',
            prefixIcon: Icon(Icons.info_outline),
            alignLabelWithHint: true,
          ),
          maxLength: 300,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: expCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Years of Experience',
            prefixIcon: Icon(Icons.work_history_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: areaCtrl,
          decoration: const InputDecoration(
            labelText: 'Service Area (city / area)',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ),
      ],
      onSave: () async {
        final token = context.read<AuthProvider>().token;
        if (token == null) return;
        final res = await http.patch(
          Uri.parse('${ApiConfig.workers}/me'),
          headers: Helpers.getAuthHeaders(token),
          body: jsonEncode({
            'bio': bioCtrl.text.trim(),
            'experience_years': int.tryParse(expCtrl.text.trim()) ?? 0,
            'service_area': areaCtrl.text.trim(),
          }),
        );
        if (res.statusCode == 200 && mounted) {
          setState(() => _workerDetail = jsonDecode(res.body));
        }
      },
    );
  }

  void _editServices() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Service management coming soon — use the web dashboard.',
        ),
      ),
    );
  }

  void _showEditSheet(
    String title,
    List<Widget> fields, {
    required Future<void> Function() onSave,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EditSheet(title: title, fields: fields, onSave: onSave),
    );
  }

  void _showLangPicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Select Language'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: LanguageProvider.supportedLanguages.length,
            itemBuilder: (_, i) {
              final l = LanguageProvider.supportedLanguages[i];
              final lang = context.read<LanguageProvider>();
              final selected = lang.locale.languageCode == l.code;
              return ListTile(
                leading: selected
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : const Icon(Icons.circle_outlined),
                title: Text(l.nativeName),
                subtitle: Text(l.englishName),
                onTap: () {
                  context.read<LanguageProvider>().setLocale(l.code);
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Stats Row widget ──────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final int completed;
  final int pending;
  final double rating;
  final int reviews;
  const _StatsRow({
    required this.completed,
    required this.pending,
    required this.rating,
    required this.reviews,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatBox(
          value: '$completed',
          label: 'Completed',
          icon: Icons.task_alt,
          color: AppColors.secondary,
        ),
        const SizedBox(width: 12),
        _StatBox(
          value: '$pending',
          label: 'Pending',
          icon: Icons.hourglass_empty,
          color: Colors.orange.shade600,
        ),
        const SizedBox(width: 12),
        _StatBox(
          value: rating.toStringAsFixed(1),
          label: '$reviews reviews',
          icon: Icons.star,
          color: Colors.amber.shade700,
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  const _StatBox({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

// ── Section Card widget ───────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onEdit;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    this.onEdit,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (onEdit != null)
                InkWell(
                  onTap: onEdit,
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const Divider(height: 20),
          ...children,
        ],
      ),
    ),
  );
}

// ── Generic edit bottom sheet ─────────────────────────────────────────────────

class _EditSheet extends StatefulWidget {
  final String title;
  final List<Widget> fields;
  final Future<void> Function() onSave;
  const _EditSheet({
    required this.title,
    required this.fields,
    required this.onSave,
  });
  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              widget.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ...widget.fields,
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving
                  ? null
                  : () async {
                      setState(() => _saving = true);
                      await widget.onSave();
                      if (mounted) {
                        setState(() => _saving = false);
                        Navigator.pop(context);
                      }
                    },
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
