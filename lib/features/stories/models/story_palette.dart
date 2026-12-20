import 'package:flutter/material.dart';

/// Background palette selection modes supported by Daily Stories v2.
enum StoryBackgroundMode {
  fixed,
  random,
  sequential,
  perSlide,
  randomPerSlide;

  static StoryBackgroundMode fromString(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'fixed':
        return StoryBackgroundMode.fixed;
      case 'sequential':
        return StoryBackgroundMode.sequential;
      case 'per_slide':
      case 'perslide':
        return StoryBackgroundMode.perSlide;
      case 'random_per_slide':
      case 'randomperslide':
        return StoryBackgroundMode.randomPerSlide;
      case 'random':
      default:
        return StoryBackgroundMode.random;
    }
  }

  String toDbValue() {
    switch (this) {
      case StoryBackgroundMode.fixed:
        return 'fixed';
      case StoryBackgroundMode.random:
        return 'random';
      case StoryBackgroundMode.sequential:
        return 'sequential';
      case StoryBackgroundMode.perSlide:
        return 'per_slide';
      case StoryBackgroundMode.randomPerSlide:
        return 'random_per_slide';
    }
  }
}

/// Curated vibrant palette for a Daily Story or slide.
@immutable
class StoryPalette {
  final String id;
  final String name;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color dark;
  final Color light;
  final Color recommendedTextColor;

  const StoryPalette({
    required this.id,
    required this.name,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.dark,
    required this.light,
    required this.recommendedTextColor,
  });

  /// Parses a hex colour string (`#RRGGBB`, `RRGGBB`, `#AARRGGBB`).
  static Color? parseHexColor(String? raw) {
    if (raw == null) return null;
    final cleaned = raw.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      final val = int.tryParse('FF$cleaned', radix: 16);
      return val != null ? Color(val) : null;
    }
    if (cleaned.length == 8) {
      final val = int.tryParse(cleaned, radix: 16);
      return val != null ? Color(val) : null;
    }
    return null;
  }

  static String toHex(Color color) {
    final argb = color.toARGB32();
    final rgb = argb & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  /// Creates a tonal variant of this palette (used for sequential / coordinated slides).
  StoryPalette tonalVariation(int step) {
    final idx = step % 4;
    if (idx == 0) return this;
    if (idx == 1) {
      final shiftedPrimary = Color.lerp(primary, dark, 0.22)!;
      final shiftedSecondary = Color.lerp(secondary, primary, 0.25)!;
      return copyWith(
        id: '${id}_v1',
        primary: shiftedPrimary,
        secondary: shiftedSecondary,
      );
    }
    if (idx == 2) {
      final shiftedPrimary = Color.lerp(primary, secondary, 0.35)!;
      final shiftedSecondary = Color.lerp(secondary, accent, 0.22)!;
      return copyWith(
        id: '${id}_v2',
        primary: shiftedPrimary,
        secondary: shiftedSecondary,
      );
    }
    final shiftedPrimary = Color.lerp(dark, primary, 0.55)!;
    final shiftedSecondary = Color.lerp(primary, accent, 0.20)!;
    return copyWith(
      id: '${id}_v3',
      primary: shiftedPrimary,
      secondary: shiftedSecondary,
    );
  }

  StoryPalette copyWith({
    String? id,
    String? name,
    Color? primary,
    Color? secondary,
    Color? accent,
    Color? dark,
    Color? light,
    Color? recommendedTextColor,
  }) {
    return StoryPalette(
      id: id ?? this.id,
      name: name ?? this.name,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      accent: accent ?? this.accent,
      dark: dark ?? this.dark,
      light: light ?? this.light,
      recommendedTextColor: recommendedTextColor ?? this.recommendedTextColor,
    );
  }

  factory StoryPalette.fromJson(Map<String, dynamic> json) {
    final primary = parseHexColor(json['primary']?.toString()) ??
        const Color(0xFF0F766E);
    final secondary = parseHexColor(json['secondary']?.toString()) ??
        Color.lerp(primary, Colors.white, 0.18)!;
    final accent = parseHexColor(json['accent']?.toString()) ??
        const Color(0xFFFBBF24);
    final dark = parseHexColor(json['dark']?.toString()) ??
        Color.lerp(primary, Colors.black, 0.35)!;
    final light = parseHexColor(json['light']?.toString()) ??
        Color.lerp(primary, Colors.white, 0.80)!;
    final text = parseHexColor(
          (json['text'] ?? json['recommended_text_color'])?.toString(),
        ) ??
        (primary.computeLuminance() > 0.38
            ? const Color(0xFF141218)
            : Colors.white);

    return StoryPalette(
      id: (json['id']?.toString().trim().isNotEmpty ?? false)
          ? json['id'].toString().trim()
          : 'custom_${toHex(primary)}',
      name: (json['name']?.toString().trim().isNotEmpty ?? false)
          ? json['name'].toString().trim()
          : 'Custom Palette',
      primary: primary,
      secondary: secondary,
      accent: accent,
      dark: dark,
      light: light,
      recommendedTextColor: text,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'primary': toHex(primary),
        'secondary': toHex(secondary),
        'accent': toHex(accent),
        'dark': toHex(dark),
        'light': toHex(light),
        'text': toHex(recommendedTextColor),
      };

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is StoryPalette &&
            other.id == id &&
            other.primary == primary &&
            other.secondary == secondary &&
            other.accent == accent &&
            other.dark == dark &&
            other.light == light &&
            other.recommendedTextColor == recommendedTextColor;
  }

  @override
  int get hashCode => Object.hash(
        id,
        primary,
        secondary,
        accent,
        dark,
        light,
        recommendedTextColor,
      );
}
