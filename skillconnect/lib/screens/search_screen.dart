import 'dart:async';
import 'package:flutter/material.dart';
import '../services/user_service.dart';
import '../screens/worker_detail_screen.dart';
import '../utils/constants.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;
  const SearchScreen({super.key, this.initialQuery});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  final _svc = UserService();
  Timer? _debounce;

  List<Map<String, dynamic>> _results = [];
  bool _loading = false;
  String? _error;
  String _lastQuery = '';
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _controller.text = widget.initialQuery!;
      _hasSearched = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _runSearch(widget.initialQuery!);
      });
    } else {
      _focus.requestFocus();
    }
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final raw = _controller.text;
    _debounce?.cancel();

    // ── Edge cases ─────────────────────────────────────────
    // 1. Trim whitespace for display but keep raw for UX
    final trimmed = raw.trim();

    // 2. Clear results if blank
    if (trimmed.isEmpty) {
      setState(() { _results = []; _error = null; _hasSearched = false; });
      return;
    }

    // 3. Skip if query unchanged (e.g. user just added trailing space)
    if (trimmed == _lastQuery) return;

    // 4. Minimum 2 chars to avoid huge result sets
    if (trimmed.length < 2) {
      setState(() { _results = []; _error = null; _hasSearched = false; });
      return;
    }

    // 5. Debounce 350ms — don't fire on every keystroke
    _debounce = Timer(const Duration(milliseconds: 350), () => _runSearch(trimmed));
  }

  Future<void> _runSearch(String query) async {
    if (query.isEmpty || query == _lastQuery) return;
    _lastQuery = query;

    setState(() { _loading = true; _error = null; _hasSearched = true; });

    try {
      // 6. Strip dangerous/useless special chars — keep letters, digits, spaces
      final sanitised = query.replaceAll(RegExp(r'[^\w\s\u0900-\u097F]'), '').trim();
      if (sanitised.isEmpty) {
        setState(() { _loading = false; _results = []; });
        return;
      }

      final data = await _svc.search(sanitised);
      setState(() {
        _results = List<Map<String, dynamic>>.from(data['workers'] ?? []);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Search failed. Check your connection.';
        _loading = false;
      });
    }
  }

  void _clearSearch() {
    _controller.clear();
    setState(() { _results = []; _error = null; _hasSearched = false; _lastQuery = ''; });
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 40,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _controller,
          focusNode: _focus,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search workers, services, areas…',
            hintStyle: TextStyle(color: Colors.grey.shade400),
            border: InputBorder.none,
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: _clearSearch,
                  )
                : null,
          ),
          onSubmitted: (v) {
            final t = v.trim();
            if (t.length >= 2) _runSearch(t);
          },
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Loading
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error
    if (_error != null) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.wifi_off, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(_error!, style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _runSearch(_lastQuery),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ]),
      );
    }

    // Nothing typed yet
    if (!_hasSearched) {
      return _buildSuggestions();
    }

    // No results
    if (_results.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('No workers found for "$_lastQuery"',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text('Try a service name, worker name, or area',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
        ]),
      );
    }

    // Results list
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _results.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _WorkerResultCard(
        data: _results[i],
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => WorkerDetailScreen(workerId: _results[i]['id']),
        )),
      ),
    );
  }

  Widget _buildSuggestions() {
    final hints = ['Plumber', 'Electrician', 'Carpenter', 'Cleaner', 'Driver', 'Cook'];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Suggestions', style: TextStyle(fontSize: 14,
            fontWeight: FontWeight.w600, color: Colors.grey.shade500)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: hints.map((h) => ActionChip(
            label: Text(h),
            avatar: const Icon(Icons.search, size: 16),
            backgroundColor: AppColors.primaryLight.withValues(alpha: 0.1),
            labelStyle: const TextStyle(color: AppColors.primary),
            onPressed: () { _controller.text = h; _runSearch(h); },
          )).toList(),
        ),
      ]),
    );
  }
}

class _WorkerResultCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;
  const _WorkerResultCard({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final services = (data['services'] as List<dynamic>? ?? []).cast<String>();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Row(children: [
          CircleAvatar(
            radius: 28,
            backgroundImage: data['profile_image_url'] != null
                ? NetworkImage(data['profile_image_url']) : null,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: data['profile_image_url'] == null
                ? const Icon(Icons.person, color: AppColors.primary) : null,
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(data['full_name'] ?? 'Worker',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Row(children: [
              const Icon(Icons.star, size: 14, color: Colors.amber),
              const SizedBox(width: 3),
              Expanded(
                child: Text('${(data['rating_avg'] as num?)?.toStringAsFixed(1) ?? '0.0'}'
                    '  •  ${data['experience_years'] ?? 0} yrs exp',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ]),
            if (data['service_area'] != null) ...[
              const SizedBox(height: 3),
              Row(children: [
                Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade500),
                Expanded(
                  child: Text(' ${data['service_area']}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ]),
            ],
            if (services.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(spacing: 4, children: services.take(3).map((s) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(8)),
                child: Text(s, style: const TextStyle(
                    fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w500)),
              )).toList()),
            ],
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: (data['is_available'] == true) ? Colors.green.shade50 : Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              (data['is_available'] == true) ? 'Available' : 'Busy',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                  color: (data['is_available'] == true) ? Colors.green.shade700 : Colors.red.shade700),
            ),
          ),
        ]),
      ),
    );
  }
}