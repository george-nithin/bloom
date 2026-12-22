import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../models/daily_story.dart';
import '../models/daily_story_slide.dart';
import '../models/story_palette.dart';

/// Immutable resolved visual theme for a single slide inside an active story session.
@immutable
class ResolvedSlideVisuals {
  final StoryPalette palette;
  final Color textColor;
  final Color secondaryTextColor;
  final Color surfaceTint;

  const ResolvedSlideVisuals({
    required this.palette,
    required this.textColor,
    required this.secondaryTextColor,
    required this.surfaceTint,
  });
}

/// Session-cached palette selections for an open story so colours never flicker
/// on widget rebuilds, progress ticks, image loading, or orientation changes.
class StorySessionPalettes {
  final String storyId;
  final StoryPalette coverPalette;
  final Map<int, ResolvedSlideVisuals> _slideVisuals;

  StorySessionPalettes({
    required this.storyId,
    required this.coverPalette,
    required Map<int, ResolvedSlideVisuals> slideVisuals,
  }) : _slideVisuals = Map.unmodifiable(slideVisuals);

  ResolvedSlideVisuals visualsForSlide(int index) {
    final existing = _slideVisuals[index];
    if (existing != null) return existing;
    return StoryPaletteEngine.buildResolvedVisuals(coverPalette);
  }
}

/// Curated editorial palette engine with 42 vibrant, accessible palettes,
/// WCAG AA contrast calculations, deterministic seeding, and session caching.
class StoryPaletteEngine {
  StoryPaletteEngine._();

  static const Color _darkInk = Color(0xFF141218);
  static const Color _lightInk = Color(0xFFFFFFFF);

  /// 42 vibrant, rich, editorial palettes — zero washed-out pastels.
  static const List<StoryPalette> curatedPalettes = [
    // 1–8: Greens & Teals
    StoryPalette(
      id: 'emerald_canopy',
      name: 'Emerald Canopy',
      primary: Color(0xFF047857),
      secondary: Color(0xFF10B981),
      accent: Color(0xFFFBBF24),
      dark: Color(0xFF064E3B),
      light: Color(0xFFD1FAE5),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'deep_teal',
      name: 'Deep Teal',
      primary: Color(0xFF0F766E),
      secondary: Color(0xFF14B8A6),
      accent: Color(0xFFFDE047),
      dark: Color(0xFF115E59),
      light: Color(0xFFCCFBF1),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'forest_pine',
      name: 'Forest Pine',
      primary: Color(0xFF14532D),
      secondary: Color(0xFF16A34A),
      accent: Color(0xFFBEF264),
      dark: Color(0xFF052E16),
      light: Color(0xFFDCFCE7),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'ocean_turquoise',
      name: 'Ocean Turquoise',
      primary: Color(0xFF0E7490),
      secondary: Color(0xFF06B6D4),
      accent: Color(0xFFFDBA74),
      dark: Color(0xFF164E63),
      light: Color(0xFFCFFAFE),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'jade_botanical',
      name: 'Jade Botanical',
      primary: Color(0xFF0D9488),
      secondary: Color(0xFF2DD4BF),
      accent: Color(0xFFF472B6),
      dark: Color(0xFF134E4A),
      light: Color(0xFFCCFBF1),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'olive_moss',
      name: 'Olive Moss',
      primary: Color(0xFF3F6212),
      secondary: Color(0xFF65A30D),
      accent: Color(0xFFFACC15),
      dark: Color(0xFF1A2E05),
      light: Color(0xFFECFCCB),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'lagoon_cyan',
      name: 'Lagoon Cyan',
      primary: Color(0xFF0369A1),
      secondary: Color(0xFF0EA5E9),
      accent: Color(0xFFFDE68A),
      dark: Color(0xFF0C4A6E),
      light: Color(0xFFE0F2FE),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'viridian_glow',
      name: 'Viridian Glow',
      primary: Color(0xFF065F46),
      secondary: Color(0xFF34D399),
      accent: Color(0xFFFB7185),
      dark: Color(0xFF022C22),
      light: Color(0xFFA7F3D0),
      recommendedTextColor: _lightInk,
    ),

    // 9–16: Reds, Corals, Burgundy & Rose
    StoryPalette(
      id: 'vibrant_coral',
      name: 'Vibrant Coral',
      primary: Color(0xFFC8352D),
      secondary: Color(0xFFFF6B6B),
      accent: Color(0xFFFDE047),
      dark: Color(0xFF991B1B),
      light: Color(0xFFFEE2E2),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'burgundy_velvet',
      name: 'Burgundy Velvet',
      primary: Color(0xFF881337),
      secondary: Color(0xFFBE123C),
      accent: Color(0xFFFDA4AF),
      dark: Color(0xFF4C0519),
      light: Color(0xFFFFE4E6),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'raspberry_crush',
      name: 'Raspberry Crush',
      primary: Color(0xFFBE185D),
      secondary: Color(0xFFEC4899),
      accent: Color(0xFFFDE047),
      dark: Color(0xFF831843),
      light: Color(0xFFFCE7F3),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'deep_rose',
      name: 'Deep Rose',
      primary: Color(0xFF9F1239),
      secondary: Color(0xFFE11D48),
      accent: Color(0xFFFDBA74),
      dark: Color(0xFF500724),
      light: Color(0xFFFFE4E6),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'crimson_bloom',
      name: 'Crimson Bloom',
      primary: Color(0xFFB91C1C),
      secondary: Color(0xFFEF4444),
      accent: Color(0xFFFCD34D),
      dark: Color(0xFF7F1D1D),
      light: Color(0xFFFEE2E2),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'hibiscus_pink',
      name: 'Hibiscus Pink',
      primary: Color(0xFFDB2777),
      secondary: Color(0xFFF43F5E),
      accent: Color(0xFFFEF08A),
      dark: Color(0xFF831843),
      light: Color(0xFFFCE7F3),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'pomegranate_rich',
      name: 'Pomegranate Rich',
      primary: Color(0xFF7F1D1D),
      secondary: Color(0xFFDC2626),
      accent: Color(0xFFFB923C),
      dark: Color(0xFF450A0A),
      light: Color(0xFFFECACA),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'magenta_spark',
      name: 'Magenta Spark',
      primary: Color(0xFFA21CAF),
      secondary: Color(0xFFD946EF),
      accent: Color(0xFF67E8F9),
      dark: Color(0xFF701A75),
      light: Color(0xFFFAE8FF),
      recommendedTextColor: _lightInk,
    ),

    // 17–24: Purples, Plums & Indigos
    StoryPalette(
      id: 'royal_purple',
      name: 'Royal Purple',
      primary: Color(0xFF6D28D9),
      secondary: Color(0xFF8B5CF6),
      accent: Color(0xFFFBBF24),
      dark: Color(0xFF4C1D95),
      light: Color(0xFFEDE9FE),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'electric_indigo',
      name: 'Electric Indigo',
      primary: Color(0xFF4338CA),
      secondary: Color(0xFF6366F1),
      accent: Color(0xFF34D399),
      dark: Color(0xFF312E81),
      light: Color(0xFFE0E7FF),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'velvet_plum',
      name: 'Velvet Plum',
      primary: Color(0xFF581C87),
      secondary: Color(0xFF9333EA),
      accent: Color(0xFFF472B6),
      dark: Color(0xFF3B0764),
      light: Color(0xFFF3E8FF),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'amethyst_editorial',
      name: 'Amethyst Editorial',
      primary: Color(0xFF7E22CE),
      secondary: Color(0xFFA855F7),
      accent: Color(0xFFFDE047),
      dark: Color(0xFF581C87),
      light: Color(0xFFF3E8FF),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'aubergine_noir',
      name: 'Aubergine Noir',
      primary: Color(0xFF4A1D5E),
      secondary: Color(0xFF86198F),
      accent: Color(0xFFFB7185),
      dark: Color(0xFF2E103B),
      light: Color(0xFFF5D0FE),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'iris_violet',
      name: 'Iris Violet',
      primary: Color(0xFF5B21B6),
      secondary: Color(0xFF7C3AED),
      accent: Color(0xFF38BDF8),
      dark: Color(0xFF2E1065),
      light: Color(0xFFDDD6FE),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'mulberry_wine',
      name: 'Mulberry Wine',
      primary: Color(0xFF701A75),
      secondary: Color(0xFFC026D3),
      accent: Color(0xFFFDBA74),
      dark: Color(0xFF4A044E),
      light: Color(0xFFF5D0FE),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'twilight_indigo',
      name: 'Twilight Indigo',
      primary: Color(0xFF3730A3),
      secondary: Color(0xFF4F46E5),
      accent: Color(0xFFF472B6),
      dark: Color(0xFF1E1B4B),
      light: Color(0xFFC7D2FE),
      recommendedTextColor: _lightInk,
    ),

    // 25–32: Cobalt, Midnight & Ocean Blues
    StoryPalette(
      id: 'cobalt_blue',
      name: 'Cobalt Blue',
      primary: Color(0xFF1D4ED8),
      secondary: Color(0xFF3B82F6),
      accent: Color(0xFFFACC15),
      dark: Color(0xFF1E3A8A),
      light: Color(0xFFDBEAFE),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'midnight_blue',
      name: 'Midnight Blue',
      primary: Color(0xFF1E293B),
      secondary: Color(0xFF334155),
      accent: Color(0xFF38BDF8),
      dark: Color(0xFF0F172A),
      light: Color(0xFFE2E8F0),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'sapphire_depth',
      name: 'Sapphire Depth',
      primary: Color(0xFF1E40AF),
      secondary: Color(0xFF2563EB),
      accent: Color(0xFF2DD4BF),
      dark: Color(0xFF172554),
      light: Color(0xFFBFDBFE),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'cerulean_wave',
      name: 'Cerulean Wave',
      primary: Color(0xFF0284C7),
      secondary: Color(0xFF38BDF8),
      accent: Color(0xFFFDE047),
      dark: Color(0xFF075985),
      light: Color(0xFFE0F2FE),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'ultramarine_bold',
      name: 'Ultramarine Bold',
      primary: Color(0xFF2737A8),
      secondary: Color(0xFF4F6BF7),
      accent: Color(0xFFFF8A65),
      dark: Color(0xFF161F66),
      light: Color(0xFFDBE2FF),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'navy_editorial',
      name: 'Navy Editorial',
      primary: Color(0xFF0F294A),
      secondary: Color(0xFF1D4E89),
      accent: Color(0xFFF7B267),
      dark: Color(0xFF07162A),
      light: Color(0xFFD6E6F7),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'aegean_teal',
      name: 'Aegean Teal',
      primary: Color(0xFF155E75),
      secondary: Color(0xFF0891B2),
      accent: Color(0xFFF43F5E),
      dark: Color(0xFF083344),
      light: Color(0xFFA5F3FC),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'slate_indigo',
      name: 'Slate Indigo',
      primary: Color(0xFF2D3A6E),
      secondary: Color(0xFF4E62B0),
      accent: Color(0xFFF59E0B),
      dark: Color(0xFF1A2245),
      light: Color(0xFFDCE3FA),
      recommendedTextColor: _lightInk,
    ),

    // 33–42: Terracotta, Burnt Orange, Mustard, Ochre & Warm Editorial
    StoryPalette(
      id: 'terracotta_earth',
      name: 'Terracotta Earth',
      primary: Color(0xFFB44C2D),
      secondary: Color(0xFFDC6843),
      accent: Color(0xFFFDE047),
      dark: Color(0xFF7A2E1A),
      light: Color(0xFFFFEDE6),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'burnt_orange',
      name: 'Burnt Orange',
      primary: Color(0xFFC2410C),
      secondary: Color(0xFFEA580C),
      accent: Color(0xFFFEF08A),
      dark: Color(0xFF7C2D12),
      light: Color(0xFFFFEDD5),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'mustard_gold',
      name: 'Mustard Gold',
      primary: Color(0xFFEAB308),
      secondary: Color(0xFFFACC15),
      accent: Color(0xFF9F1239),
      dark: Color(0xFFA16207),
      light: Color(0xFFFEF9C3),
      recommendedTextColor: _darkInk,
    ),
    StoryPalette(
      id: 'saffron_amber',
      name: 'Saffron Amber',
      primary: Color(0xFFD97706),
      secondary: Color(0xFFF59E0B),
      accent: Color(0xFF1E3A8A),
      dark: Color(0xFF92400E),
      light: Color(0xFFFEF3C7),
      recommendedTextColor: _darkInk,
    ),
    StoryPalette(
      id: 'cinnamon_spice',
      name: 'Cinnamon Spice',
      primary: Color(0xFF9A3412),
      secondary: Color(0xFFD97706),
      accent: Color(0xFF6EE7B7),
      dark: Color(0xFF5C1E0A),
      light: Color(0xFFFED7AA),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'warm_ochre',
      name: 'Warm Ochre',
      primary: Color(0xFFB45309),
      secondary: Color(0xFFD97706),
      accent: Color(0xFFFEF08A),
      dark: Color(0xFF78350F),
      light: Color(0xFFFEF3C7),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'marigold_sun',
      name: 'Marigold Sun',
      primary: Color(0xFFF59E0B),
      secondary: Color(0xFFFBBF24),
      accent: Color(0xFF6D28D9),
      dark: Color(0xFFB45309),
      light: Color(0xFFFEF3C7),
      recommendedTextColor: _darkInk,
    ),
    StoryPalette(
      id: 'espresso_cocoa',
      name: 'Espresso Cocoa',
      primary: Color(0xFF4E2A1E),
      secondary: Color(0xFF7C4430),
      accent: Color(0xFFF59E0B),
      dark: Color(0xFF2C160F),
      light: Color(0xFFF3E2DA),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'persimmon_pop',
      name: 'Persimmon Pop',
      primary: Color(0xFFBF360C),
      secondary: Color(0xFFFF7043),
      accent: Color(0xFF80DEEA),
      dark: Color(0xFF8C2507),
      light: Color(0xFFFFCCBC),
      recommendedTextColor: _lightInk,
    ),
    StoryPalette(
      id: 'obsidian_berry',
      name: 'Obsidian Berry',
      primary: Color(0xFF271834),
      secondary: Color(0xFF5B2C6F),
      accent: Color(0xFFFF5C8D),
      dark: Color(0xFF140B1C),
      light: Color(0xFFEBDEF0),
      recommendedTextColor: _lightInk,
    ),
  ];

  /// Computes WCAG 2.1 contrast ratio between two colours (`1.0` to `21.0`).
  static double contrastRatio(Color a, Color b) {
    final l1 = a.computeLuminance();
    final l2 = b.computeLuminance();
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Selects an accessible text colour meeting WCAG AA (>= 4.5:1) when possible.
  static Color accessibleTextColor(
    Color background, {
    Color? preferred,
    Color? darkFallback,
  }) {
    if (preferred != null && contrastRatio(background, preferred) >= 4.5) {
      return preferred;
    }
    final darkCandidate = darkFallback ?? _darkInk;
    final whiteRatio = contrastRatio(background, _lightInk);
    final darkRatio = contrastRatio(background, darkCandidate);
    return whiteRatio >= darkRatio ? _lightInk : darkCandidate;
  }

  /// Returns true when dark ink has equal or stronger WCAG contrast than white
  /// against [background].
  static bool prefersDarkInk(Color background) {
    return contrastRatio(background, _darkInk) >=
        contrastRatio(background, _lightInk);
  }

  /// Derives a complete [StoryPalette] from a single explicit hex background colour.
  static StoryPalette paletteFromHex(
    String hex, {
    String? textHex,
    StoryPalette? fallback,
  }) {
    final base = StoryPalette.parseHexColor(hex);
    if (base == null) {
      return fallback ?? curatedPalettes.first;
    }
    final hsl = HSLColor.fromColor(base);
    final secondary = hsl
        .withLightness((hsl.lightness + 0.12).clamp(0.18, 0.82))
        .withSaturation((hsl.saturation + 0.06).clamp(0.25, 0.95))
        .toColor();
    final dark = hsl
        .withLightness((hsl.lightness - 0.18).clamp(0.06, 0.55))
        .toColor();
    final light = hsl
        .withLightness((hsl.lightness + 0.35).clamp(0.75, 0.96))
        .toColor();
    final accent = hsl
        .withHue((hsl.hue + 42) % 360)
        .withLightness(0.62)
        .withSaturation(0.85)
        .toColor();
    final preferredText = StoryPalette.parseHexColor(textHex);
    final text = accessibleTextColor(base, preferred: preferredText);

    return StoryPalette(
      id: 'override_${StoryPalette.toHex(base)}',
      name: 'Custom Override',
      primary: base,
      secondary: secondary,
      accent: accent,
      dark: dark,
      light: light,
      recommendedTextColor: text,
    );
  }

  /// Deterministic hash of a string ID for stable thumbnail/seed mapping.
  static int stableSeedFromId(String id) {
    var hash = 2166136261;
    for (var i = 0; i < id.length; i++) {
      hash ^= id.codeUnitAt(i);
      hash = (hash * 16777619) & 0x7FFFFFFF;
    }
    return hash;
  }

  /// Resolves the thumbnail cover palette for a story (deterministic per story ID
  /// so thumbnails look rich and stay consistent across list scrolls).
  ///
  /// When both `cover_background_color` and a curated `color_palette` exist,
  /// preserves the curated secondary/accent/dark/light/text tokens while
  /// applying the explicit cover background colour.
  static StoryPalette resolveThumbnailPalette(DailyStory story) {
    final base = story.colorPalettes.isNotEmpty ? story.colorPalettes.first : null;
    if ((story.coverBackgroundColor ?? '').trim().isNotEmpty) {
      final parsedCover = StoryPalette.parseHexColor(story.coverBackgroundColor!);
      if (parsedCover != null && base != null) {
        final preferredText = StoryPalette.parseHexColor(story.coverTextColor) ??
            base.recommendedTextColor;
        final darkFallback =
            base.recommendedTextColor.computeLuminance() < 0.25
                ? base.recommendedTextColor
                : _darkInk;
        final text = accessibleTextColor(
          parsedCover,
          preferred: preferredText,
          darkFallback: darkFallback,
        );
        return base.copyWith(
          id: 'cover_${StoryPalette.toHex(parsedCover)}',
          primary: parsedCover,
          recommendedTextColor: text,
        );
      }
      return paletteFromHex(
        story.coverBackgroundColor!,
        textHex: story.coverTextColor,
      );
    }
    if (base != null) {
      return base;
    }
    final idx = stableSeedFromId(story.id) % curatedPalettes.length;
    return curatedPalettes[idx];
  }

  /// Builds accessible [ResolvedSlideVisuals] for a palette and optional text override.
  static ResolvedSlideVisuals buildResolvedVisuals(
    StoryPalette palette, {
    String? textColorOverride,
  }) {
    final preferred = StoryPalette.parseHexColor(textColorOverride) ??
        palette.recommendedTextColor;
    final darkFallback = palette.recommendedTextColor.computeLuminance() < 0.25
        ? palette.recommendedTextColor
        : _darkInk;
    final text = accessibleTextColor(
      palette.primary,
      preferred: preferred,
      darkFallback: darkFallback,
    );
    final isLightText = text.computeLuminance() > 0.5;
    return ResolvedSlideVisuals(
      palette: palette,
      textColor: text,
      secondaryTextColor: text.withValues(alpha: isLightText ? 0.86 : 0.78),
      surfaceTint: isLightText
          ? Colors.white.withValues(alpha: 0.14)
          : Colors.black.withValues(alpha: 0.08),
    );
  }

  /// Generates and caches all slide palettes once when a story session opens.
  ///
  /// Pass [seed] for deterministic tests or reproducible previews; when omitted,
  /// uses a fresh session seed for `random` / `random_per_slide` modes while
  /// keeping results immutable for the entire story session.
  static StorySessionPalettes createSessionPalettes({
    required DailyStory story,
    required List<DailyStorySlide> slides,
    int? seed,
  }) {
    final pool = story.colorPalettes.isNotEmpty
        ? story.colorPalettes
        : curatedPalettes;
    final rng = math.Random(
      seed ?? (stableSeedFromId(story.id) ^ DateTime.now().microsecondsSinceEpoch),
    );

    final StoryPalette basePalette;
    if (story.backgroundMode == StoryBackgroundMode.fixed &&
        story.colorPalettes.isNotEmpty) {
      // Honour the curated `color_palette` JSON when provided for fixed stories.
      basePalette = story.colorPalettes.first;
    } else if ((story.coverBackgroundColor ?? '').trim().isNotEmpty &&
        story.backgroundMode == StoryBackgroundMode.fixed) {
      basePalette = paletteFromHex(
        story.coverBackgroundColor!,
        textHex: story.coverTextColor,
      );
    } else if (story.backgroundMode == StoryBackgroundMode.random ||
        story.backgroundMode == StoryBackgroundMode.randomPerSlide) {
      basePalette = pool[rng.nextInt(pool.length)];
    } else if (story.colorPalettes.isNotEmpty) {
      basePalette = story.colorPalettes.first;
    } else {
      basePalette = pool[stableSeedFromId(story.id) % pool.length];
    }

    final coverPalette = resolveThumbnailPalette(
      story.colorPalettes.isNotEmpty
          ? story
          : story.copyWith(colorPalettes: [basePalette]),
    );

    final slideVisuals = <int, ResolvedSlideVisuals>{};

    for (var i = 0; i < slides.length; i++) {
      final slide = slides[i];
      StoryPalette chosen;

      // Explicit per-slide background override always wins when provided.
      if ((slide.backgroundColor ?? '').trim().isNotEmpty) {
        chosen = paletteFromHex(
          slide.backgroundColor!,
          textHex: slide.textColor,
          fallback: basePalette,
        );
      } else {
        switch (story.backgroundMode) {
          case StoryBackgroundMode.fixed:
            chosen = basePalette;
            break;
          case StoryBackgroundMode.random:
            // Consistent approved palette across the whole story session.
            chosen = basePalette;
            break;
          case StoryBackgroundMode.sequential:
            if (story.colorPalettes.length > 1) {
              chosen = story.colorPalettes[i % story.colorPalettes.length];
            } else {
              chosen = basePalette.tonalVariation(i);
            }
            break;
          case StoryBackgroundMode.perSlide:
            chosen = basePalette;
            break;
          case StoryBackgroundMode.randomPerSlide:
            if (i == 0) {
              chosen = basePalette;
            } else if (pool.length > 1) {
              chosen = pool[rng.nextInt(pool.length)];
            } else {
              chosen = basePalette.tonalVariation(i);
            }
            break;
        }
      }

      slideVisuals[i] = buildResolvedVisuals(
        chosen,
        textColorOverride: slide.textColor,
      );
    }

    return StorySessionPalettes(
      storyId: story.id,
      coverPalette: coverPalette,
      slideVisuals: slideVisuals,
    );
  }
}
