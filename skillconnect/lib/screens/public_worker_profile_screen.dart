import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../utils/constants.dart';
import 'worker_detail_screen.dart';

class PublicWorkerProfileScreen extends StatefulWidget {
  final dynamic workerId; // Accepts the ID from HomeScreen

  const PublicWorkerProfileScreen({super.key, required this.workerId});

  @override
  State<PublicWorkerProfileScreen> createState() =>
      _PublicWorkerProfileScreenState();
}

class _PublicWorkerProfileScreenState extends State<PublicWorkerProfileScreen> {
  Map<String, dynamic>? _workerDetail;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchWorkerDetails();
  }

  Future<void> _fetchWorkerDetails() async {
    try {
      final res = await http
          .get(Uri.parse('${ApiConfig.workers}/${widget.workerId}'))
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 200 && mounted) {
        setState(() {
          _workerDetail = jsonDecode(res.body);
          _loading = false;
        });
      } else if (mounted) {
        setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_workerDetail == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Worker Profile')),
        body: const Center(child: Text('Failed to load worker profile.')),
      );
    }

    final String name = _workerDetail?['full_name'] ?? 'Worker';
    final String email = _workerDetail?['email'] ?? '';
    final String? profileImageUrl = _workerDetail?['profile_image_url'];
    final bool isAvailable = _workerDetail?['is_available'] == true;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Gradient header ─────────────────────────────────────
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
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
                      CircleAvatar(
                        radius: 52,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        backgroundImage: profileImageUrl != null
                            ? NetworkImage(profileImageUrl)
                            : null,
                        child: profileImageUrl == null
                            ? const Icon(
                                Icons.person,
                                size: 52,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Read-only Availability Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? Colors.green.withOpacity(0.85)
                              : Colors.red.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isAvailable
                                  ? Icons.circle
                                  : Icons.circle_outlined,
                              size: 10,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isAvailable ? 'Available' : 'Busy',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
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
                  // ── Read-Only Stats row ─────────────────────────────────────────
                  Row(
                    children: [
                      _StatBox(
                        value: '${_workerDetail?['total_reviews'] ?? 0}',
                        label: 'Reviews',
                        icon: Icons.people,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 12),
                      _StatBox(
                        value:
                            (double.tryParse(
                                      _workerDetail?['rating_avg']
                                              ?.toString() ??
                                          '0.0',
                                    ) ??
                                    0.0)
                                .toStringAsFixed(1),
                        label: 'Rating',
                        icon: Icons.star,
                        color: Colors.amber.shade700,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ── Profile info card ─────────────────────────────────
                  _SectionCard(
                    title: 'Professional Info',
                    icon: Icons.badge_outlined,
                    children: [
                      _infoRow(
                        'Bio',
                        _workerDetail?['bio'] ?? 'No bio provided',
                        icon: Icons.info_outline,
                      ),
                      _infoRow(
                        'Experience',
                        '${_workerDetail?['experience_years'] ?? 0} years',
                        icon: Icons.work_history_outlined,
                      ),
                      _infoRow(
                        'Service Area',
                        _workerDetail?['service_area'] ?? 'Not specified',
                        icon: Icons.location_on_outlined,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ── Services card ─────────────────────────────────────
                  _SectionCard(
                    title: 'Services Offered',
                    icon: Icons.build_outlined,
                    children: [
                      if (_workerDetail?['services'] == null ||
                          (_workerDetail!['services'] as List).isEmpty)
                        const Text(
                          'No services listed.',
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

                  const SizedBox(height: 24),

                  // ── Call to Action ─────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WorkerDetailScreen(
                              workerId: widget.workerId is int
                                  ? widget.workerId as int
                                  : int.tryParse(widget.workerId.toString()) ??
                                        0,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: const Text(
                        'Book this Worker',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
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
}

// Helper Widgets (You can keep these in a separate components file later to share between screens)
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
            color: Colors.black.withOpacity(0.04),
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

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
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
            ],
          ),
          const Divider(height: 20),
          ...children,
        ],
      ),
    ),
  );
}
