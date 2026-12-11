import 'dart:io';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blur;
  final Color? color;
  final Color? borderColor;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 22,
    this.padding,
    this.blur = 18,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: color ?? VitraTheme.surfaceGlass.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor ?? VitraTheme.borderGlass,
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class VitraCachedImage extends StatelessWidget {
  final String imageUrl;
  final String? localFilePath;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const VitraCachedImage({
    super.key,
    required this.imageUrl,
    this.localFilePath,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (localFilePath != null && File(localFilePath!).existsSync()) {
      content = Image.file(
        File(localFilePath!),
        fit: fit,
        width: double.infinity,
        height: double.infinity,
      );
    } else {
      content = CachedNetworkImage(
        imageUrl: imageUrl,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        fadeInDuration: const Duration(milliseconds: 260),
        placeholder: (context, url) => const _PulsePlaceholder(),
        errorWidget: (context, url, error) => Container(
          color: VitraTheme.surfaceCard,
          alignment: Alignment.center,
          child: const Icon(
            Icons.broken_image_rounded,
            color: VitraTheme.textMuted,
            size: 28,
          ),
        ),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }
}

class _PulsePlaceholder extends StatefulWidget {
  const _PulsePlaceholder();

  @override
  State<_PulsePlaceholder> createState() => _PulsePlaceholderState();
}

class _PulsePlaceholderState extends State<_PulsePlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Container(
          color: Color.lerp(
            const Color(0xFF111624),
            const Color(0xFF1A2236),
            _controller.value,
          ),
        );
      },
    );
  }
}

class VitraTopHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSearchTap;
  final VoidCallback onStudioTap;
  final Widget? extraAction;

  const VitraTopHeader({
    super.key,
    required this.title,
    required this.onSearchTap,
    required this.onStudioTap,
    this.extraAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: VitraTheme.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),
          const Spacer(),
          if (extraAction != null) ...[
            extraAction!,
            const SizedBox(width: 8),
          ],
          _CircleGlassIconButton(
            icon: Icons.search_rounded,
            onTap: onSearchTap,
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onStudioTap,
            child: GlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              color: VitraTheme.surfaceCard.withValues(alpha: 0.88),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 13,
                    color: VitraTheme.accentBlue,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Studio',
                    style: TextStyle(
                      color: VitraTheme.textPrimary,
                      fontSize: 12,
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

class _CircleGlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleGlassIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        borderRadius: 99,
        padding: const EdgeInsets.all(8),
        color: VitraTheme.surfaceCard.withValues(alpha: 0.85),
        child: Icon(icon, size: 18, color: VitraTheme.textPrimary),
      ),
    );
  }
}

class WallpaperGridCard extends StatelessWidget {
  final WallpaperItem item;
  final VoidCallback onTap;
  final bool isLiked;
  final VoidCallback? onLikeTap;
  final String heroTagPrefix;

  const WallpaperGridCard({
    super.key,
    required this.item,
    required this.onTap,
    this.isLiked = false,
    this.onLikeTap,
    this.heroTagPrefix = 'grid',
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Hero(
        tag: '${heroTagPrefix}_${item.id}',
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: VitraTheme.surfaceCard,
            border: Border.all(color: VitraTheme.borderSubtle),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              VitraCachedImage(
                imageUrl: item.large2xUrl,
                localFilePath: item.localFilePath,
                fit: BoxFit.cover,
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.45, 1.0],
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.82),
                      ],
                    ),
                  ),
                ),
              ),
              if (onLikeTap != null)
                Positioned(
                  top: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: onLikeTap,
                    child: GlassContainer(
                      borderRadius: 99,
                      padding: const EdgeInsets.all(6),
                      blur: 10,
                      color: Colors.black.withValues(alpha: 0.42),
                      child: Icon(
                        isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        size: 16,
                        color: isLiked ? const Color(0xFFFF6B81) : Colors.white,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Material(
                  color: Colors.transparent,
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
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.category} • ${item.resolutionLabel}',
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showVitraStudioDialog(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(16),
      child: GlassContainer(
        borderRadius: 28,
        padding: const EdgeInsets.all(24),
        color: VitraTheme.bgElevated.withValues(alpha: 0.96),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: VitraTheme.accentBlue.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: VitraTheme.accentBlue,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vitra Studio',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: VitraTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'Spatial 4K • Live Depth • Unlimited Schedules',
                        style: TextStyle(fontSize: 12, color: VitraTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const _StudioFeatureRow(text: 'Uncompressed 4K & OLED Dark editions'),
            const _StudioFeatureRow(text: 'Unlimited Day & Time Auto-Rotate rules'),
            const _StudioFeatureRow(text: 'Offline local cropping & dark dimming exports'),
            const SizedBox(height: 20),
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
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Vitra Studio preview unlocked for this session.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: const Text(
                  'Activate Studio Preview',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _StudioFeatureRow extends StatelessWidget {
  final String text;
  const _StudioFeatureRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, size: 18, color: VitraTheme.accentBlue),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: VitraTheme.textPrimary, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}