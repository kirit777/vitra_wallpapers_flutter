import 'dart:async';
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
  final PageController _featuredController = PageController(viewportFraction: 0.90);
  final TextEditingController _searchController = TextEditingController();

  final List<WallpaperItem> _photos = [];
  final Set<String> _photoIds = {};
  final Set<String> _selectedKeywords = {'Aesthetic', 'Neon'};

  String _selectedCategory = 'All';
  bool _boldMode = false;
  bool _showMixerPanel = true;
  double _intensity = 2;

  Timer? _debounce;
  Timer? _carouselTimer;

  int _page = 0;
  int _totalPages = 1;
  int _featuredIndex = 0;
  int _requestToken = 0;

  bool _loading = false;
  bool _initialLoading = true;
  bool _loadingMore = false;
  String? _error;

  bool get _isBoldActive => _boldMode || _selectedCategory == 'Bold';
  bool get _hasMore => _page < _totalPages;

  String get _activeQuery => PexelsService.buildCombinedQuery(
        category: _selectedCategory,
        selectedKeywords: _selectedKeywords,
        intensity: _intensity.round(),
        customText: _searchController.text,
        boldMode: _boldMode,
      );

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchPhotos(reset: true);
    _carouselTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      final slideCount = _photos.length.clamp(0, 5);
      if (_featuredController.hasClients && slideCount > 1) {
        final next = (_featuredIndex + 1) % slideCount;
        _featuredController.animateToPage(
          next,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 500 &&
        !_loading &&
        !_initialLoading &&
        !_loadingMore &&
        _hasMore &&
        _error == null) {
      _fetchPhotos();
    }
  }

  void _scheduleSearch() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 550), () {
      if (mounted) _fetchPhotos(reset: true);
    });
  }

  void _selectCategory(String category) {
    if (category == _selectedCategory) return;
    setState(() {
      _selectedCategory = category;
      if (category == 'Bold') {
        _boldMode = true;
      } else {
        _boldMode = false;
      }
      _selectedKeywords
        ..clear()
        ..addAll(
          PexelsService.defaultSelectedKeywords(category, boldMode: _boldMode),
        );
    });
    VitraStateScope.of(context).setBoldMode(_boldMode);
    _debounce?.cancel();
    _fetchPhotos(reset: true);
  }

  void _toggleBoldMode() {
    final nextBold = !_isBoldActive;
    setState(() {
      _boldMode = nextBold;
      _selectedCategory = nextBold ? 'Bold' : 'All';
      _selectedKeywords
        ..clear()
        ..addAll(
          PexelsService.defaultSelectedKeywords(
            _selectedCategory,
            boldMode: nextBold,
          ),
        );
      if (nextBold) _showMixerPanel = true;
    });
    VitraStateScope.of(context).setBoldMode(nextBold);
    _debounce?.cancel();
    _fetchPhotos(reset: true);
  }

  void _toggleKeyword(String word) {
    setState(() {
      if (_selectedKeywords.contains(word)) {
        _selectedKeywords.remove(word);
      } else {
        _selectedKeywords.add(word);
      }
    });
    _scheduleSearch();
  }

  Future<void> _fetchPhotos({
    bool reset = false,
    bool randomDiscovery = false,
  }) async {
    if (_loading && !reset) return;
    if (!reset && !_hasMore) return;

    final token = ++_requestToken;
    final requestedPage = reset ? 1 : _page + 1;
    final query = _activeQuery;

    setState(() {
      _loading = true;
      _error = null;
      if (reset) {
        _initialLoading = true;
        _loadingMore = false;
        _photos.clear();
        _photoIds.clear();
        _page = 0;
        _totalPages = 1;
        _featuredIndex = 0;
      } else {
        _loadingMore = true;
      }
    });

    final res = await PexelsService.fetchPhotos(
      query: query,
      categoryLabel: _isBoldActive ? 'Bold' : _selectedCategory,
      page: requestedPage,
      randomDiscovery: randomDiscovery,
      forceRefresh: reset,
    );

    if (!mounted || token != _requestToken) return;

    setState(() {
      if (res.error != null && _photos.isEmpty) {
        _error = res.error;
      } else {
        for (final photo in res.items) {
          if (_photoIds.add(photo.id)) {
            _photos.add(photo);
          }
        }
        _page = res.page;
        _totalPages = res.totalPages;
      }
      _loading = false;
      _initialLoading = false;
      _loadingMore = false;
    });

    if (reset && _featuredController.hasClients) {
      _featuredController.jumpToPage(0);
    }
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

  IconData _iconForCategory(String cat) {
    switch (cat) {
      case 'All':
        return Icons.grid_view_rounded;
      case 'Bold':
        return Icons.local_fire_department_rounded;
      case 'Cyberpunk':
        return Icons.memory_rounded;
      case 'Cars':
        return Icons.directions_car_filled_rounded;
      case 'Anime':
        return Icons.auto_fix_high_rounded;
      case 'Heroes':
        return Icons.bolt_rounded;
      case 'Gaming':
        return Icons.sports_esports_rounded;
      case 'AMOLED':
        return Icons.dark_mode_rounded;
      case 'Nature':
        return Icons.landscape_rounded;
      case 'Space':
        return Icons.rocket_launch_rounded;
      default:
        return Icons.layers_rounded;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _carouselTimer?.cancel();
    _featuredController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);
    final activeAccent =
        _isBoldActive ? const Color(0xFFFF4D7D) : VitraTheme.accentBlue;
    final availableKeywords = PexelsService.keywordsFor(
      _selectedCategory,
      boldMode: _boldMode,
    );
    final featuredSlides = _photos.take(5).toList();

    return VitraAmbientBackdrop(
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: activeAccent,
          backgroundColor: VitraTheme.surfaceCard,
          onRefresh: () => _fetchPhotos(reset: true, randomDiscovery: true),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              // Header with Quick Bold Mode Toggle
              SliverToBoxAdapter(
                child: VitraTopHeader(
                  title: _isBoldActive ? 'Bold Vibe' : 'Discover',
                  extraAction: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScaleTap(
                        onTap: _toggleBoldMode,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            gradient: _isBoldActive
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFFE11D48),
                                      Color(0xFFFF4D7D),
                                    ],
                                  )
                                : null,
                            color: _isBoldActive
                                ? null
                                : VitraTheme.surfaceCard.withValues(alpha: 0.8),
                            border: Border.all(
                              color: _isBoldActive
                                  ? const Color(0xFFFF6B95)
                                  : VitraTheme.borderGlass,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded,
                                size: 14,
                                color: _isBoldActive
                                    ? Colors.white
                                    : const Color(0xFFFF5E8A),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Bold',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: _isBoldActive
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ScaleTap(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SwipeDiscoveryScreen(
                                initialBoldMode: _isBoldActive,
                              ),
                            ),
                          );
                        },
                        child: GlassContainer(
                          borderRadius: 99,
                          padding: const EdgeInsets.all(9),
                          color: VitraTheme.surfaceCard.withValues(alpha: 0.78),
                          child: Icon(
                            Icons.style_rounded,
                            size: 18,
                            color: activeAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  onSearchTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          SearchScreen(initialBoldMode: _isBoldActive),
                    ),
                  ),
                  onStudioTap: () => openVitraStudio(context),
                ),
              ),

              // Category Bar (includes Bold)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 50,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
                    scrollDirection: Axis.horizontal,
                    itemCount: PexelsService.discoverCategories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, index) {
                      final cat = PexelsService.discoverCategories[index];
                      final active = cat == _selectedCategory;
                      final isBoldChip = cat == 'Bold';
                      return GestureDetector(
                        onTap: () => _selectCategory(cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: active
                                ? LinearGradient(
                                    colors: isBoldChip
                                        ? const [
                                            Color(0xFFE11D48),
                                            Color(0xFFFF4D7D),
                                          ]
                                        : const [
                                            VitraTheme.accentBlue,
                                            VitraTheme.accentBlueStrong,
                                          ],
                                  )
                                : null,
                            color: active
                                ? null
                                : VitraTheme.surfaceCard.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: active
                                  ? (isBoldChip
                                      ? const Color(0xFFFF6B95)
                                      : VitraTheme.accentBlue)
                                  : VitraTheme.borderSubtle,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _iconForCategory(cat),
                                size: 14,
                                color: active
                                    ? (isBoldChip
                                        ? Colors.white
                                        : const Color(0xFF060A13))
                                    : (isBoldChip
                                        ? const Color(0xFFFF5E8A)
                                        : VitraTheme.textSecondary),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                cat,
                                style: TextStyle(
                                  color: active
                                      ? (isBoldChip
                                          ? Colors.white
                                          : const Color(0xFF060A13))
                                      : VitraTheme.textPrimary,
                                  fontSize: 12.5,
                                  fontWeight:
                                      active ? FontWeight.w800 : FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Vibe Keyword Mixer + Keyword Intensity Slider + Custom Search Field
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                  child: GlassContainer(
                    borderRadius: 24,
                    padding: const EdgeInsets.all(15),
                    color: VitraTheme.surfaceCard.withValues(alpha: 0.86),
                    borderColor: _isBoldActive
                        ? const Color(0xFFFF4D7D).withValues(alpha: 0.35)
                        : VitraTheme.borderGlass,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () =>
                              setState(() => _showMixerPanel = !_showMixerPanel),
                          behavior: HitTestBehavior.opaque,
                          child: Row(
                            children: [
                              Icon(
                                _isBoldActive
                                    ? Icons.local_fire_department_rounded
                                    : Icons.tune_rounded,
                                color: activeAccent,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _isBoldActive
                                      ? 'Choose your bold vibe'
                                      : 'Choose your vibe & keywords',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                '${_selectedKeywords.length} selected',
                                style: const TextStyle(
                                  color: VitraTheme.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                _showMixerPanel
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: VitraTheme.textSecondary,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                        if (_showMixerPanel) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 36,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: availableKeywords.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final word = availableKeywords[index];
                                final selected = _selectedKeywords.contains(word);
                                return GestureDetector(
                                  onTap: () => _toggleKeyword(word),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? activeAccent
                                          : VitraTheme.bgElevated,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: selected
                                            ? activeAccent
                                            : VitraTheme.borderSubtle,
                                      ),
                                    ),
                                    child: Text(
                                      word,
                                      style: TextStyle(
                                        color: selected
                                            ? (_isBoldActive
                                                ? Colors.white
                                                : const Color(0xFF060A13))
                                            : VitraTheme.textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Keyword mix',
                                  style: TextStyle(
                                    color: VitraTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Text(
                                '${_intensity.round()} keywords',
                                style: TextStyle(
                                  color: activeAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 3,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 7,
                              ),
                            ),
                            child: Slider(
                              value: _intensity,
                              min: 1,
                              max: 5,
                              divisions: 4,
                              activeColor: activeAccent,
                              inactiveColor: Colors.white12,
                              onChanged: (v) => setState(() => _intensity = v),
                              onChangeEnd: (_) => _scheduleSearch(),
                            ),
                          ),
                          // Inline Custom Keyword Search Bar
                          Container(
                            decoration: BoxDecoration(
                              color: VitraTheme.bgElevated,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: VitraTheme.borderSubtle),
                            ),
                            child: TextField(
                              controller: _searchController,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (_) {
                                _debounce?.cancel();
                                _fetchPhotos(reset: true);
                              },
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                              ),
                              decoration: InputDecoration(
                                hintText: _isBoldActive
                                    ? 'Add bold keywords (e.g. red dress, moody)...'
                                    : 'Add custom keywords...',
                                hintStyle: const TextStyle(
                                  color: VitraTheme.textMuted,
                                  fontSize: 12.5,
                                ),
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: activeAccent,
                                  size: 19,
                                ),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    _debounce?.cancel();
                                    _fetchPhotos(reset: true);
                                  },
                                  icon: Icon(
                                    Icons.arrow_forward_rounded,
                                    color: activeAccent,
                                    size: 19,
                                  ),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // Featured Carousel from live Pexels results
              if (featuredSlides.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 194,
                        child: PageView.builder(
                          controller: _featuredController,
                          itemCount: featuredSlides.length,
                          onPageChanged: (i) =>
                              setState(() => _featuredIndex = i),
                          itemBuilder: (_, index) {
                            final item = featuredSlides[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: ScaleTap(
                                onTap: () => _openPreview(item, 'hero_slide'),
                                child: Hero(
                                  tag: 'hero_slide_${item.id}',
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.16),
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        VitraCachedImage(
                                          imageUrl: item.large2xUrl,
                                          fit: BoxFit.cover,
                                        ),
                                        DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              stops: const [0.0, 0.45, 1.0],
                                              colors: [
                                                Colors.black
                                                    .withValues(alpha: 0.18),
                                                Colors.transparent,
                                                Colors.black
                                                    .withValues(alpha: 0.88),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          left: 16,
                                          right: 16,
                                          bottom: 14,
                                          child: Material(
                                            color: Colors.transparent,
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.start,
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        item.title,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 17.5,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        'by ${item.photographer} • ${item.resolutionLabel}',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          color: Colors.white
                                                              .withValues(
                                                                  alpha: 0.74),
                                                          fontSize: 11.5,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                GlassContainer(
                                                  borderRadius: 99,
                                                  padding:
                                                      const EdgeInsets.all(9),
                                                  color: Colors.white
                                                      .withValues(alpha: 0.18),
                                                  child: const Icon(
                                                    Icons.arrow_outward_rounded,
                                                    size: 15,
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
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(featuredSlides.length, (i) {
                          final active = i == _featuredIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: active ? 18 : 6,
                            height: 5,
                            decoration: BoxDecoration(
                              color: active
                                  ? activeAccent
                                  : Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),

              // Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isBoldActive
                              ? 'Bold Wallpapers (${_photos.length})'
                              : 'Discover Photos (${_photos.length})',
                          style: const TextStyle(
                            color: VitraTheme.textPrimary,
                            fontSize: 17.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),
                      ScaleTap(
                        onTap: () =>
                            _fetchPhotos(reset: true, randomDiscovery: true),
                        child: GlassContainer(
                          borderRadius: 99,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          color: VitraTheme.surfaceCard.withValues(alpha: 0.75),
                          child: Row(
                            children: [
                              Icon(
                                Icons.shuffle_rounded,
                                size: 13.5,
                                color: activeAccent,
                              ),
                              const SizedBox(width: 5),
                              const Text(
                                'Shuffle',
                                style: TextStyle(
                                  color: VitraTheme.textPrimary,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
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

              // Loading / Error / 2-Column Pexels Grid
              if (_initialLoading && _photos.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 13,
                      crossAxisSpacing: 13,
                      childAspectRatio: 0.65,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, __) => ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: const ShimmerBox(),
                      ),
                      childCount: 6,
                    ),
                  ),
                )
              else if (_photos.isEmpty && _error != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            color: VitraTheme.textMuted,
                            size: 38,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: VitraTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: activeAccent,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => _fetchPhotos(reset: true),
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 13,
                      crossAxisSpacing: 13,
                      childAspectRatio: 0.65,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = _photos[index];
                        return WallpaperGridCard(
                          item: item,
                          heroTagPrefix: 'discover',
                          isLiked: appState.isLiked(item.id),
                          onLikeTap: () => appState.toggleLike(item),
                          onTap: () => _openPreview(item, 'discover'),
                        );
                      },
                      childCount: _photos.length,
                    ),
                  ),
                ),

              // Bottom Load More + Pexels Attribution
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 118),
                  child: Column(
                    children: [
                      if (_loadingMore)
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.3,
                            color: activeAccent,
                          ),
                        )
                      else if (_hasMore && _photos.isNotEmpty)
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: _loading ? null : () => _fetchPhotos(),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text(
                              'Load More Images',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: activeAccent,
                              foregroundColor: _isBoldActive
                                  ? Colors.white
                                  : const Color(0xFF060A13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      const Text(
                        'Photos provided by Pexels',
                        style: TextStyle(
                          color: VitraTheme.textMuted,
                          fontSize: 11,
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
    );
  }
}