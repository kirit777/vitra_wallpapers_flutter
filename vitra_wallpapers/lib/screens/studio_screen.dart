import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';
import '../services/app_state_service.dart';
import '../services/local_image_service.dart';
import '../services/wallpaper_setter_service.dart';
import '../widgets/glass_components.dart';

class StudioScreen extends StatefulWidget {
  final WallpaperItem? initialWallpaper;

  const StudioScreen({super.key, this.initialWallpaper});

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen> {
  final GlobalKey _canvasKey = GlobalKey();
  late int _modeIndex; // 0 = Create, 1 = Edit

  // Creator state
  int _styleIndex = 0; // 0: Aurora, 1: Neon Waves, 2: OLED Orbs, 3: Cyber Grid
  int _paletteIndex = 0;
  int _seed = 42;
  double _glowIntensity = 0.85;
  bool _showClockPreview = true;

  // Editor state
  WallpaperItem? _editingWallpaper;
  double _brightness = 1.0;
  double _contrast = 1.0;
  double _saturation = 1.0;
  int _blurRadius = 0;
  bool _oledDim = false;
  CropAspectPreset _cropPreset = CropAspectPreset.phoneTall;

  bool _isBusy = false;
  String _busyText = '';

  static const _styles = ['Aurora Mesh', 'Neon Waves', 'OLED Orbs', 'Cyber Grid'];

  static const _palettes = <List<Color>>[
    [Color(0xFF060913), Color(0xFF3B82F6), Color(0xFF8B5CF6), Color(0xFF06B6D4)],
    [Color(0xFF0A0510), Color(0xFFEC4899), Color(0xFFF97316), Color(0xFF6366F1)],
    [Color(0xFF030D0C), Color(0xFF10B981), Color(0xFF06B6D4), Color(0xFF3B82F6)],
    [Color(0xFF090605), Color(0xFFF59E0B), Color(0xFFEF4444), Color(0xFF7C3AED)],
    [Color(0xFF000000), Color(0xFF1E293B), Color(0xFF60A5FA), Color(0xFF0F172A)],
  ];

  @override
  void initState() {
    super.initState();
    _editingWallpaper = widget.initialWallpaper;
    _modeIndex = widget.initialWallpaper != null ? 1 : 0;
  }

  Future<File?> _exportCurrentCreationOrEdit() async {
    if (_modeIndex == 0) {
      // Capture high-res PNG from the procedural Studio canvas
      final boundary =
          _canvasKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;

      final image = await boundary.toImage(pixelRatio: 3.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      return LocalImageService.saveBytesToTemp(
        byteData.buffer.asUint8List(),
        filePrefix: 'studio_${_styles[_styleIndex].toLowerCase()}_$_seed',
        extension: 'png',
      );
    } else {
      final target = _editingWallpaper;
      if (target == null) return null;

      return LocalImageService.downloadAndCropWallpaper(
        imageUrl: target.large2xUrl,
        localSourcePath: target.localFilePath,
        filePrefix: 'studio_edit_${target.id}',
        preset: _cropPreset,
        targetWidth: 1440,
        applyDarkDimming: _oledDim,
        brightness: _brightness,
        contrast: _contrast,
        saturation: _saturation,
        blurRadius: _blurRadius,
      );
    }
  }

  Future<void> _saveOnly() async {
    final appState = VitraStateScope.of(context);
    setState(() {
      _isBusy = true;
      _busyText = 'Rendering high-res wallpaper...';
    });

    final file = await _exportCurrentCreationOrEdit();
    if (!mounted) return;

    if (file != null) {
      final savedItem = WallpaperItem(
        id: 'studio_${DateTime.now().millisecondsSinceEpoch}',
        title: _modeIndex == 0
            ? 'Studio ${_styles[_styleIndex]}'
            : '${_editingWallpaper!.title} (Edited)',
        category: 'Vitra Studio',
        photographer: 'Created by You',
        large2xUrl: _editingWallpaper?.large2xUrl ?? '',
        portraitUrl: _editingWallpaper?.portraitUrl ?? '',
        mediumUrl: _editingWallpaper?.mediumUrl ?? '',
        localFilePath: file.path,
        resolutionLabel: 'Studio HD',
        source: 'Studio',
      );
      await appState.addDownloaded(savedItem);
    }

    if (!mounted) return;
    setState(() => _isBusy = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          file != null
              ? 'Saved to Saved → Downloaded!'
              : 'Could not render wallpaper. Select an image first.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _setDirectlyAsWallpaper(WallpaperTarget target) async {
    final appState = VitraStateScope.of(context);
    setState(() {
      _isBusy = true;
      _busyText = 'Rendering & applying to ${target.label}...';
    });

    final file = await _exportCurrentCreationOrEdit();
    if (!mounted) return;

    if (file == null) {
      setState(() => _isBusy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not export image. Please pick a wallpaper first.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await appState.addDownloaded(
      WallpaperItem(
        id: 'studio_${DateTime.now().millisecondsSinceEpoch}',
        title: _modeIndex == 0
            ? 'Studio ${_styles[_styleIndex]}'
            : '${_editingWallpaper!.title} (Edited)',
        category: 'Vitra Studio',
        photographer: 'Created by You',
        large2xUrl: _editingWallpaper?.large2xUrl ?? '',
        portraitUrl: _editingWallpaper?.portraitUrl ?? '',
        mediumUrl: _editingWallpaper?.mediumUrl ?? '',
        localFilePath: file.path,
        resolutionLabel: 'Studio HD',
        source: 'Studio',
      ),
    );

    final res = await WallpaperSetterService.applyFromFile(
      file: file,
      target: target,
    );

    if (!mounted) return;
    setState(() => _isBusy = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res.message),
        backgroundColor:
            res.success ? const Color(0xFF16A34A) : VitraTheme.surfaceCard,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showApplyPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: GlassContainer(
          borderRadius: 26,
          padding: const EdgeInsets.all(18),
          color: VitraTheme.bgElevated.withValues(alpha: 0.96),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.lock_outline_rounded, color: VitraTheme.accentBlue),
                title: const Text('Apply to Lock Screen'),
                onTap: () {
                  Navigator.pop(ctx);
                  _setDirectlyAsWallpaper(WallpaperTarget.lock);
                },
              ),
              ListTile(
                leading: const Icon(Icons.home_outlined, color: VitraTheme.accentBlue),
                title: const Text('Apply to Home Screen'),
                onTap: () {
                  Navigator.pop(ctx);
                  _setDirectlyAsWallpaper(WallpaperTarget.home);
                },
              ),
              ListTile(
                leading: const Icon(Icons.smartphone_rounded, color: VitraTheme.accentBlue),
                title: const Text('Apply to Both Screens'),
                onTap: () {
                  Navigator.pop(ctx);
                  _setDirectlyAsWallpaper(WallpaperTarget.both);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);
    _editingWallpaper ??= appState.allSavedWallpapers.isNotEmpty
        ? appState.allSavedWallpapers.first
        : null;

    return Scaffold(
      backgroundColor: VitraTheme.bgDark,
      body: VitraAmbientBackdrop(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // Top Studio Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                    child: Row(
                      children: [
                        ScaleTap(
                          onTap: () => Navigator.pop(context),
                          child: GlassContainer(
                            borderRadius: 99,
                            padding: const EdgeInsets.all(9),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Vitra Studio',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            Text(
                              'Generate & Edit Custom Wallpapers',
                              style: TextStyle(
                                color: VitraTheme.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        ScaleTap(
                          onTap: () =>
                              setState(() => _showClockPreview = !_showClockPreview),
                          child: GlassContainer(
                            borderRadius: 99,
                            padding: const EdgeInsets.all(9),
                            color: _showClockPreview
                                ? VitraTheme.accentBlue.withValues(alpha: 0.22)
                                : VitraTheme.surfaceCard,
                            child: Icon(
                              Icons.access_time_rounded,
                              size: 17,
                              color: _showClockPreview
                                  ? VitraTheme.accentBlue
                                  : Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Mode Switcher: Create vs Edit
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: GlassContainer(
                      borderRadius: 99,
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          Expanded(
                            child: _StudioTabButton(
                              label: 'Create Wallpaper',
                              icon: Icons.auto_awesome_rounded,
                              active: _modeIndex == 0,
                              onTap: () => setState(() => _modeIndex = 0),
                            ),
                          ),
                          Expanded(
                            child: _StudioTabButton(
                              label: 'Edit & Filter',
                              icon: Icons.tune_rounded,
                              active: _modeIndex == 1,
                              onTap: () => setState(() => _modeIndex = 1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Live Phone Canvas Preview
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 9 / 19.2,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.22),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.65),
                                blurRadius: 28,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (_modeIndex == 0)
                                RepaintBoundary(
                                  key: _canvasKey,
                                  child: CustomPaint(
                                    painter: _ProceduralWallpaperPainter(
                                      styleIndex: _styleIndex,
                                      palette: _palettes[_paletteIndex],
                                      seed: _seed,
                                      glow: _glowIntensity,
                                    ),
                                  ),
                                )
                              else
                                _buildEditorPreview(),

                              if (_showClockPreview)
                                IgnorePointer(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 34),
                                    child: Column(
                                      children: [
                                        Text(
                                          'Saturday, Dec 12',
                                          style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.88),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          '09:41',
                                          style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.95),
                                            fontSize: 38,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -1.5,
                                            height: 1.05,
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
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Controls Panel
                  Expanded(
                    flex: 5,
                    child: GlassContainer(
                      borderRadius: 28,
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                      color: VitraTheme.bgElevated.withValues(alpha: 0.92),
                      child: Column(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: _modeIndex == 0
                                  ? _buildCreatorControls()
                                  : _buildEditorControls(appState),
                            ),
                          ),
                          const SizedBox(height: 12),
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
                                      vertical: 13,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                  onPressed: _isBusy ? null : _saveOnly,
                                  icon: const Icon(
                                    Icons.download_rounded,
                                    size: 16,
                                  ),
                                  label: const Text(
                                    'Save',
                                    style: TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton.icon(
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
                                  onPressed: _isBusy ? null : _showApplyPicker,
                                  icon: const Icon(
                                    Icons.wallpaper_rounded,
                                    size: 17,
                                  ),
                                  label: const Text(
                                    'Set Wallpaper',
                                    style: TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (_isBusy)
                Container(
                  color: Colors.black.withValues(alpha: 0.65),
                  alignment: Alignment.center,
                  child: GlassContainer(
                    borderRadius: 24,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 22,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: VitraTheme.accentBlue,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _busyText,
                          style: const TextStyle(
                            color: Colors.white,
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
    );
  }

  Widget _buildEditorPreview() {
    final target = _editingWallpaper;
    if (target == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Like a wallpaper first or open Edit in Studio from any preview.',
            textAlign: TextAlign.center,
            style: TextStyle(color: VitraTheme.textSecondary, fontSize: 12),
          ),
        ),
      );
    }

    Widget imgWidget = VitraCachedImage(
      imageUrl: target.large2xUrl,
      localFilePath: target.localFilePath,
      fit: BoxFit.cover,
    );

    if (_blurRadius > 0) {
      imgWidget = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(
          sigmaX: _blurRadius.toDouble(),
          sigmaY: _blurRadius.toDouble(),
        ),
        child: imgWidget,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        ColorFiltered(
          colorFilter: ColorFilter.matrix(_buildColorMatrix()),
          child: imgWidget,
        ),
        if (_oledDim)
          Container(color: Colors.black.withValues(alpha: 0.25)),
      ],
    );
  }

  List<double> _buildColorMatrix() {
    final b = (_brightness - 1.0) * 120.0;
    final c = _contrast;
    final t = (1.0 - c) * 128.0;
    final s = _saturation;
    final invS = 1.0 - s;
    final r = 0.2126 * invS;
    final g = 0.7152 * invS;
    final bl = 0.0722 * invS;

    return [
      (r + s) * c, g * c, bl * c, 0, t + b,
      r * c, (g + s) * c, bl * c, 0, t + b,
      r * c, g * c, (bl + s) * c, 0, t + b,
      0, 0, 0, 1, 0,
    ];
  }

  Widget _buildCreatorControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'STYLE ENGINE',
              style: TextStyle(
                color: VitraTheme.textMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _seed = math.Random().nextInt(9999)),
              child: const Row(
                children: [
                  Icon(Icons.casino_rounded, size: 15, color: VitraTheme.accentBlue),
                  SizedBox(width: 4),
                  Text(
                    'Randomize',
                    style: TextStyle(
                      color: VitraTheme.accentBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(_styles.length, (i) {
            final active = i == _styleIndex;
            return GestureDetector(
              onTap: () => setState(() => _styleIndex = i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                decoration: BoxDecoration(
                  color: active ? VitraTheme.accentBlue : VitraTheme.surfaceCard,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  _styles[i],
                  style: TextStyle(
                    color: active ? const Color(0xFF060A13) : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        const Text(
          'COLOR PALETTE',
          style: TextStyle(
            color: VitraTheme.textMuted,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(_palettes.length, (i) {
            final p = _palettes[i];
            final active = i == _paletteIndex;
            return GestureDetector(
              onTap: () => setState(() => _paletteIndex = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 42,
                height: 42,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [p[1], p[2]]),
                  border: Border.all(
                    color: active ? Colors.white : Colors.white24,
                    width: active ? 2.5 : 1,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),
        _StudioSlider(
          label: 'Glow Intensity',
          value: _glowIntensity,
          min: 0.3,
          max: 1.4,
          onChanged: (v) => setState(() => _glowIntensity = v),
        ),
      ],
    );
  }

  Widget _buildEditorControls(AppStateService appState) {
    final saved = appState.allSavedWallpapers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (saved.isNotEmpty) ...[
          const Text(
            'SELECT SOURCE',
            style: TextStyle(
              color: VitraTheme.textMuted,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: saved.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final item = saved[idx];
                final active = _editingWallpaper?.id == item.id;
                return GestureDetector(
                  onTap: () => setState(() => _editingWallpaper = item),
                  child: Container(
                    width: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: active ? VitraTheme.accentBlue : Colors.white24,
                        width: active ? 2 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: VitraCachedImage(
                      imageUrl: item.mediumUrl,
                      localFilePath: item.localFilePath,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        Wrap(
          spacing: 8,
          children: CropAspectPreset.values.map((preset) {
            final active = preset == _cropPreset;
            return GestureDetector(
              onTap: () => setState(() => _cropPreset = preset),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: active ? VitraTheme.accentBlue : VitraTheme.surfaceCard,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  preset.label,
                  style: TextStyle(
                    color: active ? const Color(0xFF060A13) : Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        _StudioSlider(
          label: 'Frosted Blur (Home Screen)',
          value: _blurRadius.toDouble(),
          min: 0,
          max: 16,
          onChanged: (v) => setState(() => _blurRadius = v.round()),
        ),
        _StudioSlider(
          label: 'Brightness',
          value: _brightness,
          min: 0.55,
          max: 1.45,
          onChanged: (v) => setState(() => _brightness = v),
        ),
        _StudioSlider(
          label: 'Contrast',
          value: _contrast,
          min: 0.7,
          max: 1.5,
          onChanged: (v) => setState(() => _contrast = v),
        ),
        _StudioSlider(
          label: 'Saturation',
          value: _saturation,
          min: 0.0,
          max: 1.8,
          onChanged: (v) => setState(() => _saturation = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'OLED Dark Dimming',
            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
          ),
          value: _oledDim,
          onChanged: (v) => setState(() => _oledDim = v),
        ),
      ],
    );
  }
}

class _StudioTabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _StudioTabButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: active ? VitraTheme.accentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: active ? const Color(0xFF060A13) : VitraTheme.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? const Color(0xFF060A13) : VitraTheme.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudioSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _StudioSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: VitraTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              value.toStringAsFixed(1),
              style: const TextStyle(
                color: VitraTheme.accentBlue,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            activeTrackColor: VitraTheme.accentBlue,
            inactiveTrackColor: Colors.white12,
            thumbColor: Colors.white,
          ),
          child: Slider(value: value, min: min, max: max, onChanged: onChanged),
        ),
      ],
    );
  }
}

class _ProceduralWallpaperPainter extends CustomPainter {
  final int styleIndex;
  final List<Color> palette;
  final int seed;
  final double glow;

  const _ProceduralWallpaperPainter({
    required this.styleIndex,
    required this.palette,
    required this.seed,
    required this.glow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(seed);
    canvas.drawRect(Offset.zero & size, Paint()..color = palette[0]);

    if (styleIndex == 0) {
      // Aurora Mesh
      for (int i = 0; i < 5; i++) {
        final c = palette[1 + (i % (palette.length - 1))];
        final cx = rng.nextDouble() * size.width;
        final cy = rng.nextDouble() * size.height;
        final radius = size.width * (0.55 + rng.nextDouble() * 0.55);
        final paint = Paint()
          ..shader = RadialGradient(
            colors: [
              c.withValues(alpha: (0.42 * glow).clamp(0.08, 0.85)),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius));
        canvas.drawRect(Offset.zero & size, paint);
      }
    } else if (styleIndex == 1) {
      // Neon Waves
      for (int i = 0; i < 6; i++) {
        final path = Path();
        final yBase = size.height * (0.18 + i * 0.14);
        path.moveTo(0, yBase);
        for (double x = 0; x <= size.width; x += 12) {
          final wave = math.sin((x / size.width) * math.pi * (2 + i % 2) + seed + i) *
              (28 + rng.nextDouble() * 24);
          path.lineTo(x, yBase + wave);
        }
        final c = palette[1 + (i % (palette.length - 1))];
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 22
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18)
            ..color = c.withValues(alpha: (0.45 * glow).clamp(0.1, 0.9)),
        );
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..color = Colors.white.withValues(alpha: 0.72),
        );
      }
    } else if (styleIndex == 2) {
      // OLED Minimal Orbs
      for (int i = 0; i < 4; i++) {
        final cx = size.width * (0.2 + rng.nextDouble() * 0.6);
        final cy = size.height * (0.2 + rng.nextDouble() * 0.6);
        final r = size.width * (0.18 + rng.nextDouble() * 0.24);
        final c = palette[1 + (i % (palette.length - 1))];
        final paint = Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.35),
            colors: [
              Colors.white.withValues(alpha: 0.75),
              c.withValues(alpha: (0.85 * glow).clamp(0.2, 1.0)),
              palette[0],
            ],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
        canvas.drawCircle(Offset(cx, cy), r, paint);
      }
    } else {
      // Cyber Grid
      final gridPaint = Paint()
        ..color = palette[1].withValues(alpha: 0.28)
        ..strokeWidth = 1;
      for (double x = 0; x < size.width; x += 26) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      }
      for (double y = 0; y < size.height; y += 26) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
      final sunCenter = Offset(size.width * 0.5, size.height * 0.42);
      final sunRadius = size.width * 0.34;
      canvas.drawCircle(
        sunCenter,
        sunRadius,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [palette[1], palette[2]],
          ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProceduralWallpaperPainter oldDelegate) =>
      oldDelegate.styleIndex != styleIndex ||
      oldDelegate.palette != palette ||
      oldDelegate.seed != seed ||
      oldDelegate.glow != glow;
}