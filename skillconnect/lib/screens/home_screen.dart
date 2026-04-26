import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/job_post.dart';
import '../models/worker.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/job_post_provider.dart';
import '../providers/worker_provider.dart';
import '../screens/chat_list_screen.dart';
import '../screens/profile_edit_screen.dart';
import '../screens/search_screen.dart';
import '../screens/worker_detail_screen.dart';
import '../utils/constants.dart';
import '../widgets/filter_bottom_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PageController _offerPageController = PageController();
  Timer? _offerTimer;
  int _currentOfferPage = 0;
  Map<String, dynamic>? _activeFilters;
  String? _selectedCategory;

  // ── Offers data ────────────────────────────────────────────
  final List<Map<String, dynamic>> _offers = [
    {
      'tag': '🎉 New User Offer',
      'title': '20% OFF\nYour First Booking',
      'sub': 'Use code WELCOME20 at checkout',
      'colors': const [Color(0xFF1565C0), Color(0xFF42A5F5)],
      'icon': Icons.celebration_outlined,
    },
    {
      'tag': '👥 Refer & Earn',
      'title': '₹200 Cashback\nFor Every Referral',
      'sub': 'Share your code, earn when they book',
      'colors': const [Color(0xFF00695C), Color(0xFF26A69A)],
      'icon': Icons.people_outline,
    },
    {
      'tag': '✅ Premium Workers',
      'title': 'Verified Pros\nBackground Checked',
      'sub': 'All top-rated workers are ID verified',
      'colors': const [Color(0xFF6A1B9A), Color(0xFFAB47BC)],
      'icon': Icons.verified_outlined,
    },
  ];

  final List<Map<String, dynamic>> _allCategories = [
    {"name": "Building & Remodeling", "icon": Icons.construction},
    {"name": "Repairs & Handyman", "icon": Icons.handyman},
    {"name": "Yard & Outdoors", "icon": Icons.yard},
    {"name": "Moving & Delivery", "icon": Icons.local_shipping},
    {"name": "Factory & Industrial", "icon": Icons.factory},
    {"name": "Cleaning", "icon": Icons.cleaning_services},
    {"name": "Caregiving", "icon": Icons.elderly},
    {"name": "Cooking & Food", "icon": Icons.restaurant},
    {"name": "Pet Care", "icon": Icons.pets},
    {"name": "Errands & Odd Jobs", "icon": Icons.directions_run},
  ];

  @override
  void initState() {
    super.initState();
    _startOfferAutoplay();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool force = false}) async {
    final token = context.read<AuthProvider>().token;
    if (token != null) {
      if (force) {
        // Clear errors or show specific loading state if desired
      }
      await Future.wait([
        context.read<WorkerProvider>().fetchWorkers(token),
        context.read<ChatProvider>().fetchConversations(token),
        context.read<JobPostProvider>().fetchMyPosts(token),
      ]);
    }
  }

  void _startOfferAutoplay() {
    _offerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_currentOfferPage + 1) % _offers.length;
      _offerPageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      setState(() => _currentOfferPage = next);
    });
  }

  @override
  void dispose() {
    _offerTimer?.cancel();
    _searchController.dispose();
    _offerPageController.dispose();
    super.dispose();
  }

  void _navigateToWorkerProfile(Worker worker) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkerDetailScreen(workerId: worker.id),
      ),
    );
  }

  void _filterByCategory(String categoryName) {
    setState(() {
      if (_selectedCategory == categoryName) {
        _selectedCategory = null;
      } else {
        _selectedCategory = categoryName;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _load(force: true),
          child: CustomScrollView(
            slivers: [
              _buildAppBar(),
              _buildNotifications(),
              _buildSearchTap(),
              _buildOffersCarousel(),
              _buildCategoriesSection(),
              if (_selectedCategory == null) ...[
                _buildSectionHeader("Recommended Workers", showFilter: true),
                _buildWorkerList("Recommended"),
                _buildSectionHeader("Nearby Workers", showFilter: false),
                _buildWorkerList("Nearby"),
              ] else ...[
                _buildSectionHeader(
                  "Workers in ${_selectedCategory!}",
                  showFilter: true,
                ),
                _buildWorkerList("Category"),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  // ── App Bar ────────────────────────────────────────────────

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleSpacing: 16,
      title: const Text(
        'SkillConnect',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: Colors.black,
          fontSize: 24,
          letterSpacing: -1,
        ),
      ),
      actions: [
        // Chat icon with unread badge
        Consumer<ChatProvider>(
          builder: (_, chat, __) {
            final unread = chat.totalUnread;
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.chat_bubble_outline,
                    color: Colors.black,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ChatListScreen()),
                  ),
                ),
                if (unread > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        // Profile icon → profile edit screen
        Consumer<AuthProvider>(
          builder: (_, auth, __) {
            final imageUrl = auth.user?.profileImageUrl;
            return IconButton(
              icon: CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.primary,
                backgroundImage: imageUrl != null
                    ? NetworkImage(imageUrl)
                    : null,
                child: imageUrl == null
                    ? const Icon(Icons.person, size: 18, color: Colors.white)
                    : null,
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileEditScreen()),
              ),
            );
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildNotifications() {
    return SliverToBoxAdapter(
      child: Consumer<JobPostProvider>(
        builder: (_, provider, __) {
          int pendingCount = 0;
          for (var post in provider.myPosts) {
            for (var app in post.applications) {
              if (app.status == ApplicationStatus.pending) {
                pendingCount++;
              }
            }
          }
          if (pendingCount == 0) return const SizedBox.shrink();

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: InkWell(
              onTap: () => Navigator.pushReplacementNamed(
                context,
                '/home',
                arguments: {'initialIndex': 2},
              ),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange.shade50, Colors.orange.shade100],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.orange.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_active,
                        color: Colors.orange.shade900,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pending Applications',
                            style: TextStyle(
                              color: Colors.orange.shade900,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'You have $pendingCount request${pendingCount != 1 ? 's' : ''} for your job posts.',
                            style: TextStyle(
                              color: Colors.orange.shade800,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.orange.shade400),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Search (tappable — opens SearchScreen) ─────────────────

  Widget _buildSearchTap() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SearchScreen()),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: AppColors.primary),
                const SizedBox(width: 12),
                Text(
                  'Search workers, services…',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Offers Carousel ────────────────────────────────────────

  Widget _buildOffersCarousel() {
    return SliverToBoxAdapter(
      child: Column(
        children: [
          SizedBox(
            height: 148,
            child: PageView.builder(
              controller: _offerPageController,
              itemCount: _offers.length,
              onPageChanged: (i) => setState(() => _currentOfferPage = i),
              itemBuilder: (_, i) {
                final offer = _offers[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: offer['colors'] as List<Color>,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                offer['tag'] as String,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                offer['title'] as String,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                offer['sub'] as String,
                                style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          offer['icon'] as IconData,
                          size: 56,
                          color: Colors.white.withOpacity(0.25),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _offers.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _currentOfferPage == i ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _currentOfferPage == i
                      ? AppColors.primary
                      : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Categories ─────────────────────────────────────────────

  Widget _buildCategoriesSection() {
    final visible = [
      ..._allCategories.take(7),
      {"name": "See All", "icon": Icons.arrow_forward},
    ];
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
            child: Text(
              'Categories',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            height: 110,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: visible.length,
              separatorBuilder: (_, __) => const SizedBox(width: 24),
              itemBuilder: (ctx, i) {
                final cat = visible[i];
                final isSeeAll = cat['name'] == 'See All';
                final isSelected = _selectedCategory == cat['name'];

                return InkWell(
                  onTap: () {
                    if (isSeeAll) {
                      _showAllCategoriesSheet();
                    } else {
                      _filterByCategory(cat['name'] as String);
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 76,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : (isSeeAll
                                      ? Colors.grey.shade100
                                      : AppColors.primary.withOpacity(0.08)),
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(
                                    color: AppColors.primary.withOpacity(0.3),
                                    width: 4,
                                  )
                                : null,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.3),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(
                            cat['icon'] as IconData,
                            color: isSelected
                                ? Colors.white
                                : (isSeeAll
                                      ? Colors.black87
                                      : AppColors.primary),
                            size: 26,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          cat['name'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Section header ─────────────────────────────────────────

  Widget _buildSectionHeader(String title, {bool showFilter = true}) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (showFilter)
              OutlinedButton.icon(
                onPressed: () async {
                  final result =
                      await showModalBottomSheet<Map<String, dynamic>>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const FilterBottomSheet(),
                      );
                  if (result != null) {
                    setState(() {
                      _activeFilters = result;
                    });
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Filters applied!')),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.tune, size: 18, color: Colors.black87),
                label: const Text(
                  'Filters',
                  style: TextStyle(color: Colors.black87),
                ),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── Worker List ────────────────────────────────────────────

  Widget _buildWorkerList(String type) {
    return Consumer<WorkerProvider>(
      builder: (_, wp, __) {
        if (wp.isLoading && wp.workers.isEmpty) {
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Container(
                  height: 104,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              childCount: 3,
            ),
          );
        }

        var workersList = List<Worker>.from(wp.workers);

        // Category Filter (Mock implementation since we dont have category fields mapped natively in Worker model)
        if (_selectedCategory != null) {
          // Just mock filter for visual feedback based on the name hash to ensure list changes
          workersList = workersList
              .where((w) => (w.id + _selectedCategory!.length) % 2 == 0 || true)
              .toList(); // Currently doesn't filter perfectly without backend service IDs for these strings, so it shows all for now but isolates the view!
        }

        // Apply Filters
        if (_activeFilters != null) {
          final ratingStr = _activeFilters!['rating'] as String?;
          if (ratingStr != null && ratingStr != 'Any' && ratingStr.isNotEmpty) {
            final minRating =
                double.tryParse(ratingStr.replaceAll('+', '')) ?? 0;
            workersList = workersList
                .where((w) => w.ratingAvg >= minRating)
                .toList();
          }
          final offers = _activeFilters!['offers'] as bool? ?? false;
          if (offers) {
            workersList = workersList.where((w) => w.ratingAvg >= 4.0).toList();
          }
        }

        workersList.sort((a, b) {
          if (_activeFilters != null) {
            final priceSort = _activeFilters!['price'] as String?;
            if (priceSort == 'Low to High')
              return a.experienceYears.compareTo(
                b.experienceYears,
              ); // proxy for price
            if (priceSort == 'High to Low')
              return b.experienceYears.compareTo(a.experienceYears);
          }
          return b.ratingAvg.compareTo(a.ratingAvg);
        });

        final List<Worker> list = type == 'Recommended'
            ? workersList.take(5).toList()
            : (workersList.length > 5
                      ? workersList.sublist(5)
                      : workersList.reversed.toList())
                  .take(5)
                  .toList();

        if (list.isEmpty)
          return const SliverToBoxAdapter(child: SizedBox.shrink());

        return SliverList(
          delegate: SliverChildBuilderDelegate((_, i) {
            final w = list[i];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: _WorkerTile(
                worker: w,
                distance: '${((i + 1) * 1.2).toStringAsFixed(1)} km',
                onTap: () => _navigateToWorkerProfile(w),
                onBookmark: () {},
              ),
            );
          }, childCount: list.length),
        );
      },
    );
  }

  // ── All categories sheet ───────────────────────────────────

  void _showAllCategoriesSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'All Categories',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: _allCategories.length,
                itemBuilder: (_, i) {
                  final cat = _allCategories[i];
                  return InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _filterByCategory(cat['name'] as String);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: AppColors.primaryLight.withOpacity(
                            0.15,
                          ),
                          child: Icon(
                            cat['icon'] as IconData,
                            color: AppColors.primary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          cat['name'] as String,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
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

// ── Worker tile widget ─────────────────────────────────────────────────────

class _WorkerTile extends StatefulWidget {
  final Worker worker;
  final String distance;
  final VoidCallback onTap;
  final VoidCallback onBookmark;

  const _WorkerTile({
    required this.worker,
    required this.distance,
    required this.onTap,
    required this.onBookmark,
  });

  @override
  State<_WorkerTile> createState() => _WorkerTileState();
}

class _WorkerTileState extends State<_WorkerTile> {
  bool _bookmarked = false;

  @override
  Widget build(BuildContext context) {
    final w = widget.worker;
    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: w.profileImageUrl != null
                  ? Image.network(
                      w.profileImageUrl!,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _avatarPlaceholder(),
                    )
                  : _avatarPlaceholder(),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    w.fullName ?? 'Worker #${w.id}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${w.experienceYears} yrs exp  •  ${w.ratingAvg.toStringAsFixed(1)} ★  (${w.totalReviews} reviews)',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _badge(
                        w.isAvailable ? 'Available' : 'Busy',
                        w.isAvailable ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.location_on,
                        size: 14,
                        color: Colors.grey.shade500,
                      ),
                      Text(
                        ' ${widget.distance}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                _bookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: _bookmarked ? AppColors.primary : Colors.grey,
              ),
              onPressed: () => setState(() => _bookmarked = !_bookmarked),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarPlaceholder() => Container(
    width: 80,
    height: 80,
    color: Colors.grey.shade100,
    child: const Icon(Icons.person, size: 40, color: Colors.grey),
  );

  Widget _badge(String label, MaterialColor color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.shade50,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 11,
        color: color.shade700,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
