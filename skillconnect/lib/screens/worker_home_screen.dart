import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/job_post.dart';
import '../providers/auth_provider.dart';
import '../providers/job_post_provider.dart';
import '../utils/constants.dart';

/// WorkerHomeScreen
///
/// Shows the worker a live feed of open job posts that customers have created.
/// Workers can search/filter by service type, read the full post, and apply
/// with an optional cover letter and proposed rate.

class WorkerHomeScreen extends StatefulWidget {
  const WorkerHomeScreen({super.key});

  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _filter = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    _searchCtrl.addListener(() {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 300), () {
        if (mounted) {
          setState(() => _filter = _searchCtrl.text.trim().toLowerCase());
        }
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _load() {
    final token = context.read<AuthProvider>().token;
    if (token != null) {
      context.read<JobPostProvider>().fetchOpenPosts(token);
      context.read<JobPostProvider>().fetchMyApplications(token);
    }
  }

  List<JobPost> _applyFilter(List<JobPost> posts) {
    if (_filter.isEmpty) return posts;
    return posts
        .where(
          (p) =>
              p.title.toLowerCase().contains(_filter) ||
              p.description.toLowerCase().contains(_filter) ||
              p.location.toLowerCase().contains(_filter) ||
              (p.serviceName?.toLowerCase().contains(_filter) ?? false) ||
              (p.customerName?.toLowerCase().contains(_filter) ?? false),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Browse Jobs'),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: () async => _load(),
        child: Column(
          children: [
            // ── Search bar ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: 'Search jobs by title, area, service…',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.primary,
                  ),
                  suffixIcon: _filter.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _filter = '');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),

            // ── Feed ────────────────────────────────────────────────
            Expanded(
              child: Consumer<JobPostProvider>(
                builder: (_, provider, __) {
                  if (provider.isLoading && provider.openPosts.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final posts = _applyFilter(provider.openPosts);

                  if (posts.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.work_off_outlined,
                            size: 72,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _filter.isNotEmpty
                                ? 'No jobs match "$_filter"'
                                : 'No open jobs right now',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _filter.isNotEmpty
                                ? 'Try a different keyword'
                                : 'Check back soon — new jobs are posted daily!',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: _load,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Refresh'),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async => _load(),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: posts.length,
                      itemBuilder: (_, i) => _JobFeedCard(post: posts[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Job Feed Card ─────────────────────────────────────────────────────────────

class _JobFeedCard extends StatelessWidget {
  final JobPost post;
  const _JobFeedCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: customer avatar + name + time
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  backgroundImage: post.customerImage != null
                      ? NetworkImage(post.customerImage!)
                      : null,
                  child: post.customerImage == null
                      ? const Icon(
                          Icons.person,
                          color: AppColors.primary,
                          size: 22,
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.customerName ?? 'Customer',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        _timeAgo(post.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Applications count badge
                if (post.applicationCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 14,
                          color: Colors.orange.shade700,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${post.applicationCount}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Title
            Text(
              post.title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),

            // Description
            Text(
              post.description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),

            // Tags
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (post.serviceName != null)
                  _tag(
                    Icons.build_outlined,
                    post.serviceName!,
                    AppColors.primary,
                  ),
                _tag(
                  Icons.location_on_outlined,
                  post.location,
                  Colors.orange.shade700,
                ),
                if (post.budget != null)
                  _tag(
                    Icons.currency_rupee,
                    '${post.budget} budget',
                    Colors.green.shade700,
                  ),
              ],
            ),

            const SizedBox(height: 14),

            // Apply button
            Consumer<JobPostProvider>(
              builder: (context, provider, _) {
                final isApplied = provider.myApplications.any(
                  (a) => a.jobPostId == post.id,
                );
                final isClosed = post.status == JobPostStatus.closed;

                String label = 'Apply for this Job';
                IconData icon = Icons.send_outlined;
                VoidCallback? onApply = () => _showApplySheet(context);

                if (isApplied) {
                  label = 'Applied (Waiting for response)';
                  icon = Icons.hourglass_empty;
                  onApply = null;
                } else if (isClosed) {
                  label = 'Job Closed';
                  icon = Icons.lock_outline;
                  onApply = null;
                }

                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onApply,
                    icon: Icon(icon, size: 18),
                    label: Text(label),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: isApplied
                          ? Colors.grey.shade100
                          : (isClosed ? Colors.red.shade50 : null),
                      foregroundColor: isApplied
                          ? Colors.grey.shade600
                          : (isClosed ? Colors.red.shade700 : null),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );

  String _timeAgo(String dt) {
    try {
      final d = DateTime.parse(dt);
      final diff = DateTime.now().difference(d);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return '';
    }
  }

  void _showApplySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ApplySheet(post: post),
    );
  }
}

// ── Apply Sheet ───────────────────────────────────────────────────────────────

class _ApplySheet extends StatefulWidget {
  final JobPost post;
  const _ApplySheet({required this.post});
  @override
  State<_ApplySheet> createState() => _ApplySheetState();
}

class _ApplySheetState extends State<_ApplySheet> {
  final _rateCtrl = TextEditingController();
  final _letterCtrl = TextEditingController();

  @override
  void dispose() {
    _rateCtrl.dispose();
    _letterCtrl.dispose();
    super.dispose();
  }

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
            // Handle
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
              'Apply: ${widget.post.title}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            if (widget.post.budget != null)
              Text(
                'Customer budget: ₹${widget.post.budget}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            const SizedBox(height: 20),

            TextFormField(
              controller: _rateCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Your Proposed Rate (₹)',
                prefixIcon: Icon(Icons.currency_rupee),
                helperText: 'Leave blank to negotiate later',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _letterCtrl,
              maxLines: 4,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Cover Letter (optional)',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.edit_note_outlined),
                helperText: 'Tell the customer why you are the right person',
              ),
            ),
            const SizedBox(height: 20),

            Consumer<JobPostProvider>(
              builder: (_, p, __) => ElevatedButton.icon(
                onPressed: p.isLoading
                    ? null
                    : () async {
                        final token = context.read<AuthProvider>().token;
                        if (token == null) return;
                        final data = <String, dynamic>{
                          'job_post_id': widget.post.id,
                        };
                        if (_rateCtrl.text.trim().isNotEmpty) {
                          data['proposed_rate'] = int.tryParse(
                            _rateCtrl.text.trim(),
                          );
                        }
                        if (_letterCtrl.text.trim().isNotEmpty) {
                          data['cover_letter'] = _letterCtrl.text.trim();
                        }

                        final ok = await p.applyToJob(
                          token,
                          widget.post.id,
                          data,
                        );
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? '✅ Application submitted!'
                                  : p.errorMessage ?? 'Failed to apply',
                            ),
                            backgroundColor: ok ? Colors.green : Colors.red,
                          ),
                        );
                        p.clearError();
                      },
                icon: p.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(p.isLoading ? 'Submitting…' : 'Submit Application'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
