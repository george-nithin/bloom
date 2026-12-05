import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Self Care design system for Bloom.
///
/// A calm, multi-toned botanical wellness palette: warm linen neutrals,
/// eucalyptus sage, ocean aqua, twilight lavender, warm honey apricot, and
/// Bloom's signature rose used deliberately as a focal accent.
class ScColors {
  ScColors._();

  /// Signature Bloom rose (used intentionally as focal accent).
  static const Color rose = Color(0xFFF04A88);
  static const Color roseDeep = Color(0xFFD93578);
  static const Color roseSoft = Color(0xFFFF8DB8);
  static const Color coral = Color(0xFFE87A64);
  static const Color plum = Color(0xFF7B5CE0); // Soft twilight lavender-violet
  static const Color sage = Color(0xFF4F9D7A); // Botanical eucalyptus sage
  static const Color ocean = Color(0xFF3998A6); // Serene hydration aqua
  static const Color amber = Color(0xFFD98B38); // Warm honey apricot
  static const Color sky = Color(0xFF4A8EC2); // Calm breath sky
  static const Color blush = Color(0xFFFFE5EE);
  static const Color petal = Color(0xFFF5F2F3); // Calm warm linen track
  static const Color mist = Color(0xFFFAF8F7); // Warm ivory canvas
  static const Color ink = Color(0xFF261E22); // Deep warm charcoal
  static const Color inkSoft = Color(0xFF72686D); // Calm stone taupe
  static const Color line = Color(0xFFEBE4E7); // Hairline warm stone border
}

class ScGradients {
  ScGradients._();

  static const LinearGradient rose = LinearGradient(
    colors: [Color(0xFFFF689D), Color(0xFFE2387E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient plum = LinearGradient(
    colors: [Color(0xFF9378F0), Color(0xFF6B4ED4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient coral = LinearGradient(
    colors: [Color(0xFFF49A7E), Color(0xFFE26D5A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient sage = LinearGradient(
    colors: [Color(0xFF6BB592), Color(0xFF438C6B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient ocean = LinearGradient(
    colors: [Color(0xFF56B8C2), Color(0xFF2E8799)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient blush = LinearGradient(
    colors: [Color(0xFFFFF4EA), Color(0xFFFFFAF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient skySoft = LinearGradient(
    colors: [Color(0xFFEBF5FC), Color(0xFFF7FBFE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient amberSoft = LinearGradient(
    colors: [Color(0xFFFFF3E3), Color(0xFFFFFAF2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient lavenderSoft = LinearGradient(
    colors: [Color(0xFFF3EEFF), Color(0xFFFAF8FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient sageSoft = LinearGradient(
    colors: [Color(0xFFECF7F1), Color(0xFFF7FCF9)],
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

/// Tonal pairs used for icon chips across a balanced botanical wellness palette.
class ScTone {
  final Color bg;
  final Color fg;
  const ScTone(this.bg, this.fg);

  static const ScTone rose = ScTone(Color(0xFFFFE6F0), ScColors.rose);
  static const ScTone plum = ScTone(Color(0xFFEEE8FF), ScColors.plum);
  static const ScTone coral = ScTone(Color(0xFFFFEAE3), ScColors.coral);
  static const ScTone berry = ScTone(Color(0xFFE6F5EE), ScColors.sage);
  static const ScTone ocean = ScTone(Color(0xFFE3F5F7), ScColors.ocean);
  static const ScTone amber = ScTone(Color(0xFFFFF1DE), ScColors.amber);
  static const ScTone neutral = ScTone(Color(0xFFF1EEF0), ScColors.inkSoft);

  static const List<ScTone> all = [berry, ocean, plum, coral, amber, rose];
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
  static const ScSurface sage = ScSurface(
    gradient: ScGradients.sage,
    fg: Colors.white,
    sub: Color(0xEBFFFFFF),
    chipBg: Color(0x2EFFFFFF),
    chipFg: Colors.white,
    mark: Color(0x22FFFFFF),
    glow: ScColors.sage,
  );
  static const ScSurface ocean = ScSurface(
    gradient: ScGradients.ocean,
    fg: Colors.white,
    sub: Color(0xEBFFFFFF),
    chipBg: Color(0x2EFFFFFF),
    chipFg: Colors.white,
    mark: Color(0x22FFFFFF),
    glow: ScColors.ocean,
  );
  static const ScSurface sky = ScSurface(
    gradient: ScGradients.skySoft,
    border: Color(0xFFD5E9F6),
    fg: ScColors.ink,
    sub: ScColors.inkSoft,
    chipBg: Colors.white,
    chipFg: ScColors.sky,
    mark: Color(0x1A4A8EC2),
  );
  static const ScSurface amber = ScSurface(
    gradient: ScGradients.amberSoft,
    border: Color(0xFFF5DFC2),
    fg: ScColors.ink,
    sub: ScColors.inkSoft,
    chipBg: Colors.white,
    chipFg: ScColors.amber,
    mark: Color(0x1AD98B38),
  );
  static const ScSurface lavender = ScSurface(
    gradient: ScGradients.lavenderSoft,
    border: Color(0xFFE2D8FA),
    fg: ScColors.ink,
    sub: ScColors.inkSoft,
    chipBg: Colors.white,
    chipFg: ScColors.plum,
    mark: Color(0x1A7B5CE0),
  );
  static const ScSurface blush = ScSurface(
    gradient: ScGradients.blush,
    border: Color(0xFFF4E1D6),
    fg: ScColors.ink,
    sub: ScColors.inkSoft,
    chipBg: Colors.white,
    chipFg: ScColors.coral,
    mark: Color(0x1AE87A64),
  );
  static const ScSurface white = ScSurface(
    color: Colors.white,
    border: ScColors.line,
    fg: ScColors.ink,
    sub: ScColors.inkSoft,
    chipBg: ScColors.petal,
    chipFg: ScColors.ink,
    mark: Color(0x0E261E22),
  );

  static const List<ScSurface> all = [sage, ocean, lavender, amber, coral, white];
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
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: fontSize + 3, color: foreground),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: scText(
                fontSize,
                weight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ],
        ),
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
