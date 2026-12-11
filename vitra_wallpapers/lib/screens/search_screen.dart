import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';
import '../services/app_state_service.dart';
import '../services/pexels_service.dart';
import '../widgets/glass_components.dart';
import 'wallpaper_preview_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const _trendingTags = [
    'Liquid Glass',
    'Tokyo Neon',
    'OLED Black',
    'Aurora Borealis',
    'Minimal Architecture',
    'Cyberpunk Rain',
  ];

  List<WallpaperItem> _results = [];
  bool _loading = false;
  bool _loadingMore = false;
  int _page = 1;
  String _activeQuery = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 300 &&
          !_loadingMore &&
          !_loading &&
          _activeQuery.isNotEmpty) {
        _loadMore();
      }
    });
  }

  Future<void> _search(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return;
    setState(() {
      _activeQuery = clean;
      _loading = true;
      _page = 1;
    });

    final data = await PexelsService.fetchWallpapers(
      query: clean,
      categoryLabel: clean,
      page: 1,
    );
    if (!mounted) return;
    setState(() {
      _results = data;
      _loading = false;
    });
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    _page += 1;
    final more = await PexelsService.fetchWallpapers(
      query: _activeQuery,
      categoryLabel: _activeQuery,
      page: _page,
    );
    if (!mounted) return;
    setState(() {
      _results.addAll(more);
      _loadingMore = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);

    return Scaffold(
      backgroundColor: VitraTheme.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 18, 12),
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
                        border: Border.all(color: VitraTheme.borderGlass),
                      ),
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        textInputAction: TextInputAction.search,
                        onSubmitted: _search,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search 4K wallpapers, colors, moods...',
                          hintStyle: const TextStyle(
                            color: VitraTheme.textMuted,
                            fontSize: 13.5,
                          ),
                          border: InputBorder.none,
                          suffixIcon: IconButton(
                            icon: const Icon(
                              Icons.search_rounded,
                              color: VitraTheme.accentBlue,
                            ),
                            onPressed: () => _search(_controller.text),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_results.isEmpty && !_loading)
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Trending Searches',
                      style: TextStyle(
                        color: VitraTheme.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _trendingTags.map((tag) {
                        return GestureDetector(
                          onTap: () {
                            _controller.text = tag;
                            _search(tag);
                          },
                          child: GlassContainer(
                            borderRadius: 99,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            color: VitraTheme.surfaceCard,
                            child: Text(
                              tag,
                              style: const TextStyle(
                                color: VitraTheme.textPrimary,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              )
            else if (_loading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: VitraTheme.accentBlue),
                ),
              )
            else
              Expanded(
                child: GridView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.68,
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
              const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: VitraTheme.accentBlue,
                ),
              ),
          ],
        ),
      ),
    );
  }
}