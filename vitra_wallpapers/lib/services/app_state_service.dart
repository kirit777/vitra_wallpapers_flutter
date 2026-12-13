import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/wallpaper_model.dart';
import 'auto_rotate_engine.dart';
import 'local_image_service.dart';
import 'pexels_service.dart';

class AppStateService extends ChangeNotifier {
  static const _kOnboardingSeen = 'vitra_onboarding_seen';
  static const _kLikedWallpapers = 'vitra_liked_wallpapers';
  static const _kDownloadedWallpapers = 'vitra_downloaded_wallpapers';
  static const _kAutoRotateRules = 'vitra_auto_rotate_rules_v2';
  static const _kIntervalEnabled = 'vitra_interval_enabled';
  static const _kIntervalFreq = 'vitra_interval_freq';
  static const _kDepthEffect = 'vitra_depth_effect';
  static const _kDownloadQuality = 'vitra_download_quality';
  static const _kAutoDarkDimming = 'vitra_auto_dark_dimming';
  static const _kBoldMode = 'vitra_bold_mode';
  static const _kLastRuleId = 'vitra_last_applied_rule_id';
  static const _kLastAppliedMs = 'vitra_last_applied_ms';
  static const _kFallbackIndex = 'vitra_fallback_index';

  bool _initialized = false;
  bool onboardingSeen = false;

  List<WallpaperItem> likedWallpapers = [];
  List<WallpaperItem> downloadedWallpapers = [];

  bool intervalRotationEnabled = false;
  String intervalFrequency = '1hr';
  List<AutoRotateRule> rotateRules = [];

  String lastAppliedRuleId = '';
  int lastAppliedAtMs = 0;
  int fallbackCurrentIndex = 0;

  bool lockScreenDepthEffect = true;
  String downloadQuality = 'Original 4K';
  bool autoDarkDimming = false;
  bool boldModeEnabled = false;
  String pexelsApiKey = PexelsService.defaultApiKey;

  bool get isInitialized => _initialized;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    onboardingSeen = prefs.getBool(_kOnboardingSeen) ?? false;
    intervalRotationEnabled = prefs.getBool(_kIntervalEnabled) ?? false;
    intervalFrequency = prefs.getString(_kIntervalFreq) ?? '1hr';
    lockScreenDepthEffect = prefs.getBool(_kDepthEffect) ?? true;
    downloadQuality = prefs.getString(_kDownloadQuality) ?? 'Original 4K';
    autoDarkDimming = prefs.getBool(_kAutoDarkDimming) ?? false;
    boldModeEnabled = prefs.getBool(_kBoldMode) ?? false;
    lastAppliedRuleId = prefs.getString(_kLastRuleId) ?? '';
    lastAppliedAtMs = prefs.getInt(_kLastAppliedMs) ?? 0;
    fallbackCurrentIndex = prefs.getInt(_kFallbackIndex) ?? 0;
    pexelsApiKey =
        prefs.getString(PexelsService.apiKeyPrefKey) ?? PexelsService.defaultApiKey;

    final likedRaw = prefs.getString(_kLikedWallpapers);
    if (likedRaw != null) {
      likedWallpapers = (json.decode(likedRaw) as List<dynamic>)
          .map((e) => WallpaperItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final downloadedRaw = prefs.getString(_kDownloadedWallpapers);
    if (downloadedRaw != null) {
      downloadedWallpapers = (json.decode(downloadedRaw) as List<dynamic>)
          .map((e) => WallpaperItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final rulesRaw = prefs.getString(_kAutoRotateRules);
    if (rulesRaw != null) {
      rotateRules = (json.decode(rulesRaw) as List<dynamic>)
          .map((e) => AutoRotateRule.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } else {
      // Starter example rules (user can drag to reprioritize, edit, or add images)
      rotateRules = [
        const AutoRotateRule(
          id: 'rule_afternoon_2pm',
          name: '2 PM Refresh',
          weekdays: [1, 2, 3, 4, 5, 6, 7],
          allDay: false,
          startMinutes: 14 * 60, // 2:00 PM
          endMinutes: 16 * 60, // 4:00 PM
          intervalMinutes: 30,
          targetLocation: 3,
          wallpapers: [],
          isEnabled: true,
        ),
        const AutoRotateRule(
          id: 'rule_monday_vibe',
          name: 'Monday Wallpapers',
          weekdays: [1], // Monday only
          allDay: true,
          intervalMinutes: 60,
          targetLocation: 3,
          wallpapers: [],
          isEnabled: true,
        ),
      ];
    }

    _initialized = true;
    notifyListeners();
  }

  List<WallpaperItem> get allSavedWallpapers {
    final map = <String, WallpaperItem>{};
    for (final item in downloadedWallpapers) {
      map[item.id] = item;
    }
    for (final item in likedWallpapers) {
      map.putIfAbsent(item.id, () => item);
    }
    return map.values.toList();
  }

  bool isLiked(String id) => likedWallpapers.any((w) => w.id == id);

  bool isWallpaperInRule(String ruleId, String wallpaperId) {
    final idx = rotateRules.indexWhere((r) => r.id == ruleId);
    if (idx == -1) return false;
    return rotateRules[idx].wallpapers.any((w) => w.id == wallpaperId);
  }

  int countRulesContainingWallpaper(String wallpaperId) {
    return rotateRules
        .where((r) => r.wallpapers.any((w) => w.id == wallpaperId))
        .length;
  }

  Future<void> completeOnboarding() async {
    onboardingSeen = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingSeen, true);
    notifyListeners();
  }

  Future<void> setBoldMode(bool enabled) async {
    boldModeEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kBoldMode, enabled);
    notifyListeners();
  }

  Future<void> toggleLike(WallpaperItem item) async {
    if (isLiked(item.id)) {
      likedWallpapers.removeWhere((w) => w.id == item.id);
    } else {
      likedWallpapers.insert(0, item);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kLikedWallpapers,
      json.encode(likedWallpapers.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
    AutoRotateEngine.instance.syncToNative();
  }

  Future<void> addDownloaded(WallpaperItem item) async {
    downloadedWallpapers.removeWhere((w) => w.id == item.id);
    downloadedWallpapers.insert(0, item);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kDownloadedWallpapers,
      json.encode(downloadedWallpapers.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
    AutoRotateEngine.instance.syncToNative();
  }

  Future<void> setIntervalRotation(bool enabled) async {
    intervalRotationEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIntervalEnabled, enabled);
    notifyListeners();
    await AutoRotateEngine.instance.syncToNative();
  }

  Future<void> setIntervalFrequency(String freq) async {
    intervalFrequency = freq;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kIntervalFreq, freq);
    notifyListeners();
    await AutoRotateEngine.instance.syncToNative();
  }

  Future<void> toggleRule(String id, bool enabled) async {
    rotateRules = rotateRules
        .map((r) => r.id == id ? r.copyWith(isEnabled: enabled) : r)
        .toList();
    await _saveRulesAndSync();
  }

  Future<void> addRule(AutoRotateRule rule) async {
    rotateRules.insert(0, rule);
    await _saveRulesAndSync();
    // Pre-cache any images added inside the new rule
    for (final w in rule.wallpapers) {
      if (w.localFilePath == null) {
        _precacheWallpaperForRule(rule.id, w);
      }
    }
  }

  Future<void> updateRule(AutoRotateRule updated) async {
    rotateRules = rotateRules
        .map((r) => r.id == updated.id ? updated : r)
        .toList();
    await _saveRulesAndSync();
  }

  Future<void> deleteRule(String id) async {
    rotateRules.removeWhere((r) => r.id == id);
    await _saveRulesAndSync();
  }

  /// Drag-to-reorder rules by priority (index 0 = Priority #1, highest priority)
  Future<void> reorderRules(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final moved = rotateRules.removeAt(oldIndex);
    rotateRules.insert(newIndex, moved);
    await _saveRulesAndSync();
    // Immediately re-evaluate if the top priority rule changed!
    AutoRotateEngine.instance.evaluateAndRotate(forceNow: false);
  }

  /// Adds a wallpaper to a rule and pre-caches it locally so offline/background rotation works
  Future<void> addWallpaperToRule(String ruleId, WallpaperItem item) async {
    final idx = rotateRules.indexWhere((r) => r.id == ruleId);
    if (idx == -1) return;
    final rule = rotateRules[idx];
    if (rule.wallpapers.any((w) => w.id == item.id)) return;

    final updatedList = [...rule.wallpapers, item];
    rotateRules[idx] = rule.copyWith(wallpapers: updatedList);
    await _saveRulesAndSync();

    // Background cache download so Android AlarmManager can apply offline
    _precacheWallpaperForRule(ruleId, item);
  }

  Future<void> removeWallpaperFromRule(String ruleId, String wallpaperId) async {
    final idx = rotateRules.indexWhere((r) => r.id == ruleId);
    if (idx == -1) return;
    final rule = rotateRules[idx];
    final updatedList =
        rule.wallpapers.where((w) => w.id != wallpaperId).toList();
    rotateRules[idx] = rule.copyWith(
      wallpapers: updatedList,
      currentIndex: 0,
    );
    await _saveRulesAndSync();
  }

  Future<void> _precacheWallpaperForRule(
    String ruleId,
    WallpaperItem item,
  ) async {
    final file = await LocalImageService.downloadAndCropWallpaper(
      imageUrl: item.large2xUrl,
      localSourcePath: item.localFilePath,
      filePrefix: 'rule_${item.id}',
      preset: CropAspectPreset.phoneTall,
      targetWidth: 1440,
      applyDarkDimming: autoDarkDimming,
    );
    if (file != null) {
      await cacheLocalPathForRuleWallpaper(
        ruleId: ruleId,
        wallpaperId: item.id,
        localPath: file.path,
      );
    }
  }

  Future<void> cacheLocalPathForRuleWallpaper({
    required String ruleId,
    required String wallpaperId,
    required String localPath,
  }) async {
    final idx = rotateRules.indexWhere((r) => r.id == ruleId);
    if (idx == -1) return;
    final rule = rotateRules[idx];
    final updatedWalls = rule.wallpapers
        .map((w) => w.id == wallpaperId ? w.copyWith(localFilePath: localPath) : w)
        .toList();
    rotateRules[idx] = rule.copyWith(wallpapers: updatedWalls);
    await _saveRulesAndSync();
  }

  Future<void> recordRotationApplied({
    required String ruleId,
    required int appliedIndex,
    required int appliedAtMs,
    required bool isFallback,
  }) async {
    lastAppliedRuleId = ruleId;
    lastAppliedAtMs = appliedAtMs;
    if (isFallback) {
      fallbackCurrentIndex = appliedIndex;
    } else {
      rotateRules = rotateRules
          .map(
            (r) => r.id == ruleId
                ? r.copyWith(
                    currentIndex: appliedIndex,
                    lastAppliedAtMs: appliedAtMs,
                  )
                : r,
          )
          .toList();
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLastRuleId, lastAppliedRuleId);
    await prefs.setInt(_kLastAppliedMs, lastAppliedAtMs);
    await prefs.setInt(_kFallbackIndex, fallbackCurrentIndex);
    await prefs.setString(
      _kAutoRotateRules,
      json.encode(rotateRules.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> _saveRulesAndSync() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kAutoRotateRules,
      json.encode(rotateRules.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
    await AutoRotateEngine.instance.syncToNative();
  }

  Future<void> setDepthEffect(bool val) async {
    lockScreenDepthEffect = val;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDepthEffect, val);
    notifyListeners();
  }

  Future<void> setDownloadQuality(String quality) async {
    downloadQuality = quality;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kDownloadQuality, quality);
    notifyListeners();
  }

  Future<void> setAutoDarkDimming(bool val) async {
    autoDarkDimming = val;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAutoDarkDimming, val);
    notifyListeners();
  }

  Future<void> updatePexelsApiKey(String key) async {
    final clean = key.trim().isEmpty ? PexelsService.defaultApiKey : key.trim();
    pexelsApiKey = clean;
    PexelsService.clearMemoryCache();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PexelsService.apiKeyPrefKey, clean);
    notifyListeners();
  }

  int get activeRulesCount =>
      rotateRules.where((r) => r.isEnabled).length +
      (intervalRotationEnabled ? 1 : 0);
}

class VitraStateScope extends InheritedNotifier<AppStateService> {
  const VitraStateScope({
    super.key,
    required AppStateService notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppStateService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<VitraStateScope>();
    assert(scope != null, 'VitraStateScope not found in widget tree');
    return scope!.notifier!;
  }
}