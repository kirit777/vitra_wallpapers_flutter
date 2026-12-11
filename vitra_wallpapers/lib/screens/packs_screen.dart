import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';
import '../services/app_state_service.dart';
import '../services/pexels_service.dart';
import '../widgets/glass_components.dart';
import 'search_screen.dart';
import 'wallpaper_preview_screen.dart';

class PacksScreen extends StatelessWidget {
  const PacksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: VitraTopHeader(
              title: 'Packs',
              onSearchTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              ),
              onStudioTap: () => showVitraStudioDialog(context),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 112),
            sliver: SliverList.separated(
              itemCount: PexelsService.curatedPacks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final pack = PexelsService.curatedPacks[index];
                return _PackCard(
                  pack: pack,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PackDetailScreen(pack: pack),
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
}

class _PackCard extends StatelessWidget {
  final WallpaperPack pack;
  final VoidCallback onTap;

  const _PackCard({required this.pack, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 118,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: VitraTheme.surfaceCard,
          border: Border.all(color: VitraTheme.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Uses small/medium thumbnail style for lightweight pack cards
            Opacity(
              opacity: 0.42,
              child: VitraCachedImage(
                imageUrl: pack.fallbackCoverUrl,
                fit: BoxFit.cover,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    VitraTheme.bgElevated.withValues(alpha: 0.94),
                    VitraTheme.bgElevated.withValues(alpha: 0.62),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          pack.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          pack.subtitle,
                          style: const TextStyle(
                            color: VitraTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: VitraTheme.textSecondary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PackDetailScreen extends StatefulWidget {
  final WallpaperPack pack;

  const PackDetailScreen({super.key, required this.pack});

  @override
  State<PackDetailScreen> createState() => _PackDetailScreenState();
}

class _PackDetailScreenState extends State<PackDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  List<WallpaperItem> _items = [];
  bool _loading = true;
  bool _loadingMore = false;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    _fetch();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 300 &&
          !_loadingMore &&
          !_loading) {
        _fetchMore();
      }
    });
  }

  Future<void> _fetch() async {
    final res = await PexelsService.fetchWallpapers(
      query: widget.pack.query,
      categoryLabel: widget.pack.title,
      page: 1,
    );
    if (!mounted) return;
    setState(() {
      _items = res;
      _loading = false;
    });
  }

  Future<void> _fetchMore() async {
    setState(() => _loadingMore = true);
    _page += 1;
    final res = await PexelsService.fetchWallpapers(
      query: widget.pack.query,
      categoryLabel: widget.pack.title,
      page: _page,
    );
    if (!mounted) return;
    setState(() {
      _items.addAll(res);
      _loadingMore = false;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);

    return Scaffold(
      backgroundColor: VitraTheme.bgDark,
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: VitraTheme.bgDark,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.pack.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  VitraCachedImage(imageUrl: widget.pack.fallbackCoverUrl),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.25),
                          VitraTheme.bgDark,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_loading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: VitraTheme.accentBlue),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 40),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.68,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = _items[index];
                    return WallpaperGridCard(
                      item: item,
                      heroTagPrefix: 'pack_${widget.pack.id}',
                      isLiked: appState.isLiked(item.id),
                      onLikeTap: () => appState.toggleLike(item),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WallpaperPreviewScreen(
                            wallpaper: item,
                            heroTag: 'pack_${widget.pack.id}_${item.id}',
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: _items.length,
                ),
              ),
            ),
          if (_loadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 32),
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: VitraTheme.accentBlue,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}