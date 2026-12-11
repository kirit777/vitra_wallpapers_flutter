import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/wallpaper_model.dart';

class PexelsService {
  static const String defaultApiKey = 'YOUR_PEXELS_API_KEY';
  static const String apiKeyPrefKey = 'pexely7rBIvKfoLGSCqcwTUson4pU687JqoSS9N2xHMWboQO0luWlGIbcr707s_api_key';

  static final Random _random = Random();

  static const List<String> discoverCategories = [
    'All',
    'Liquid Glass',
    'Anime',
    'Marvel',
    'Cyberpunk',
    'Minimal',
    'Aurora',
  ];

  static const List<WallpaperPack> curatedPacks = [
    WallpaperPack(
      id: 'anime_worlds',
      title: 'Anime Worlds',
      subtitle: '24 Animated & Neon Scenes',
      query: 'neon tokyo night anime aesthetic',
      fallbackCoverUrl:
          'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?w=800&auto=format&fit=crop',
    ),
    WallpaperPack(
      id: 'marvel_heroes',
      title: 'Marvel & Heroes',
      subtitle: '18 Cosmic & Dark Editions',
      query: 'cosmic galaxy nebula dark hero',
      fallbackCoverUrl:
          'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?w=800&auto=format&fit=crop',
    ),
    WallpaperPack(
      id: 'cyberpunk_scifi',
      title: 'Cyberpunk & Sci-Fi',
      subtitle: '32 Neon & Futuristic 4K',
      query: 'cyberpunk neon city dark rain',
      fallbackCoverUrl:
          'https://images.unsplash.com/photo-1519608487953-e999c86e7455?w=800&auto=format&fit=crop',
    ),
    WallpaperPack(
      id: 'nature_aurora',
      title: 'Nature & Aurora',
      subtitle: '28 4K Landscapes',
      query: 'northern lights aurora night sky',
      fallbackCoverUrl:
          'https://images.unsplash.com/photo-1531366936337-7c912a4589a7?w=800&auto=format&fit=crop',
    ),
    WallpaperPack(
      id: 'optical_glass',
      title: 'Optical Glass Series',
      subtitle: '20 Liquid 4K Wallpapers',
      query: 'abstract liquid glass 3d dark',
      fallbackCoverUrl:
          'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800&auto=format&fit=crop',
    ),
    WallpaperPack(
      id: 'nordic_minimal',
      title: 'Nordic Minimal',
      subtitle: '16 Architectural Studies',
      query: 'minimal fog monolith architecture',
      fallbackCoverUrl:
          'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=800&auto=format&fit=crop',
    ),
    WallpaperPack(
      id: 'obsidian_mercury',
      title: 'Obsidian & Mercury',
      subtitle: '18 OLED Dark Abstracts',
      query: 'black liquid metal abstract wave',
      fallbackCoverUrl:
          'https://images.unsplash.com/photo-1614850523459-c2f4c699c52e?w=800&auto=format&fit=crop',
    ),
    WallpaperPack(
      id: 'chromatic_refractions',
      title: 'Chromatic Refractions',
      subtitle: '22 Prism & Light Renders',
      query: 'prism light refraction dark glass',
      fallbackCoverUrl:
          'https://images.unsplash.com/photo-1557672172-298e090bd0f1?w=800&auto=format&fit=crop',
    ),
  ];

  static final List<WallpaperItem> _fallbackWallpapers = [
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
      id: 'fb_tokyo_twilight',
      title: 'Tokyo Twilight',
      category: 'Anime',
      photographer: 'Vitra Studio',
      large2xUrl:
          'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?w=800&auto=format&fit=crop',
      portraitUrl:
          'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?w=800&auto=format&fit=crop',
      mediumUrl:
          'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?w=800&auto=format&fit=crop',
    ),
    const WallpaperItem(
      id: 'fb_multiverse_core',
      title: 'Multiverse Core',
      category: 'Marvel',
      photographer: 'Vitra Studio',
      large2xUrl:
          'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?w=800&auto=format&fit=crop',
      portraitUrl:
          'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?w=800&auto=format&fit=crop',
      mediumUrl:
          'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?w=800&auto=format&fit=crop',
    ),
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
      id: 'fb_frost_glass',
      title: 'Frost Glass',
      category: 'Minimal',
      photographer: 'Vitra Studio',
      large2xUrl:
          'https://images.unsplash.com/photo-1557672172-298e090bd0f1?w=800&auto=format&fit=crop',
      portraitUrl:
          'https://images.unsplash.com/photo-1557672172-298e090bd0f1?w=800&auto=format&fit=crop',
      mediumUrl:
          'https://images.unsplash.com/photo-1557672172-298e090bd0f1?w=800&auto=format&fit=crop',
    ),
    const WallpaperItem(
      id: 'fb_neon_rain',
      title: 'Neon Rain',
      category: 'Cyberpunk',
      photographer: 'Vitra Studio',
      large2xUrl:
          'https://images.unsplash.com/photo-1519608487953-e999c86e7455?w=800&auto=format&fit=crop',
      portraitUrl:
          'https://images.unsplash.com/photo-1519608487953-e999c86e7455?w=800&auto=format&fit=crop',
      mediumUrl:
          'https://images.unsplash.com/photo-1519608487953-e999c86e7455?w=800&auto=format&fit=crop',
    ),
    const WallpaperItem(
      id: 'fb_arctic_aurora',
      title: 'Arctic Aurora',
      category: 'Aurora',
      photographer: 'Vitra Studio',
      large2xUrl:
          'https://images.unsplash.com/photo-1531366936337-7c912a4589a7?w=800&auto=format&fit=crop',
      portraitUrl:
          'https://images.unsplash.com/photo-1531366936337-7c912a4589a7?w=800&auto=format&fit=crop',
      mediumUrl:
          'https://images.unsplash.com/photo-1531366936337-7c912a4589a7?w=800&auto=format&fit=crop',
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
    const WallpaperItem(
      id: 'fb_deep_nebula',
      title: 'Deep Nebula',
      category: 'Marvel',
      photographer: 'Vitra Studio',
      large2xUrl:
          'https://images.unsplash.com/photo-1506703719100-a0f3a48c0f86?w=800&auto=format&fit=crop',
      portraitUrl:
          'https://images.unsplash.com/photo-1506703719100-a0f3a48c0f86?w=800&auto=format&fit=crop',
      mediumUrl:
          'https://images.unsplash.com/photo-1506703719100-a0f3a48c0f86?w=800&auto=format&fit=crop',
    ),
    const WallpaperItem(
      id: 'fb_obsidian_wave',
      title: 'Obsidian Wave',
      category: 'Liquid Glass',
      photographer: 'Vitra Studio',
      large2xUrl:
          'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=800&auto=format&fit=crop',
      portraitUrl:
          'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=800&auto=format&fit=crop',
      mediumUrl:
          'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=800&auto=format&fit=crop',
    ),
    const WallpaperItem(
      id: 'fb_cyber_alley',
      title: 'Cyber Alley',
      category: 'Cyberpunk',
      photographer: 'Vitra Studio',
      large2xUrl:
          'https://images.unsplash.com/photo-1514565131-fce0801e5785?w=800&auto=format&fit=crop',
      portraitUrl:
          'https://images.unsplash.com/photo-1514565131-fce0801e5785?w=800&auto=format&fit=crop',
      mediumUrl:
          'https://images.unsplash.com/photo-1514565131-fce0801e5785?w=800&auto=format&fit=crop',
    ),
  ];

  static String mapCategoryToQuery(String category) {
    switch (category) {
      case 'All':
        return 'dark abstract liquid glass 4k wallpaper';
      case 'Liquid Glass':
        return 'liquid glass 3d abstract dark';
      case 'Anime':
        return 'tokyo neon night aesthetic';
      case 'Marvel':
        return 'galaxy nebula dark space';
      case 'Cyberpunk':
        return 'cyberpunk neon city rain';
      case 'Minimal':
        return 'dark minimal architecture fog';
      case 'Aurora':
        return 'northern lights aurora borealis';
      default:
        return category;
    }
  }

  static Future<String> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(apiKeyPrefKey)?.trim();
    if (saved != null && saved.isNotEmpty) {
      return saved;
    }
    return defaultApiKey;
  }

  static Future<List<WallpaperItem>> fetchWallpapers({
    required String query,
    required String categoryLabel,
    int page = 1,
    bool randomDiscovery = false,
  }) async {
    final resolvedPage = randomDiscovery ? _random.nextInt(35) + 1 : page;
    final apiKey = await getApiKey();

    if (apiKey.isEmpty || apiKey == defaultApiKey) {
      return _getFallbacksForCategory(categoryLabel, resolvedPage);
    }

    final uri = Uri.parse(
      'https://api.pexels.com/v1/search?query=${Uri.encodeComponent(query)}&per_page=20&page=$resolvedPage',
    );

    try {
      final response = await http
          .get(uri, headers: {'Authorization': apiKey})
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final photos = (decoded['photos'] as List<dynamic>?) ?? [];
        if (photos.isNotEmpty) {
          return photos
              .map(
                (item) => WallpaperItem.fromPexelsJson(
                  item as Map<String, dynamic>,
                  category: categoryLabel,
                ),
              )
              .where((w) => w.large2xUrl.isNotEmpty)
              .toList();
        }
      }
    } catch (_) {
      // Offline or API error: seamlessly serve Unsplash fallback gallery
    }

    return _getFallbacksForCategory(categoryLabel, resolvedPage);
  }

  static List<WallpaperItem> _getFallbacksForCategory(String category, int page) {
    List<WallpaperItem> filtered;
    if (category == 'All' || category.isEmpty) {
      filtered = List<WallpaperItem>.from(_fallbackWallpapers);
    } else {
      filtered = _fallbackWallpapers
          .where((w) => w.category.toLowerCase().contains(category.toLowerCase()))
          .toList();
      if (filtered.length < 4) {
        filtered = [
          ...filtered,
          ..._fallbackWallpapers.where((w) => !filtered.contains(w)),
        ];
      }
    }

    if (page > 1) {
      final offset = (page * 3) % filtered.length;
      final rotated = [
        ...filtered.sublist(offset),
        ...filtered.sublist(0, offset),
      ];
      return rotated
          .map(
            (w) => WallpaperItem(
              id: '${w.id}_p$page',
              title: w.title,
              category: w.category,
              photographer: w.photographer,
              large2xUrl: w.large2xUrl,
              portraitUrl: w.portraitUrl,
              mediumUrl: w.mediumUrl,
            ),
          )
          .toList();
    }

    return filtered;
  }

  static WallpaperItem get featuredHero => _fallbackWallpapers.first;
}