import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Self Care design system for Bloom.
///
/// Palette is pulled from the Bloom logo concept: a saturated rose, soft blush
/// tints and one deep plum for contrast. Cards deliberately use mirrored,
/// asymmetric corner radii (echoing the notched shape of the app icon) so
/// neighbouring cards never look cloned.
class ScColors {
  ScColors._();

  /// Primary brand pink (swap for BloomColors.primary if you want one source).
  static const Color rose = Color(0xFFF0508F);
  static const Color roseDeep = Color(0xFFE03A82);
  static const Color roseSoft = Color(0xFFFF8DB8);
  static const Color coral = Color(0xFFFF7A93);
  static const Color plum = Color(0xFF9B2F6C);
  static const Color blush = Color(0xFFFFDCE9);
  static const Color petal = Color(0xFFFFF0F6);
  static const Color mist = Color(0xFFFFF8FB);
  static const Color ink = Color(0xFF3A1B2B);
  static const Color inkSoft = Color(0xFF86616F);
  static const Color line = Color(0xFFF6D6E3);
}

class ScGradients {
  ScGradients._();

  static const LinearGradient rose = LinearGradient(
    colors: [Color(0xFFFF6BA3), Color(0xFFE23B82)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient plum = LinearGradient(
    colors: [Color(0xFFC63D8A), Color(0xFF8A2A62)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient coral = LinearGradient(
    colors: [Color(0xFFFFA3BA), Color(0xFFFF6F93)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient blush = LinearGradient(
    colors: [Color(0xFFFFE3EE), Color(0xFFFFF5F9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class ScRadius {
  ScRadius._();

  static const BorderRadius leaf = BorderRadius.only(
    topLeft: Radius.circular(34),
    topRight: Radius.circular(10),
    bottomRight: Radius.circular(34),
    bottomLeft: Radius.circular(10),
  );
  static const BorderRadius leafAlt = BorderRadius.only(
    topLeft: Radius.circular(10),
    topRight: Radius.circular(34),
    bottomRight: Radius.circular(10),
    bottomLeft: Radius.circular(34),
  );
  static const BorderRadius soft = BorderRadius.only(
    topLeft: Radius.circular(26),
    topRight: Radius.circular(26),
    bottomRight: Radius.circular(26),
    bottomLeft: Radius.circular(8),
  );
  static const BorderRadius softAlt = BorderRadius.only(
    topLeft: Radius.circular(8),
    topRight: Radius.circular(26),
    bottomRight: Radius.circular(26),
    bottomLeft: Radius.circular(26),
  );
  static const BorderRadius tileA = BorderRadius.only(
    topLeft: Radius.circular(22),
    topRight: Radius.circular(8),
    bottomRight: Radius.circular(22),
    bottomLeft: Radius.circular(8),
  );
  static const BorderRadius tileB = BorderRadius.only(
    topLeft: Radius.circular(8),
    topRight: Radius.circular(22),
    bottomRight: Radius.circular(8),
    bottomLeft: Radius.circular(22),
  );
}

/// One typeface for the whole Self Care area. Change it here only.
TextStyle scText(
  double size, {
  FontWeight weight = FontWeight.w600,
  Color color = ScColors.ink,
  double? height,
  double? spacing,
}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: spacing,
  );
}

/// Small tonal pair used for icon chips so lists stay pink but not identical.
class ScTone {
  final Color bg;
  final Color fg;
  const ScTone(this.bg, this.fg);

  static const ScTone rose = ScTone(Color(0xFFFFDCE9), ScColors.rose);
  static const ScTone plum = ScTone(Color(0xFFF5DDEB), ScColors.plum);
  static const ScTone coral = ScTone(Color(0xFFFFE2E6), Color(0xFFE8506E));
  static const ScTone berry = ScTone(Color(0xFFFFE8F3), Color(0xFFC2358B));
  static const ScTone neutral = ScTone(Color(0xFFF3E8ED), ScColors.inkSoft);

  static const List<ScTone> all = [rose, plum, coral, berry];
  static ScTone at(int i) => all[i % all.length];
}

/// A full card "skin": fill, border, foreground colours and watermark colour.
class ScSurface {
  final Gradient? gradient;
  final Color? color;
  final Color? border;
  final Color fg;
  final Color sub;
  final Color chipBg;
  final Color chipFg;
  final Color mark;
  final Color? glow;

  const ScSurface({
    this.gradient,
    this.color,
    this.border,
    required this.fg,
    required this.sub,
    required this.chipBg,
    required this.chipFg,
    required this.mark,
    this.glow,
  });

  static const ScSurface rose = ScSurface(
    gradient: ScGradients.rose,
    fg: Colors.white,
    sub: Color(0xE6FFFFFF),
    chipBg: Color(0x2EFFFFFF),
    chipFg: Colors.white,
    mark: Color(0x1FFFFFFF),
    glow: ScColors.rose,
  );
  static const ScSurface plum = ScSurface(
    gradient: ScGradients.plum,
    fg: Colors.white,
    sub: Color(0xE6FFFFFF),
    chipBg: Color(0x2EFFFFFF),
    chipFg: Colors.white,
    mark: Color(0x1FFFFFFF),
    glow: ScColors.plum,
  );
  static const ScSurface coral = ScSurface(
    gradient: ScGradients.coral,
    fg: Colors.white,
    sub: Color(0xEBFFFFFF),
    chipBg: Color(0x33FFFFFF),
    chipFg: Colors.white,
    mark: Color(0x24FFFFFF),
    glow: ScColors.coral,
  );
  static const ScSurface blush = ScSurface(
    gradient: ScGradients.blush,
    border: Color(0xFFFAC9DC),
    fg: ScColors.ink,
    sub: ScColors.inkSoft,
    chipBg: Colors.white,
    chipFg: ScColors.rose,
    mark: Color(0x1FF0508F),
  );
  static const ScSurface white = ScSurface(
    color: Colors.white,
    border: ScColors.line,
    fg: ScColors.ink,
    sub: ScColors.inkSoft,
    chipBg: ScColors.petal,
    chipFg: ScColors.rose,
    mark: Color(0x12F0508F),
  );

  static const List<ScSurface> all = [rose, blush, white, plum, coral];
  static ScSurface at(int i) => all[i % all.length];
}

/// Asymmetric rounded container with an optional oversized watermark icon.
class ScCard extends StatelessWidget {
  final Widget child;
  final ScSurface surface;
  final BorderRadius radius;
  final EdgeInsetsGeometry padding;
  final IconData? watermark;
  final Alignment watermarkAlignment;
  final Offset watermarkShift;
  final double watermarkSize;
  final VoidCallback? onTap;
  final double? height;
  final double? width;

  const ScCard({
    super.key,
    required this.child,
    this.surface = ScSurface.white,
    this.radius = ScRadius.soft,
    this.padding = const EdgeInsets.all(16),
    this.watermark,
    this.watermarkAlignment = Alignment.bottomRight,
    this.watermarkShift = const Offset(22, 22),
    this.watermarkSize = 110,
    this.onTap,
    this.height,
    this.width = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    final s = surface;
    final card = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: s.gradient == null ? s.color : null,
        gradient: s.gradient,
        borderRadius: radius,
        border: s.border == null ? null : Border.all(color: s.border!),
        boxShadow: s.glow == null
            ? null
            : [
                BoxShadow(
                  color: s.glow!.withValues(alpha: 0.26),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            if (watermark != null)
              Positioned.fill(
                child: Align(
                  alignment: watermarkAlignment,
                  child: Transform.translate(
                    offset: watermarkShift,
                    child: Transform.rotate(
                      angle: -0.22,
                      child: Icon(
                        watermark,
                        size: watermarkSize,
                        color: s.mark,
                      ),
                    ),
                  ),
                ),
              ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );

    if (onTap == null) return card;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: card,
    );
  }
}

/// Icon chip with a notched (asymmetric) squircle shape.
class ScIconBadge extends StatelessWidget {
  final IconData icon;
  final double size;
  final double? iconSize;
  final Color background;
  final Color foreground;
  final Gradient? gradient;

  const ScIconBadge({
    super.key,
    required this.icon,
    this.size = 40,
    this.iconSize,
    this.background = ScColors.blush,
    this.foreground = ScColors.rose,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: gradient == null ? background : null,
        gradient: gradient,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(size * 0.42),
          topRight: Radius.circular(size * 0.2),
          bottomRight: Radius.circular(size * 0.42),
          bottomLeft: Radius.circular(size * 0.2),
        ),
      ),
      child: Icon(icon, size: iconSize ?? size * 0.48, color: foreground),
    );
  }
}

class ScPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final double fontSize;

  const ScPill({
    super.key,
    required this.label,
    this.icon,
    this.background = ScColors.blush,
    this.foreground = ScColors.rose,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 3, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: scText(
                fontSize,
                weight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ScSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ScSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ScIconBadge(icon: icon, size: 30, iconSize: 16),
        const SizedBox(width: 10),
        Expanded(
          child: Text(title, style: scText(17, weight: FontWeight.w800)),
        ),
        if (actionLabel != null)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionLabel!,
                    style: scText(
                      12.5,
                      weight: FontWeight.w700,
                      color: ScColors.rose,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: ScColors.rose,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Round completion toggle used by habits and routines.
class ScCheckDot extends StatelessWidget {
  final bool done;
  final VoidCallback? onTap;
  final double size;

  const ScCheckDot({super.key, required this.done, this.onTap, this.size = 30});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? ScColors.rose : Colors.transparent,
            border: Border.all(
              color: done
                  ? ScColors.rose
                  : ScColors.rose.withValues(alpha: 0.35),
              width: 1.6,
            ),
          ),
          child: done
              ? Icon(Icons.check_rounded, size: size * 0.6, color: Colors.white)
              : null,
        ),
      ),
    );
  }
}

class ScEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const ScEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 92,
              height: 92,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ScColors.blush.withValues(alpha: 0.55),
                    ),
                  ),
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: ScColors.rose.withValues(alpha: 0.16),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(icon, size: 28, color: ScColors.rose),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: scText(15, weight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: scText(
                12,
                weight: FontWeight.w500,
                color: ScColors.inkSoft,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
