import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';
import '../services/app_state_service.dart';
import '../services/pexels_service.dart';
import '../widgets/glass_components.dart';
import 'wallpaper_preview_screen.dart';

class SwipeDiscoveryScreen extends StatefulWidget {
  const SwipeDiscoveryScreen({super.key});

  @override
  State<SwipeDiscoveryScreen> createState() => _SwipeDiscoveryScreenState();
}

class _SwipeDiscoveryScreenState extends State<SwipeDiscoveryScreen> {
  final PageController _pageController = PageController();
  List<WallpaperItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRandomFeed();
  }

  Future<void> _loadRandomFeed() async {
    setState(() => _loading = true);
    // Random discovery: passes page = Random().nextInt(35) + 1
    final results = await PexelsService.fetchWallpapers(
      query: 'vertical aesthetic dark wallpaper 4k',
      categoryLabel: 'Random Drop',
      randomDiscovery: true,
    );
    if (!mounted) return;
    setState(() {
      _items = results;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);

    return Scaffold(
      backgroundColor: VitraTheme.bgDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_loading)
            const Center(
              child: CircularProgressIndicator(color: VitraTheme.accentBlue),
            )
          else
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                final liked = appState.isLiked(item.id);
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // Portrait swipe cards use photo['src']['portrait']
                    VitraCachedImage(
                      imageUrl: item.portraitUrl,
                      fit: BoxFit.cover,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.55, 1.0],
                          colors: [
                            Colors.black.withValues(alpha: 0.45),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.86),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      right: 18,
                      bottom: 34,
                      child: GlassContainer(
                        borderRadius: 24,
                        padding: const EdgeInsets.all(16),
                        color: const Color(0xFF0E1320).withValues(alpha: 0.82),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Swipe up for more • ${item.photographer}',
                                    style: const TextStyle(
                                      color: VitraTheme.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => appState.toggleLike(item),
                              icon: Icon(
                                liked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: liked
                                    ? const Color(0xFFFF6B81)
                                    : Colors.white,
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: VitraTheme.accentBlue,
                                foregroundColor: const Color(0xFF070B14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => WallpaperPreviewScreen(
                                    wallpaper: item,
                                    heroTag: 'swipe_${item.id}',
                                  ),
                                ),
                              ),
                              child: const Text(
                                'Preview',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: GlassContainer(
                      borderRadius: 99,
                      padding: const EdgeInsets.all(10),
                      color: Colors.black.withValues(alpha: 0.45),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 17,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _loadRandomFeed,
                    child: GlassContainer(
                      borderRadius: 99,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      color: Colors.black.withValues(alpha: 0.48),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.shuffle_rounded,
                            size: 15,
                            color: VitraTheme.accentBlue,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Shuffle Feed',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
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
        ],
      ),
    );
  }
}