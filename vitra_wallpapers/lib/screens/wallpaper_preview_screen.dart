import 'dart:io';
import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';
import '../services/app_state_service.dart';
import '../services/local_image_service.dart';
import '../widgets/glass_components.dart';

class WallpaperPreviewScreen extends StatefulWidget {
  final WallpaperItem wallpaper;
  final String heroTag;

  const WallpaperPreviewScreen({
    super.key,
    required this.wallpaper,
    required this.heroTag,
  });

  @override
  State<WallpaperPreviewScreen> createState() => _WallpaperPreviewScreenState();
}

class _WallpaperPreviewScreenState extends State<WallpaperPreviewScreen> {
  bool _isLockMode = true;
  bool _hideChrome = false;
  bool _isExporting = false;
  File? _croppedPreviewFile;

  Future<void> _openLocalCropSheet() async {
    final appState = VitraStateScope.of(context);
    CropAspectPreset selectedPreset = CropAspectPreset.phoneTall;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: GlassContainer(
                borderRadius: 28,
                padding: const EdgeInsets.all(20),
                color: VitraTheme.bgElevated.withValues(alpha: 0.96),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Local Crop & Export',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Decodes, crops & encodes locally via image + path_provider.',
                      style: TextStyle(
                        color: VitraTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: CropAspectPreset.values.map((preset) {
                        final active = preset == selectedPreset;
                        return GestureDetector(
                          onTap: () => setModalState(() => selectedPreset = preset),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? VitraTheme.accentBlue
                                  : VitraTheme.surfaceCard,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              preset.label,
                              style: TextStyle(
                                color: active
                                    ? const Color(0xFF070B14)
                                    : VitraTheme.textPrimary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (_croppedPreviewFile != null) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Latest Local Output (Image.file):',
                        style: TextStyle(
                          color: VitraTheme.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          height: 140,
                          width: double.infinity,
                          child: Image.file(
                            _croppedPreviewFile!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: VitraTheme.accentBlue,
                          foregroundColor: const Color(0xFF070B14),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        onPressed: _isExporting
                            ? null
                            : () async {
                                setModalState(() => _isExporting = true);
                                final file = await LocalImageService
                                    .downloadAndCropWallpaper(
                                  imageUrl: widget.wallpaper.large2xUrl,
                                  filePrefix: widget.wallpaper.id,
                                  preset: selectedPreset,
                                  applyDarkDimming: appState.autoDarkDimming,
                                );
                                setModalState(() => _isExporting = false);

                                if (file != null && mounted) {
                                  setState(() => _croppedPreviewFile = file);
                                  await appState.addDownloaded(
                                    widget.wallpaper.copyWith(
                                      localFilePath: file.path,
                                    ),
                                  );
                                  if (mounted) {
                                    ScaffoldMessenger.of(this.context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Cropped & saved locally (${selectedPreset.label})',
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                }
                              },
                        child: _isExporting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF070B14),
                                ),
                              )
                            : const Text(
                                'Process & Save Local JPG',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSetWallpaperSheet() {
    final appState = VitraStateScope.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: GlassContainer(
          borderRadius: 28,
          padding: const EdgeInsets.all(20),
          color: VitraTheme.bgElevated.withValues(alpha: 0.96),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Apply Wallpaper',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              _ApplyOptionTile(
                icon: Icons.lock_outline_rounded,
                title: 'Lock Screen',
                subtitle: appState.lockScreenDepthEffect
                    ? 'With Depth Effect enabled'
                    : 'Standard framing',
                onTap: () => _completeApply(ctx, 'Lock Screen'),
              ),
              _ApplyOptionTile(
                icon: Icons.home_outlined,
                title: 'Home Screen',
                subtitle: 'Optimized for app icon contrast',
                onTap: () => _completeApply(ctx, 'Home Screen'),
              ),
              _ApplyOptionTile(
                icon: Icons.smartphone_rounded,
                title: 'Both Screens',
                subtitle: 'Seamless Lock → Home animation',
                onTap: () => _completeApply(ctx, 'Lock & Home Screens'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _completeApply(BuildContext sheetContext, String target) async {
    Navigator.pop(sheetContext);
    final appState = VitraStateScope.of(context);
    final file = await LocalImageService.downloadAndCropWallpaper(
      imageUrl: widget.wallpaper.large2xUrl,
      filePrefix: widget.wallpaper.id,
      preset: CropAspectPreset.phoneTall,
      applyDarkDimming: appState.autoDarkDimming,
    );
    await appState.addDownloaded(
      widget.wallpaper.copyWith(localFilePath: file?.path),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Prepared & saved "${widget.wallpaper.title}" for $target.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);
    final liked = appState.isLiked(widget.wallpaper.id);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen pinch-to-zoom InteractiveViewer (minScale 1.0, maxScale 4.0)
          GestureDetector(
            onTap: () => setState(() => _hideChrome = !_hideChrome),
            child: InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.0,
              child: Hero(
                tag: widget.heroTag,
                child: _croppedPreviewFile != null
                    ? Image.file(
                        _croppedPreviewFile!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      )
                    : VitraCachedImage(
                        imageUrl: widget.wallpaper.large2xUrl,
                        localFilePath: widget.wallpaper.localFilePath,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
          ),

          if (appState.autoDarkDimming)
            IgnorePointer(
              child: Container(color: Colors.black.withValues(alpha: 0.22)),
            ),

          // Live Lock / Home Preview Overlay
          IgnorePointer(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _isLockMode
                  ? const _LockScreenOverlay(key: ValueKey('lock'))
                  : const _HomeScreenOverlay(key: ValueKey('home')),
            ),
          ),

          // Top Bar: Back + Lock/Home Segmented Pill + Crop Button
          AnimatedOpacity(
            duration: const Duration(milliseconds: 220),
            opacity: _hideChrome ? 0.0 : 1.0,
            child: IgnorePointer(
              ignoring: _hideChrome,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Column(
                    children: [
                      Row(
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
                          GlassContainer(
                            borderRadius: 99,
                            padding: const EdgeInsets.all(4),
                            color: Colors.black.withValues(alpha: 0.52),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _SegmentChip(
                                  label: 'Lock',
                                  active: _isLockMode,
                                  onTap: () => setState(() => _isLockMode = true),
                                ),
                                _SegmentChip(
                                  label: 'Home',
                                  active: !_isLockMode,
                                  onTap: () => setState(() => _isLockMode = false),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: _openLocalCropSheet,
                            child: GlassContainer(
                              borderRadius: 99,
                              padding: const EdgeInsets.all(10),
                              color: Colors.black.withValues(alpha: 0.45),
                              child: const Icon(
                                Icons.crop_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),

                      // Bottom Action Card (matches Screen 6)
                      GlassContainer(
                        borderRadius: 26,
                        padding: const EdgeInsets.all(16),
                        blur: 24,
                        color: const Color(0xFF0E1320).withValues(alpha: 0.84),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.wallpaper.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${widget.wallpaper.category} • ${widget.wallpaper.resolutionLabel} • ${widget.wallpaper.photographer}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: VitraTheme.textSecondary,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                GestureDetector(
                                  onTap: () => appState.toggleLike(widget.wallpaper),
                                  child: GlassContainer(
                                    borderRadius: 99,
                                    padding: const EdgeInsets.all(10),
                                    color: Colors.white.withValues(alpha: 0.08),
                                    child: Icon(
                                      liked
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      size: 20,
                                      color: liked
                                          ? const Color(0xFFFF6B81)
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: VitraTheme.borderGlass,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                    onPressed: _openLocalCropSheet,
                                    icon: const Icon(Icons.tune_rounded, size: 16),
                                    label: const Text(
                                      'Crop & Save',
                                      style: TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: VitraTheme.accentBlue,
                                      foregroundColor: const Color(0xFF070B14),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 13,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                    onPressed: _showSetWallpaperSheet,
                                    child: const Text(
                                      'Set Wallpaper',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SegmentChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: active ? VitraTheme.accentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF070B14) : Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _LockScreenOverlay extends StatelessWidget {
  const _LockScreenOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final dateStr = '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';

    return Padding(
      padding: const EdgeInsets.only(top: 112),
      child: Column(
        children: [
          Text(
            dateStr,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 16,
              fontWeight: FontWeight.w500,
              shadows: [
                Shadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 12),
              ],
            ),
          ),
          Text(
            '$hh:$mm',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.96),
              fontSize: 74,
              fontWeight: FontWeight.w700,
              letterSpacing: -2,
              height: 1.04,
              shadows: [
                Shadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeScreenOverlay extends StatelessWidget {
  const _HomeScreenOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 120, 28, 180),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 12,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 22,
          crossAxisSpacing: 22,
        ),
        itemBuilder: (_, index) {
          return GlassContainer(
            borderRadius: 16,
            blur: 10,
            color: Colors.white.withValues(alpha: 0.18),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _ApplyOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ApplyOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: VitraTheme.surfaceCard,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: VitraTheme.accentBlue, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: VitraTheme.textSecondary, fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: VitraTheme.textMuted),
      onTap: onTap,
    );
  }
}