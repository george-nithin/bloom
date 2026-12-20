import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../models/pregnancy_week_detail.dart';
import '../../../../theme/bloom_theme.dart';
import '../theme/week_detail_theme.dart';

/// Modern editorial Bento hero for the Pregnancy Week Detail screen.
class BabyHeroOverview extends StatelessWidget {
  final int week;
  final PregnancyWeekDetail detail;
  final String? overviewText;
  final bool showSizeHero;

  const BabyHeroOverview({
    super.key,
    required this.week,
    required this.detail,
    this.overviewText,
    this.showSizeHero = false,
  });

  static String fruitAssetFor(String? fruitName) {
    if (fruitName == null || fruitName.trim().isEmpty) {
      return 'assets/images/pregnancy/fruits/avocado.webp';
    }
    final name = fruitName.toLowerCase();
    String filename;
    if (name.contains('poppy')) {
      filename = 'poppy-seed.webp';
    } else if (name.contains('sesame')) {
      filename = 'sesame.webp';
    } else if (name.contains('lentil')) {
      filename = 'lentils.webp';
    } else if (name.contains('blueberry')) {
      filename = 'blueberry.webp';
    } else if (name.contains('raspberry')) {
      filename = 'raspberry.webp';
    } else if (name.contains('grapefruit')) {
      filename = 'grapefruit.webp';
    } else if (name.contains('grape')) {
      filename = 'grapes.webp';
    } else if (name.contains('fig')) {
      filename = 'fig.webp';
    } else if (name.contains('lime')) {
      filename = 'lime.webp';
    } else if (name.contains('lemon')) {
      filename = 'lemon.webp';
    } else if (name.contains('peach')) {
      filename = 'peach.webp';
    } else if (name.contains('apple')) {
      filename = 'apple.webp';
    } else if (name.contains('avocado')) {
      filename = 'avocado.webp';
    } else if (name.contains('pear')) {
      filename = 'pear.webp';
    } else if (name.contains('mango')) {
      filename = 'mango.webp';
    } else if (name.contains('banana')) {
      filename = 'banana.webp';
    } else if (name.contains('carrot')) {
      filename = 'carrot.webp';
    } else if (name.contains('papaya')) {
      filename = 'papaya.webp';
    } else if (name.contains('corn')) {
      filename = 'corn.webp';
    } else if (name.contains('cauliflower')) {
      filename = 'Cauliflower.webp';
    } else if (name.contains('eggplant')) {
      filename = 'Eggplant.webp';
    } else if (name.contains('cabbage')) {
      filename = 'Cabbage.webp';
    } else if (name.contains('coconut')) {
      filename = 'coconut.webp';
    } else if (name.contains('pineapple')) {
      filename = 'pineapple.webp';
    } else if (name.contains('cantaloupe')) {
      filename = 'Cantaloupe.webp';
    } else {
      filename = 'avocado.webp';
    }
    return 'assets/images/pregnancy/fruits/$filename';
  }

  String _headline(String overview) {
    if (overview.trim().isEmpty) {
      return 'Your little one is growing steadily this week.';
    }
    final firstSentence = overview.split(RegExp(r'(?<=[.!?])\s+')).first.trim();
    if (firstSentence.length <= 82) return firstSentence;
    return '${firstSentence.substring(0, 79)}...';
  }

  String _growthSummary() {
    final len = detail.babyLengthCm;
    final wt = detail.babyWeightG;
    if (len != null && wt != null) {
      return '${len.toStringAsFixed(1)} cm · ${wt >= 1000 ? '${(wt / 1000).toStringAsFixed(2)} kg' : '${wt.round()} g'}';
    }
    if (len != null) return '${len.toStringAsFixed(1)} cm';
    if (wt != null) return '${wt.round()} g';
    return 'Tap to view';
  }

  @override
  Widget build(BuildContext context) {
    final accent = TrimesterHelper.colorForWeek(week);
    final trimesterLabel = TrimesterHelper.labelForWeek(week);
    final overview = (overviewText ?? detail.overview ?? '').trim();
    final fruitName = detail.fruitSizeName?.trim().isNotEmpty == true
        ? detail.fruitSizeName!
        : 'Growing Berry';
    final weeksLeft = (40 - week).clamp(0, 40);

    return Column(
      key: const ValueKey('baby_hero_overview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showSizeHero) ...[
          // ── Section Header Row ("Your Baby" · "Trimester") ───────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Baby',
                  style: GoogleFonts.roboto(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                    letterSpacing: -0.3,
                  ),
                ),
                GestureDetector(
                  onTap: () => _openInsightSheet(context, accent, overview),
                  child: Text(
                    trimesterLabel,
                    style: GoogleFonts.roboto(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: BloomColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // ── Floating Hero Pill Card with Subtle Stacked Depth ────────────
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // Subtle stacked shadow card underneath (matching reference)
              Positioned(
                left: 16,
                right: 16,
                bottom: -6,
                height: 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2D1B14).withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _openSizeSheet(context, accent),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: const Color(0xFFF3E7EC)),
                    boxShadow: [
                      BoxShadow(
                        color: BloomColors.primary.withValues(alpha: 0.06),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Glowing radial-gradient orb holding the fruit illustration
                      Container(
                        width: 60,
                        height: 60,
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            colors: [Color(0xFFFFC299), Color(0xFFF37A64)],
                            center: Alignment(-0.25, -0.25),
                            radius: 0.95,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF37A64)
                                  .withValues(alpha: 0.34),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          fruitAssetFor(detail.fruitSizeName),
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.child_care_rounded,
                            size: 28,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              weeksLeft == 0
                                  ? 'Week $week · Due week'
                                  : 'Week $week · $weeksLeft wks to go',
                              style: GoogleFonts.roboto(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: BloomColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Size of a $fruitName',
                              style: GoogleFonts.roboto(
                                fontSize: 17.5,
                                fontWeight: FontWeight.w800,
                                color: BloomColors.textDark,
                                letterSpacing: -0.2,
                              ),
                            ),
                            if (overview.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                _headline(overview),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.roboto(
                                  fontSize: 12.5,
                                  color: BloomColors.textMuted,
                                  height: 1.38,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: BloomColors.textMuted.withValues(alpha: 0.65),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
        ],

        // ── Quick Highlights Header ("Baby Overview" · "Show more") ────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Baby Overview',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _openInsightSheet(context, accent, overview),
                child: Text(
                  'Show more',
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: BloomColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // ── Soft Rounded White Tray with 2×2 Glowing-Orb Pills ─────────────
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFF3E7EC)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2D1B14).withValues(alpha: 0.035),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _GlowOrbPill(
                      key: const ValueKey('bento_tile_size'),
                      icon: Icons.eco_rounded,
                      gradLight: const Color(0xFFFFC194),
                      gradDark: const Color(0xFFF08056),
                      title: 'Baby Size',
                      subtitle: fruitName,
                      onTap: () => _openSizeSheet(context, accent),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GlowOrbPill(
                      key: const ValueKey('bento_tile_growth'),
                      icon: Icons.straighten_rounded,
                      gradLight: const Color(0xFFFF8AB4),
                      gradDark: BloomColors.primary,
                      title: 'Growth',
                      subtitle: _growthSummary(),
                      onTap: () => _openGrowthSheet(context, accent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _GlowOrbPill(
                      key: const ValueKey('bento_tile_insight'),
                      icon: Icons.auto_awesome_rounded,
                      gradLight: const Color(0xFFCBB6F8),
                      gradDark: const Color(0xFF8C5CF2),
                      title: 'Insight',
                      subtitle: 'Week $week brief',
                      onTap: () => _openInsightSheet(context, accent, overview),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GlowOrbPill(
                      icon: Icons.calendar_today_rounded,
                      gradLight: const Color(0xFF9CD8B0),
                      gradDark: const Color(0xFF56A86B),
                      title: 'Countdown',
                      subtitle: weeksLeft == 0 ? 'Due week' : '$weeksLeft wks left',
                      onTap: () => _openInsightSheet(context, accent, overview),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  // ── Detail Bottom Sheets ──────────────────────────────────────────────────

  void _openSizeSheet(BuildContext context, Color accent) {
    final fruitName = detail.fruitSizeName ?? 'Growing Berry';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditorialDetailSheet(
        accent: accent,
        badge: 'SIZE COMPARISON · WEEK $week',
        title: 'About the size of a $fruitName',
        visual: Container(
          width: 112,
          height: 112,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFFFF4F7),
            border: Border.all(color: accent.withValues(alpha: 0.2)),
          ),
          child: Image.asset(
            fruitAssetFor(detail.fruitSizeName),
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) =>
                Icon(Icons.eco_rounded, size: 48, color: accent),
          ),
        ),
        body:
            'At week $week, your baby is roughly the size of a $fruitName (${_growthSummary()}), developing new features every day.',
      ),
    );
  }

  void _openGrowthSheet(BuildContext context, Color accent) {
    final len = detail.babyLengthCm != null
        ? '${detail.babyLengthCm!.toStringAsFixed(1)} cm'
        : 'Developing';
    final wt = detail.babyWeightG != null
        ? (detail.babyWeightG! >= 1000
            ? '${(detail.babyWeightG! / 1000).toStringAsFixed(2)} kg'
            : '${detail.babyWeightG!.round()} g')
        : 'Growing';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditorialDetailSheet(
        accent: accent,
        badge: 'GROWTH MEASUREMENTS · WEEK $week',
        title: 'Estimated Length & Weight',
        visual: Row(
          children: [
            Expanded(
              child: _SheetStatBox(
                icon: Icons.straighten_rounded,
                label: 'Length',
                value: len,
                accent: BloomColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SheetStatBox(
                icon: Icons.monitor_weight_outlined,
                label: 'Weight',
                value: wt,
                accent: const Color(0xFF8C5CF2),
              ),
            ),
          ],
        ),
        body:
            'Every baby grows at their own unique pace. These measurements represent typical averages for Week $week.',
      ),
    );
  }

  void _openInsightSheet(BuildContext context, Color accent, String overview) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditorialDetailSheet(
        accent: accent,
        badge: 'WEEKLY OVERVIEW · WEEK $week',
        title: 'What\'s special about Week $week',
        body: overview.isNotEmpty
            ? overview
            : 'Week $week brings important developmental milestones as your baby continues to grow.',
      ),
    );
  }
}

class _GlowOrbPill extends StatelessWidget {
  final IconData icon;
  final Color gradLight;
  final Color gradDark;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _GlowOrbPill({
    super.key,
    required this.icon,
    required this.gradLight,
    required this.gradDark,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFFFDF9FB),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF4E8ED)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D1B14).withValues(alpha: 0.025),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [gradLight, gradDark],
                  center: const Alignment(-0.25, -0.25),
                  radius: 0.95,
                ),
                boxShadow: [
                  BoxShadow(
                    color: gradDark.withValues(alpha: 0.3),
                    blurRadius: 7,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, size: 15, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: BloomColors.textDark,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: BloomColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditorialDetailSheet extends StatelessWidget {
  final Color accent;
  final String badge;
  final String title;
  final Widget? visual;
  final String body;

  const _EditorialDetailSheet({
    required this.accent,
    required this.badge,
    required this.title,
    this.visual,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 30),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5D8DC),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                badge,
                style: GoogleFonts.roboto(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: accent,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: BloomColors.textDark,
              ),
            ),
            if (visual != null) ...[
              const SizedBox(height: 18),
              visual!,
            ],
            const SizedBox(height: 18),
            Text(
              body,
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 14.5,
                height: 1.6,
                color: BloomColors.textMuted,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BloomColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Text(
                  'Got it',
                  style: GoogleFonts.roboto(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetStatBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _SheetStatBox({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: BloomColors.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.roboto(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: BloomColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
