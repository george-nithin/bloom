import'package:animate_do/animate_do.dart';
import'package:flutter/material.dart';
import'package:flutter/services.dart';
import'../../../theme/bloom_theme.dart';

/// Shared Bloom Partner visual tokens matching the Individual Bloom experience.
/// Warm rose, blush, and soft peach — zero dark/heavy violet overload.
abstract class PartnerTheme {
  static const Color primary = BloomColors.primary; // #F9388F
  static const Color rose = Color(0xFFE85D8A);
  static const Color coral = Color(0xFFFF7E98);
  static const Color peach = BloomColors.gradientBottom; // #F0A898
  static const Color surfaceBg = Color(0xFFFBF7F9);
  static const Color blushBg = Color(0xFFFFF0F5);
  static const Color peachBg = Color(0xFFFFF3EE);
  static const Color borderSoft = Color(0xFFF5E1EC);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFFE85D8A), Color(0xFFF9388F), Color(0xFFF0A898)],
    stops: [0.0, 0.52, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient iconGradient = LinearGradient(
    colors: [Color(0xFFF9388F), Color(0xFFFF7E98), Color(0xFFF0A898)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmIconGradient = LinearGradient(
    colors: [Color(0xFFE85D8A), Color(0xFFF4978E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softCardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFFFF4F8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Renders a crisp Material icon painted with a Bloom rose-to-peach gradient (no emojis).
class PartnerGradientIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Gradient gradient;

  const PartnerGradientIcon(
    this.icon, {
    super.key,
    this.size = 22,
    this.gradient = PartnerTheme.iconGradient,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: Icon(icon, size: size, color: Colors.white),
    );
  }
}

/// Soft tinted squircle container holding a [PartnerGradientIcon].
class PartnerIconBadge extends StatelessWidget {
  final IconData icon;
  final double boxSize;
  final double iconSize;
  final Color backgroundColor;
  final Gradient iconGradient;

  const PartnerIconBadge({
    super.key,
    required this.icon,
    this.boxSize = 42,
    this.iconSize = 21,
    this.backgroundColor = PartnerTheme.blushBg,
    this.iconGradient = PartnerTheme.iconGradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: boxSize,
      height: boxSize,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(boxSize * 0.31),
      ),
      alignment: Alignment.center,
      child: PartnerGradientIcon(icon, size: iconSize, gradient: iconGradient),
    );
  }
}

/// Subtle staggered entrance wrapper for partner cards.
class PartnerReveal extends StatelessWidget {
  final Widget child;
  final int delayMs;

  const PartnerReveal({
    super.key,
    required this.child,
    this.delayMs = 0,
  });

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      duration: const Duration(milliseconds: 420),
      delay: Duration(milliseconds: delayMs),
      from: 18,
      child: child,
    );
  }
}

/// Tactile press-scale wrapper with light haptic feedback.
class PartnerTactileTap extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double pressedScale;

  const PartnerTactileTap({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.96,
  });

  @override
  State<PartnerTactileTap> createState() => _PartnerTactileTapState();
}

class _PartnerTactileTapState extends State<PartnerTactileTap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
