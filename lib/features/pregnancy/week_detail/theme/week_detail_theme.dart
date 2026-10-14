import 'package:flutter/material.dart';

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
    return TextStyle(
      fontFamily: '.SF Pro Text',
      fontFamilyFallback: const [
        'SF Pro Display',
        'Roboto',
        'Helvetica Neue',
        'Arial',
      ],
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
  Color(0xFFFF7E98),
  Color(0xFFB07FD4),
  Color(0xFF6BBFB5),
  Color(0xFF5BA4CF),
  Color(0xFF6BCB9B),
  Color(0xFFFF9950),
];

class TrimesterHelper {
  static Color colorForWeek(int week) {
    if (week <= 13) return const Color(0xFFC28A54); // Copper/Gold
    if (week <= 26) return const Color(0xFF5D9B51); // Green
    return const Color(0xFF5387C6); // Blue
  }

  static Color lightForWeek(int week) {
    if (week <= 13) return const Color(0xFFF7EFE6);
    if (week <= 26) return const Color(0xFFEAF4E9);
    return const Color(0xFFE9F0F8);
  }

  static String labelForWeek(int week) {
    if (week <= 13) return '1st Trimester';
    if (week <= 26) return '2nd Trimester';
    return '3rd Trimester';
  }
}
