import 'dart:io';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';
import '../screens/studio_screen.dart';

/// Multi-layered Apple-inspired Liquid Glass surface with directional specular sheen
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
    this.blur = 20,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = color ?? VitraTheme.surfaceGlass.withValues(alpha: 0.72);
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(Colors.white.withValues(alpha: 0.10), baseColor),
                baseColor,
                Color.alphaBlend(Colors.black.withValues(alpha: 0.18), baseColor),
              ],
            ),
            border: Border.all(
              color: borderColor ?? VitraTheme.borderGlass,
              width: 0.9,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Subtle ambient background glow behind Liquid Glass surfaces
class VitraAmbientBackdrop extends StatelessWidget {
  final Widget child;
  const VitraAmbientBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: VitraTheme.bgDark),
        Positioned(
          top: -120,
          left: -60,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  VitraTheme.accentBlueStrong.withValues(alpha: 0.14),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 90,
          right: -100,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  VitraTheme.accentViolet.withValues(alpha: 0.10),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Tactile press-down micro-animation for commercial polish
class ScaleTap extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const ScaleTap({super.key, required this.child, required this.onTap});

  @override
  State<ScaleTap> createState() => _ScaleTapState();
}

class _ScaleTapState extends State<ScaleTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: widget.child,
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
        fadeInDuration: const Duration(milliseconds: 280),
        placeholder: (context, url) => const ShimmerBox(),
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

class ShimmerBox extends StatefulWidget {
  const ShimmerBox({super.key});

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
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
        final slide = -1.0 + (_controller.value * 3.0);
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(slide - 1.0, -0.3),
              end: Alignment(slide, 0.3),
              colors: const [
                Color(0xFF0E1320),
                Color(0xFF1A2338),
                Color(0xFF0E1320),
              ],
            ),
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
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: VitraTheme.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const Spacer(),
          if (extraAction != null) ...[
            extraAction!,
            const SizedBox(width: 8),
          ],
          ScaleTap(
            onTap: onSearchTap,
            child: GlassContainer(
              borderRadius: 99,
              padding: const EdgeInsets.all(9),
              color: VitraTheme.surfaceCard.withValues(alpha: 0.78),
              child: const Icon(
                Icons.search_rounded,
                size: 18,
                color: VitraTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ScaleTap(
            onTap: onStudioTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                gradient: const LinearGradient(
                  colors: [VitraTheme.accentBlue, VitraTheme.accentViolet],
                ),
                boxShadow: [
                  BoxShadow(
                    color: VitraTheme.accentBlue.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 13.5,
                    color: Color(0xFF060A13),
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Studio',
                    style: TextStyle(
                      color: Color(0xFF060A13),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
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
    return ScaleTap(
      onTap: onTap,
      child: Hero(
        tag: '${heroTagPrefix}_${item.id}',
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: VitraTheme.surfaceCard,
            border: Border.all(color: Colors.white.withValues(alpha: 0.11)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.42),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              VitraCachedImage(
                imageUrl: item.portraitUrl.isNotEmpty
                    ? item.portraitUrl
                    : item.large2xUrl,
                localFilePath: item.localFilePath,
                fit: BoxFit.cover,
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.35, 0.62, 1.0],
                      colors: [
                        Colors.black.withValues(alpha: 0.22),
                        Colors.transparent,
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.88),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: GlassContainer(
                  borderRadius: 99,
                  blur: 10,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                  color: Colors.black.withValues(alpha: 0.42),
                  child: Text(
                    item.resolutionLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
              if (onLikeTap != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: onLikeTap,
                    child: GlassContainer(
                      borderRadius: 99,
                      padding: const EdgeInsets.all(6.5),
                      blur: 12,
                      color: Colors.black.withValues(alpha: 0.42),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, anim) =>
                            ScaleTransition(scale: anim, child: child),
                        child: Icon(
                          isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          key: ValueKey(isLiked),
                          size: 15,
                          color: isLiked ? const Color(0xFFFF5E7E) : Colors.white,
                        ),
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
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.25,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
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

/// Opens the full interactive Vitra Studio (Generator + Wallpaper Editor)
void openVitraStudio(BuildContext context, {WallpaperItem? initialWallpaper}) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => StudioScreen(initialWallpaper: initialWallpaper),
    ),
  );
}

/// Backward-compatible alias so all existing screens open the full Studio directly
void showVitraStudioDialog(BuildContext context) => openVitraStudio(context);