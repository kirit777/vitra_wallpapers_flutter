import 'dart:io';
import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';
import '../services/app_state_service.dart';
import '../services/local_image_service.dart';
import '../services/wallpaper_setter_service.dart';
import '../widgets/glass_components.dart';
import 'auto_rotate_screen.dart';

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
  bool _isApplying = false;
  String _applyStatus = '';
  File? _localPreparedFile;

  Color _parseHex(String hex) {
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      return Color(int.parse('FF$clean', radix: 16));
    }
    return VitraTheme.accentBlue;
  }

  /// Bottom sheet allowing the user to add/remove this wallpaper to/from any Auto-Rotate rule
  void _showAddToRuleSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final appState = VitraStateScope.of(context);
            final rules = appState.rotateRules;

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
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Add to Auto-Rotate Rule',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Select one or more rules to include this wallpaper',
                                style: TextStyle(
                                  color: VitraTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              this.context,
                              MaterialPageRoute(
                                builder: (_) => const AutoRotateScreen(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.tune_rounded,
                            color: VitraTheme.accentBlue,
                          ),
                          tooltip: 'Manage Priority',
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (rules.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          'No rules yet. Create your first rule below!',
                          style: TextStyle(
                            color: VitraTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 280),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: rules.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final rule = rules[idx];
                            final included = appState.isWallpaperInRule(
                              rule.id,
                              widget.wallpaper.id,
                            );
                            return GestureDetector(
                              onTap: () async {
                                if (included) {
                                  await appState.removeWallpaperFromRule(
                                    rule.id,
                                    widget.wallpaper.id,
                                  );
                                } else {
                                  await appState.addWallpaperToRule(
                                    rule.id,
                                    widget.wallpaper,
                                  );
                                }
                                setModalState(() {});
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: included
                                      ? VitraTheme.accentBlue
                                          .withValues(alpha: 0.16)
                                      : VitraTheme.surfaceCard,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: included
                                        ? VitraTheme.accentBlue
                                        : VitraTheme.borderSubtle,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                      child: Text(
                                        '#${idx + 1}',
                                        style: const TextStyle(
                                          color: VitraTheme.accentBlue,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            rule.name,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            '${rule.scheduleText} • ${rule.wallpapers.length} img',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: VitraTheme.textSecondary,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      included
                                          ? Icons.check_circle_rounded
                                          : Icons.add_circle_outline_rounded,
                                      color: included
                                          ? VitraTheme.accentBlue
                                          : VitraTheme.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: VitraTheme.accentBlue,
                          foregroundColor: const Color(0xFF060A13),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        onPressed: () async {
                          Navigator.pop(ctx);
                          final created = await showRuleEditorSheet(
                            this.context,
                            prefilledWallpaper: widget.wallpaper,
                          );
                          if (created != null && mounted) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Created "${created.name}" with this wallpaper!',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text(
                          'New Rule With This Image',
                          style: TextStyle(fontWeight: FontWeight.w800),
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
          padding: const EdgeInsets.all(22),
          color: VitraTheme.bgElevated.withValues(alpha: 0.96),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Set Wallpaper',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Downloads crisp 4K image & applies directly via Android WallpaperManager.',
                style: TextStyle(color: VitraTheme.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 16),
              _ApplyOptionTile(
                icon: Icons.lock_outline_rounded,
                title: 'Lock Screen',
                subtitle: appState.lockScreenDepthEffect
                    ? 'Fits 9:19.5 Lock Screen with Depth framing'
                    : 'Standard Lock Screen framing',
                onTap: () => _applyWallpaperNow(ctx, WallpaperTarget.lock),
              ),
              _ApplyOptionTile(
                icon: Icons.home_outlined,
                title: 'Home Screen',
                subtitle: 'Applies directly to your launcher background',
                onTap: () => _applyWallpaperNow(ctx, WallpaperTarget.home),
              ),
              _ApplyOptionTile(
                icon: Icons.smartphone_rounded,
                title: 'Both Screens',
                subtitle: 'Sets Home & Lock Screen simultaneously',
                onTap: () => _applyWallpaperNow(ctx, WallpaperTarget.both),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _applyWallpaperNow(
    BuildContext sheetContext,
    WallpaperTarget target,
  ) async {
    Navigator.pop(sheetContext);
    final appState = VitraStateScope.of(context);

    setState(() {
      _isApplying = true;
      _applyStatus = 'Downloading high-res wallpaper...';
    });

    final file = _localPreparedFile ??
        await LocalImageService.downloadAndCropWallpaper(
          imageUrl: widget.wallpaper.large2xUrl,
          localSourcePath: widget.wallpaper.localFilePath,
          filePrefix: widget.wallpaper.id,
          preset: CropAspectPreset.phoneTall,
          targetWidth: 1440,
          applyDarkDimming: appState.autoDarkDimming,
        );

    if (!mounted) return;

    if (file == null) {
      setState(() => _isApplying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Failed to download wallpaper image. Check internet connection.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _localPreparedFile = file;
    await appState.addDownloaded(
      widget.wallpaper.copyWith(localFilePath: file.path),
    );

    if (!mounted) return;
    setState(() => _applyStatus = 'Applying to ${target.label}...');

    final result = await WallpaperSetterService.applyFromFile(
      file: file,
      target: target,
    );

    if (!mounted) return;
    setState(() => _isApplying = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.success
            ? const Color(0xFF16A34A)
            : VitraTheme.surfaceCard,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);
    final liked = appState.isLiked(widget.wallpaper.id);
    final assignedRulesCount =
        appState.countRulesContainingWallpaper(widget.wallpaper.id);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => setState(() => _hideChrome = !_hideChrome),
            child: InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.0,
              child: Hero(
                tag: widget.heroTag,
                child: _localPreparedFile != null
                    ? Image.file(
                        _localPreparedFile!,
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
              child: Container(color: Colors.black.withValues(alpha: 0.24)),
            ),

          IgnorePointer(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 220),
              opacity: _hideChrome ? 0.0 : 1.0,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _isLockMode
                    ? const _LockScreenOverlay(key: ValueKey('lock'))
                    : const _HomeScreenOverlay(key: ValueKey('home')),
              ),
            ),
          ),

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
                          ScaleTap(
                            onTap: () => Navigator.pop(context),
                            child: GlassContainer(
                              borderRadius: 99,
                              padding: const EdgeInsets.all(10),
                              color: Colors.black.withValues(alpha: 0.48),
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
                            color: Colors.black.withValues(alpha: 0.55),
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
                          ScaleTap(
                            onTap: () => openVitraStudio(
                              context,
                              initialWallpaper: widget.wallpaper,
                            ),
                            child: GlassContainer(
                              borderRadius: 99,
                              padding: const EdgeInsets.all(10),
                              color: Colors.black.withValues(alpha: 0.48),
                              child: const Icon(
                                Icons.auto_fix_high_rounded,
                                size: 18,
                                color: VitraTheme.accentBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),

                      GlassContainer(
                        borderRadius: 28,
                        padding: const EdgeInsets.all(18),
                        blur: 26,
                        color: const Color(0xFF0A0E19).withValues(alpha: 0.88),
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
                                          fontSize: 17.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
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
                                const SizedBox(width: 8),
                                Row(
                                  children: widget.wallpaper.colors
                                      .take(3)
                                      .map(
                                        (hex) => Container(
                                          width: 13,
                                          height: 13,
                                          margin: const EdgeInsets.only(right: 4),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: _parseHex(hex),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.35),
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                                const SizedBox(width: 6),
                                ScaleTap(
                                  onTap: () =>
                                      appState.toggleLike(widget.wallpaper),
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
                                          ? const Color(0xFFFF5E7E)
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                // Add to Auto-Rotate Rule Button
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: BorderSide(
                                        color: assignedRulesCount > 0
                                            ? VitraTheme.accentBlue
                                            : VitraTheme.borderGlass,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 13,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                    onPressed: _showAddToRuleSheet,
                                    icon: Icon(
                                      assignedRulesCount > 0
                                          ? Icons.playlist_add_check_rounded
                                          : Icons.playlist_add_rounded,
                                      size: 18,
                                      color: VitraTheme.accentBlue,
                                    ),
                                    label: Text(
                                      assignedRulesCount > 0
                                          ? 'In $assignedRulesCount Rule${assignedRulesCount == 1 ? '' : 's'}'
                                          : 'Add to Rule',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: VitraTheme.accentBlue,
                                      foregroundColor: const Color(0xFF060A13),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 13.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                    onPressed: _isApplying
                                        ? null
                                        : _showSetWallpaperSheet,
                                    child: const Text(
                                      'Set Wallpaper',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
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

          if (_isApplying)
            Container(
              color: Colors.black.withValues(alpha: 0.65),
              alignment: Alignment.center,
              child: GlassContainer(
                borderRadius: 24,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 22,
                ),
                color: VitraTheme.bgElevated.withValues(alpha: 0.94),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(
                      color: VitraTheme.accentBlue,
                      strokeWidth: 2.6,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _applyStatus,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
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
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6.5),
        decoration: BoxDecoration(
          color: active ? VitraTheme.accentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF060A13) : Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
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
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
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
    final dateStr =
        '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';

    return Padding(
      padding: const EdgeInsets.only(top: 112),
      child: Column(
        children: [
          const Icon(Icons.lock_rounded, color: Colors.white70, size: 16),
          const SizedBox(height: 8),
          Text(
            dateStr,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 16,
              fontWeight: FontWeight.w600,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 14,
                ),
              ],
            ),
          ),
          Text(
            '$hh:$mm',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.96),
              fontSize: 82,
              fontWeight: FontWeight.w700,
              letterSpacing: -3,
              height: 1.0,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 20,
                ),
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

  static const _icons = [
    Icons.photo_camera_rounded,
    Icons.photo_library_rounded,
    Icons.music_note_rounded,
    Icons.chat_bubble_rounded,
    Icons.map_rounded,
    Icons.wb_sunny_rounded,
    Icons.calendar_month_rounded,
    Icons.mail_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 126, 26, 190),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _icons.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 22,
          crossAxisSpacing: 20,
        ),
        itemBuilder: (_, index) {
          return GlassContainer(
            borderRadius: 17,
            blur: 14,
            color: Colors.white.withValues(alpha: 0.22),
            child: Icon(_icons[index], color: Colors.white, size: 24),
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
          border: Border.all(color: VitraTheme.borderSubtle),
        ),
        child: Icon(icon, color: VitraTheme.accentBlue, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: VitraTheme.textSecondary, fontSize: 12),
      ),
      trailing:
          const Icon(Icons.chevron_right_rounded, color: VitraTheme.textMuted),
      onTap: onTap,
    );
  }
}