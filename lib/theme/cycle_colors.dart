import 'package:flutter/material.dart';

class CycleColors {
  // Primary Pink Colors
  static const Color primary = Color(0xFFFC5C82);
  static const Color coral = Color(0xFFFF6B6B);
  static const Color lightPink = Color(0xFFFFF0F5);
  static const Color veryLightPink = Color(0xFFFFE4EC);

  // Text Colors
  static const Color textDark = Color(0xFF2D1B14);
  static const Color textGray = Color(0xFFA89B94);

  // Background / Border Colors
  static const Color bgCream = Color(0xFFF7F2EF);
  static const Color bgLightCream = Color(0xFFF2E6E1);
  static const Color borderGray = Color(0xFFD0C8C4);
  static const Color borderLightGray = Color(0xFFF0E0DA);
  static const Color borderPink = Color(0xFFF48FB1);
  static const Color textDarkPink = Color(0xFFC2185B);
  static const Color textMediumPink = Color(0xFFE91E63);
  static const Color textBrown = Color(0xFF8B4A1E);
  static const Color bgPurple = Color(0xFFF3E8FF);
  static const Color lightPurple = Color(0xFFE9D5FF);
  static const Color lightOrange = Color(0xFFFFEDD5);

  static const LinearGradient ovulationGradient = LinearGradient(
    colors: [Color(0xFFE9D5FF), Color(0xFFD8B4FE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Other Accents
  static const Color purple = Color(0xFFB07FD4);
  static const Color darkPurple = Color(0xFF8A55C8);
  static const Color orange = Color(0xFFFF9A50);
  static const Color darkOrange = Color(0xFFF09E54);

  // Gradients
  static const LinearGradient painGradient = LinearGradient(
    colors: [coral, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dischargeGradient = LinearGradient(
    colors: [purple, darkPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient flowGradient = LinearGradient(
    colors: [primary, orange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
