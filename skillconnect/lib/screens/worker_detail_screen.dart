import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/worker_provider.dart';
import '../models/worker.dart';
import '../utils/constants.dart';

/// WorkerDetailScreen — Customer-facing worker profile page.
///
/// Shows a worker's real profile fetched from the backend:
/// name, bio, services, ratings, and a Hire button.
///
/// Navigation contract (caller):
///   // By name (from WorkerListScreen):
///   Navigator.pushNamed(context, '/worker-profile', arguments: worker.id);
///
///   // Direct (from SearchScreen):
///   Navigator.push(context, MaterialPageRoute(
///     builder: (_) => WorkerDetailScreen(workerId: someId),
///   ));
///
/// IMPORTANT: This file is separate from worker_profile_screen.dart.
///   worker_profile_screen.dart  = worker's OWN profile management (no workerId)
///   worker_detail_screen.dart   = customer-facing view of a worker (requires workerId)

class WorkerDetailScreen extends StatefulWidget {
  final int workerId;
  const WorkerDetailScreen({super.key, required this.workerId});

  @override
  State<WorkerDetailScreen> createState() => _WorkerDetailScreenState();
}

class _WorkerDetailScreenState extends State<WorkerDetailScreen> {
  bool _initialized = false;
  bool _localLoading = false;
  int? _selectedServiceId;

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    _localLoading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<WorkerProvider>().fetchWorkerDetail(widget.workerId).then((_) {
        if (!mounted) return;
        final services =
            context.read<WorkerProvider>().selectedWorker?.services ?? [];
        setState(() {
          _localLoading = false;
          if (services.isNotEmpty && _selectedServiceId == null) {
            _selectedServiceId = services.first.serviceId;
          }
        });
      });
    });
  }

  void _retry() {
    setState(() => _localLoading = true);
    context.read<WorkerProvider>().fetchWorkerDetail(widget.workerId).then((_) {
      if (!mounted) return;
      final services =
          context.read<WorkerProvider>().selectedWorker?.services ?? [];
      setState(() {
        _localLoading = false;
        if (services.isNotEmpty && _selectedServiceId == null) {
          _selectedServiceId = services.first.serviceId;
        }
      });
    });
  }

  void _onServiceTap(int serviceId) => setState(() => _selectedServiceId = serviceId);

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Worker Profile',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(icon: const Icon(Icons.share_outlined), onPressed: () {}),
        ],
      ),
      bottomNavigationBar: Consumer<WorkerProvider>(
        builder: (ctx, provider, _) {
          final worker = provider.selectedWorker;
          final available = worker?.isAvailable ?? false;
          final canHire = available && _selectedServiceId != null && !_localLoading;
          return _buildBottomBar(context, worker, canHire, available);
        },
      ),
      body: Consumer<WorkerProvider>(
        builder: (ctx, provider, _) {
          if (provider.isLoading || _localLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 56, color: AppColors.error),
                    const SizedBox(height: 12),
                    Text(provider.errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          final worker = provider.selectedWorker;
          if (worker == null) {
            return const Center(child: Text('Worker not found.'));
          }
          return _buildContent(worker);
        },
      ),
    );
  }

  // ── Bottom bar ─────────────────────────────────────────────────────────────

  Widget _buildBottomBar(BuildContext context, WorkerDetail? worker,
      bool canHire, bool isAvailable) {
    String label;
    if (!isAvailable) {
      label = 'Unavailable';
    } else if (_selectedServiceId == null) {
      label = 'Select a Service Above';
    } else {
      label = 'Hire';
    }

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: canHire ? Colors.blue.shade700 : Colors.grey.shade400,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: canHire ? 2 : 0,
            ),
            onPressed: canHire
                ? () => Navigator.pushNamed(
                      context,
                      '/booking',
                      arguments: {
                        'workerId': worker!.id,
                        'workerName': worker.fullName,
                        'serviceId': _selectedServiceId,
                      },
                    )
                : null,
            child: Text(
              label,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  // ── Profile content ────────────────────────────────────────────────────────

  Widget _buildContent(WorkerDetail worker) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(worker),
          const Divider(thickness: 8, color: Colors.black12, height: 32),
          _buildAbout(worker),
          if (worker.services.isNotEmpty) ...[
            const Divider(thickness: 8, color: Colors.black12, height: 32),
            _buildServicesAndPricing(worker),
          ],
          const Divider(thickness: 8, color: Colors.black12, height: 32),
          _buildSatisfaction(worker),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHeader(WorkerDetail worker) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: worker.profileImageUrl != null
                ? Image.network(worker.profileImageUrl!,
                    width: 100, height: 100, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _avatarPlaceholder())
                : _avatarPlaceholder(),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(worker.fullName,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                if (worker.serviceArea != null)
                  Row(children: [
                    Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(worker.serviceArea!,
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                          overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.star, color: Colors.amber, size: 18),
                  const SizedBox(width: 4),
                  Text(worker.ratingAvg.toStringAsFixed(1),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 4),
                  Text('(${worker.totalReviews} reviews)',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.work_outline, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                      '${worker.experienceYears} yr${worker.experienceYears == 1 ? '' : 's'} experience',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatarPlaceholder() => Container(
        width: 100, height: 100, color: Colors.grey.shade100,
        child: const Icon(Icons.person, size: 60, color: Colors.grey));

  Widget _buildAbout(WorkerDetail worker) {
    final bio = worker.bio?.trim() ?? '';
    if (bio.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('About', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text(bio, style: TextStyle(fontSize: 15, color: Colors.grey.shade800, height: 1.5)),
      ]),
    );
  }

  Widget _buildServicesAndPricing(WorkerDetail worker) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('Services & Pricing',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Text('— tap to select', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
        ]),
        const SizedBox(height: 16),
        ...worker.services.map((svc) {
          final isSelected = _selectedServiceId == svc.serviceId;
          return GestureDetector(
            onTap: () => _onServiceTap(svc.serviceId),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.07)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey.shade200,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    Icon(
                      isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: isSelected ? AppColors.primary : Colors.grey.shade400,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      svc.serviceName ?? 'Service',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        color: isSelected ? AppColors.primary : AppColors.textPrimary,
                      ),
                    ),
                  ]),
                  Text(
                    svc.hourlyRate != null
                        ? '₹${svc.hourlyRate!.toStringAsFixed(0)}/hr'
                        : '—',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ]),
    );
  }

  Widget _buildSatisfaction(WorkerDetail worker) {
    final pct = (worker.ratingAvg / 5).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Client Satisfaction',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Satisfaction Level',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            Text('${(pct * 100).toStringAsFixed(0)}%',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
                    color: Colors.green.shade600)),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: pct, minHeight: 12,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.green.shade500),
          ),
        ),
      ]),
    );
  }
}