import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';
import '../services/app_state_service.dart';
import '../services/pexels_service.dart';
import '../widgets/glass_components.dart';
import 'wallpaper_preview_screen.dart';

class SearchScreen extends StatefulWidget {
  final bool initialBoldMode;

  const SearchScreen({super.key, this.initialBoldMode = false});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<WallpaperItem> _results = [];
  final Set<String> _ids = {};
  final Set<String> _selectedKeywords = {};

  late bool _boldMode;
  double _intensity = 2;
  Timer? _debounce;

  bool _loading = false;
  bool _loadingMore = false;
  int _page = 0;
  int _totalPages = 1;
  String? _error;

  bool get _hasMore => _page < _totalPages;

  @override
  void initState() {
    super.initState();
    _boldMode = widget.initialBoldMode;
    if (_boldMode) {
      _selectedKeywords.addAll({'Sensual', 'Glamour'});
      _search(reset: true);
    }
    _scrollController.addListener(() {
      if (_scrollController.position.extentAfter < 500 &&
          !_loadingMore &&
          !_loading &&
          _hasMore &&
          _results.isNotEmpty) {
        _search();
      }
    });
  }

  String get _composedQuery {
    final typed = _controller.text.trim();
    if (_boldMode) {
      return PexelsService.buildCombinedQuery(
        category: 'Bold',
        selectedKeywords: _selectedKeywords,
        intensity: _intensity.round(),
        customText: typed,
        boldMode: true,
      );
    }
    final terms = _selectedKeywords.take(_intensity.round()).toList();
    return [...terms, if (typed.isNotEmpty) typed].join(' ').trim();
  }

  void _scheduleSearch() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted && _composedQuery.isNotEmpty) {
        _search(reset: true);
      }
    });
  }

  Future<void> _search({bool reset = false}) async {
    final query = _composedQuery;
    if (query.isEmpty) return;

    final requestedPage = reset ? 1 : _page + 1;
    setState(() {
      _error = null;
      if (reset) {
        _loading = true;
        _results.clear();
        _ids.clear();
        _page = 0;
        _totalPages = 1;
      } else {
        _loadingMore = true;
      }
    });

    final res = await PexelsService.fetchPhotos(
      query: query,
      categoryLabel: _boldMode ? 'Bold' : query,
      page: requestedPage,
    );

    if (!mounted) return;
    setState(() {
      if (res.error != null && _results.isEmpty) {
        _error = res.error;
      } else {
        for (final item in res.items) {
          if (_ids.add(item.id)) {
            _results.add(item);
          }
        }
        _page = res.page;
        _totalPages = res.totalPages;
      }
      _loading = false;
      _loadingMore = false;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);
    final accent =
        _boldMode ? const Color(0xFFFF4D7D) : VitraTheme.accentBlue;
    final tags = _boldMode
        ? PexelsService.boldKeywords
        : const [
            'Cyberpunk',
            'Tokyo Neon',
            'Supercar',
            'Portrait',
            'Aurora',
            'AMOLED Black',
            'Galaxy',
            'Minimal',
          ];

    return Scaffold(
      backgroundColor: VitraTheme.bgDark,
      body: VitraAmbientBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: VitraTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: _boldMode
                                ? const Color(0xFFFF4D7D).withValues(alpha: 0.5)
                                : VitraTheme.borderGlass,
                          ),
                        ),
                        child: TextField(
                          controller: _controller,
                          autofocus: !widget.initialBoldMode,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _search(reset: true),
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: _boldMode
                                ? 'Add bold keywords...'
                                : 'Search Pexels 4K wallpapers...',
                            hintStyle: const TextStyle(
                              color: VitraTheme.textMuted,
                              fontSize: 13.5,
                            ),
                            border: InputBorder.none,
                            suffixIcon: IconButton(
                              icon: Icon(Icons.search_rounded, color: accent),
                              onPressed: () => _search(reset: true),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ScaleTap(
                      onTap: () {
                        setState(() {
                          _boldMode = !_boldMode;
                          _selectedKeywords.clear();
                          if (_boldMode) {
                            _selectedKeywords.addAll({'Sensual', 'Glamour'});
                          }
                        });
                        if (_composedQuery.isNotEmpty) {
                          _search(reset: true);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: _boldMode
                              ? const Color(0xFFE11D48)
                              : VitraTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: _boldMode
                                ? const Color(0xFFFF6B95)
                                : VitraTheme.borderGlass,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Bold',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Multi-select Keyword Bar
              SizedBox(
                height: 38,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  scrollDirection: Axis.horizontal,
                  itemCount: tags.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final word = tags[idx];
                    final selected = _selectedKeywords.contains(word);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (selected) {
                            _selectedKeywords.remove(word);
                          } else {
                            _selectedKeywords.add(word);
                          }
                        });
                        _scheduleSearch();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? accent : VitraTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected ? accent : VitraTheme.borderSubtle,
                          ),
                        ),
                        child: Text(
                          word,
                          style: TextStyle(
                            color: selected
                                ? (_boldMode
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

              // Mix slider when 2+ keywords selected
              if (_selectedKeywords.length > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  child: Row(
                    children: [
                      const Text(
                        'Keyword mix',
                        style: TextStyle(
                          color: VitraTheme.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: _intensity,
                          min: 1,
                          max: 5,
                          divisions: 4,
                          activeColor: accent,
                          inactiveColor: Colors.white12,
                          onChanged: (v) => setState(() => _intensity = v),
                          onChangeEnd: (_) => _scheduleSearch(),
                        ),
                      ),
                      Text(
                        '${_intensity.round()}',
                        style: TextStyle(
                          color: accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 10),

              if (_loading)
                Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: accent),
                  ),
                )
              else if (_error != null && _results.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      _error!,
                      style: const TextStyle(color: VitraTheme.textSecondary),
                    ),
                  ),
                )
              else if (_results.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text(
                      'Select vibe keywords or type above to search Pexels 4K',
                      style: TextStyle(
                        color: VitraTheme.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: GridView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 13,
                      crossAxisSpacing: 13,
                      childAspectRatio: 0.65,
                    ),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final item = _results[index];
                      return WallpaperGridCard(
                        item: item,
                        heroTagPrefix: 'search',
                        isLiked: appState.isLiked(item.id),
                        onLikeTap: () => appState.toggleLike(item),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WallpaperPreviewScreen(
                              wallpaper: item,
                              heroTag: 'search_${item.id}',
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

              if (_loadingMore)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: accent,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}