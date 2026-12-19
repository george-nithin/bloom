import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';

import '../../domain/reproductive/reproductive.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../pregnancy/week_detail/widgets/bloom_guidance_chat_screen.dart';
import 'act_fertility_chances.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Typography helper (100% Roboto, Bloom warm palette)
// ─────────────────────────────────────────────────────────────────────────────

TextStyle _roboto(
  double size, {
  FontWeight w = FontWeight.w500,
  Color c = BloomColors.textDark,
  double? h,
  double? ls,
}) =>
    GoogleFonts.roboto(
      fontSize: size,
      fontWeight: w,
      color: c,
      height: h,
      letterSpacing: ls,
    );

// ─────────────────────────────────────────────────────────────────────────────
// MAIN SCREEN: All About Conception
// ─────────────────────────────────────────────────────────────────────────────

class ConceptionTipsScreen extends StatefulWidget {
  const ConceptionTipsScreen({super.key});

  @override
  State<ConceptionTipsScreen> createState() => _ConceptionTipsScreenState();
}

class _ConceptionTipsScreenState extends State<ConceptionTipsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _curveController;
  final Set<int> _completedActions = {0};
  int? _expandedMythIndex = 0;

  static const _dailyActions = [
    _ConceptionAction(
      title: 'Folic acid (400–800 mcg)',
      subtitle:
          'Take daily starting at least one month before conception to lower neural tube defect risk.',
      icon: Icons.medication_liquid_rounded,
      accent: BloomColors.primary,
      tint: Color(0xFFFFEEF4),
    ),
    _ConceptionAction(
      title: 'Log fertile biomarkers',
      subtitle:
          'Track cervical mucus clarity, LH ovulation strips, or waking basal temperature each morning.',
      icon: Icons.track_changes_rounded,
      accent: Color(0xFF2B8A8A),
      tint: Color(0xFFE9F6F5),
    ),
    _ConceptionAction(
      title: 'Rest & steady hydration',
      subtitle:
          'Aim for 7–9 hours of regular sleep and balanced meals to support predictable ovulation.',
      icon: Icons.bedtime_rounded,
      accent: Color(0xFFD97724),
      tint: Color(0xFFFFF4E8),
    ),
  ];

  static const _guides = [
    _ConceptionGuide(
      title: 'Timing & Ovulation',
      subtitle: '6-day window, LH surge & frequency',
      svgAsset: 'assets/images/self_care/assessments.svg',
      icon: Icons.calendar_today_rounded,
      theme: BloomGuidanceTheme.mentalHealth,
      messages: [
        'Your fertile window spans 6 days each cycle: the 5 days leading up to ovulation plus ovulation day itself.',
        'Sperm can survive in fertile cervical mucus for up to 5 days, while an egg remains viable for 12 to 24 hours after release.',
        'Having intercourse every 1 to 2 days during the fertile window yields conception rates comparable to daily intercourse while reducing pressure.',
        'Ovulation predictor kits (OPKs) detect the luteinizing hormone (LH) surge roughly 24 to 36 hours before ovulation.',
        'Clear, stretchy, egg-white cervical mucus signals rising estrogen and peak receptivity right before egg release.',
      ],
    ),
    _ConceptionGuide(
      title: 'Nutrition & Supplements',
      subtitle: 'Folate, vitamin D, iron & caffeine',
      svgAsset: 'assets/images/self_care/hydration.svg',
      icon: Icons.eco_rounded,
      theme: BloomGuidanceTheme.partnerTips,
      messages: [
        'Start a prenatal vitamin containing 400 to 800 mcg of folic acid daily at least 1 to 3 months before trying to conceive.',
        'Include iron-rich foods (lentils, spinach, lean meats) paired with vitamin C to build healthy preconception stores.',
        'Keep caffeine intake moderate — under 200 mg per day (roughly one 12-oz cup of brewed coffee).',
        'Prioritize omega-3 DHA from low-mercury fish (such as salmon or sardines) or an algae-based supplement.',
        'Ask your clinician whether checking vitamin D and B12 levels makes sense for your diet and sun exposure.',
      ],
    ),
    _ConceptionGuide(
      title: 'Lifestyle & Partner Health',
      subtitle: 'Sleep, movement & sperm quality',
      svgAsset: 'assets/images/self_care/yoga.svg',
      icon: Icons.favorite_outline_rounded,
      theme: BloomGuidanceTheme.specialConditions,
      messages: [
        'Consistent 7 to 9 hours of sleep supports regular luteinizing hormone pulses and predictable ovulation.',
        'Moderate movement such as brisk walking, yoga, or strength training supports insulin sensitivity and reproductive health.',
        'Avoid smoking and vaping, and minimize alcohol while trying to conceive — both affect egg and sperm quality.',
        'Sperm take roughly 74 days to mature, so partner habits (avoiding excess heat, tobacco, and heavy alcohol) matter 2 to 3 months ahead.',
        'Use fertility-friendly lubricants if needed; standard petroleum or silicone lubricants can slow sperm motility.',
      ],
    ),
    _ConceptionGuide(
      title: 'Preconception Check-up',
      subtitle: 'Screenings, vaccines & when to ask',
      svgAsset: 'assets/images/assessments/thyroid.svg',
      icon: Icons.medical_services_outlined,
      theme: BloomGuidanceTheme.lifestyle,
      messages: [
        'Schedule a preconception visit to review current prescriptions, supplements, and family health history.',
        'Confirm immunity to rubella and varicella before pregnancy, as live vaccines are given at least one month prior to conceiving.',
        'If you have irregular cycles, fatigue, or thyroid history, ask your clinician about a baseline TSH screening.',
        'Clinical guidance recommends consulting a fertility specialist after 12 months of trying if under age 35, or after 6 months if 35 or older.',
        'Seek earlier evaluation at any age if cycles are consistently shorter than 21 days, longer than 35 days, or absent.',
      ],
    ),
  ];

  static const _myths = [
    _MythFact(
      myth: 'You must ovulate on Day 14 of your cycle.',
      fact:
          'Only a minority of cycles ovulate on Day 14. Ovulation typically occurs 12 to 14 days before your next period, which shifts earlier in shorter cycles and later in longer ones.',
    ),
    _MythFact(
      myth: 'Lying flat or elevating your hips after sex increases conception odds.',
      fact:
          'Motile sperm enter the cervical canal within seconds to minutes. Resting briefly is comfortable, but elevating your legs has no clinical effect on pregnancy rates.',
    ),
    _MythFact(
      myth: 'You need to have sex every single day during the fertile window.',
      fact:
          'Clinical studies show intercourse every 1 to 2 days across the fertile window achieves essentially the same per-cycle pregnancy rate as daily timing.',
    ),
    _MythFact(
      myth: 'If it takes more than two months, something must be wrong.',
      fact:
          'Even in healthy couples with well-timed intercourse, the average chance of conceiving is about 20% to 25% per cycle, with roughly 85% conceiving within one year.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _curveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _curveController.dispose();
    super.dispose();
  }

  void _toggleAction(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_completedActions.contains(index)) {
        _completedActions.remove(index);
      } else {
        _completedActions.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bloomState = context.watch<BloomState>();

    final todayCal = bloomState.currentReproductiveDate;
    final today = DateTime(todayCal.year, todayCal.month, todayCal.day);
    final resolved = bloomState.resolveOvulationAndFertility();
    final ssotStats = resolved.statistics.value!;
    final ssotOv = resolved.ovulation.value;
    final ssotFertile = resolved.fertileWindow.value;
    final dayState = resolved.dayState;

    final cyLen = ssotStats.effectiveCycleLength.clamp(21, 45);
    final pLen = ssotStats.effectivePeriodLength.clamp(2, 9);
    final ovulationDay =
        ssotOv?.estimatedCycleDay ?? (cyLen - 14).clamp(pLen + 2, cyLen - 10);
    final fertileStartDay = ssotFertile != null && ssotOv != null
        ? (ovulationDay - ssotOv.estimatedOvulationDate.daysSince(ssotFertile.start))
            .clamp(1, ovulationDay)
        : (ovulationDay - 5).clamp(1, ovulationDay);
    final currentDay = dayState.cycleDay.value?.clamp(1, cyLen);

    final expectedOvulation = ssotOv != null
        ? DateTime(
            ssotOv.estimatedOvulationDate.year,
            ssotOv.estimatedOvulationDate.month,
            ssotOv.estimatedOvulationDate.day,
          )
        : null;
    final hasCycleData = !resolved.history.isEmpty && ssotOv != null;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F6),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _AtmosphericHeroSection(
              animation: _curveController,
              cyLen: cyLen,
              pLen: pLen,
              fertileStartDay: fertileStartDay,
              ovulationDay: ovulationDay,
              currentDay: currentDay,
              dayState: dayState,
              today: today,
              hasCycleData: hasCycleData,
              onBack: () => Navigator.of(context).pop(),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Connected Peak Days Card (Ref 1) ──────────────────────
                _PeakWindowConnectedCard(
                  expectedOvulation: expectedOvulation,
                  ovulationDay: ovulationDay,
                  hasCycleData: hasCycleData,
                  today: today,
                  onOpenCalendar: () => Navigator.of(context)
                      .push(FertilityChancesScreen.route()),
                ),
                const SizedBox(height: 18),

                // ── Weekly Preconception Focus with Segmented Arc (Ref 5) ─
                _SegmentedArcActionsCard(
                  actions: _dailyActions,
                  completedIndices: _completedActions,
                  onToggle: _toggleAction,
                ),
                const SizedBox(height: 18),

                // ── 6-Day Fertile Window Stage Breakdown (Ref 4) ──────────
                _FertileStagesSummaryCard(
                  cyLen: cyLen,
                  pLen: pLen,
                  fertileStartDay: fertileStartDay,
                  ovulationDay: ovulationDay,
                ),
                const SizedBox(height: 22),

                // ── Illustrated Conception Guides (Pregnancy Details style) ─
                _SectionHeader(
                  eyebrow: 'ESSENTIAL GUIDES',
                  title: 'Evidence-based conception library',
                  subtitle:
                      'Tap any guide to open step-by-step clinical notes.',
                ),
                const SizedBox(height: 12),
                _ConceptionGuidesGrid(guides: _guides),
                const SizedBox(height: 22),

                // ── Clinical Numbers at a Glance ──────────────────────────
                const _ClinicalSnapshotCard(),
                const SizedBox(height: 22),

                // ── Myth vs Clinical Fact ─────────────────────────────────
                _SectionHeader(
                  eyebrow: 'EVIDENCE CHECK',
                  title: 'Common myths, clarified',
                  subtitle:
                      'Grounded in ACOG and ASRM reproductive guidelines.',
                ),
                const SizedBox(height: 12),
                ...List.generate(_myths.length, (i) {
                  final item = _myths[i];
                  final expanded = _expandedMythIndex == i;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _MythFactTile(
                      item: item,
                      expanded: expanded,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _expandedMythIndex = expanded ? null : i;
                        });
                      },
                    ),
                  );
                }),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. ATMOSPHERIC HERO + LUMINOUS FERTILE RHYTHM CURVE (Ref 2)
// ─────────────────────────────────────────────────────────────────────────────

class _AtmosphericHeroSection extends StatelessWidget {
  final Animation<double> animation;
  final int cyLen;
  final int pLen;
  final int fertileStartDay;
  final int ovulationDay;
  final int? currentDay;
  final DayReproductiveState dayState;
  final DateTime today;
  final bool hasCycleData;
  final VoidCallback onBack;

  const _AtmosphericHeroSection({
    required this.animation,
    required this.cyLen,
    required this.pLen,
    required this.fertileStartDay,
    required this.ovulationDay,
    required this.currentDay,
    required this.dayState,
    required this.today,
    required this.hasCycleData,
    required this.onBack,
  });

  String _insightMessage() {
    final phase = dayState.phase.value;
    if (phase == CyclePhase.pregnant) {
      return 'Ovulation estimates are paused during active pregnancy';
    }
    if (phase == CyclePhase.postpartum) {
      return 'Ovulation estimates are paused during postpartum recovery';
    }
    if (!hasCycleData || currentDay == null) {
      return 'Log your last period to personalize your 6-day fertile window';
    }
    if (dayState.isOvulationDay || dayState.fertilityBand.value == FertilityBand.peak) {
      return 'Estimated peak ovulation day — highest fertility timing in your cycle';
    }
    if (dayState.isFertileWindowDay ||
        dayState.fertilityBand.value == FertilityBand.high ||
        dayState.fertilityBand.value == FertilityBand.moderate) {
      final daysToOv = ovulationDay - currentDay!;
      if (daysToOv > 0) {
        return 'Inside your fertile window · estimated ovulation in $daysToOv ${daysToOv == 1 ? 'day' : 'days'}';
      }
      return 'Inside your 6-day fertile window today';
    }
    if (currentDay! < fertileStartDay) {
      final wait = fertileStartDay - currentDay!;
      return 'Fertile window opens in $wait ${wait == 1 ? 'day' : 'days'} (Cycle Day $fertileStartDay)';
    }
    return 'Luteal phase · next fertile window begins next cycle';
  }

  String _headerSubtitle() {
    if (!hasCycleData || currentDay == null) {
      return '$cyLen-day cycle baseline';
    }
    final todayStr = DateFormat('EEEE, d MMM').format(today);
    return '$todayStr · Day $currentDay of $cyLen';
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFDCE8),
            Color(0xFFFFEFE7),
            Color(0xFFFFFAF6),
            Color(0xFFFFF9F6),
          ],
          stops: [0.0, 0.36, 0.78, 1.0],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, topPad + 10, 18, 16),
        child: Column(
          children: [
            // Top App Bar row
            Row(
              children: [
                Material(
                  color: Colors.white.withValues(alpha: 0.78),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onBack,
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'All About Conception',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _roboto(
                          18,
                          w: FontWeight.w800,
                          c: BloomColors.textDark,
                          ls: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _headerSubtitle(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _roboto(
                          12.5,
                          w: FontWeight.w500,
                          c: BloomColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 50),
              ],
            ),
            const SizedBox(height: 18),

            // Luminous Fertile Rhythm Curve
            SizedBox(
              height: 128,
              width: double.infinity,
              child: AnimatedBuilder(
                animation: animation,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _FertileCurvePainter(
                      progress: Curves.easeOutCubic.transform(animation.value),
                      cyLen: cyLen,
                      fertileStartDay: fertileStartDay,
                      ovulationDay: ovulationDay,
                      currentDay: currentDay,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),

            // X-axis cycle milestones
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Day 1',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _roboto(10.5, c: BloomColors.textMuted),
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Fertile D$fertileStartDay',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _roboto(
                      10.5,
                      w: FontWeight.w700,
                      c: BloomColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Peak D$ovulationDay',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _roboto(
                      10.5,
                      w: FontWeight.w700,
                      c: const Color(0xFF2B8A8A),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Day $cyLen',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _roboto(10.5, c: BloomColors.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Soft Insight Pill
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: BloomColors.primary.withValues(alpha: 0.14),
                ),
                boxShadow: [
                  BoxShadow(
                    color: BloomColors.primary.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9F6F5),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 16,
                      color: Color(0xFF2B8A8A),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _insightMessage(),
                      style: _roboto(
                        12.8,
                        w: FontWeight.w600,
                        c: BloomColors.textDark,
                        h: 1.35,
                      ),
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

class _FertileCurvePainter extends CustomPainter {
  final double progress;
  final int cyLen;
  final int fertileStartDay;
  final int ovulationDay;
  final int? currentDay;

  _FertileCurvePainter({
    required this.progress,
    required this.cyLen,
    required this.fertileStartDay,
    required this.ovulationDay,
    required this.currentDay,
  });

  double _yForDay(double day, double height) {
    final peakCenter = ovulationDay - 0.5;
    final sigma = 3.2;
    final dist = (day - peakCenter) / sigma;
    final gaussian = math.exp(-0.5 * dist * dist);
    final baseline = 0.78 - 0.08 * math.sin((day / cyLen) * math.pi);
    final normalized = (baseline - gaussian * 0.58).clamp(0.14, 0.86);
    return normalized * height;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const steps = 80;
    final points = <Offset>[];

    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final day = 1 + t * (cyLen - 1);
      points.add(Offset(t * w, _yForDay(day, h)));
    }

    // Soft glowing area fill under the curve
    final fillPath = Path()..moveTo(0, h);
    for (final p in points) {
      fillPath.lineTo(p.dx, p.dy);
    }
    fillPath
      ..lineTo(w, h)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          BloomColors.primary.withValues(alpha: 0.16 * progress),
          const Color(0xFFFFD6C2).withValues(alpha: 0.08 * progress),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(fillPath, fillPaint);

    // Subtle dashed guides at fertile window start & ovulation peak
    final fertileX = ((fertileStartDay - 1) / (cyLen - 1)) * w;
    final ovX = ((ovulationDay - 1) / (cyLen - 1)) * w;
    final fertileY = _yForDay(fertileStartDay.toDouble(), h);
    final ovY = _yForDay(ovulationDay.toDouble(), h);

    _drawDashedVertical(
      canvas,
      fertileX,
      fertileY + 8,
      h - 2,
      BloomColors.primary.withValues(alpha: 0.28),
    );
    _drawDashedVertical(
      canvas,
      ovX,
      ovY + 8,
      h - 2,
      const Color(0xFF2B8A8A).withValues(alpha: 0.34),
    );

    // Smooth gradient stroke
    final strokePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final mid = Offset((prev.dx + curr.dx) / 2, (prev.dy + curr.dy) / 2);
      strokePath.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
    }
    strokePath.lineTo(points.last.dx, points.last.dy);

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFEFA593),
          Color(0xFFF37299),
          Color(0xFF3FB3A8),
          Color(0xFFF4B17A),
        ],
        stops: [0.0, 0.38, 0.56, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, w * progress.clamp(0.05, 1.0), h));
    canvas.drawPath(strokePath, strokePaint);
    canvas.restore();

    if (progress > 0.6) {
      // Fertile start node
      _drawNode(canvas, Offset(fertileX, fertileY), BloomColors.primary);
      // Ovulation peak node
      _drawNode(canvas, Offset(ovX, ovY), const Color(0xFF2B8A8A));

      // Current day subtle halo if distinct
      if (currentDay != null &&
          currentDay != fertileStartDay &&
          currentDay != ovulationDay) {
        final cx = ((currentDay! - 1) / (cyLen - 1)) * w;
        final cy = _yForDay(currentDay!.toDouble(), h);
        canvas.drawCircle(
          Offset(cx, cy),
          6.5,
          Paint()..color = BloomColors.textDark.withValues(alpha: 0.14),
        );
        canvas.drawCircle(
          Offset(cx, cy),
          3.8,
          Paint()..color = BloomColors.textDark,
        );
      }
    }
  }

  void _drawNode(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(
      center,
      10,
      Paint()..color = color.withValues(alpha: 0.16),
    );
    canvas.drawCircle(center, 6, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      4.2,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
  }

  void _drawDashedVertical(
    Canvas canvas,
    double x,
    double yStart,
    double yEnd,
    Color color,
  ) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    double y = yStart;
    while (y < yEnd) {
      canvas.drawLine(Offset(x, y), Offset(x, math.min(y + 4, yEnd)), p);
      y += 8;
    }
  }

  @override
  bool shouldRepaint(covariant _FertileCurvePainter old) =>
      old.progress != progress ||
      old.cyLen != cyLen ||
      old.ovulationDay != ovulationDay ||
      old.currentDay != currentDay;
}

// ─────────────────────────────────────────────────────────────────────────────
// 2. CONNECTED PILL PEAK WINDOW CARD (Ref 1)
// ─────────────────────────────────────────────────────────────────────────────

class _PeakWindowConnectedCard extends StatelessWidget {
  final DateTime? expectedOvulation;
  final int ovulationDay;
  final bool hasCycleData;
  final DateTime today;
  final VoidCallback onOpenCalendar;

  const _PeakWindowConnectedCard({
    required this.expectedOvulation,
    required this.ovulationDay,
    required this.hasCycleData,
    required this.today,
    required this.onOpenCalendar,
  });

  @override
  Widget build(BuildContext context) {
    final dayFmt = DateFormat('EEE');
    final dateFmt = DateFormat('d');

    String label1, value1;
    String label2, value2;
    String label3, value3;

    if (hasCycleData && expectedOvulation != null) {
      final d1 = expectedOvulation!.subtract(const Duration(days: 2));
      final d2 = expectedOvulation!.subtract(const Duration(days: 1));
      final d3 = expectedOvulation!;
      label1 = dayFmt.format(d1);
      value1 = dateFmt.format(d1);
      label2 = dayFmt.format(d2);
      value2 = dateFmt.format(d2);
      label3 = d3.year == today.year &&
              d3.month == today.month &&
              d3.day == today.day
          ? 'Today'
          : dayFmt.format(d3);
      value3 = dateFmt.format(d3);
    } else {
      label1 = 'O-2';
      value1 = 'D${ovulationDay - 2}';
      label2 = 'O-1';
      value2 = 'D${ovulationDay - 1}';
      label3 = 'Peak';
      value3 = 'D$ovulationDay';
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: BloomColors.primary.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [BloomColors.primary, Color(0xFFFF8AA8)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.event_available_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'PEAK CONCEPTION WINDOW',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _roboto(
                    11,
                    w: FontWeight.w800,
                    c: BloomColors.textMuted,
                    ls: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'The two days before ovulation and ovulation day carry the highest per-cycle conception chance.',
            style: _roboto(
              15,
              w: FontWeight.w600,
              c: BloomColors.textDark,
              h: 1.4,
            ),
          ),
          const SizedBox(height: 16),

          // Connected 3-pill strip
          Row(
            children: [
              Expanded(
                child: _ConnectedDayPill(
                  label: label1,
                  value: value1,
                  bg: const Color(0xFFF3EEFF),
                  textColor: const Color(0xFF4C3D8F),
                ),
              ),
              Container(
                width: 10,
                height: 5,
                color: const Color(0xFFFBE9D7),
              ),
              Expanded(
                child: _ConnectedDayPill(
                  label: label2,
                  value: value2,
                  bg: const Color(0xFFFFF1E2),
                  textColor: const Color(0xFF9C5111),
                ),
              ),
              Container(
                width: 10,
                height: 5,
                color: const Color(0xFFFFD8E4),
              ),
              Expanded(
                child: _ConnectedDayPill(
                  label: label3,
                  value: value3,
                  bg: BloomColors.primary,
                  textColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Action row
          Row(
            children: [
              Expanded(
                child: Material(
                  color: const Color(0xFFFFEEF4),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: onOpenCalendar,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            size: 17,
                            color: BloomColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'View fertility calendar',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _roboto(
                                13.5,
                                w: FontWeight.w700,
                                c: BloomColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: BloomColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConnectedDayPill extends StatelessWidget {
  final String label;
  final String value;
  final Color bg;
  final Color textColor;

  const _ConnectedDayPill({
    required this.label,
    required this.value,
    required this.bg,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _roboto(
                12,
                w: FontWeight.w500,
                c: textColor.withValues(alpha: 0.85),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: _roboto(14, w: FontWeight.w800, c: textColor),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. SEGMENTED ARC WEEKLY FOCUS CARD (Ref 5)
// ─────────────────────────────────────────────────────────────────────────────

class _ConceptionAction {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color tint;

  const _ConceptionAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.tint,
  });
}

class _SegmentedArcActionsCard extends StatelessWidget {
  final List<_ConceptionAction> actions;
  final Set<int> completedIndices;
  final ValueChanged<int> onToggle;

  const _SegmentedArcActionsCard({
    required this.actions,
    required this.completedIndices,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final completed = completedIndices.length;
    final total = actions.length;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFF4F7),
            Colors.white,
            Colors.white,
          ],
          stops: [0.0, 0.45, 1.0],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: BloomColors.primary.withValues(alpha: 0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Segmented Arc Gauge + Counter
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 118),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ThreeSegmentArcPainter(
                      completedCount: completed,
                      totalCount: total,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 36),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '$completed OF $total ACTIONS TODAY',
                        style: _roboto(
                          10.5,
                          w: FontWeight.w800,
                          c: BloomColors.textMuted,
                          ls: 0.9,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEEF4),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'DAILY PREP',
                          style: _roboto(
                            10.5,
                            w: FontWeight.w800,
                            c: BloomColors.primary,
                            ls: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'What to focus on today',
                        textAlign: TextAlign.center,
                        style: _roboto(
                          19,
                          w: FontWeight.w800,
                          c: BloomColors.textDark,
                          ls: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Action items
          ...List.generate(actions.length, (i) {
            final action = actions[i];
            final done = completedIndices.contains(i);
            return Padding(
              padding: EdgeInsets.only(bottom: i == actions.length - 1 ? 0 : 10),
              child: Material(
                color: done ? action.tint : const Color(0xFFFAF7F8),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onToggle(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: done
                            ? action.accent.withValues(alpha: 0.35)
                            : const Color(0xFFECE6E8),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: done ? action.accent : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: done
                                  ? action.accent
                                  : const Color(0xFFDAD1D4),
                            ),
                          ),
                          child: Center(
                            child: done
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  )
                                : Text(
                                    '${i + 1}',
                                    style: _roboto(
                                      13.5,
                                      w: FontWeight.w800,
                                      c: BloomColors.textDark,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                action.title,
                                style: _roboto(
                                  14.5,
                                  w: FontWeight.w700,
                                  c: BloomColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                action.subtitle,
                                style: _roboto(
                                  12.3,
                                  w: FontWeight.w400,
                                  c: BloomColors.textMuted,
                                  h: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          action.icon,
                          size: 18,
                          color: done
                              ? action.accent
                              : BloomColors.textMuted.withValues(alpha: 0.6),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ThreeSegmentArcPainter extends CustomPainter {
  final int completedCount;
  final int totalCount;

  _ThreeSegmentArcPainter({
    required this.completedCount,
    required this.totalCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width * 0.42, 128.0);
    final center = Offset(size.width / 2, radius + 12);
    final rect = Rect.fromCircle(center: center, radius: radius);

    const startDeg = 198.0;
    const sweepTotalDeg = 144.0;
    const gapDeg = 10.0;
    final segDeg = (sweepTotalDeg - gapDeg * (totalCount - 1)) / totalCount;

    final colors = [
      BloomColors.primary,
      const Color(0xFF2B8A8A),
      const Color(0xFFD97724),
    ];

    for (int i = 0; i < totalCount; i++) {
      final sRad = (startDeg + i * (segDeg + gapDeg)) * math.pi / 180;
      final swRad = segDeg * math.pi / 180;
      final active = i < completedCount;

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = active ? colors[i % colors.length] : const Color(0xFFEAE3E6);

      canvas.drawArc(rect, sRad, swRad, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ThreeSegmentArcPainter old) =>
      old.completedCount != completedCount || old.totalCount != totalCount;
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. 6-DAY FERTILE WINDOW STAGE BREAKDOWN CARD (Ref 4)
// ─────────────────────────────────────────────────────────────────────────────

class _FertileStagesSummaryCard extends StatelessWidget {
  final int cyLen;
  final int pLen;
  final int fertileStartDay;
  final int ovulationDay;

  const _FertileStagesSummaryCard({
    required this.cyLen,
    required this.pLen,
    required this.fertileStartDay,
    required this.ovulationDay,
  });

  @override
  Widget build(BuildContext context) {
    final preFertileDays = math.max(1, fertileStartDay - pLen - 1);
    const fertileDays = 6;
    final lutealDays = math.max(8, cyLen - ovulationDay);

    final stages = [
      _CycleStageMetric(
        label: 'Period',
        days: '${pLen}d',
        flex: math.max(2, pLen),
        color: const Color(0xFFF6CFD9),
      ),
      _CycleStageMetric(
        label: 'Follicular',
        days: '${preFertileDays}d',
        flex: math.max(2, preFertileDays),
        color: const Color(0xFFFADBB8),
      ),
      const _CycleStageMetric(
        label: 'Fertile',
        days: '${fertileDays}d',
        flex: 7,
        color: BloomColors.primary,
      ),
      _CycleStageMetric(
        label: 'Luteal',
        days: '${lutealDays}d',
        flex: math.max(4, lutealDays),
        color: const Color(0xFF2B8A8A),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: BloomColors.primary.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEF4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'CYCLE MAP',
                  style: _roboto(
                    10.5,
                    w: FontWeight.w800,
                    c: BloomColors.primary,
                    ls: 0.7,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFFE9F6F5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.timeline_rounded,
                  size: 18,
                  color: Color(0xFF2B8A8A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: '6 ',
                  style: _roboto(32, w: FontWeight.w900, c: BloomColors.textDark),
                ),
                TextSpan(
                  text: 'fertile days',
                  style: _roboto(18, w: FontWeight.w600, c: BloomColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Across your $cyLen-day cycle (Days $fertileStartDay–$ovulationDay)',
            textAlign: TextAlign.center,
            style: _roboto(12.5, w: FontWeight.w600, c: BloomColors.primary),
          ),
          const SizedBox(height: 18),

          // 4 color-coded rounded horizontal stage blocks (Ref 4)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF7F8),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 34,
                  child: Row(
                    children: [
                      for (int i = 0; i < stages.length; i++) ...[
                        Expanded(
                          flex: stages[i].flex,
                          child: Container(
                            decoration: BoxDecoration(
                              color: stages[i].color,
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                        ),
                        if (i < stages.length - 1) const SizedBox(width: 5),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: stages.map((s) {
                    return Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: s.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  s.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _roboto(
                                    10.8,
                                    w: FontWeight.w600,
                                    c: BloomColors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.days,
                            style: _roboto(
                              12.5,
                              w: FontWeight.w800,
                              c: BloomColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Bottom clinical facts row
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: BloomColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Sperm: up to 5 days',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _roboto(
                          12,
                          w: FontWeight.w700,
                          c: BloomColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.brightness_1_outlined,
                      size: 15,
                      color: BloomColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Egg: 12–24 hours',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _roboto(
                          12,
                          w: FontWeight.w700,
                          c: BloomColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CycleStageMetric {
  final String label;
  final String days;
  final int flex;
  final Color color;

  const _CycleStageMetric({
    required this.label,
    required this.days,
    required this.flex,
    required this.color,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// 5. 2×2 ILLUSTRATED CONCEPTION GUIDES (Pregnancy Details Pattern)
// ─────────────────────────────────────────────────────────────────────────────

class _ConceptionGuide {
  final String title;
  final String subtitle;
  final String svgAsset;
  final IconData icon;
  final BloomGuidanceTheme theme;
  final List<String> messages;

  const _ConceptionGuide({
    required this.title,
    required this.subtitle,
    required this.svgAsset,
    required this.icon,
    required this.theme,
    required this.messages,
  });
}

class _ConceptionGuidesGrid extends StatelessWidget {
  final List<_ConceptionGuide> guides;

  const _ConceptionGuidesGrid({required this.guides});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < guides.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _IllustratedGuideTile(guide: guides[i])),
                const SizedBox(width: 12),
                Expanded(
                  child: i + 1 < guides.length
                      ? _IllustratedGuideTile(guide: guides[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          if (i + 2 < guides.length) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _IllustratedGuideTile extends StatelessWidget {
  final _ConceptionGuide guide;

  const _IllustratedGuideTile({required this.guide});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          HapticFeedback.lightImpact();
          openBloomGuidanceChat(
            context,
            title: guide.title,
            headerTag: 'CONCEPTION GUIDE',
            subtitle: guide.subtitle,
            icon: guide.icon,
            messages: guide.messages,
            theme: guide.theme,
          );
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                guide.theme.softColor,
                Colors.white,
                Colors.white,
              ],
              stops: const [0.0, 0.52, 1.0],
            ),
            border: Border.all(
              color: guide.theme.accentColor.withValues(alpha: 0.16),
            ),
            boxShadow: [
              BoxShadow(
                color: guide.theme.accentColor.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: guide.theme.accentColor.withValues(alpha: 0.12),
                      ),
                    ),
                    child: SvgPicture.asset(
                      guide.svgAsset,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: guide.theme.softColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: guide.theme.accentColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                guide.title,
                style: _roboto(
                  14.5,
                  w: FontWeight.w800,
                  c: BloomColors.textDark,
                  h: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                guide.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _roboto(
                  12,
                  w: FontWeight.w400,
                  c: BloomColors.textMuted,
                  h: 1.35,
                ),
              ),
              const Spacer(),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: guide.theme.accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${guide.messages.length} clinical notes',
                  style: _roboto(
                    10.5,
                    w: FontWeight.w700,
                    c: guide.theme.accentColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 6. CLINICAL SNAPSHOT CARD
// ─────────────────────────────────────────────────────────────────────────────

class _ClinicalSnapshotCard extends StatelessWidget {
  const _ClinicalSnapshotCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: BloomColors.primary.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F6F5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  size: 16,
                  color: Color(0xFF2B8A8A),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Clinical conception benchmarks',
                  style: _roboto(
                    15,
                    w: FontWeight.w800,
                    c: BloomColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: const [
              Expanded(
                child: _BenchmarkBox(
                  value: '20–25%',
                  label: 'Average chance per cycle',
                  accent: BloomColors.primary,
                  tint: Color(0xFFFFF2F6),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _BenchmarkBox(
                  value: '~85%',
                  label: 'Conceive within 12 months',
                  accent: Color(0xFF2B8A8A),
                  tint: Color(0xFFEFF8F7),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _BenchmarkBox(
                  value: '400 mcg',
                  label: 'Daily folic acid baseline',
                  accent: Color(0xFFD97724),
                  tint: Color(0xFFFFF6EB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF7F8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.verified_outlined,
                  size: 17,
                  color: Color(0xFF2B8A8A),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Tracking cycle length alongside cervical mucus or LH strips improves fertile-window accuracy over calendar dates alone.',
                    style: _roboto(
                      12.3,
                      w: FontWeight.w400,
                      c: BloomColors.textMuted,
                      h: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BenchmarkBox extends StatelessWidget {
  final String value;
  final String label;
  final Color accent;
  final Color tint;

  const _BenchmarkBox({
    required this.value,
    required this.label,
    required this.accent,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: _roboto(17.5, w: FontWeight.w900, c: accent),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _roboto(
              10.5,
              w: FontWeight.w600,
              c: BloomColors.textDark,
              h: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 7. MYTH VS CLINICAL FACT ACCORDION
// ─────────────────────────────────────────────────────────────────────────────

class _MythFact {
  final String myth;
  final String fact;

  const _MythFact({required this.myth, required this.fact});
}

class _MythFactTile extends StatelessWidget {
  final _MythFact item;
  final bool expanded;
  final VoidCallback onTap;

  const _MythFactTile({
    required this.item,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: expanded
                  ? BloomColors.primary.withValues(alpha: 0.28)
                  : const Color(0xFFEDE6E8),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEEF4),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'MYTH',
                      style: _roboto(
                        10,
                        w: FontWeight.w800,
                        c: BloomColors.primary,
                        ls: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.myth,
                      style: _roboto(
                        13.8,
                        w: FontWeight.w700,
                        c: BloomColors.textDark,
                        h: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: BloomColors.textMuted,
                  ),
                ],
              ),
              if (expanded) ...[
                const SizedBox(height: 11),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF8F7),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: Color(0xFF2B8A8A),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.fact,
                          style: _roboto(
                            12.8,
                            w: FontWeight.w400,
                            c: BloomColors.textDark,
                            h: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: _roboto(
            10.5,
            w: FontWeight.w800,
            c: BloomColors.primary,
            ls: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: _roboto(
            19,
            w: FontWeight.w800,
            c: BloomColors.textDark,
            ls: -0.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: _roboto(12.8, w: FontWeight.w400, c: BloomColors.textMuted),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HOME CARD WIDGET (used in frag_home.dart)
// ─────────────────────────────────────────────────────────────────────────────

class ConceptionTipsCard extends StatelessWidget {
  const ConceptionTipsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ConceptionTipsScreen()),
        ),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFEEF4),
                Color(0xFFFFF6F0),
                Colors.white,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: BloomColors.primary.withValues(alpha: 0.18),
            ),
            boxShadow: [
              BoxShadow(
                color: BloomColors.primary.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: BloomColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'CONCEPTION GUIDE',
                        style: _roboto(
                          10,
                          w: FontWeight.w800,
                          c: BloomColors.primary,
                          ls: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'All about conception',
                      style: _roboto(
                        18,
                        w: FontWeight.w800,
                        c: BloomColors.textDark,
                        h: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Fertile window timing, daily prep & clinical guidance.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _roboto(
                        12.5,
                        w: FontWeight.w400,
                        c: BloomColors.textMuted,
                        h: 1.35,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: BloomColors.primary,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'Explore guide',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _roboto(
                                12.5,
                                w: FontWeight.w700,
                                c: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 76,
                height: 88,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: BloomColors.primary.withValues(alpha: 0.12),
                  ),
                ),
                child: SvgPicture.asset(
                  'assets/images/self_care/assessments.svg',
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
