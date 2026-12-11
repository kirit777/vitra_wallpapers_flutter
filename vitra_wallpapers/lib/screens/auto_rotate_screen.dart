import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';
import '../services/app_state_service.dart';
import '../services/pexels_service.dart';
import '../widgets/glass_components.dart';

class AutoRotateScreen extends StatelessWidget {
  const AutoRotateScreen({super.key});

  static const _frequencies = ['15m', '1hr', '6hr', 'Daily'];

  void _showNewRuleSheet(BuildContext context) {
    final nameController = TextEditingController();
    final timeController = TextEditingController(text: 'Mon–Fri • 7:00 PM – 11:00 PM');
    String selectedPack = PexelsService.curatedPacks.first.title;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: GlassContainer(
                borderRadius: 28,
                padding: const EdgeInsets.all(22),
                color: VitraTheme.bgElevated.withValues(alpha: 0.96),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'New Auto-Rotate Rule',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Rule Name (e.g. Night Chill)',
                        labelStyle: const TextStyle(color: VitraTheme.textSecondary),
                        filled: true,
                        fillColor: VitraTheme.surfaceCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: timeController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Days & Time Window',
                        labelStyle: const TextStyle(color: VitraTheme.textSecondary),
                        filled: true,
                        fillColor: VitraTheme.surfaceCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedPack,
                      dropdownColor: VitraTheme.surfaceCard,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Wallpaper Pack',
                        labelStyle: const TextStyle(color: VitraTheme.textSecondary),
                        filled: true,
                        fillColor: VitraTheme.surfaceCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: PexelsService.curatedPacks
                          .map(
                            (p) => DropdownMenuItem(
                              value: p.title,
                              child: Text(p.title),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => selectedPack = v);
                      },
                    ),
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
                        onPressed: () {
                          final name = nameController.text.trim();
                          if (name.isEmpty) return;
                          VitraStateScope.of(context).addRule(
                            AutoRotateRule(
                              id: 'rule_${DateTime.now().millisecondsSinceEpoch}',
                              name: name,
                              scheduleText: timeController.text.trim(),
                              packName: selectedPack,
                              isEnabled: true,
                            ),
                          );
                          Navigator.pop(ctx);
                        },
                        child: const Text(
                          'Save Rule',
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

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);
    final thumbs = appState.allSavedWallpapers.take(4).toList();

    return Scaffold(
      backgroundColor: VitraTheme.bgDark,
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 19,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Auto-Rotate',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VitraTheme.accentBlue,
                    foregroundColor: const Color(0xFF070B14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  onPressed: () => _showNewRuleSheet(context),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text(
                    'New Rule',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Section 1: Interval Rotation
            Row(
              children: [
                const Text(
                  'INTERVAL ROTATION',
                  style: TextStyle(
                    color: VitraTheme.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                Text(
                  appState.intervalRotationEnabled ? 'ACTIVE' : 'PAUSED',
                  style: TextStyle(
                    color: appState.intervalRotationEnabled
                        ? VitraTheme.accentBlue
                        : VitraTheme.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            GlassContainer(
              borderRadius: 22,
              padding: const EdgeInsets.all(16),
              color: VitraTheme.surfaceCard.withValues(alpha: 0.9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'All Favorites Mix',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Auto-cycles your liked & saved wallpapers',
                              style: TextStyle(
                                color: VitraTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: appState.intervalRotationEnabled,
                        onChanged: appState.setIntervalRotation,
                      ),
                    ],
                  ),
                  if (thumbs.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: thumbs.map((w) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 44,
                              height: 58,
                              // Small thumbnails use photo['src']['medium']
                              child: VitraCachedImage(
                                imageUrl: w.mediumUrl,
                                localFilePath: w.localFilePath,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 14),
                  const Text(
                    'Change wallpaper every',
                    style: TextStyle(
                      color: VitraTheme.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: _frequencies.map((freq) {
                      final active = freq == appState.intervalFrequency;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => appState.setIntervalFrequency(freq),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? VitraTheme.accentBlue
                                  : VitraTheme.bgElevated,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: active
                                    ? VitraTheme.accentBlue
                                    : VitraTheme.borderSubtle,
                              ),
                            ),
                            child: Text(
                              freq,
                              style: TextStyle(
                                color: active
                                    ? const Color(0xFF070B14)
                                    : VitraTheme.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section 2: Day & Time Rules
            Row(
              children: [
                const Text(
                  'DAY & TIME RULES',
                  style: TextStyle(
                    color: VitraTheme.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                Text(
                  '${appState.rotateRules.length} Schedules',
                  style: const TextStyle(
                    color: VitraTheme.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...appState.rotateRules.map((rule) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Dismissible(
                  key: ValueKey(rule.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  ),
                  onDismissed: (_) => appState.deleteRule(rule.id),
                  child: GlassContainer(
                    borderRadius: 20,
                    padding: const EdgeInsets.all(15),
                    color: VitraTheme.surfaceCard.withValues(alpha: 0.9),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    rule.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (rule.isActiveNow && rule.isEnabled) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: VitraTheme.accentBlue
                                            .withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: const Text(
                                        'Active',
                                        style: TextStyle(
                                          color: VitraTheme.accentBlue,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                rule.scheduleText,
                                style: const TextStyle(
                                  color: VitraTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Pack: ${rule.packName}',
                                style: const TextStyle(
                                  color: VitraTheme.textMuted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: rule.isEnabled,
                          onChanged: (v) => appState.toggleRule(rule.id, v),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}