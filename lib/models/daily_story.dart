import '../features/stories/models/daily_story_slide.dart';
import '../features/stories/models/story_background_config.dart';
import '../features/stories/models/story_palette.dart';

class DailyStory {
  final String id;
  final String title;
  final String? description;
  final String? coverImageUrl;
  final List<String> images;
  final String? category;
  final String? place;
  final List<String> phases;
  final String? coverBackgroundColor;
  final String? coverTextColor;
  final List<StoryPalette> colorPalettes;
  final StoryBackgroundMode backgroundMode;
  final StoryBackgroundStyle backgroundStyle;
  final bool isPublished;
  final int sortOrder;
  final int contentVersion;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<DailyStorySlide> slides;

  DailyStory({
    required this.id,
    required this.title,
    this.description,
    this.coverImageUrl,
    required this.images,
    this.category,
    this.place,
    required this.phases,
    this.coverBackgroundColor,
    this.coverTextColor,
    this.colorPalettes = const [],
    this.backgroundMode = StoryBackgroundMode.random,
    this.backgroundStyle = StoryBackgroundStyle.organicShapes,
    this.isPublished = true,
    this.sortOrder = 0,
    this.contentVersion = 1,
    this.createdAt,
    this.updatedAt,
    this.slides = const [],
  });

  /// True when this story uses the new 4-layer relational architecture.
  bool get isVersion2 => contentVersion >= 2;

  /// True when this story uses the legacy full-screen image array renderer.
  bool get isLegacy => !isVersion2;

  DailyStory copyWith({
    String? id,
    String? title,
    String? description,
    String? coverImageUrl,
    List<String>? images,
    String? category,
    String? place,
    List<String>? phases,
    String? coverBackgroundColor,
    String? coverTextColor,
    List<StoryPalette>? colorPalettes,
    StoryBackgroundMode? backgroundMode,
    StoryBackgroundStyle? backgroundStyle,
    bool? isPublished,
    int? sortOrder,
    int? contentVersion,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<DailyStorySlide>? slides,
  }) {
    return DailyStory(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      images: images ?? this.images,
      category: category ?? this.category,
      place: place ?? this.place,
      phases: phases ?? this.phases,
      coverBackgroundColor: coverBackgroundColor ?? this.coverBackgroundColor,
      coverTextColor: coverTextColor ?? this.coverTextColor,
      colorPalettes: colorPalettes ?? this.colorPalettes,
      backgroundMode: backgroundMode ?? this.backgroundMode,
      backgroundStyle: backgroundStyle ?? this.backgroundStyle,
      isPublished: isPublished ?? this.isPublished,
      sortOrder: sortOrder ?? this.sortOrder,
      contentVersion: contentVersion ?? this.contentVersion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      slides: slides ?? this.slides,
    );
  }

  static List<StoryPalette> _parsePalettes(dynamic raw) {
    if (raw == null) return const [];
    if (raw is Map) {
      return [StoryPalette.fromJson(Map<String, dynamic>.from(raw))];
    }
    if (raw is List) {
      final out = <StoryPalette>[];
      for (final item in raw) {
        if (item is Map) {
          out.add(StoryPalette.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      return out;
    }
    return const [];
  }

  static List<String> _parseStringList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .map((e) => e?.toString() ?? '')
        .where((s) => s.trim().isNotEmpty)
        .toList();
  }

  factory DailyStory.fromJson(Map<String, dynamic> json) {
    final parsedSlides = <DailyStorySlide>[];
    final rawSlides = json['daily_story_slides'] ?? json['slides'];
    if (rawSlides is List) {
      for (final item in rawSlides) {
        if (item is Map) {
          parsedSlides.add(
            DailyStorySlide.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
      parsedSlides.sort((a, b) => a.slideOrder.compareTo(b.slideOrder));
    }

    return DailyStory(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      coverImageUrl: json['cover_image_url']?.toString(),
      images: _parseStringList(json['images']),
      category: json['category']?.toString(),
      place: json['place']?.toString(),
      phases: _parseStringList(json['phases']),
      coverBackgroundColor: json['cover_background_color']?.toString(),
      coverTextColor: json['cover_text_color']?.toString(),
      colorPalettes: _parsePalettes(json['color_palette']),
      backgroundMode: StoryBackgroundMode.fromString(
        json['background_mode']?.toString(),
      ),
      backgroundStyle: StoryBackgroundStyle.fromString(
        json['background_style']?.toString(),
      ),
      isPublished: json['is_published'] is bool
          ? json['is_published'] as bool
          : parsedSlides.isEmpty, // fail closed for v2 stories lacking explicit flag
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      contentVersion: (json['content_version'] as num?)?.toInt() ?? 1,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      slides: parsedSlides,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      if (description != null) 'description': description,
      'cover_image_url': coverImageUrl,
      'images': images,
      'category': category,
      'place': place,
      'phases': phases,
      if (coverBackgroundColor != null)
        'cover_background_color': coverBackgroundColor,
      if (coverTextColor != null) 'cover_text_color': coverTextColor,
      if (colorPalettes.isNotEmpty)
        'color_palette': colorPalettes.length == 1
            ? colorPalettes.first.toJson()
            : colorPalettes.map((p) => p.toJson()).toList(),
      'background_mode': backgroundMode.toDbValue(),
      'background_style': backgroundStyle.toDbValue(),
      'is_published': isPublished,
      'sort_order': sortOrder,
      'content_version': contentVersion,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (slides.isNotEmpty) 'slides': slides.map((s) => s.toJson()).toList(),
    };
  }
}
