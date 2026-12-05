import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theme/bloom_theme.dart';

class AppTextStyles {
  static TextStyle sf({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.normal,
    Color? color,
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
    FontStyle? fontStyle,
  }) {
    return GoogleFonts.roboto(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? BloomColors.textDark,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration,
      fontStyle: fontStyle,
    );
  }
}

const List<Color> palette = [
  BloomColors.primary,
  Color(0xFFE87A9A),
  Color(0xFFF09878),
  Color(0xFF9B6BC9),
  Color(0xFF4CA89E),
  Color(0xFFE8A458),
];

/// Harmonized Bloom editorial trimester accents.
class TrimesterHelper {
  static Color colorForWeek(int week) {
    if (week <= 13) return const Color(0xFFE07A5F); // Warm terracotta peach
    if (week <= 27) return BloomColors.primary; // Bloom signature rose
    return const Color(0xFF8C5CF2); // Soft royal plum
  }

  static Color lightForWeek(int week) {
    if (week <= 13) return const Color(0xFFFFF3EC);
    if (week <= 27) return const Color(0xFFFFEFF5);
    return const Color(0xFFF4EEFF);
  }

  static String labelForWeek(int week) {
    if (week <= 13) return '1st Trimester';
    if (week <= 27) return '2nd Trimester';
    return '3rd Trimester';
  }
}
