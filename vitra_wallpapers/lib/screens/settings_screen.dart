import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../services/app_state_service.dart';
import '../services/local_image_service.dart';
import '../services/pexels_service.dart';
import '../widgets/glass_components.dart';
import 'auto_rotate_screen.dart';
import 'search_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _cacheSizeMB = 0.0;
  bool _clearingCache = false;

  @override
  void initState() {
    super.initState();
    _refreshCacheSize();
  }

  Future<void> _refreshCacheSize() async {
    final size = await LocalImageService.calculateCacheSizeMB();
    if (!mounted) return;
    setState(() => _cacheSizeMB = size);
  }

  Future<void> _clearCache() async {
    setState(() => _clearingCache = true);
    PexelsService.clearMemoryCache();
    await LocalImageService.clearAllCache();
    await _refreshCacheSize();
    if (!mounted) return;
    setState(() => _clearingCache = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Image preview cache cleared.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showApiKeyDialog() {
    final appState = VitraStateScope.of(context);
    final controller = TextEditingController(text: appState.pexelsApiKey);
    String? errorMsg;
    bool checking = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: VitraTheme.bgElevated,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text(
            'Pexels API Key',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Stored locally in SharedPreferences (`pexels_api_key`). Leave blank to restore the built-in Pexels key.',
                style: TextStyle(color: VitraTheme.textSecondary, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                style: const TextStyle(color: Colors.white, fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: 'Paste Pexels API key...',
                  hintStyle: const TextStyle(color: VitraTheme.textMuted),
                  filled: true,
                  fillColor: VitraTheme.surfaceCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (errorMsg != null) ...[
                const SizedBox(height: 8),
                Text(
                  errorMsg!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: checking ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: VitraTheme.accentBlue,
                foregroundColor: const Color(0xFF060A13),
              ),
              onPressed: checking
                  ? null
                  : () async {
                      final key = controller.text.trim();
                      if (key.isEmpty) {
                        await appState.updatePexelsApiKey('');
                        if (ctx.mounted) Navigator.pop(ctx);
                        return;
                      }
                      setDialogState(() {
                        checking = true;
                        errorMsg = null;
                      });
                      final err = await PexelsService.verifyApiKey(key);
                      if (err != null) {
                        setDialogState(() {
                          checking = false;
                          errorMsg = err;
                        });
                        return;
                      }
                      await appState.updatePexelsApiKey(key);
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(
                            content: Text('Pexels API key verified & saved.'),
                            backgroundColor: Color(0xFF16A34A),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
              child: checking
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF060A13),
                      ),
                    )
                  : const Text('Verify & Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showQualityPicker() {
    final appState = VitraStateScope.of(context);
    const options = ['Original 4K', 'High Res (Large2x)', 'Data Saver (Medium)'];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: GlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(16),
          color: VitraTheme.bgElevated.withValues(alpha: 0.96),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: options.map((opt) {
              final selected = opt == appState.downloadQuality;
              return ListTile(
                title: Text(opt, style: const TextStyle(color: Colors.white)),
                trailing: selected
                    ? const Icon(Icons.check_rounded, color: VitraTheme.accentBlue)
                    : null,
                onTap: () {
                  appState.setDownloadQuality(opt);
                  Navigator.pop(ctx);
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);

    return VitraAmbientBackdrop(
      child: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 116),
          children: [
            VitraTopHeader(
              title: 'Settings',
              onSearchTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              ),
              onStudioTap: () => openVitraStudio(context),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: ScaleTap(
                onTap: () => openVitraStudio(context),
                child: GlassContainer(
                  borderRadius: 24,
                  padding: const EdgeInsets.all(20),
                  color: VitraTheme.surfaceCard.withValues(alpha: 0.9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Vitra Studio',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Generate custom 4K walls, add blur, filters & OLED dimming',
                                  style: TextStyle(
                                    color: VitraTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: VitraTheme.accentBlue,
                            size: 24,
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: VitraTheme.accentBlue,
                          foregroundColor: const Color(0xFF060A13),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        onPressed: () => openVitraStudio(context),
                        icon: const Icon(Icons.brush_rounded, size: 15),
                        label: const Text(
                          'Open Wallpaper Studio',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const _SettingsSectionLabel('DISPLAY & PEXELS API'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: GlassContainer(
                borderRadius: 22,
                color: VitraTheme.surfaceCard.withValues(alpha: 0.88),
                child: Column(
                  children: [
                    _SettingsNavTile(
                      title: 'Pexels Live API',
                      subtitle: 'Connected • Portrait 4K Search Active',
                      onTap: _showApiKeyDialog,
                    ),
                    const Divider(height: 1, color: VitraTheme.borderSubtle),
                    _SettingsSwitchTile(
                      title: 'Bold Wallpapers Mode',
                      subtitle: 'Enable Sensual, Glamour & Intimate vibe feeds',
                      value: appState.boldModeEnabled,
                      onChanged: appState.setBoldMode,
                    ),
                    const Divider(height: 1, color: VitraTheme.borderSubtle),
                    _SettingsSwitchTile(
                      title: 'Lock Screen Depth Effect',
                      subtitle: 'Optimize framing behind Lock Screen clock',
                      value: appState.lockScreenDepthEffect,
                      onChanged: appState.setDepthEffect,
                    ),
                    const Divider(height: 1, color: VitraTheme.borderSubtle),
                    _SettingsNavTile(
                      title: 'Auto-Rotate & Schedules',
                      subtitle: '${appState.activeRulesCount} active rules',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AutoRotateScreen(),
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: VitraTheme.borderSubtle),
                    _SettingsNavTile(
                      title: 'Download Quality',
                      subtitle: appState.downloadQuality,
                      onTap: _showQualityPicker,
                    ),
                    const Divider(height: 1, color: VitraTheme.borderSubtle),
                    _SettingsSwitchTile(
                      title: 'Auto-Dark Dimming',
                      subtitle: 'Subtly dim bright wallpapers for OLED screens',
                      value: appState.autoDarkDimming,
                      onChanged: appState.setAutoDarkDimming,
                    ),
                  ],
                ),
              ),
            ),

            const _SettingsSectionLabel('STORAGE'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: GlassContainer(
                borderRadius: 20,
                color: VitraTheme.surfaceCard.withValues(alpha: 0.88),
                child: ListTile(
                  title: const Text(
                    'Clear Preview Cache',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Removes cached Pexels images & Studio temp exports',
                    style: TextStyle(
                      color: VitraTheme.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                  trailing: _clearingCache
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: VitraTheme.accentBlue,
                          ),
                        )
                      : Text(
                          '${_cacheSizeMB.toStringAsFixed(1)} MB',
                          style: const TextStyle(
                            color: VitraTheme.accentBlue,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                  onTap: _clearingCache ? null : _clearCache,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSectionLabel extends StatelessWidget {
  final String text;
  const _SettingsSectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
      child: Text(
        text,
        style: const TextStyle(
          color: VitraTheme.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: VitraTheme.textSecondary, fontSize: 11.5),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _SettingsNavTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsNavTile({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: VitraTheme.textSecondary, fontSize: 11.5),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: VitraTheme.textSecondary,
      ),
      onTap: onTap,
    );
  }
}