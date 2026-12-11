class WallpaperItem {
  final String id;
  final String title;
  final String category;
  final String photographer;
  final String large2xUrl;
  final String portraitUrl;
  final String mediumUrl;
  final String? localFilePath;
  final String resolutionLabel;

  const WallpaperItem({
    required this.id,
    required this.title,
    required this.category,
    required this.photographer,
    required this.large2xUrl,
    required this.portraitUrl,
    required this.mediumUrl,
    this.localFilePath,
    this.resolutionLabel = '4K UHD',
  });

  factory WallpaperItem.fromPexelsJson(
    Map<String, dynamic> photo, {
    required String category,
  }) {
    final src = (photo['src'] as Map<String, dynamic>?) ?? {};
    final alt = (photo['alt'] as String?)?.trim();
    final photographer =
        (photo['photographer'] as String?)?.trim() ?? 'Vitra Studio';
    final id = photo['id'].toString();

    final cleanTitle = (alt != null && alt.isNotEmpty)
        ? (alt.length > 26 ? '${alt.substring(0, 26).trim()}…' : alt)
        : '$category #$id';

    return WallpaperItem(
      id: id,
      title: cleanTitle,
      category: category,
      photographer: photographer,
      large2xUrl: (src['large2x'] as String?) ??
          (src['original'] as String?) ??
          (src['portrait'] as String?) ??
          '',
      portraitUrl: (src['portrait'] as String?) ??
          (src['large2x'] as String?) ??
          '',
      mediumUrl: (src['medium'] as String?) ??
          (src['portrait'] as String?) ??
          '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'photographer': photographer,
        'large2xUrl': large2xUrl,
        'portraitUrl': portraitUrl,
        'mediumUrl': mediumUrl,
        'localFilePath': localFilePath,
        'resolutionLabel': resolutionLabel,
      };

  factory WallpaperItem.fromJson(Map<String, dynamic> json) => WallpaperItem(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        photographer: (json['photographer'] as String?) ?? 'Vitra Studio',
        large2xUrl: json['large2xUrl'] as String,
        portraitUrl: json['portraitUrl'] as String,
        mediumUrl: json['mediumUrl'] as String,
        localFilePath: json['localFilePath'] as String?,
        resolutionLabel: (json['resolutionLabel'] as String?) ?? '4K UHD',
      );

  WallpaperItem copyWith({String? localFilePath}) => WallpaperItem(
        id: id,
        title: title,
        category: category,
        photographer: photographer,
        large2xUrl: large2xUrl,
        portraitUrl: portraitUrl,
        mediumUrl: mediumUrl,
        localFilePath: localFilePath ?? this.localFilePath,
        resolutionLabel: resolutionLabel,
      );
}

class WallpaperPack {
  final String id;
  final String title;
  final String subtitle;
  final String query;
  final String fallbackCoverUrl;

  const WallpaperPack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.query,
    required this.fallbackCoverUrl,
  });
}

class AutoRotateRule {
  final String id;
  final String name;
  final String scheduleText;
  final String packName;
  final bool isEnabled;
  final bool isActiveNow;

  const AutoRotateRule({
    required this.id,
    required this.name,
    required this.scheduleText,
    required this.packName,
    required this.isEnabled,
    this.isActiveNow = false,
  });

  AutoRotateRule copyWith({
    String? name,
    String? scheduleText,
    String? packName,
    bool? isEnabled,
    bool? isActiveNow,
  }) {
    return AutoRotateRule(
      id: id,
      name: name ?? this.name,
      scheduleText: scheduleText ?? this.scheduleText,
      packName: packName ?? this.packName,
      isEnabled: isEnabled ?? this.isEnabled,
      isActiveNow: isActiveNow ?? this.isActiveNow,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'scheduleText': scheduleText,
        'packName': packName,
        'isEnabled': isEnabled,
        'isActiveNow': isActiveNow,
      };

  factory AutoRotateRule.fromJson(Map<String, dynamic> json) => AutoRotateRule(
        id: json['id'] as String,
        name: json['name'] as String,
        scheduleText: json['scheduleText'] as String,
        packName: json['packName'] as String,
        isEnabled: json['isEnabled'] as bool,
        isActiveNow: (json['isActiveNow'] as bool?) ?? false,
      );
}