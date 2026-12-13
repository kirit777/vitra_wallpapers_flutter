import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/wallpaper_model.dart';

class PexelsFetchResponse {
  final List<WallpaperItem> items;
  final int page;
  final int totalPages;
  final int totalResults;
  final String? error;

  const PexelsFetchResponse({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalResults,
    this.error,
  });

  bool get hasMore => page < totalPages && items.isNotEmpty;
}

class PexelsService {
  static const int pageSize = 20;
  static const String defaultApiKey =
      'y7rBIvKfoLGSCqcwTUson4pU687JqoSS9N2xHMWboQO0luWlGIbcr707';
  static const String apiKeyPrefKey = 'pexels_api_key';

  static final Random _random = Random();
  static final Map<String, PexelsFetchResponse> _memoryCache = {};

  static const List<String> discoverCategories = [
    'All',
    'Bold',
    'Cyberpunk',
    'Cars',
    'Anime',
    'Heroes',
    'Gaming',
    'AMOLED',
    'Nature',
    'Space',
    'Minimal',
  ];

  /// Bold wallpaper keywords matching the Vibe Gallery search architecture
  static const List<String> boldKeywords = [
    'Sensual',
    'Glamour',
    'Intimate',
    'Passion',
    'Allure',
    'Portrait',
    'Boudoir',
    'Elegance',
    'Romantic',
    'Nightlife',
  ];

  /// Multi-select vibe keywords per category so users can mix keywords + intensity
  static const Map<String, List<String>> categoryKeywords = {
    'All': [
      'Aesthetic',
      'Neon',
      'Dark',
      'Portrait',
      'Cyberpunk',
      'Luxury',
      'Mountains',
      'Galaxy',
      'Minimal',
      'Nightlife',
    ],
    'Bold': boldKeywords,
    'Cyberpunk': [
      'Cyberpunk',
      'Neon',
      'Night',
      'Rain',
      'Futuristic',
      'Synthwave',
      'Street',
      'Purple',
      'City',
    ],
    'Cars': [
      'Supercar',
      'Porsche',
      'Sports Car',
      'Lamborghini',
      'Ferrari',
      'Night',
      'Neon',
      'Luxury',
      'Drift',
    ],
    'Anime': [
      'Tokyo',
      'Neon',
      'Japan',
      'Shibuya',
      'Lantern',
      'Night',
      'Cherry Blossom',
      'Cosplay',
      'Rain',
    ],
    'Heroes': [
      'Cosplay',
      'Superhero',
      'Dark',
      'Lightning',
      'City Night',
      'Mask',
      'Dramatic',
      'Action',
      'Comic',
    ],
    'Gaming': [
      'Gaming',
      'Neon',
      'RGB',
      'Setup',
      'Esports',
      'Controller',
      'Arcade',
      'Cyber',
      'Dark',
    ],
    'AMOLED': [
      'Black',
      'Dark',
      'Shadow',
      'Minimal',
      'Neon',
      'Moon',
      'Abstract',
      'Smoke',
      'Obsidian',
    ],
    'Nature': [
      'Aurora',
      'Mountains',
      'Forest',
      'Waterfall',
      'Misty',
      'Ocean',
      'Sunset',
      'Alpine',
      'Night Sky',
    ],
    'Space': [
      'Galaxy',
      'Nebula',
      'Milky Way',
      'Stars',
      'Astronaut',
      'Moon',
      'Cosmos',
      'Night',
      'Eclipse',
    ],
    'Minimal': [
      'Minimal',
      'Architecture',
      'Monochrome',
      'Shadow',
      'Geometric',
      'Clean',
      'Pastel',
      'Fog',
    ],
  };

  static const List<WallpaperPack> curatedPacks = [
    WallpaperPack(
      id: 'bold_glamour',
      title: 'Bold & Glamour',
      subtitle: 'Sensual · Glamour · Intimate · Boudoir',
      query: 'sensual theme Sensual Glamour',
      isBold: true,
      accentHex: 0xFFE11D48,
      secondaryHex: 0xFF7C3AED,
    ),
    WallpaperPack(
      id: 'midnight_allure',
      title: 'Midnight Allure',
      subtitle: 'Passion · Allure · Romantic · Nightlife',
      query: 'sensual theme Passion Allure Nightlife',
      isBold: true,
      accentHex: 0xFFDB2777,
      secondaryHex: 0xFF1E1B4B,
    ),
    WallpaperPack(
      id: 'cyberpunk_neon',
      title: 'Cyberpunk & Neon',
      subtitle: 'Neon rain, synthwave & futuristic nights',
      query: 'cyberpunk neon night city',
      accentHex: 0xFF8B5CF6,
      secondaryHex: 0xFF06B6D4,
    ),
    WallpaperPack(
      id: 'supercars_night',
      title: 'Supercars & Night Drive',
      subtitle: 'Porsche, Lamborghini, Ferrari & JDM',
      query: 'supercar sports car night',
      accentHex: 0xFFF59E0B,
      secondaryHex: 0xFF1E293B,
    ),
    WallpaperPack(
      id: 'tokyo_vibes',
      title: 'Tokyo & Japan Night',
      subtitle: 'Shibuya neon, lanterns & rainy alleys',
      query: 'tokyo neon night japan street',
      accentHex: 0xFFEC4899,
      secondaryHex: 0xFF3B82F6,
    ),
    WallpaperPack(
      id: 'amoled_pitch',
      title: 'True AMOLED Dark',
      subtitle: 'Deep black shadows & glowing contrasts',
      query: 'dark black abstract minimal',
      accentHex: 0xFF334155,
      secondaryHex: 0xFF020617,
    ),
    WallpaperPack(
      id: 'nature_aurora',
      title: 'Nature & Aurora',
      subtitle: 'Northern lights, misty peaks & night skies',
      query: 'aurora mountains night landscape',
      accentHex: 0xFF10B981,
      secondaryHex: 0xFF0F172A,
    ),
    WallpaperPack(
      id: 'space_odyssey',
      title: 'Space Odyssey',
      subtitle: 'Galaxies, nebulae & deep starfields',
      query: 'galaxy nebula milky way stars',
      accentHex: 0xFF6366F1,
      secondaryHex: 0xFF090814,
    ),
  ];

  static List<String> keywordsFor(String category, {bool boldMode = false}) {
    if (boldMode || category == 'Bold') return boldKeywords;
    return categoryKeywords[category] ?? categoryKeywords['All']!;
  }

  static Set<String> defaultSelectedKeywords(
    String category, {
    bool boldMode = false,
  }) {
    if (boldMode || category == 'Bold') {
      return {'Sensual', 'Glamour'};
    }
    final list = keywordsFor(category);
    return list.take(2).toSet();
  }

  /// Combines base theme + selected keywords (capped by intensity slider) + custom text,
  /// using the exact Vibe Gallery query strategy for crisp Pexels results.
  static String buildCombinedQuery({
    required String category,
    required Set<String> selectedKeywords,
    required int intensity,
    required String customText,
    required bool boldMode,
  }) {
    final custom = customText.trim();
    final terms = selectedKeywords.take(intensity.clamp(1, 5)).toList();
    final isBold = boldMode || category == 'Bold';

    final String baseTheme = isBold
        ? 'sensual theme'
        : switch (category) {
            'All' => 'dark aesthetic',
            'Cyberpunk' => 'cyberpunk',
            'Cars' => 'supercar',
            'Anime' => 'tokyo neon',
            'Heroes' => 'dramatic portrait',
            'Gaming' => 'gaming neon',
            'AMOLED' => 'dark black',
            'Nature' => 'moody nature',
            'Space' => 'space galaxy',
            'Minimal' => 'minimal',
            _ => category.toLowerCase(),
          };

    final keywordPart = [...terms, if (custom.isNotEmpty) custom].join(' ');
    if (keywordPart.isEmpty) {
      return isBold ? 'sensual theme portrait' : '$baseTheme wallpaper';
    }
    return '$baseTheme $keywordPart';
  }

  static Future<String> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(apiKeyPrefKey)?.trim();
    if (saved != null && saved.isNotEmpty) {
      return saved;
    }
    return defaultApiKey;
  }

  static void clearMemoryCache() => _memoryCache.clear();

  static Future<String?> verifyApiKey(String key) async {
    final clean = key.trim();
    if (clean.isEmpty) return 'Please enter a valid Pexels API key.';
    try {
      final uri = Uri.https('api.pexels.com', '/v1/search', {
        'query': 'portrait',
        'page': '1',
        'per_page': '1',
      });
      final res = await http
          .get(uri, headers: {'Authorization': clean})
          .timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) return null;
      if (res.statusCode == 401) return 'Invalid Pexels API key (HTTP 401).';
      if (res.statusCode == 429) return 'Pexels rate limit hit (HTTP 429).';
      return 'Pexels returned HTTP ${res.statusCode}.';
    } catch (_) {
      return 'Network error while verifying Pexels API key.';
    }
  }

  /// Pure Pexels API v1 portrait search with total_results pagination & caching
  static Future<PexelsFetchResponse> fetchPhotos({
    required String query,
    required String categoryLabel,
    int page = 1,
    bool randomDiscovery = false,
    bool forceRefresh = false,
  }) async {
    final cleanQuery =
        query.trim().isEmpty ? 'dark aesthetic portrait' : query.trim();
    final requestedPage = randomDiscovery ? _random.nextInt(35) + 1 : page;
    final cacheKey = '$cleanQuery|p$requestedPage';

    if (!randomDiscovery &&
        !forceRefresh &&
        _memoryCache.containsKey(cacheKey)) {
      return _memoryCache[cacheKey]!;
    }

    final apiKey = await getApiKey();

    try {
      final uri = Uri.https('api.pexels.com', '/v1/search', {
        'query': cleanQuery,
        'page': '$requestedPage',
        'per_page': '$pageSize',
        'orientation': 'portrait',
      });

      final response = await http.get(
        uri,
        headers: {'Authorization': apiKey},
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        return PexelsFetchResponse(
          items: const [],
          page: requestedPage,
          totalPages: requestedPage,
          totalResults: 0,
          error: 'Pexels returned HTTP ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['photos'] is! List) {
        return PexelsFetchResponse(
          items: const [],
          page: requestedPage,
          totalPages: requestedPage,
          totalResults: 0,
          error: 'Unexpected Pexels API response format.',
        );
      }

      final results = <WallpaperItem>[];
      for (final raw in decoded['photos'] as List<dynamic>) {
        if (raw is Map) {
          final item = WallpaperItem.fromPexelsJson(
            Map<String, dynamic>.from(raw),
            category: categoryLabel,
          );
          if (item.large2xUrl.isNotEmpty) {
            results.add(item);
          }
        }
      }

      final totalResults = (decoded['total_results'] as num?)?.toInt() ?? 0;
      final calculatedTotalPages = (totalResults / pageSize).ceil();
      final totalPages =
          calculatedTotalPages > 0 ? calculatedTotalPages : requestedPage;

      final result = PexelsFetchResponse(
        items: results,
        page: requestedPage,
        totalPages: totalPages,
        totalResults: totalResults,
      );

      if (!randomDiscovery && results.isNotEmpty) {
        _memoryCache[cacheKey] = result;
      }
      return result;
    } catch (e) {
      return PexelsFetchResponse(
        items: const [],
        page: requestedPage,
        totalPages: requestedPage,
        totalResults: 0,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
}