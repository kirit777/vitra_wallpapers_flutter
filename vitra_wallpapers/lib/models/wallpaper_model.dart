class WallpaperItem {
  final String id;
  final String title;
  final String category;
  final String photographer;
  final String photographerUrl;
  final String photoUrl;
  final String large2xUrl;
  final String portraitUrl;
  final String mediumUrl;
  final String? localFilePath;
  final String resolutionLabel;
  final String source;
  final List<String> colors;

  const WallpaperItem({
    required this.id,
    required this.title,
    required this.category,
    required this.photographer,
    this.photographerUrl = 'https://www.pexels.com',
    this.photoUrl = 'https://www.pexels.com',
    required this.large2xUrl,
    required this.portraitUrl,
    required this.mediumUrl,
    this.localFilePath,
    this.resolutionLabel = '4K UHD',
    this.source = 'Pexels',
    this.colors = const ['#0E1424', '#7CB2FF', '#9B7BFF'],
  });

  factory WallpaperItem.fromPexelsJson(
    Map<String, dynamic> photo, {
    required String category,
  }) {
    final src = photo['src'] is Map
        ? Map<String, dynamic>.from(photo['src'] as Map)
        : const <String, dynamic>{};

    final id = (photo['id'] ?? '').toString();
    final alt = (photo['alt'] ?? '').toString().trim();
    final photographer =
        (photo['photographer'] ?? 'Pexels Photographer').toString().trim();
    final photographerUrl =
        (photo['photographer_url'] ?? 'https://www.pexels.com').toString();
    final photoUrl = (photo['url'] ?? 'https://www.pexels.com').toString();
    final avgColor = (photo['avg_color'] ?? '#141B2D').toString();

    final width = (photo['width'] as num?)?.toInt() ?? 0;
    final height = (photo['height'] as num?)?.toInt() ?? 0;
    final resTag = (width >= 3000 || height >= 3000) ? '4K UHD' : 'HD+';

    final portrait =
        (src['portrait'] ?? src['large'] ?? src['medium'] ?? '').toString();
    final large2x = (src['large2x'] ?? src['original'] ?? portrait).toString();
    final medium = (src['medium'] ?? portrait).toString();

    final cleanTitle = alt.isNotEmpty
        ? (alt.length > 34 ? '${alt.substring(0, 34).trim()}…' : alt)
        : '$category #$id';

    return WallpaperItem(
      id: id,
      title: cleanTitle,
      category: category,
      photographer: photographer,
      photographerUrl: photographerUrl,
      photoUrl: photoUrl,
      large2xUrl: large2x,
      portraitUrl: portrait.isNotEmpty ? portrait : large2x,
      mediumUrl: medium.isNotEmpty ? medium : portrait,
      resolutionLabel: resTag,
      source: 'Pexels',
      colors: [avgColor, '#0E1424', '#7CB2FF'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'photographer': photographer,
        'photographerUrl': photographerUrl,
        'photoUrl': photoUrl,
        'large2xUrl': large2xUrl,
        'portraitUrl': portraitUrl,
        'mediumUrl': mediumUrl,
        'localFilePath': localFilePath,
        'resolutionLabel': resolutionLabel,
        'source': source,
        'colors': colors,
      };

  factory WallpaperItem.fromJson(Map<String, dynamic> json) => WallpaperItem(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        photographer: (json['photographer'] as String?) ?? 'Pexels Photographer',
        photographerUrl:
            (json['photographerUrl'] as String?) ?? 'https://www.pexels.com',
        photoUrl: (json['photoUrl'] as String?) ?? 'https://www.pexels.com',
        large2xUrl: json['large2xUrl'] as String,
        portraitUrl: json['portraitUrl'] as String,
        mediumUrl: json['mediumUrl'] as String,
        localFilePath: json['localFilePath'] as String?,
        resolutionLabel: (json['resolutionLabel'] as String?) ?? '4K UHD',
        source: (json['source'] as String?) ?? 'Pexels',
        colors: (json['colors'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const ['#0E1424', '#7CB2FF'],
      );

  WallpaperItem copyWith({
    String? title,
    String? localFilePath,
  }) =>
      WallpaperItem(
        id: id,
        title: title ?? this.title,
        category: category,
        photographer: photographer,
        photographerUrl: photographerUrl,
        photoUrl: photoUrl,
        large2xUrl: large2xUrl,
        portraitUrl: portraitUrl,
        mediumUrl: mediumUrl,
        localFilePath: localFilePath ?? this.localFilePath,
        resolutionLabel: resolutionLabel,
        source: source,
        colors: colors,
      );
}

class WallpaperPack {
  final String id;
  final String title;
  final String subtitle;
  final String query;
  final bool isBold;
  final int accentHex;
  final int secondaryHex;

  const WallpaperPack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.query,
    this.isBold = false,
    required this.accentHex,
    required this.secondaryHex,
  });
}

class AutoRotateRule {
  final String id;
  final String name;
  /// ISO weekdays: 1 = Mon, 2 = Tue, ..., 7 = Sun (matches DateTime.weekday)
  final List<int> weekdays;
  final bool allDay;
  /// Minutes since midnight (0..1439)
  final int startMinutes;
  final int endMinutes;
  /// Rotation interval when the rule has multiple images (in minutes)
  final int intervalMinutes;
  /// 1 = Home Screen, 2 = Lock Screen, 3 = Both
  final int targetLocation;
  final List<WallpaperItem> wallpapers;
  final int currentIndex;
  final int lastAppliedAtMs;
  final bool isEnabled;

  const AutoRotateRule({
    required this.id,
    required this.name,
    required this.weekdays,
    this.allDay = true,
    this.startMinutes = 540,
    this.endMinutes = 1080,
    this.intervalMinutes = 60,
    this.targetLocation = 3,
    this.wallpapers = const [],
    this.currentIndex = 0,
    this.lastAppliedAtMs = 0,
    this.isEnabled = true,
  });

  bool matchesTime(DateTime now) {
    if (!weekdays.contains(now.weekday)) return false;
    if (allDay) return true;

    final nowMin = now.hour * 60 + now.minute;
    if (startMinutes <= endMinutes) {
      return nowMin >= startMinutes && nowMin < endMinutes;
    }
    return nowMin >= startMinutes || nowMin < endMinutes;
  }

  String get daysSummary {
    if (weekdays.length == 7) return 'Every Day';
    final sorted = List<int>.from(weekdays)..sort();
    if (sorted.length == 5 && sorted.first == 1 && sorted.last == 5) {
      return 'Mon–Fri';
    }
    if (sorted.length == 2 && sorted[0] == 6 && sorted[1] == 7) {
      return 'Sat–Sun';
    }
    const labels = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return sorted.map((d) => labels[d.clamp(1, 7)]).join(', ');
  }

  String get timeSummary {
    if (allDay) return 'All Day';
    return '${formatMinutes(startMinutes)} – ${formatMinutes(endMinutes)}';
  }

  String get intervalSummary {
    if (intervalMinutes < 60) return 'Every ${intervalMinutes}m';
    if (intervalMinutes == 1440) return 'Daily';
    final hrs = intervalMinutes ~/ 60;
    return 'Every ${hrs}hr';
  }

  String get targetSummary => switch (targetLocation) {
        1 => 'Home',
        2 => 'Lock',
        _ => 'Home & Lock',
      };

  String get scheduleText => '$daysSummary • $timeSummary • $intervalSummary';

  static String formatMinutes(int totalMinutes) {
    final normalized = totalMinutes.clamp(0, 1439);
    final h24 = normalized ~/ 60;
    final m = normalized % 60;
    final period = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 == 0 ? 12 : (h24 > 12 ? h24 - 12 : h24);
    final mm = m.toString().padLeft(2, '0');
    return '$h12:$mm $period';
  }

  AutoRotateRule copyWith({
    String? name,
    List<int>? weekdays,
    bool? allDay,
    int? startMinutes,
    int? endMinutes,
    int? intervalMinutes,
    int? targetLocation,
    List<WallpaperItem>? wallpapers,
    int? currentIndex,
    int? lastAppliedAtMs,
    bool? isEnabled,
  }) {
    return AutoRotateRule(
      id: id,
      name: name ?? this.name,
      weekdays: weekdays ?? this.weekdays,
      allDay: allDay ?? this.allDay,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      targetLocation: targetLocation ?? this.targetLocation,
      wallpapers: wallpapers ?? this.wallpapers,
      currentIndex: currentIndex ?? this.currentIndex,
      lastAppliedAtMs: lastAppliedAtMs ?? this.lastAppliedAtMs,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'weekdays': weekdays,
        'allDay': allDay,
        'startMinutes': startMinutes,
        'endMinutes': endMinutes,
        'intervalMinutes': intervalMinutes,
        'targetLocation': targetLocation,
        'wallpapers': wallpapers.map((w) => w.toJson()).toList(),
        'currentIndex': currentIndex,
        'lastAppliedAtMs': lastAppliedAtMs,
        'isEnabled': isEnabled,
      };

  factory AutoRotateRule.fromJson(Map<String, dynamic> json) {
    final rawDays = (json['weekdays'] as List<dynamic>?)
            ?.map((e) => (e as num).toInt())
            .toList() ??
        const [1, 2, 3, 4, 5, 6, 7];

    final rawWalls = (json['wallpapers'] as List<dynamic>?)
            ?.map((e) => WallpaperItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        const <WallpaperItem>[];

    return AutoRotateRule(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Custom Rule').toString(),
      weekdays: rawDays,
      allDay: (json['allDay'] as bool?) ?? true,
      startMinutes: (json['startMinutes'] as num?)?.toInt() ?? 540,
      endMinutes: (json['endMinutes'] as num?)?.toInt() ?? 1080,
      intervalMinutes: (json['intervalMinutes'] as num?)?.toInt() ?? 60,
      targetLocation: (json['targetLocation'] as num?)?.toInt() ?? 3,
      wallpapers: rawWalls,
      currentIndex: (json['currentIndex'] as num?)?.toInt() ?? 0,
      lastAppliedAtMs: (json['lastAppliedAtMs'] as num?)?.toInt() ?? 0,
      isEnabled: (json['isEnabled'] as bool?) ?? true,
    );
  }
}