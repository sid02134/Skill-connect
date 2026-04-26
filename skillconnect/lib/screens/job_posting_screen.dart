import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/job_post.dart';
import '../providers/auth_provider.dart';
import '../providers/job_post_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/location_picker_field.dart';

class JobPostingScreen extends StatefulWidget {
  const JobPostingScreen({super.key});
  @override
  State<JobPostingScreen> createState() => _JobPostingScreenState();
}

class _JobPostingScreenState extends State<JobPostingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final token = context.read<AuthProvider>().token;
    if (token != null) {
      context.read<JobPostProvider>().fetchMyPosts(token);
    }
  }

  void _showCreateSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _CreatePostForm(onSuccess: () {
        Navigator.pop(context);
        _load();
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.jobPosting),
        automaticallyImplyLeading: false,
      ),
      body: _MyPostsFeed(onCreateTap: _showCreateSheet),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateSheet,
        icon: const Icon(Icons.add),
        label: Text(l10n.postAJob),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}

// ── My Posts Feed ─────────────────────────────────────────────────────────────

class _MyPostsFeed extends StatelessWidget {
  final VoidCallback onCreateTap;
  const _MyPostsFeed({required this.onCreateTap});

  @override
  Widget build(BuildContext context) {
    return Consumer<JobPostProvider>(builder: (_, provider, __) {
      if (provider.isLoading && provider.myPosts.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (provider.myPosts.isEmpty) {
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.work_off_outlined, size: 72, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('No job posts yet', style: TextStyle(fontSize: 18,
              fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text('Post a job and let workers come to you!',
              style: TextStyle(color: Colors.grey.shade500)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onCreateTap,
            icon: const Icon(Icons.add),
            label: const Text('Post a Job'),
          ),
        ]));
      }
      return RefreshIndicator(
        onRefresh: () async {
          final token = context.read<AuthProvider>().token;
          if (token != null) await context.read<JobPostProvider>().fetchMyPosts(token);
        },
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: provider.myPosts.length,
          itemBuilder: (_, i) => _JobPostCard(post: provider.myPosts[i]),
        ),
      );
    });
  }
}

// ── Single Job Post Card (Instagram-like) ─────────────────────────────────────

class _JobPostCard extends StatelessWidget {
  final JobPost post;
  const _JobPostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final isOpen = post.status == JobPostStatus.open;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── Header: customer info + 3-dot menu ──────────────
          Row(children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              backgroundImage: post.customerImage != null
                  ? NetworkImage(post.customerImage!) : null,
              child: post.customerImage == null
                  ? const Icon(Icons.person, color: AppColors.primary) : null,
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(post.customerName ?? 'You',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              Text(Helpers.formatDate(post.createdAt),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            ])),
            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isOpen ? Colors.green.shade50 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(isOpen ? '🟢 Open' : '⚫ Closed',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                      color: isOpen ? Colors.green.shade700 : Colors.grey.shade600)),
            ),
            const SizedBox(width: 4),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (v) => _handleMenu(context, v),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit',
                    child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Edit'))),
                PopupMenuItem(value: 'toggle',
                    child: ListTile(
                      leading: Icon(isOpen ? Icons.close : Icons.check_circle_outline),
                      title: Text(isOpen ? 'Close Post' : 'Reopen Post'),
                    )),
                const PopupMenuItem(value: 'delete',
                    child: ListTile(leading: Icon(Icons.delete_outline, color: Colors.red),
                        title: Text('Delete', style: TextStyle(color: Colors.red)))),
              ],
            ),
          ]),

          const SizedBox(height: 12),

          // ── Title ──────────────────────────────────────────
          Text(post.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold,
              color: AppColors.textPrimary)),
          const SizedBox(height: 6),

          // ── Description ────────────────────────────────────
          Text(post.description, style: TextStyle(fontSize: 14, color: Colors.grey.shade700,
              height: 1.4), maxLines: 4, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 12),

          // ── Tags row ───────────────────────────────────────
          Wrap(spacing: 8, runSpacing: 6, children: [
            if (post.serviceName != null)
              _tag(Icons.build_outlined, post.serviceName!, AppColors.primary),
            _tag(Icons.location_on_outlined, post.location, Colors.orange.shade700),
            if (post.budget != null)
              _tag(Icons.currency_rupee, '₹${post.budget}', Colors.green.shade700),
          ]),

          const Divider(height: 24, thickness: 0.5),

          // ── Footer: applications count ─────────────────────
          Row(children: [
            Badge(
              label: Text('${post.applications.where((a) => a.status == ApplicationStatus.pending).length}'),
              isLabelVisible: post.applications.any((a) => a.status == ApplicationStatus.pending),
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Icon(Icons.people_outline, size: 20, color: Colors.grey.shade600),
            ),
            const SizedBox(width: 10),
            Text('${post.applicationCount} application${post.applicationCount != 1 ? 's' : ''}',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
            const Spacer(),
            if (post.applicationCount > 0)
              TextButton.icon(
                onPressed: () => _showApplications(context),
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('View'),
              ),
          ]),
        ]),
      ),
    );
  }

  Widget _tag(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: color),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          label,
          style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
    ]),
  );

  void _handleMenu(BuildContext context, String action) {
    final token = context.read<AuthProvider>().token;
    final provider = context.read<JobPostProvider>();
    if (token == null) return;

    switch (action) {
      case 'edit':
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          builder: (_) => _EditPostSheet(post: post),
        );
        break;
      case 'toggle':
        provider.updatePost(token, post.id,
            {'status': post.status == JobPostStatus.open ? 'closed' : 'open'});
        break;
      case 'delete':
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Delete Post?'),
            content: const Text('This will permanently delete this job post and all its applications.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  provider.deletePost(token, post.id);
                },
                child: const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
        break;
    }
  }

  void _showApplications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _ApplicationsSheet(post: post),
    );
  }
}

// ── Edit post bottom sheet ─────────────────────────────────────────────────────

class _EditPostSheet extends StatefulWidget {
  final JobPost post;
  const _EditPostSheet({required this.post});
  @override
  State<_EditPostSheet> createState() => _EditPostSheetState();
}

class _EditPostSheetState extends State<_EditPostSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // ✅ ADD THIS

  late final TextEditingController _title, _desc, _budget, _location;
  double? _lat, _lng;
  @override
  void initState() {
    super.initState();
    _title    = TextEditingController(text: widget.post.title);
    _desc     = TextEditingController(text: widget.post.description);
    _budget   = TextEditingController(text: widget.post.budget?.toString() ?? '');
    _location = TextEditingController(text: widget.post.location);
  }
  @override void dispose() { _title.dispose(); _desc.dispose(); _budget.dispose(); _location.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('Edit Job Post', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Field required';
                if (v.trim().length < 5) return 'Title must be at least 5 characters';
                return null;
              },
              decoration: const InputDecoration(labelText: 'Job Title', prefixIcon: Icon(Icons.title)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _desc,
              maxLines: 3,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Field required';
                if (v.trim().length < 10) return 'Description must be at least 10 characters';
                return null;
              },
              decoration: const InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.description_outlined), alignLabelWithHint: true),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _budget,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Budget (₹)', prefixIcon: Icon(Icons.currency_rupee)),
            ),
            const SizedBox(height: 12),
            LocationPickerField(
              controller: _location,
              labelText: 'Location',
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Field required';
                if (v.trim().length < 5) return 'Location must be at least 5 characters';
                return null;
              },
              onLocationFetched: (lat, lng) {
                setState(() { _lat = lat; _lng = lng; });
              },
            ),
            const SizedBox(height: 20),
            Consumer<JobPostProvider>(builder: (_, p, __) => ElevatedButton(
              onPressed: p.isLoading ? null : () async {
                if (!_formKey.currentState!.validate()) return;
                final token = context.read<AuthProvider>().token;
              if (token == null) return;
              final data = <String, dynamic>{
                'title': _title.text.trim(),
                'description': _desc.text.trim(),
                'location': _location.text.trim(),
                'latitude': _lat,
                'longitude': _lng,
              };
              if (_budget.text.trim().isNotEmpty) data['budget'] = int.tryParse(_budget.text.trim());
              final ok = await p.updatePost(token, widget.post.id, data);
              if (ok && context.mounted) Navigator.pop(context);
              else if (p.errorMessage != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(p.errorMessage!), backgroundColor: Colors.red));
                p.clearError();
              }
            },
            child: p.isLoading ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                : const Text('Save Changes'),
          )),
          ]),
        ),
      ),
    );
  }
}

// ── Applications sheet ────────────────────────────────────────────────────────

class _ApplicationsSheet extends StatelessWidget {
  final JobPost post;
  const _ApplicationsSheet({required this.post});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6, maxChildSize: 0.95, minChildSize: 0.4,
      expand: false,
      builder: (_, scroll) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Applications (${post.applicationCount})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Expanded(child: post.applications.isEmpty
              ? const Center(child: Text('No applications yet.'))
              : ListView.separated(
                  controller: scroll,
                  itemCount: post.applications.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (_, i) {
                    final app = post.applications[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: app.workerImage != null
                            ? NetworkImage(app.workerImage!) : null,
                        child: app.workerImage == null ? const Icon(Icons.person) : null,
                      ),
                      title: Text(app.workerName ?? 'Worker',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Row(children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            Text(' ${app.workerRating?.toStringAsFixed(1) ?? '-'} (Average Rating)'),
                          ]),
                          const SizedBox(height: 8),
                          if (app.proposedRate != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Proposed Rate: ₹${app.proposedRate}',
                                style: TextStyle(
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          if (app.coverLetter != null && app.coverLetter!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            const Text(
                              'Statement / Cover Letter:',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              app.coverLetter!,
                              style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.3),
                            ),
                          ],
                        ],
                      ),
                      trailing: app.status == ApplicationStatus.pending
                          ? Row(mainAxisSize: MainAxisSize.min, children: [
                              IconButton(
                                icon: const Icon(Icons.check_circle, color: Colors.green),
                                tooltip: 'Accept',
                                onPressed: () => _updateApp(context, post.id, app.id, 'accepted'),
                              ),
                              IconButton(
                                icon: const Icon(Icons.cancel, color: Colors.red),
                                tooltip: 'Reject',
                                onPressed: () => _updateApp(context, post.id, app.id, 'rejected'),
                              ),
                            ])
                          : app.status == ApplicationStatus.accepted
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(4)),
                                      child: const Text('ACCEPTED', style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                    if (app.completionCode != null) ...[
                                      const SizedBox(height: 4),
                                      Text('Code: ${app.completionCode}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: AppColors.secondary)),
                                    ]
                                  ]
                                )
                              : Chip(
                                  label: Text(app.status.name.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                  backgroundColor: app.status == ApplicationStatus.completed
                                      ? Colors.blue.shade50 : Colors.red.shade50,
                                ),
                    );
                  },
                )),
        ]),
      ),
    );
  }

  void _updateApp(BuildContext context, int postId, int appId, String status) async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;

    final provider = context.read<JobPostProvider>();
    final ok = await provider.updateApplicationStatus(token, postId, appId, status);

    if (!context.mounted) return;

    if (ok) {
      // Re-fetch to ensure the UI is in sync
      provider.fetchMyPosts(token);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Application $status successfully!'), backgroundColor: Colors.green));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Failed to update application'), backgroundColor: Colors.red));
      provider.clearError();
    }
  }
}

// ── Create Post Form ──────────────────────────────────────────────────────────

class _CreatePostForm extends StatefulWidget {
  final VoidCallback onSuccess;
  const _CreatePostForm({required this.onSuccess});
  @override State<_CreatePostForm> createState() => _CreatePostFormState();
}

class _CreatePostFormState extends State<_CreatePostForm> {
  final _formKey = GlobalKey<FormState>();
  final _title    = TextEditingController();
  final _desc     = TextEditingController();
  final _budget   = TextEditingController();
  final _location = TextEditingController();
  double? _lat, _lng;

  @override
  void dispose() { _title.dispose(); _desc.dispose(); _budget.dispose(); _location.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              const Icon(Icons.work_outline, color: Colors.white, size: 36),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.postAJob, style: const TextStyle(color: Colors.white,
                    fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(l10n.postAJobDesc,
                    style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ])),
            ]),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _title,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return l10n.fieldRequired;
              if (v.trim().length < 5) return 'Title must be at least 5 characters';
              return null;
            },
            decoration: InputDecoration(labelText: l10n.jobTitle, prefixIcon: const Icon(Icons.title)),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _desc,
            maxLines: 4,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return l10n.fieldRequired;
              if (v.trim().length < 10) return 'Description must be at least 10 characters';
              return null;
            },
            decoration: InputDecoration(labelText: l10n.jobDescription,
                prefixIcon: const Icon(Icons.description_outlined), alignLabelWithHint: true),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _budget,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.estimatedBudget,
                prefixIcon: const Icon(Icons.currency_rupee)),
          ),
          const SizedBox(height: 16),
          LocationPickerField(
            controller: _location,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return l10n.fieldRequired;
              if (v.trim().length < 5) return 'Location must be at least 5 characters';
              return null;
            },
            labelText: l10n.serviceAddress,
            onLocationFetched: (lat, lng) {
              setState(() { _lat = lat; _lng = lng; });
            },
          ),
          const SizedBox(height: 32),
          Consumer<JobPostProvider>(builder: (_, p, __) => ElevatedButton.icon(
            onPressed: p.isLoading ? null : () async {
              if (!_formKey.currentState!.validate()) return;
              final token = context.read<AuthProvider>().token;
              if (token == null) return;
              final data = <String, dynamic>{
                'title': _title.text.trim(),
                'description': _desc.text.trim(),
                'location': _location.text.trim(),
                'latitude': _lat,
                'longitude': _lng,
          };
              if (_budget.text.trim().isNotEmpty) {
                data['budget'] = int.tryParse(_budget.text.trim());
              }
              final ok = await p.createPost(token, data);
              if (ok && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Job posted successfully! 🎉'),
                      backgroundColor: Colors.green));
                _title.clear(); _desc.clear(); _budget.clear(); _location.clear();
                _lat = null; _lng = null;
                widget.onSuccess();
              } else if (p.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(p.errorMessage!), backgroundColor: Colors.red));
                p.clearError();
              }
            },
            icon: p.isLoading
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.send),
            label: Text(p.isLoading ? 'Posting…' : l10n.submitJob),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          )),
        ]),
      ),
    );
  }
}
