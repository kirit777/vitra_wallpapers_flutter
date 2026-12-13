import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import '../models/wallpaper_model.dart';
import 'app_state_service.dart';
import 'local_image_service.dart';
import 'wallpaper_setter_service.dart';

class ActiveRuleResolution {
  final AutoRotateRule? winningRule;
  final int winningPriorityIndex; // 0-based (-1 if none)
  final Set<String> overriddenRuleIds;

  const ActiveRuleResolution({
    required this.winningRule,
    required this.winningPriorityIndex,
    required this.overriddenRuleIds,
  });
}

class AutoRotateEngine with WidgetsBindingObserver {
  AutoRotateEngine._();
  static final AutoRotateEngine instance = AutoRotateEngine._();

  AppStateService? _state;
  Timer? _timer;
  bool _isRunning = false;

  void attach(AppStateService state) {
    _state = state;
    WidgetsBinding.instance.addObserver(this);
    _timer?.cancel();
    // Checks every 30 seconds while app is open (supports 1m test interval & exact time switches)
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      evaluateAndRotate(forceNow: false);
    });
    syncToNative();
    evaluateAndRotate(forceNow: false);
  }

  void detach() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      evaluateAndRotate(forceNow: false);
    }
  }

  /// Resolves overlapping rules strictly by priority (index 0 = Priority #1).
  static ActiveRuleResolution resolveActiveRule(
    List<AutoRotateRule> rules, {
    DateTime? now,
  }) {
    final time = now ?? DateTime.now();
    AutoRotateRule? winner;
    int winnerIdx = -1;
    final overridden = <String>{};

    for (int i = 0; i < rules.length; i++) {
      final rule = rules[i];
      if (!rule.isEnabled || rule.wallpapers.isEmpty) continue;
      if (rule.matchesTime(time)) {
        if (winner == null) {
          winner = rule;
          winnerIdx = i;
        } else {
          overridden.add(rule.id);
        }
      }
    }

    return ActiveRuleResolution(
      winningRule: winner,
      winningPriorityIndex: winnerIdx,
      overriddenRuleIds: overridden,
    );
  }

  /// Syncs full priority-ordered rule list & fallback config to Android's native background receiver.
  Future<void> syncToNative() async {
    final state = _state;
    if (state == null) return;

    final payload = {
      'rules': state.rotateRules.map((r) => r.toJson()).toList(),
      'fallbackEnabled': state.intervalRotationEnabled,
      'fallbackIntervalMinutes': _frequencyToMinutes(state.intervalFrequency),
      'fallbackWallpapers':
          state.allSavedWallpapers.map((w) => w.toJson()).toList(),
    };

    final hasActiveCustom =
        state.rotateRules.any((r) => r.isEnabled && r.wallpapers.isNotEmpty);
    final hasActiveFallback =
        state.intervalRotationEnabled && state.allSavedWallpapers.isNotEmpty;

    await WallpaperSetterService.syncAutoRotateConfig(
      configJson: json.encode(payload),
      hasActive: hasActiveCustom || hasActiveFallback,
    );
  }

  /// Evaluates current time against priority rules and applies wallpaper to Android if due.
  Future<WallpaperSetResult?> evaluateAndRotate({bool forceNow = false}) async {
    final state = _state;
    if (state == null || _isRunning) return null;
    _isRunning = true;

    try {
      final now = DateTime.now();
      final nowMs = now.millisecondsSinceEpoch;
      final resolution = resolveActiveRule(state.rotateRules, now: now);

      AutoRotateRule? targetRule = resolution.winningRule;
      bool usingFallback = false;

      if (targetRule == null &&
          state.intervalRotationEnabled &&
          state.allSavedWallpapers.isNotEmpty) {
        usingFallback = true;
        targetRule = AutoRotateRule(
          id: '__favorites_mix__',
          name: 'All Favorites Mix',
          weekdays: const [1, 2, 3, 4, 5, 6, 7],
          allDay: true,
          intervalMinutes: _frequencyToMinutes(state.intervalFrequency),
          targetLocation: 3,
          wallpapers: state.allSavedWallpapers,
          currentIndex: state.fallbackCurrentIndex,
          lastAppliedAtMs: state.lastAppliedAtMs,
          isEnabled: true,
        );
      }

      if (targetRule == null || targetRule.wallpapers.isEmpty) {
        if (forceNow) {
          return const WallpaperSetResult(
            success: false,
            message:
                'No active rule with images matches right now. Add images to an enabled rule first.',
          );
        }
        return null;
      }

      final isRuleSwitch = state.lastAppliedRuleId != targetRule.id;
      final elapsedMs = nowMs - state.lastAppliedAtMs;
      final intervalMs = targetRule.intervalMinutes * 60 * 1000;

      final shouldApply = forceNow ||
          isRuleSwitch ||
          (targetRule.wallpapers.length > 1 && elapsedMs >= intervalMs);

      if (!shouldApply) return null;

      final nextIndex = targetRule.wallpapers.length == 1
          ? 0
          : (isRuleSwitch && !forceNow
              ? targetRule.currentIndex % targetRule.wallpapers.length
              : (targetRule.currentIndex + 1) % targetRule.wallpapers.length);

      final wallpaper = targetRule.wallpapers[nextIndex];

      // Ensure local cropped file exists for native Android WallpaperManager
      File? file;
      if (wallpaper.localFilePath != null &&
          File(wallpaper.localFilePath!).existsSync()) {
        file = File(wallpaper.localFilePath!);
      } else {
        file = await LocalImageService.downloadAndCropWallpaper(
          imageUrl: wallpaper.large2xUrl,
          filePrefix: 'rotate_${wallpaper.id}',
          preset: CropAspectPreset.phoneTall,
          targetWidth: 1440,
          applyDarkDimming: state.autoDarkDimming,
        );
        if (file != null && !usingFallback) {
          await state.cacheLocalPathForRuleWallpaper(
            ruleId: targetRule.id,
            wallpaperId: wallpaper.id,
            localPath: file.path,
          );
        }
      }

      if (file == null) {
        return const WallpaperSetResult(
          success: false,
          message: 'Could not download wallpaper for Auto-Rotate.',
        );
      }

      final result = await WallpaperSetterService.applyFromFile(
        file: file,
        target: WallpaperTarget.fromCode(targetRule.targetLocation),
      );

      if (result.success) {
        await state.recordRotationApplied(
          ruleId: targetRule.id,
          appliedIndex: nextIndex,
          appliedAtMs: nowMs,
          isFallback: usingFallback,
        );
        return WallpaperSetResult(
          success: true,
          message:
              'Applied "${wallpaper.title}" from "${targetRule.name}" (${targetRule.targetSummary})',
        );
      }
      return result;
    } finally {
      _isRunning = false;
    }
  }

  static int _frequencyToMinutes(String freq) {
    return switch (freq) {
      '1m' => 1,
      '15m' => 15,
      '30m' => 30,
      '1hr' => 60,
      '3hr' => 180,
      '6hr' => 360,
      'Daily' => 1440,
      _ => 60,
    };
  }
}