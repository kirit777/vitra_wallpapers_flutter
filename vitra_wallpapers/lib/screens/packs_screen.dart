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
    return VitraAmbientBackdrop(
      child: SafeArea(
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
                onStudioTap: () => openVitraStudio(context),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 114),
              sliver: SliverList.separated(
                itemCount: PexelsService.curatedPacks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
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
    final accent = Color(pack.accentHex);
    final secondary = Color(pack.secondaryHex);

    return ScaleTap(
      onTap: onTap,
      child: Container(
        height: 126,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accent.withValues(alpha: 0.32),
              secondary.withValues(alpha: 0.85),
              const Color(0xFF0A0E18),
            ],
          ),
          border: Border.all(
            color: pack.isBold
                ? const Color(0xFFFF4D7D).withValues(alpha: 0.35)
                : Colors.white.withValues(alpha: 0.14),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.38),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: (pack.isBold
                              ? const Color(0xFFFF4D7D)
                              : VitraTheme.accentBlue)
                          .withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      pack.isBold ? 'BOLD COLLECTION' : 'PEXELS 4K PACK',
                      style: TextStyle(
                        color: pack.isBold
                            ? const Color(0xFFFF85A8)
                            : VitraTheme.accentBlue,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pack.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    pack.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            GlassContainer(
              borderRadius: 99,
              padding: const EdgeInsets.all(9),
              color: Colors.white.withValues(alpha: 0.12),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
                size: 18,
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
  final List<WallpaperItem> _items = [];
  final Set<String> _ids = {};

  bool _loading = true;
  bool _loadingMore = false;
  int _page = 0;
  int _totalPages = 1;

  bool get _hasMore => _page < _totalPages;

  @override
  void initState() {
    super.initState();
    _fetch(reset: true);
    _scrollController.addListener(() {
      if (_scrollController.position.extentAfter < 500 &&
          !_loadingMore &&
          !_loading &&
          _hasMore) {
        _fetch();
      }
    });
  }

  Future<void> _fetch({bool reset = false}) async {
    final requestedPage = reset ? 1 : _page + 1;
    setState(() {
      if (reset) {
        _loading = true;
      } else {
        _loadingMore = true;
      }
    });

    final res = await PexelsService.fetchPhotos(
      query: widget.pack.query,
      categoryLabel: widget.pack.title,
      page: requestedPage,
    );

    if (!mounted) return;
    setState(() {
      for (final item in res.items) {
        if (_ids.add(item.id)) {
          _items.add(item);
        }
      }
      _page = res.page;
      _totalPages = res.totalPages;
      _loading = false;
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
    final accent =
        widget.pack.isBold ? const Color(0xFFFF4D7D) : VitraTheme.accentBlue;

    return Scaffold(
      backgroundColor: VitraTheme.bgDark,
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 210,
            pinned: true,
            backgroundColor: VitraTheme.bgDark,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.pack.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (_items.isNotEmpty)
                    VitraCachedImage(imageUrl: _items.first.large2xUrl)
                  else
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(widget.pack.accentHex),
                            Color(widget.pack.secondaryHex),
                          ],
                        ),
                      ),
                    ),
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
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 40),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 13,
                  crossAxisSpacing: 13,
                  childAspectRatio: 0.65,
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
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 42),
              child: Center(
                child: _loadingMore
                    ? CircularProgressIndicator(strokeWidth: 2.2, color: accent)
                    : _hasMore
                        ? SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton.icon(
                              onPressed: () => _fetch(),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text(
                                'Load More Images',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: widget.pack.isBold
                                    ? Colors.white
                                    : const Color(0xFF060A13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}