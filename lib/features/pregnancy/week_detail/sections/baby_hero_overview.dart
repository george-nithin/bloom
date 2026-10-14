import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../models/pregnancy_week_detail.dart';
import '../../../../theme/bloom_theme.dart';

// ─── Baby Hero Overview ───────────────────────────────────────────────────────

class BabyHeroOverview extends StatefulWidget {
  final int week;
  final PregnancyWeekDetail detail;
  final String? overviewText;

  const BabyHeroOverview({
    Key? key,
    required this.week,
    required this.detail,
    this.overviewText,
  }) : super(key: key);

  @override
  State<BabyHeroOverview> createState() => _BabyHeroOverviewState();
}

class _BabyHeroOverviewState extends State<BabyHeroOverview>
    with TickerProviderStateMixin {
  // ── Background animation ──────────────────────────────────────────────────
  late final AnimationController _bgCtrl;
  late final Animation<double> _bgAnim;

  // ── Trimester palette ─────────────────────────────────────────────────────
  _TrimesterPalette get _palette {
    if (widget.week <= 13) {
      return const _TrimesterPalette(
        gradientA: [Color(0xFF6BBBFF), Color(0xFF9DD4FF), Color(0xFFD6EEFF)],
        gradientB: [Color(0xFF93C5FD), Color(0xFFBADAFF), Color(0xFFEDF5FF)],
        accentColor: Color(0xFF1A5FB4),
        accentLight: Color(0xFF8EC5F7),
        trimesterName: '1st Trimester',
        tagBg: Color(0xFFD6EEFF),
        tagText: Color(0xFF1A5FB4),
        labelPrimary: Color(0xFF0A3666),
        labelSecondary: Color(0xFF3B82F6),
      );
    } else if (widget.week <= 27) {
      return const _TrimesterPalette(
        gradientA: [Color(0xFFFF8EC4), Color(0xFFFFB5D8), Color(0xFFFFDDEE)],
        gradientB: [Color(0xFFFFA4CA), Color(0xFFFFCBE2), Color(0xFFFFEEF5)],
        accentColor: Color(0xFFB4195F),
        accentLight: Color(0xFFF7A8CE),
        trimesterName: '2nd Trimester',
        tagBg: Color(0xFFFFD6E8),
        tagText: Color(0xFFB4195F),
        labelPrimary: Color(0xFF660A38),
        labelSecondary: Color(0xFFEC4899),
      );
    } else {
      return const _TrimesterPalette(
        gradientA: [Color(0xFFAA88FF), Color(0xFFC8AEFF), Color(0xFFE4D6FF)],
        gradientB: [Color(0xFFBFA0F5), Color(0xFFD5C0FF), Color(0xFFEFEAFF)],
        accentColor: Color(0xFF5B1AB4),
        accentLight: Color(0xFFB89CF7),
        trimesterName: '3rd Trimester',
        tagBg: Color(0xFFE4D6FF),
        tagText: Color(0xFF5B1AB4),
        labelPrimary: Color(0xFF300A66),
        labelSecondary: Color(0xFF9B59E8),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
    _bgAnim = CurvedAnimation(parent: _bgCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette;
    final detail = widget.detail;
    final overview = widget.overviewText ?? detail.overview ?? '';

    return AnimatedBuilder(
      animation: _bgAnim,
      builder: (context, child) {
        final t = _bgAnim.value;

        // Interpolate colors between two gradient states for the moving effect
        final colors = List.generate(
          palette.gradientA.length,
          (i) => Color.lerp(palette.gradientA[i], palette.gradientB[i], t)!,
        );

        // Alignment sweeps left ↔ right for the aurora-like motion
        final begin = Alignment.lerp(
          const Alignment(-0.6, -1.0),
          const Alignment(0.6, -1.0),
          t,
        )!;
        final end = Alignment.lerp(
          const Alignment(0.6, 1.0),
          const Alignment(-0.6, 1.0),
          t,
        )!;

        return Container(
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: begin,
              end: end,
            ),
          ),
          child: child,
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ───────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 34, 22, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Trimester label
                Text(
                  '${_palette.trimesterName}  ·  Week ${widget.week}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _palette.accentColor.withValues(alpha: 0.72),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),

                // "Week" + week-number display — like "Work Life" in reference
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Week',
                      style: GoogleFonts.fraunces(
                        fontSize: 58,
                        fontWeight: FontWeight.w600,
                        color: _palette.labelPrimary,
                        letterSpacing: -2.5,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '${widget.week}',
                        style: GoogleFonts.fraunces(
                          fontSize: 58,
                          fontWeight: FontWeight.w300,
                          color: _palette.accentColor.withValues(alpha: 0.28),
                          letterSpacing: -2.5,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Headline
                Text(
                  _extractHeadline(overview, widget.week),
                  style: GoogleFonts.fraunces(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: _palette.labelPrimary,
                    height: 1.3,
                    letterSpacing: -0.2,
                  ),
                ),

                if (overview.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    overview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      color: _palette.accentColor.withValues(alpha: 0.62),
                      height: 1.55,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ── Horizontal Card Fan ───────────────────────────────────────────
          _buildCardFan(context, _palette, detail),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ─── Horizontal Fan: Left · Center · Right ───────────────────────────────
  //
  // Three cards spread across the full width like a hand of playing cards.
  // Paint order (back → front): Growth | Insight | BabySize
  //
  Widget _buildCardFan(
    BuildContext context,
    _TrimesterPalette palette,
    PregnancyWeekDetail detail,
  ) {
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth; // full screen width (no horizontal padding)
      final cardW = w * 0.44;         // each card = 44% of width
      final centerX = (w - cardW) / 2;
      
      // We want them overlapping in the center.
      // Move left card slightly left of center, right card slightly right.
      final offset = w * 0.08;

      return SizedBox(
        // Height accounts for card body + vertical shift from rotation
        height: 150,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // ── GROWTH card — left, rotated CCW, stacked behind ──────────────────────────
            Positioned(
              left: centerX - offset,
              width: cardW,
              top: 10,
              bottom: 0,
              child: Transform.rotate(
                angle: -0.25, // tilt left
                alignment: Alignment.bottomCenter,
                child: _GrowthCard(
                  week: widget.week,
                  detail: detail,
                  palette: palette,
                  onTap: () => _openMeasurementsPopup(context, detail, palette),
                ),
              ),
            ),

            // ── INSIGHT card — right, rotated CW, stacked behind ─────────────────────────
            Positioned(
              left: centerX + offset,
              width: cardW,
              top: 10,
              bottom: 0,
              child: Transform.rotate(
                angle: 0.25, // tilt right
                alignment: Alignment.bottomCenter,
                child: _InsightCard(
                  week: widget.week,
                  palette: palette,
                  onTap: () => _openInsightPopup(context, detail, palette),
                ),
              ),
            ),

            // ── BABY SIZE card — center, front, no tilt ──────────
            Positioned(
              left: centerX,
              width: cardW,
              top: 0,
              bottom: 0,
              child: Transform.rotate(
                angle: -0.03, // barely perceptible tilt
                alignment: Alignment.bottomCenter,
                child: _BabySizeCard(
                  detail: detail,
                  palette: palette,
                  onTap: () => _openSizePopup(context, detail, palette),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  // ─── Popup launchers ──────────────────────────────────────────────────────

  void _openSizePopup(
    BuildContext context,
    PregnancyWeekDetail detail,
    _TrimesterPalette palette,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SizeDetailModal(
        week: widget.week,
        detail: detail,
        palette: palette,
      ),
    );
  }

  void _openMeasurementsPopup(
    BuildContext context,
    PregnancyWeekDetail detail,
    _TrimesterPalette palette,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MeasurementsDetailModal(
        week: widget.week,
        detail: detail,
        palette: palette,
      ),
    );
  }

  void _openInsightPopup(
    BuildContext context,
    PregnancyWeekDetail detail,
    _TrimesterPalette palette,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _InsightDetailModal(
        week: widget.week,
        detail: detail,
        palette: palette,
      ),
    );
  }

  String _extractHeadline(String text, int week) {
    if (text.isEmpty) return 'A milestone week of growth & wonder';
    final sentences = text.split(RegExp(r'(?<=[.!?])\s+'));
    if (sentences.isNotEmpty) {
      final first = sentences.first.trim();
      if (first.length < 72) return first;
    }
    return 'Your baby is growing beautifully in Week $week';
  }
}

// ─── Baby Size Card ───────────────────────────────────────────────────────────

class _BabySizeCard extends StatefulWidget {
  final PregnancyWeekDetail detail;
  final _TrimesterPalette palette;
  final VoidCallback onTap;

  const _BabySizeCard({
    required this.detail,
    required this.palette,
    required this.onTap,
  });

  @override
  State<_BabySizeCard> createState() => _BabySizeCardState();
}

class _BabySizeCardState extends State<_BabySizeCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final d = widget.detail;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _pressed ? Colors.white.withValues(alpha: 0.90) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.accentLight.withValues(alpha: 0.45), width: 1),
          boxShadow: [
            BoxShadow(
              color: p.accentColor.withValues(alpha: 0.18),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _BadgeChip(label: 'BABY SIZE', palette: p),
                Text(d.fruitEmoji ?? '🥑',
                    style: const TextStyle(fontSize: 20)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Size of a\n${d.fruitSizeName ?? 'Sweet Miracle'}',
              style: GoogleFonts.fraunces(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: p.labelPrimary,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  'Tap to see comparison',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: p.accentColor.withValues(alpha: 0.58),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(Icons.arrow_forward_rounded,
                    size: 11,
                    color: p.accentColor.withValues(alpha: 0.55)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Growth Card ──────────────────────────────────────────────────────────────

class _GrowthCard extends StatefulWidget {
  final int week;
  final PregnancyWeekDetail detail;
  final _TrimesterPalette palette;
  final VoidCallback onTap;

  const _GrowthCard({
    required this.week,
    required this.detail,
    required this.palette,
    required this.onTap,
  });

  @override
  State<_GrowthCard> createState() => _GrowthCardState();
}

class _GrowthCardState extends State<_GrowthCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final d = widget.detail;
    final wk = widget.week;

    final weight = d.babyWeightG != null && d.babyWeightG! > 0
        ? '${d.babyWeightG!.toStringAsFixed(0)}g'
        : '~${(wk * 25)}g';
    final length = d.babyLengthCm != null && d.babyLengthCm! > 0
        ? '${d.babyLengthCm!.toStringAsFixed(1)} cm'
        : '~${(wk * 1.2).toStringAsFixed(1)} cm';

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _pressed ? Colors.white.withValues(alpha: 0.90) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.accentLight.withValues(alpha: 0.45), width: 1),
          boxShadow: [
            BoxShadow(
              color: p.accentColor.withValues(alpha: 0.16),
              blurRadius: 18,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _BadgeChip(label: 'GROWTH', palette: p),
                Icon(Icons.straighten_rounded,
                    size: 14,
                    color: p.accentColor.withValues(alpha: 0.50)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              weight,
              style: GoogleFonts.fraunces(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: p.labelPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              length,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: p.accentColor.withValues(alpha: 0.62),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Insight Card ─────────────────────────────────────────────────────────────

class _InsightCard extends StatefulWidget {
  final int week;
  final _TrimesterPalette palette;
  final VoidCallback onTap;

  const _InsightCard({
    required this.week,
    required this.palette,
    required this.onTap,
  });

  @override
  State<_InsightCard> createState() => _InsightCardState();
}

class _InsightCardState extends State<_InsightCard> {
  bool _pressed = false;

  String get _milestone {
    final w = widget.week;
    if (w <= 6) return 'Heart forms';
    if (w <= 8) return 'Heartbeat';
    if (w <= 10) return 'Tiny fingers';
    if (w <= 13) return 'Reflexes';
    if (w <= 16) return 'Yawning!';
    if (w <= 20) return 'First Kicks';
    if (w <= 24) return 'Hearing you';
    if (w <= 27) return 'Eyes open';
    if (w <= 30) return 'Dream States';
    if (w <= 34) return 'Head down';
    return 'Almost here';
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _pressed ? Colors.white.withValues(alpha: 0.90) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.accentLight.withValues(alpha: 0.45), width: 1),
          boxShadow: [
            BoxShadow(
              color: p.accentColor.withValues(alpha: 0.16),
              blurRadius: 18,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _BadgeChip(label: 'INSIGHT', palette: p),
                Icon(Icons.auto_awesome_rounded,
                    size: 14,
                    color: p.accentColor.withValues(alpha: 0.50)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              _milestone,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.fraunces(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: p.labelPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  'Tap to explore',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: p.accentColor.withValues(alpha: 0.58),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(Icons.arrow_forward_rounded,
                    size: 11,
                    color: p.accentColor.withValues(alpha: 0.55)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Badge chip ───────────────────────────────────────────────────────────────

class _BadgeChip extends StatelessWidget {
  final String label;
  final _TrimesterPalette palette;

  const _BadgeChip({required this.label, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: palette.tagBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: palette.tagText,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

// ─── Trimester Palette ────────────────────────────────────────────────────────

class _TrimesterPalette {
  // Two gradient states — animated between for moving background
  final List<Color> gradientA;
  final List<Color> gradientB;
  final Color accentColor;
  final Color accentLight;
  final String trimesterName;
  final Color tagBg;
  final Color tagText;
  final Color labelPrimary;
  final Color labelSecondary;

  const _TrimesterPalette({
    required this.gradientA,
    required this.gradientB,
    required this.accentColor,
    required this.accentLight,
    required this.trimesterName,
    required this.tagBg,
    required this.tagText,
    required this.labelPrimary,
    required this.labelSecondary,
  });
}

// ─── 1. Size Detail Modal ─────────────────────────────────────────────────────

class _SizeDetailModal extends StatelessWidget {
  final int week;
  final PregnancyWeekDetail detail;
  final _TrimesterPalette palette;

  const _SizeDetailModal(
      {required this.week, required this.detail, required this.palette});

  String _getFruitAsset(String? fruitName) {
    if (fruitName == null)
      return 'assets/images/pregnancy/fruits/poppy-seed.png';
    final name = fruitName.toLowerCase();
    String filename;
    if (name.contains('poppy')) filename = 'poppy-seed.png';
    else if (name.contains('sesame')) filename = 'sesame.png';
    else if (name.contains('lentil')) filename = 'lentils.png';
    else if (name.contains('blueberry')) filename = 'blueberry.png';
    else if (name.contains('raspberry')) filename = 'raspberry.png';
    else if (name.contains('grapefruit')) filename = 'grapefruit.png';
    else if (name.contains('grape')) filename = 'grapes.png';
    else if (name.contains('fig')) filename = 'fig.png';
    else if (name.contains('lime')) filename = 'lime.png';
    else if (name.contains('lemon')) filename = 'lemon.png';
    else if (name.contains('peach')) filename = 'peach.png';
    else if (name.contains('apple')) filename = 'apple.png';
    else if (name.contains('avocado')) filename = 'avocado.png';
    else if (name.contains('pear')) filename = 'pear.png';
    else if (name.contains('mango')) filename = 'mango.png';
    else if (name.contains('banana')) filename = 'banana.png';
    else if (name.contains('carrot')) filename = 'carrot.png';
    else if (name.contains('papaya')) filename = 'papaya.png';
    else if (name.contains('corn')) filename = 'corn.png';
    else if (name.contains('cauliflower')) filename = 'Cauliflower.png';
    else if (name.contains('eggplant')) filename = 'Eggplant.png';
    else if (name.contains('cabbage')) filename = 'Cabbage.png';
    else if (name.contains('coconut')) filename = 'coconut.png';
    else if (name.contains('pineapple')) filename = 'pineapple.png';
    else if (name.contains('cantaloupe')) filename = 'Cantaloupe.png';
    else filename = 'avocado.png';
    return 'assets/images/pregnancy/fruits/$filename';
  }

  @override
  Widget build(BuildContext context) {
    final fruitName = detail.fruitSizeName ?? 'Sweet Seed';
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10)),
          ),
          const SizedBox(height: 24),
          Text('BABY SIZE',
              style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.accentColor,
                  letterSpacing: 1.2)),
          const SizedBox(height: 6),
          Text(
            'Week $week: $fruitName ${detail.fruitEmoji ?? ''}',
            style: GoogleFonts.fraunces(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E1822)),
          ),
          const SizedBox(height: 24),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: palette.tagBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.accentLight, width: 1),
            ),
            padding: const EdgeInsets.all(18),
            child: Image.asset(
              _getFruitAsset(detail.fruitSizeName),
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Center(
                  child: Text(detail.fruitEmoji ?? '🥑',
                      style: const TextStyle(fontSize: 54))),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.tagBg.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.accentLight),
            ),
            child: Text(
              'At Week $week, your baby is roughly the size of a $fruitName. '
              'Their body is steadily growing in proportion, and vital internal '
              'structures are maturing every day.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 13.5,
                  color: const Color(0xFF4A4250),
                  height: 1.55),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.accentColor,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            child: Text('Got it',
                style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─── 2. Measurements Detail Modal ─────────────────────────────────────────────

class _MeasurementsDetailModal extends StatelessWidget {
  final int week;
  final PregnancyWeekDetail detail;
  final _TrimesterPalette palette;

  const _MeasurementsDetailModal(
      {required this.week, required this.detail, required this.palette});

  @override
  Widget build(BuildContext context) {
    final weight = detail.babyWeightG != null && detail.babyWeightG! > 0
        ? detail.babyWeightG!
        : (week * 25).toDouble();
    final length = detail.babyLengthCm != null && detail.babyLengthCm! > 0
        ? detail.babyLengthCm!
        : (week * 1.2);
    final weightPct = (weight / 3500.0).clamp(0.02, 1.0);
    final lengthPct = (length / 51.0).clamp(0.04, 1.0);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10)),
          ),
          const SizedBox(height: 24),
          Text('GROWTH',
              style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.accentColor,
                  letterSpacing: 1.2)),
          const SizedBox(height: 6),
          Text('Week $week Growth Vitals',
              style: GoogleFonts.fraunces(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E1822))),
          const SizedBox(height: 24),
          _buildMetricBar(
            title: 'Baby Weight',
            value: '${weight.toStringAsFixed(0)} g',
            target: 'Full-term target: ~3500g',
            progress: weightPct,
            color: palette.accentColor,
            icon: Icons.scale_rounded,
          ),
          const SizedBox(height: 16),
          _buildMetricBar(
            title: 'Length',
            value: '${length.toStringAsFixed(1)} cm',
            target: 'Full-term target: ~51cm',
            progress: lengthPct,
            color: palette.labelSecondary,
            icon: Icons.straighten_rounded,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.accentColor,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            child: Text('Close',
                style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBar({
    required String title,
    required String value,
    required String target,
    required double progress,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 8),
              Text(title,
                  style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: color)),
              const Spacer(),
              Text(value,
                  style: GoogleFonts.fraunces(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: BloomColors.textDark)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: color.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(height: 6),
          Text(target,
              style: GoogleFonts.inter(
                  fontSize: 11, color: Colors.grey.shade500)),
        ],
      ),
    );
  }
}

// ─── 3. Insight Detail Modal ──────────────────────────────────────────────────

class _InsightDetailModal extends StatelessWidget {
  final int week;
  final PregnancyWeekDetail detail;
  final _TrimesterPalette palette;

  const _InsightDetailModal(
      {required this.week, required this.detail, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10)),
          ),
          const SizedBox(height: 24),
          Text('MILESTONE',
              style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.accentColor,
                  letterSpacing: 1.2)),
          const SizedBox(height: 6),
          Text('Week $week Breakthrough',
              style: GoogleFonts.fraunces(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E1822))),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.tagBg.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.accentLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded,
                        size: 18, color: palette.accentColor),
                    const SizedBox(width: 8),
                    Text("What's happening this week?",
                        style: GoogleFonts.inter(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: palette.accentColor)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  detail.babyDevelopment ??
                      detail.overview ??
                      'Your baby is actively forming new nerve connections, '
                          'practicing breathing motions, and responding to your '
                          'touch and voice.',
                  style: GoogleFonts.inter(
                      fontSize: 13.5,
                      color: const Color(0xFF2E2436),
                      height: 1.6),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.accentColor,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            child: Text('Understood',
                style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
