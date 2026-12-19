import 'package:flutter/material.dart';

/// Bloom Design System — Color Palette
/// Inspired by the warm purple → rose → peach gradient visual identity.
abstract class BloomColors {
  // ── Core gradient stops ──────────────────────────────────────────────────
  /// Soft lavender/lilac — top of gradient
  static const Color gradientTop = Color(0xFFB89FD8);

  /// Vibrant rose/mauve — middle of gradient
  static const Color gradientMid = Color(0xFFD97FB0);

  /// Warm peach/coral — bottom of gradient
  static const Color gradientBottom = Color(0xFFF0A898);

  // ── Brand accent ────────────────────────────────────────────────────────
  static const Color primary = Color.fromARGB(255, 249, 56, 143);
  static const Color primaryLight = Color(0xFFE4A0C8);
  static const Color secondary = Color(0xFFD182F7);

  // ── Button ──────────────────────────────────────────────────────────────
  /// Dark charcoal used for the CTA button (matches image)
  static const Color buttonDark = Color(0xFF1E1E2E);
  static const Color buttonDarkSecond = Color(0xFF2E2040);

  // ── Neutrals ────────────────────────────────────────────────────────────
  static const Color textDark = Color(0xFF2D1B14);
  static const Color textMuted = Color(0xFFA89B94);
  static const Color surface = Colors.white;
  static const Color scaffoldBg = Color(0xFFF9F9FB);

  // ── Full-screen gradient ─────────────────────────────────────────────────
  static const LinearGradient screenGradient = LinearGradient(
    colors: [gradientTop, gradientMid, gradientBottom],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Lighter, more translucent version for content screens
  static const LinearGradient softScreenGradient = LinearGradient(
    colors: [Color(0xFFEADFF5), Color(0xFFF5D0E8), Color(0xFFFDE8E0)],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Dark pill button gradient
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [buttonDark, buttonDarkSecond],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

/// Compatibility alias for components referencing BloomTheme
abstract class BloomTheme {
  static const Color background = BloomColors.scaffoldBg;
  static const Color cardBackground = BloomColors.surface;
  static const Color textPrimary = BloomColors.textDark;
  static const Color textSecondary = BloomColors.textMuted;
  static const Color primary = BloomColors.primary;
  static const Color secondary = BloomColors.secondary;
}

/// A full-screen gradient container matching the Bloom brand palette.
class BloomGradientScaffold extends StatelessWidget {
  final Widget child;
  final bool soft;

  const BloomGradientScaffold({
    Key? key,
    required this.child,
    this.soft = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: soft
              ? BloomColors.softScreenGradient
              : BloomColors.screenGradient,
        ),
        child: child,
      ),
    );
  }
}

/// Dark gradient pill button — the "Start my journey" CTA style.
class BloomDarkButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double height;
  final Widget? icon;

  const BloomDarkButton({
    Key? key,
    required this.label,
    required this.onPressed,
    this.height = 54,
    this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        constraints: BoxConstraints(minHeight: height),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: BloomColors.buttonGradient,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: BloomColors.buttonDark.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 10)],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                softWrap: true,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gradient accent button using brand gradient.
class BloomGradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double height;

  const BloomGradientButton({
    Key? key,
    required this.label,
    required this.onPressed,
    this.height = 54,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              BloomColors.gradientTop,
              BloomColors.gradientMid,
              BloomColors.gradientBottom,
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: BloomColors.gradientMid.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }
}
