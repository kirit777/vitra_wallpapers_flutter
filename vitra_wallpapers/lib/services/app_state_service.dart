import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/wallpaper_model.dart';
import 'pexels_service.dart';

class AppStateService extends ChangeNotifier {
  static const _kOnboardingSeen = 'vitra_onboarding_seen';
  static const _kLikedWallpapers = 'vitra_liked_wallpapers';
  static const _kDownloadedWallpapers = 'vitra_downloaded_wallpapers';
  static const _kAutoRotateRules = 'vitra_auto_rotate_rules';
  static const _kIntervalEnabled = 'vitra_interval_enabled';
  static const _kIntervalFreq = 'vitra_interval_freq';
  static const _kDepthEffect = 'vitra_depth_effect';
  static const _kDownloadQuality = 'vitra_download_quality';
  static const _kAutoDarkDimming = 'vitra_auto_dark_dimming';

  bool _initialized = false;
  bool onboardingSeen = false;

  List<WallpaperItem> likedWallpapers = [];
  List<WallpaperItem> downloadedWallpapers = [];

  bool intervalRotationEnabled = true;
  String intervalFrequency = '1hr';
  List<AutoRotateRule> rotateRules = [];

  bool lockScreenDepthEffect = true;
  String downloadQuality = 'Original 4K';
  bool autoDarkDimming = false;
  String pexelsApiKey = PexelsService.defaultApiKey;

  bool get isInitialized => _initialized;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    onboardingSeen = prefs.getBool(_kOnboardingSeen) ?? false;
    intervalRotationEnabled = prefs.getBool(_kIntervalEnabled) ?? true;
    intervalFrequency = prefs.getString(_kIntervalFreq) ?? '1hr';
    lockScreenDepthEffect = prefs.getBool(_kDepthEffect) ?? true;
    downloadQuality = prefs.getString(_kDownloadQuality) ?? 'Original 4K';
    autoDarkDimming = prefs.getBool(_kAutoDarkDimming) ?? false;
    pexelsApiKey = prefs.getString(PexelsService.apiKeyPrefKey) ?? PexelsService.defaultApiKey;

    final likedRaw = prefs.getString(_kLikedWallpapers);
    if (likedRaw != null) {
      likedWallpapers = (json.decode(likedRaw) as List<dynamic>)
          .map((e) => WallpaperItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      // Seed initial favorites so Saved & Auto-Rotate match the design on first launch
      likedWallpapers = [
        const WallpaperItem(
          id: 'fb_liquid_prism',
          title: 'Liquid Prism',
          category: 'Liquid Glass',
          photographer: 'Vitra Studio',
          large2xUrl:
              'https://images.unsplash.com/photo-1634017839464-5c339ebe3cb4?w=800&auto=format&fit=crop',
          portraitUrl:
              'https://images.unsplash.com/photo-1634017839464-5c339ebe3cb4?w=800&auto=format&fit=crop',
          mediumUrl:
              'https://images.unsplash.com/photo-1634017839464-5c339ebe3cb4?w=800&auto=format&fit=crop',
        ),
        const WallpaperItem(
          id: 'fb_amber_fluidity',
          title: 'Amber Fluidity',
          category: 'Liquid Glass',
          photographer: 'Vitra Studio',
          large2xUrl:
              'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800&auto=format&fit=crop',
          portraitUrl:
              'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800&auto=format&fit=crop',
          mediumUrl:
              'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800&auto=format&fit=crop',
        ),
        const WallpaperItem(
          id: 'fb_nordic_monolith',
          title: 'Nordic Monolith',
          category: 'Minimal',
          photographer: 'Vitra Studio',
          large2xUrl:
              'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=800&auto=format&fit=crop',
          portraitUrl:
              'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=800&auto=format&fit=crop',
          mediumUrl:
              'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=800&auto=format&fit=crop',
        ),
        const WallpaperItem(
          id: 'fb_zen_halo',
          title: 'Zen Halo',
          category: 'Liquid Glass',
          photographer: 'Vitra Studio',
          large2xUrl:
              'https://images.unsplash.com/photo-1614850523459-c2f4c699c52e?w=800&auto=format&fit=crop',
          portraitUrl:
              'https://images.unsplash.com/photo-1614850523459-c2f4c699c52e?w=800&auto=format&fit=crop',
          mediumUrl:
              'https://images.unsplash.com/photo-1614850523459-c2f4c699c52e?w=800&auto=format&fit=crop',
        ),
      ];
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
          .map((e) => AutoRotateRule.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      rotateRules = [
        const AutoRotateRule(
          id: 'rule_friday_focus',
          name: 'Friday Focus',
          scheduleText: 'Fri • 9:00 AM – 6:00 PM',
          packName: 'Optical Glass Series',
          isEnabled: true,
          isActiveNow: true,
        ),
        const AutoRotateRule(
          id: 'rule_weekday_focus',
          name: 'Weekday Focus',
          scheduleText: 'Mon–Thu • 8:00 AM – 5:00 PM',
          packName: 'Nordic Minimal',
          isEnabled: true,
        ),
        const AutoRotateRule(
          id: 'rule_weekend_heroes',
          name: 'Weekend Heroes',
          scheduleText: 'Sat–Sun • All Day',
          packName: 'Marvel & Heroes',
          isEnabled: false,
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

  Future<void> completeOnboarding() async {
    onboardingSeen = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingSeen, true);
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
  }

  Future<void> setIntervalRotation(bool enabled) async {
    intervalRotationEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIntervalEnabled, enabled);
    notifyListeners();
  }

  Future<void> setIntervalFrequency(String freq) async {
    intervalFrequency = freq;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kIntervalFreq, freq);
    notifyListeners();
  }

  Future<void> toggleRule(String id, bool enabled) async {
    rotateRules = rotateRules
        .map((r) => r.id == id ? r.copyWith(isEnabled: enabled) : r)
        .toList();
    await _saveRules();
  }

  Future<void> addRule(AutoRotateRule rule) async {
    rotateRules.insert(0, rule);
    await _saveRules();
  }

  Future<void> deleteRule(String id) async {
    rotateRules.removeWhere((r) => r.id == id);
    await _saveRules();
  }

  Future<void> _saveRules() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kAutoRotateRules,
      json.encode(rotateRules.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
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