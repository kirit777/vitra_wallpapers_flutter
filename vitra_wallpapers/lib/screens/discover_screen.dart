import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';
import '../services/app_state_service.dart';
import '../services/pexels_service.dart';
import '../widgets/glass_components.dart';
import 'search_screen.dart';
import 'swipe_discovery_screen.dart';
import 'wallpaper_preview_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final ScrollController _scrollController = ScrollController();

  String _selectedCategory = 'All';
  int _page = 1;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  List<WallpaperItem> _wallpapers = [];

  @override
  void initState() {
    super.initState();
    _loadInitial();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300 &&
        !_isLoadingMore &&
        !_isLoading) {
      _loadMore();
    }
  }

  Future<void> _loadInitial({bool randomDiscovery = false}) async {
    setState(() {
      _isLoading = true;
      _page = 1;
    });

    final results = await PexelsService.fetchWallpapers(
      query: PexelsService.mapCategoryToQuery(_selectedCategory),
      categoryLabel: _selectedCategory == 'All' ? 'Liquid Glass' : _selectedCategory,
      page: _page,
      randomDiscovery: randomDiscovery,
    );

    if (!mounted) return;
    setState(() {
      _wallpapers = results;
      _isLoading = false;
    });
  }

  Future<void> _loadMore() async {
    setState(() => _isLoadingMore = true);
    _page += 1;

    final more = await PexelsService.fetchWallpapers(
      query: PexelsService.mapCategoryToQuery(_selectedCategory),
      categoryLabel: _selectedCategory == 'All' ? 'Liquid Glass' : _selectedCategory,
      page: _page,
    );

    if (!mounted) return;
    setState(() {
      _wallpapers.addAll(more);
      _isLoadingMore = false;
    });
  }

  void _openPreview(WallpaperItem item, String heroPrefix) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WallpaperPreviewScreen(
          wallpaper: item,
          heroTag: '${heroPrefix}_${item.id}',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);
    final heroItem =
        _wallpapers.isNotEmpty ? _wallpapers.first : PexelsService.featuredHero;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: VitraTheme.accentBlue,
        backgroundColor: VitraTheme.surfaceCard,
        onRefresh: () => _loadInitial(randomDiscovery: true),
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: VitraTopHeader(
                title: 'Discover',
                extraAction: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SwipeDiscoveryScreen(),
                      ),
                    );
                  },
                  child: GlassContainer(
                    borderRadius: 99,
                    padding: const EdgeInsets.all(8),
                    color: VitraTheme.surfaceCard.withValues(alpha: 0.85),
                    child: const Icon(
                      Icons.style_rounded,
                      size: 18,
                      color: VitraTheme.accentBlue,
                    ),
                  ),
                ),
                onSearchTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                ),
                onStudioTap: () => showVitraStudioDialog(context),
              ),
            ),

            // Featured Hero Card (Amber Fluidity)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: GestureDetector(
                  onTap: () => _openPreview(heroItem, 'hero_featured'),
                  child: Hero(
                    tag: 'hero_featured_${heroItem.id}',
                    child: Container(
                      height: 196,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: VitraTheme.borderGlass),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          VitraCachedImage(
                            imageUrl: heroItem.large2xUrl,
                            fit: BoxFit.cover,
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.18),
                                  Colors.black.withValues(alpha: 0.82),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 14,
                            left: 14,
                            child: GlassContainer(
                              borderRadius: 99,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              blur: 12,
                              color: Colors.black.withValues(alpha: 0.45),
                              child: const Text(
                                '• FEATURED DROP',
                                style: TextStyle(
                                  color: VitraTheme.accentBlue,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 16,
                            child: Material(
                              color: Colors.transparent,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          heroItem.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.4,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${heroItem.category} • ${heroItem.resolutionLabel}',
                                          style: const TextStyle(
                                            color: VitraTheme.textSecondary,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GlassContainer(
                                    borderRadius: 99,
                                    padding: const EdgeInsets.all(9),
                                    color: Colors.white.withValues(alpha: 0.16),
                                    child: const Icon(
                                      Icons.arrow_outward_rounded,
                                      size: 16,
                                      color: Colors.white,
                                    ),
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
            ),

            // Category Filter Chips
            SliverToBoxAdapter(
              child: SizedBox(
                height: 58,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
                  scrollDirection: Axis.horizontal,
                  itemCount: PexelsService.discoverCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final cat = PexelsService.discoverCategories[index];
                    final active = cat == _selectedCategory;
                    return GestureDetector(
                      onTap: () {
                        if (!active) {
                          setState(() => _selectedCategory = cat);
                          _loadInitial();
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? VitraTheme.accentBlue
                              : VitraTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: active
                                ? VitraTheme.accentBlue
                                : VitraTheme.borderSubtle,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            color: active
                                ? const Color(0xFF070B14)
                                : VitraTheme.textSecondary,
                            fontSize: 12.5,
                            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Section Header: Fresh Drops
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
                child: Row(
                  children: [
                    const Text(
                      'Fresh Drops',
                      style: TextStyle(
                        color: VitraTheme.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => _loadInitial(randomDiscovery: true),
                      child: Row(
                        children: [
                          Text(
                            '${_wallpapers.length} Wallpapers',
                            style: const TextStyle(
                              color: VitraTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.shuffle_rounded,
                            size: 15,
                            color: VitraTheme.accentBlue,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2-Column Wallpaper Grid
            if (_isLoading)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(color: VitraTheme.surfaceCard),
                    ),
                    childCount: 6,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = _wallpapers[index];
                      return WallpaperGridCard(
                        item: item,
                        heroTagPrefix: 'discover',
                        isLiked: appState.isLiked(item.id),
                        onLikeTap: () => appState.toggleLike(item),
                        onTap: () => _openPreview(item, 'discover'),
                      );
                    },
                    childCount: _wallpapers.length,
                  ),
                ),
              ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 18, bottom: 112),
                child: _isLoadingMore
                    ? const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: VitraTheme.accentBlue,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}