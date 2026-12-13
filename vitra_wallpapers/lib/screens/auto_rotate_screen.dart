import 'package:flutter/material.dart';
import '../core/theme/vitra_theme.dart';
import '../models/wallpaper_model.dart';
import '../services/app_state_service.dart';
import '../services/auto_rotate_engine.dart';
import '../widgets/glass_components.dart';

class AutoRotateScreen extends StatefulWidget {
  const AutoRotateScreen({super.key});

  @override
  State<AutoRotateScreen> createState() => _AutoRotateScreenState();
}

class _AutoRotateScreenState extends State<AutoRotateScreen> {
  bool _rotatingNow = false;

  static const _fallbackFreqs = ['15m', '1hr', '6hr', 'Daily'];

  Future<void> _runRotateNow() async {
    setState(() => _rotatingNow = true);
    final res = await AutoRotateEngine.instance.evaluateAndRotate(forceNow: true);
    if (!mounted) return;
    setState(() => _rotatingNow = false);

    if (res != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor:
              res.success ? const Color(0xFF16A34A) : VitraTheme.surfaceCard,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = VitraStateScope.of(context);
    final resolution = AutoRotateEngine.resolveActiveRule(appState.rotateRules);
    final winner = resolution.winningRule;
    final savedThumbs = appState.allSavedWallpapers.take(4).toList();

    return Scaffold(
      backgroundColor: VitraTheme.bgDark,
      body: VitraAmbientBackdrop(
        child: SafeArea(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 40),
            children: [
              // Top Bar
              Row(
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
                  const Expanded(
                    child: Text(
                      'Auto-Rotate',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: VitraTheme.accentBlue,
                      foregroundColor: const Color(0xFF060A13),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    onPressed: () => showRuleEditorSheet(context),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text(
                      'New Rule',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Live Status & Instant Apply Card
              GlassContainer(
                borderRadius: 24,
                padding: const EdgeInsets.all(16),
                color: VitraTheme.surfaceCard.withValues(alpha: 0.92),
                borderColor: winner != null
                    ? VitraTheme.successGreen.withValues(alpha: 0.35)
                    : VitraTheme.borderGlass,
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: (winner != null
                                ? VitraTheme.successGreen
                                : VitraTheme.accentBlue)
                            .withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        winner != null
                            ? Icons.play_circle_fill_rounded
                            : Icons.schedule_rounded,
                        color: winner != null
                            ? VitraTheme.successGreen
                            : VitraTheme.accentBlue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            winner != null
                                ? 'Active: #${resolution.winningPriorityIndex + 1} ${winner.name}'
                                : 'No Rule Active Right Now',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            winner != null
                                ? '${winner.wallpapers.length} image(s) • ${winner.intervalSummary} • ${winner.targetSummary}'
                                : 'Add images to a matching rule or enable Favorites Mix',
                            style: const TextStyle(
                              color: VitraTheme.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: VitraTheme.accentBlue,
                        foregroundColor: const Color(0xFF060A13),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 9,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      onPressed: _rotatingNow ? null : _runRotateNow,
                      child: _rotatingNow
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF060A13),
                              ),
                            )
                          : const Text(
                              'Run Now',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Priority Rules Header
              Row(
                children: [
                  const Text(
                    'PRIORITY RULES (DRAG TO REORDER)',
                    style: TextStyle(
                      color: VitraTheme.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Top wins overlap',
                    style: TextStyle(
                      color: VitraTheme.accentBlue.withValues(alpha: 0.9),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (appState.rotateRules.isEmpty)
                GlassContainer(
                  borderRadius: 22,
                  padding: const EdgeInsets.all(24),
                  child: const Center(
                    child: Text(
                      'No rules yet. Tap "+ New Rule" or add images directly from any wallpaper preview.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: VitraTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                )
              else
                ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  itemCount: appState.rotateRules.length,
                  onReorder: appState.reorderRules,
                  proxyDecorator: (child, index, animation) {
                    return Material(
                      color: Colors.transparent,
                      elevation: 10,
                      child: child,
                    );
                  },
                  itemBuilder: (context, index) {
                    final rule = appState.rotateRules[index];
                    final isWinner = winner?.id == rule.id;
                    final isOverridden =
                        resolution.overriddenRuleIds.contains(rule.id);

                    return Padding(
                      key: ValueKey(rule.id),
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PriorityRuleCard(
                        rule: rule,
                        priorityNumber: index + 1,
                        dragIndex: index,
                        isWinner: isWinner,
                        isOverridden: isOverridden,
                        winnerPriorityNumber:
                            resolution.winningPriorityIndex + 1,
                        onToggle: (v) => appState.toggleRule(rule.id, v),
                        onEdit: () =>
                            showRuleEditorSheet(context, existingRule: rule),
                        onDelete: () => appState.deleteRule(rule.id),
                        onRemoveImage: (wallId) =>
                            appState.removeWallpaperFromRule(rule.id, wallId),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 18),

              // Lowest-Priority Fallback: All Favorites Mix
              Row(
                children: [
                  const Text(
                    'FALLBACK ROTATION (WHEN NO RULE MATCHES)',
                    style: TextStyle(
                      color: VitraTheme.textMuted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    appState.intervalRotationEnabled ? 'ACTIVE' : 'OFF',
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
                                'Cycles saved/liked wallpapers if no custom rule is active',
                                style: TextStyle(
                                  color: VitraTheme.textSecondary,
                                  fontSize: 11.5,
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
                    if (savedThumbs.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: savedThumbs.map((w) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 42,
                                height: 56,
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
                    const SizedBox(height: 12),
                    Row(
                      children: _fallbackFreqs.map((freq) {
                        final active = freq == appState.intervalFrequency;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => appState.setIntervalFrequency(freq),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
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
                                      ? const Color(0xFF060A13)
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
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityRuleCard extends StatelessWidget {
  final AutoRotateRule rule;
  final int priorityNumber;
  final int dragIndex;
  final bool isWinner;
  final bool isOverridden;
  final int winnerPriorityNumber;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String> onRemoveImage;

  const _PriorityRuleCard({
    required this.rule,
    required this.priorityNumber,
    required this.dragIndex,
    required this.isWinner,
    required this.isOverridden,
    required this.winnerPriorityNumber,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 22,
      padding: const EdgeInsets.all(14),
      color: VitraTheme.surfaceCard.withValues(alpha: 0.92),
      borderColor: isWinner
          ? VitraTheme.successGreen.withValues(alpha: 0.45)
          : isOverridden
              ? Colors.amber.withValues(alpha: 0.35)
              : VitraTheme.borderGlass,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Drag Handle to Reprioritize
              ReorderableDragStartListener(
                index: dragIndex,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  child: const Icon(
                    Icons.drag_indicator_rounded,
                    color: VitraTheme.textSecondary,
                    size: 20,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: VitraTheme.accentBlue.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '#$priorityNumber',
                  style: const TextStyle(
                    color: VitraTheme.accentBlue,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: onEdit,
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              rule.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (isWinner) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: VitraTheme.successGreen
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: const Text(
                                'ACTIVE',
                                style: TextStyle(
                                  color: VitraTheme.successGreen,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ] else if (isOverridden) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                'UNDER #$winnerPriorityNumber',
                                style: const TextStyle(
                                  color: Colors.amber,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${rule.scheduleText} • ${rule.targetSummary}',
                        maxLines: 2,
                        style: const TextStyle(
                          color: VitraTheme.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Switch(value: rule.isEnabled, onChanged: onToggle),
            ],
          ),

          const SizedBox(height: 10),

          // Rule's Assigned Images Strip
          if (rule.wallpapers.isEmpty)
            GestureDetector(
              onTap: onEdit,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: VitraTheme.bgElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: VitraTheme.borderSubtle),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 16,
                      color: VitraTheme.accentBlue,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'No images yet — tap to pick or add from any wallpaper screen',
                        style: TextStyle(
                          color: VitraTheme.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 62,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: rule.wallpapers.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final w = rule.wallpapers[i];
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 48,
                          height: 62,
                          child: VitraCachedImage(
                            imageUrl: w.mediumUrl,
                            localFilePath: w.localFilePath,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () => onRemoveImage(w.id),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.72),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${rule.wallpapers.length} wallpaper${rule.wallpapers.length == 1 ? '' : 's'}',
                style: const TextStyle(
                  color: VitraTheme.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: VitraTheme.accentBlue,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 30),
                ),
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded, size: 14),
                label: const Text('Edit', style: TextStyle(fontSize: 12)),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 30),
                ),
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 14),
                label: const Text('Delete', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Reusable Create / Edit Rule Bottom Sheet (also called from WallpaperPreviewScreen!)
Future<AutoRotateRule?> showRuleEditorSheet(
  BuildContext context, {
  AutoRotateRule? existingRule,
  WallpaperItem? prefilledWallpaper,
}) async {
  final appState = VitraStateScope.of(context);
  final nameController = TextEditingController(
    text: existingRule?.name ?? '',
  );
  final selectedDays = Set<int>.from(
    existingRule?.weekdays ?? const [1], // Defaults to Monday for quick creation
  );
  bool allDay = existingRule?.allDay ?? true;
  TimeOfDay startTime = TimeOfDay(
    hour: (existingRule?.startMinutes ?? 14 * 60) ~/ 60,
    minute: (existingRule?.startMinutes ?? 14 * 60) % 60,
  );
  TimeOfDay endTime = TimeOfDay(
    hour: (existingRule?.endMinutes ?? 16 * 60) ~/ 60,
    minute: (existingRule?.endMinutes ?? 16 * 60) % 60,
  );
  int intervalMinutes = existingRule?.intervalMinutes ?? 60;
  int targetLocation = existingRule?.targetLocation ?? 3;

  final chosenWallpapers = <WallpaperItem>[
    ...(existingRule?.wallpapers ?? const []),
    if (prefilledWallpaper != null &&
        !(existingRule?.wallpapers.any((w) => w.id == prefilledWallpaper.id) ??
            false))
      prefilledWallpaper,
  ];

  const dayChips = [
    (1, 'M'),
    (2, 'T'),
    (3, 'W'),
    (4, 'T'),
    (5, 'F'),
    (6, 'S'),
    (7, 'S'),
  ];

  const intervalOptions = [
    (1, '1m'),
    (15, '15m'),
    (30, '30m'),
    (60, '1hr'),
    (180, '3hr'),
    (360, '6hr'),
    (1440, 'Daily'),
  ];

  return showModalBottomSheet<AutoRotateRule>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final savedLibrary = appState.allSavedWallpapers;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              24,
              14,
              MediaQuery.of(ctx).viewInsets.bottom + 14,
            ),
            child: GlassContainer(
              borderRadius: 28,
              padding: const EdgeInsets.all(20),
              color: VitraTheme.bgElevated.withValues(alpha: 0.97),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existingRule == null ? 'Create Auto-Rotate Rule' : 'Edit Rule',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Rule Name (e.g. Monday Vibes, 2 PM Focus)',
                        labelStyle:
                            const TextStyle(color: VitraTheme.textSecondary),
                        filled: true,
                        fillColor: VitraTheme.surfaceCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Day Selection
                    Row(
                      children: [
                        const Text(
                          'DAYS',
                          style: TextStyle(
                            color: VitraTheme.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => setModalState(() {
                            selectedDays
                              ..clear()
                              ..addAll([1, 2, 3, 4, 5, 6, 7]);
                          }),
                          child: const Text(
                            'Every Day',
                            style: TextStyle(
                              color: VitraTheme.accentBlue,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: dayChips.map((entry) {
                        final active = selectedDays.contains(entry.$1);
                        return GestureDetector(
                          onTap: () => setModalState(() {
                            if (active && selectedDays.length > 1) {
                              selectedDays.remove(entry.$1);
                            } else {
                              selectedDays.add(entry.$1);
                            }
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? VitraTheme.accentBlue
                                  : VitraTheme.surfaceCard,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: active
                                    ? VitraTheme.accentBlue
                                    : VitraTheme.borderSubtle,
                              ),
                            ),
                            child: Text(
                              entry.$2,
                              style: TextStyle(
                                color: active
                                    ? const Color(0xFF060A13)
                                    : Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 14),

                    // Time Window Toggle
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'All Day',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        allDay
                            ? 'Active all day on selected days'
                            : 'Active only between Start & End time',
                        style: const TextStyle(
                          color: VitraTheme.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                      value: allDay,
                      onChanged: (v) => setModalState(() => allDay = v),
                    ),

                    if (!allDay) ...[
                      Row(
                        children: [
                          Expanded(
                            child: _TimePickerBox(
                              label: 'Start Time',
                              value: startTime.format(context),
                              onTap: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: startTime,
                                );
                                if (picked != null) {
                                  setModalState(() => startTime = picked);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _TimePickerBox(
                              label: 'End Time',
                              value: endTime.format(context),
                              onTap: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: endTime,
                                );
                                if (picked != null) {
                                  setModalState(() => endTime = picked);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Interval Picker (used when multiple images are in this rule)
                    const Text(
                      'IMAGE CHANGE INTERVAL (WHEN MULTIPLE IMAGES)',
                      style: TextStyle(
                        color: VitraTheme.textMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: intervalOptions.map((opt) {
                        final active = opt.$1 == intervalMinutes;
                        return GestureDetector(
                          onTap: () => setModalState(() => intervalMinutes = opt.$1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? VitraTheme.accentBlue
                                  : VitraTheme.surfaceCard,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              opt.$2,
                              style: TextStyle(
                                color: active
                                    ? const Color(0xFF060A13)
                                    : VitraTheme.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 14),

                    // Target Screen Selector
                    const Text(
                      'APPLY TO',
                      style: TextStyle(
                        color: VitraTheme.textMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        (1, 'Home'),
                        (2, 'Lock'),
                        (3, 'Both'),
                      ].map((t) {
                        final active = targetLocation == t.$1;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setModalState(() => targetLocation = t.$1),
                            child: Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active
                                    ? VitraTheme.accentBlue
                                    : VitraTheme.surfaceCard,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                t.$2,
                                style: TextStyle(
                                  color: active
                                      ? const Color(0xFF060A13)
                                      : Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    // Quick Pick from Saved Wallpapers
                    if (savedLibrary.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'RULE IMAGES (${chosenWallpapers.length} SELECTED)',
                        style: const TextStyle(
                          color: VitraTheme.textMuted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 68,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: savedLibrary.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, idx) {
                            final item = savedLibrary[idx];
                            final picked =
                                chosenWallpapers.any((w) => w.id == item.id);
                            return GestureDetector(
                              onTap: () => setModalState(() {
                                if (picked) {
                                  chosenWallpapers
                                      .removeWhere((w) => w.id == item.id);
                                } else {
                                  chosenWallpapers.add(item);
                                }
                              }),
                              child: Container(
                                width: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: picked
                                        ? VitraTheme.accentBlue
                                        : Colors.white24,
                                    width: picked ? 2.2 : 1,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    VitraCachedImage(
                                      imageUrl: item.mediumUrl,
                                      localFilePath: item.localFilePath,
                                    ),
                                    if (picked)
                                      Container(
                                        color: VitraTheme.accentBlue
                                            .withValues(alpha: 0.35),
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.check_circle_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: VitraTheme.accentBlue,
                          foregroundColor: const Color(0xFF060A13),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        onPressed: () async {
                          final cleanName = nameController.text.trim().isEmpty
                              ? 'Custom Rule'
                              : nameController.text.trim();
                          final rule = AutoRotateRule(
                            id: existingRule?.id ??
                                'rule_${DateTime.now().millisecondsSinceEpoch}',
                            name: cleanName,
                            weekdays: selectedDays.toList()..sort(),
                            allDay: allDay,
                            startMinutes:
                                startTime.hour * 60 + startTime.minute,
                            endMinutes: endTime.hour * 60 + endTime.minute,
                            intervalMinutes: intervalMinutes,
                            targetLocation: targetLocation,
                            wallpapers: chosenWallpapers,
                            currentIndex: existingRule?.currentIndex ?? 0,
                            lastAppliedAtMs: existingRule?.lastAppliedAtMs ?? 0,
                            isEnabled: existingRule?.isEnabled ?? true,
                          );

                          if (existingRule == null) {
                            await appState.addRule(rule);
                          } else {
                            await appState.updateRule(rule);
                          }
                          if (ctx.mounted) Navigator.pop(ctx, rule);
                        },
                        child: Text(
                          existingRule == null ? 'Create Rule' : 'Save Changes',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

class _TimePickerBox extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _TimePickerBox({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: VitraTheme.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: VitraTheme.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: VitraTheme.textMuted,
                fontSize: 10.5,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: VitraTheme.accentBlue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}