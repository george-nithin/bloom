import 'package:flutter/material.dart';
import 'story_background_config.dart';

/// Semantic purpose of a Daily Story v2 slide.
enum StorySlideType {
  cover,
  introduction,
  content,
  explanation,
  tips,
  mythFact,
  warning,
  summary,
  disclaimer;

  static StorySlideType fromString(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'cover':
        return StorySlideType.cover;
      case 'introduction':
        return StorySlideType.introduction;
      case 'explanation':
        return StorySlideType.explanation;
      case 'tips':
        return StorySlideType.tips;
      case 'myth_fact':
      case 'mythfact':
        return StorySlideType.mythFact;
      case 'warning':
        return StorySlideType.warning;
      case 'summary':
        return StorySlideType.summary;
      case 'disclaimer':
        return StorySlideType.disclaimer;
      case 'content':
      default:
        return StorySlideType.content;
    }
  }

  String toDbValue() {
    switch (this) {
      case StorySlideType.cover:
        return 'cover';
      case StorySlideType.introduction:
        return 'introduction';
      case StorySlideType.content:
        return 'content';
      case StorySlideType.explanation:
        return 'explanation';
      case StorySlideType.tips:
        return 'tips';
      case StorySlideType.mythFact:
        return 'myth_fact';
      case StorySlideType.warning:
        return 'warning';
      case StorySlideType.summary:
        return 'summary';
      case StorySlideType.disclaimer:
        return 'disclaimer';
    }
  }
}

/// Composition layout for a Daily Story v2 slide.
enum StoryLayoutType {
  illustrationTop,
  illustrationCenter,
  illustrationBottom,
  illustrationFull,
  textOnly,
  titleCover,
  splitContent;

  static StoryLayoutType fromString(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'illustration_center':
        return StoryLayoutType.illustrationCenter;
      case 'illustration_bottom':
        return StoryLayoutType.illustrationBottom;
      case 'illustration_full':
        return StoryLayoutType.illustrationFull;
      case 'text_only':
        return StoryLayoutType.textOnly;
      case 'title_cover':
        return StoryLayoutType.titleCover;
      case 'split_content':
        return StoryLayoutType.splitContent;
      case 'illustration_top':
      default:
        return StoryLayoutType.illustrationTop;
    }
  }

  String toDbValue() {
    switch (this) {
      case StoryLayoutType.illustrationTop:
        return 'illustration_top';
      case StoryLayoutType.illustrationCenter:
        return 'illustration_center';
      case StoryLayoutType.illustrationBottom:
        return 'illustration_bottom';
      case StoryLayoutType.illustrationFull:
        return 'illustration_full';
      case StoryLayoutType.textOnly:
        return 'text_only';
      case StoryLayoutType.titleCover:
        return 'title_cover';
      case StoryLayoutType.splitContent:
        return 'split_content';
    }
  }
}

/// Structured content block types for `daily_story_slides.content_blocks`.
///
/// Documented JSON schema (array of block objects):
/// - `{"type": "paragraph", "text": "..."}`
/// - `{"type": "subheading", "text": "..."}`
/// - `{"type": "bullet_list", "items": ["...", "..."]}`
/// - `{"type": "numbered_list", "items": ["...", "..."]}`
/// - `{"type": "highlight", "title": "...", "text": "..."}`
/// - `{"type": "warning", "title": "...", "text": "..."}`
/// - `{"type": "takeaway", "title": "...", "text": "..."}`
enum StoryContentBlockType {
  paragraph,
  subheading,
  bulletList,
  numberedList,
  highlight,
  warning,
  takeaway;

  static StoryContentBlockType? tryParse(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'paragraph':
        return StoryContentBlockType.paragraph;
      case 'subheading':
      case 'heading':
        return StoryContentBlockType.subheading;
      case 'bullet_list':
      case 'bullets':
        return StoryContentBlockType.bulletList;
      case 'numbered_list':
      case 'numbered':
        return StoryContentBlockType.numberedList;
      case 'highlight':
      case 'callout':
      case 'info':
        return StoryContentBlockType.highlight;
      case 'warning':
      case 'alert':
        return StoryContentBlockType.warning;
      case 'takeaway':
      case 'key_takeaway':
        return StoryContentBlockType.takeaway;
      default:
        return null;
    }
  }

  String toDbValue() {
    switch (this) {
      case StoryContentBlockType.paragraph:
        return 'paragraph';
      case StoryContentBlockType.subheading:
        return 'subheading';
      case StoryContentBlockType.bulletList:
        return 'bullet_list';
      case StoryContentBlockType.numberedList:
        return 'numbered_list';
      case StoryContentBlockType.highlight:
        return 'highlight';
      case StoryContentBlockType.warning:
        return 'warning';
      case StoryContentBlockType.takeaway:
        return 'takeaway';
    }
  }
}

@immutable
class StoryContentBlock {
  final StoryContentBlockType type;
  final String? title;
  final String? text;
  final List<String> items;

  const StoryContentBlock({
    required this.type,
    this.title,
    this.text,
    this.items = const [],
  });

  bool get hasRenderableContent {
    if ((text ?? '').trim().isNotEmpty) return true;
    if ((title ?? '').trim().isNotEmpty) return true;
    return items.any((item) => item.trim().isNotEmpty);
  }

  static StoryContentBlock? tryFromJson(dynamic raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final parsedType = StoryContentBlockType.tryParse(map['type']?.toString());
    if (parsedType == null) return null;

    final items = <String>[];
    final rawItems = map['items'];
    if (rawItems is List) {
      for (final item in rawItems) {
        final str = item?.toString().trim() ?? '';
        if (str.isNotEmpty) items.add(str);
      }
    }

    final block = StoryContentBlock(
      type: parsedType,
      title: map['title']?.toString().trim(),
      text: map['text']?.toString().trim(),
      items: items,
    );
    return block.hasRenderableContent ? block : null;
  }

  Map<String, dynamic> toJson() => {
        'type': type.toDbValue(),
        if (title != null && title!.isNotEmpty) 'title': title,
        if (text != null && text!.isNotEmpty) 'text': text,
        if (items.isNotEmpty) 'items': items,
      };
}

@immutable
class StorySourceReference {
  final String title;
  final String? url;
  final String? publisher;

  const StorySourceReference({
    required this.title,
    this.url,
    this.publisher,
  });

  static StorySourceReference? tryFromJson(dynamic raw) {
    if (raw is String && raw.trim().isNotEmpty) {
      return StorySourceReference(title: raw.trim());
    }
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      final title = (map['title'] ?? map['label'] ?? '').toString().trim();
      if (title.isEmpty) return null;
      return StorySourceReference(
        title: title,
        url: map['url']?.toString().trim(),
        publisher: map['publisher']?.toString().trim(),
      );
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        if (url != null && url!.isNotEmpty) 'url': url,
        if (publisher != null && publisher!.isNotEmpty) 'publisher': publisher,
      };
}

/// Individual slide record mapped to `public.daily_story_slides`.
@immutable
class DailyStorySlide {
  final String id;
  final String storyId;
  final int slideOrder;
  final String? heading;
  final String? content;
  final List<StoryContentBlock> contentBlocks;
  final String? illustrationUrl;
  final String? illustrationAlt;
  final String illustrationAlignment;
  final double illustrationScale;
  final String? backgroundColor;
  final StoryBackgroundStyle? backgroundStyle;
  final StoryBackgroundConfig backgroundConfig;
  final String? textColor;
  final StoryLayoutType layoutType;
  final StorySlideType slideType;
  final int? durationSeconds;
  final List<StorySourceReference> sourceReferences;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DailyStorySlide({
    required this.id,
    required this.storyId,
    required this.slideOrder,
    this.heading,
    this.content,
    this.contentBlocks = const [],
    this.illustrationUrl,
    this.illustrationAlt,
    this.illustrationAlignment = 'center',
    this.illustrationScale = 1.0,
    this.backgroundColor,
    this.backgroundStyle,
    this.backgroundConfig = const StoryBackgroundConfig(),
    this.textColor,
    this.layoutType = StoryLayoutType.illustrationTop,
    this.slideType = StorySlideType.content,
    this.durationSeconds,
    this.sourceReferences = const [],
    this.createdAt,
    this.updatedAt,
  });

  bool get hasStructuredBlocks => contentBlocks.isNotEmpty;

  bool get hasIllustration =>
      illustrationUrl != null && illustrationUrl!.trim().isNotEmpty;

  bool get hasTextContent =>
      (heading ?? '').trim().isNotEmpty ||
      hasStructuredBlocks ||
      (content ?? '').trim().isNotEmpty;

  /// Resolves Flutter [Alignment] from [illustrationAlignment].
  Alignment get resolvedIllustrationAlignment {
    switch (illustrationAlignment.trim().toLowerCase()) {
      case 'top':
        return Alignment.topCenter;
      case 'bottom':
        return Alignment.bottomCenter;
      case 'left':
        return Alignment.centerLeft;
      case 'right':
        return Alignment.centerRight;
      case 'center':
      default:
        return Alignment.center;
    }
  }

  /// Estimates total word count for content-aware reading duration calculation.
  int get estimatedWordCount {
    final buffer = StringBuffer();
    if ((heading ?? '').isNotEmpty) {
      buffer.write('$heading ');
    }
    if (hasStructuredBlocks) {
      for (final block in contentBlocks) {
        if ((block.title ?? '').isNotEmpty) buffer.write('${block.title} ');
        if ((block.text ?? '').isNotEmpty) buffer.write('${block.text} ');
        for (final item in block.items) {
          buffer.write('$item ');
        }
      }
    } else if ((content ?? '').isNotEmpty) {
      buffer.write(content);
    }
    final words = buffer
        .toString()
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    return words;
  }

  factory DailyStorySlide.fromJson(Map<String, dynamic> json) {
    final parsedBlocks = <StoryContentBlock>[];
    final rawBlocks = json['content_blocks'];
    if (rawBlocks is List) {
      for (final item in rawBlocks) {
        final parsed = StoryContentBlock.tryFromJson(item);
        if (parsed != null) parsedBlocks.add(parsed);
      }
    }

    final parsedRefs = <StorySourceReference>[];
    final rawRefs = json['source_references'];
    if (rawRefs is List) {
      for (final item in rawRefs) {
        final parsed = StorySourceReference.tryFromJson(item);
        if (parsed != null) parsedRefs.add(parsed);
      }
    }

    final rawScale = (json['illustration_scale'] as num?)?.toDouble() ?? 1.0;
    final rawBgStyle = json['background_style']?.toString();
    final rawBgConfig = json['background_config'];

    return DailyStorySlide(
      id: (json['id'] ?? '').toString(),
      storyId: (json['story_id'] ?? '').toString(),
      slideOrder: (json['slide_order'] as num?)?.toInt() ?? 0,
      heading: json['heading']?.toString(),
      content: json['content']?.toString(),
      contentBlocks: parsedBlocks,
      illustrationUrl: json['illustration_url']?.toString(),
      illustrationAlt: json['illustration_alt']?.toString(),
      illustrationAlignment:
          json['illustration_alignment']?.toString() ?? 'center',
      illustrationScale: rawScale.clamp(0.4, 2.5),
      backgroundColor: json['background_color']?.toString(),
      backgroundStyle: (rawBgStyle != null && rawBgStyle.trim().isNotEmpty)
          ? StoryBackgroundStyle.fromString(rawBgStyle)
          : null,
      backgroundConfig: rawBgConfig is Map
          ? StoryBackgroundConfig.fromJson(
              Map<String, dynamic>.from(rawBgConfig),
            )
          : const StoryBackgroundConfig(),
      textColor: json['text_color']?.toString(),
      layoutType: StoryLayoutType.fromString(json['layout_type']?.toString()),
      slideType: StorySlideType.fromString(json['slide_type']?.toString()),
      durationSeconds: (json['duration_seconds'] as num?)?.toInt(),
      sourceReferences: parsedRefs,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'story_id': storyId,
        'slide_order': slideOrder,
        'heading': heading,
        'content': content,
        'content_blocks': contentBlocks.map((b) => b.toJson()).toList(),
        'illustration_url': illustrationUrl,
        'illustration_alt': illustrationAlt,
        'illustration_alignment': illustrationAlignment,
        'illustration_scale': illustrationScale,
        'background_color': backgroundColor,
        'background_style': backgroundStyle?.toDbValue(),
        'background_config': backgroundConfig.toJson(),
        'text_color': textColor,
        'layout_type': layoutType.toDbValue(),
        'slide_type': slideType.toDbValue(),
        'duration_seconds': durationSeconds,
        'source_references': sourceReferences.map((r) => r.toJson()).toList(),
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
        if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      };
}
