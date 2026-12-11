import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';
import '../services/app_state_service.dart';
import '../widgets/glass_components.dart';
import 'auto_rotate_screen.dart';
import 'search_screen.dart';
import 'wallpaper_preview_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  int _tabIndex = 0; // 0: All, 1: Liked, 2: Downloaded

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);
    final List<WallpaperItem> list = switch (_tabIndex) {
      1 => appState.likedWallpapers,
      2 => appState.downloadedWallpapers,
      _ => appState.allSavedWallpapers,
    };

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: VitraTopHeader(
              title: 'Saved',
              onSearchTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              ),
              onStudioTap: () => showVitraStudioDialog(context),
            ),
          ),

          // Auto-Rotate & Schedules Banner Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AutoRotateScreen()),
                ),
                child: GlassContainer(
                  borderRadius: 20,
                  padding: const EdgeInsets.all(14),
                  color: VitraTheme.surfaceCard.withValues(alpha: 0.9),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: VitraTheme.accentBlue.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.autorenew_rounded,
                          color: VitraTheme.accentBlue,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Auto-Rotate & Schedules',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${appState.activeRulesCount} active rules • Every ${appState.intervalFrequency}',
                              style: const TextStyle(
                                color: VitraTheme.textSecondary,
                                fontSize: 11.5,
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
              ),
            ),
          ),

          // Filter Chips: All / Liked / Downloaded
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
              child: Row(
                children: [
                  _SavedFilterChip(
                    label: 'All (${appState.allSavedWallpapers.length})',
                    active: _tabIndex == 0,
                    onTap: () => setState(() => _tabIndex = 0),
                  ),
                  const SizedBox(width: 8),
                  _SavedFilterChip(
                    label: 'Liked',
                    active: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                  const SizedBox(width: 8),
                  _SavedFilterChip(
                    label: 'Downloaded',
                    active: _tabIndex == 2,
                    onTap: () => setState(() => _tabIndex = 2),
                  ),
                ],
              ),
            ),
          ),

          if (list.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 90),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bookmark_border_rounded,
                        size: 42,
                        color: VitraTheme.textMuted,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No wallpapers saved here yet',
                        style: TextStyle(
                          color: VitraTheme.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 112),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.68,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = list[index];
                    return WallpaperGridCard(
                      item: item,
                      heroTagPrefix: 'saved',
                      isLiked: appState.isLiked(item.id),
                      onLikeTap: () => appState.toggleLike(item),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WallpaperPreviewScreen(
                            wallpaper: item,
                            heroTag: 'saved_${item.id}',
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: list.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SavedFilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SavedFilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? VitraTheme.accentBlue : VitraTheme.surfaceCard,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: active ? VitraTheme.accentBlue : VitraTheme.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF070B14) : VitraTheme.textSecondary,
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}