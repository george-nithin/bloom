import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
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
// MAIN SCREEN: Getting Ready to Conceive
// ─────────────────────────────────────────────────────────────────────────────

class ConceptionPrepScreen extends StatefulWidget {
  const ConceptionPrepScreen({super.key});

  @override
  State<ConceptionPrepScreen> createState() => _ConceptionPrepScreenState();
}

class _ConceptionPrepScreenState extends State<ConceptionPrepScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _arcController;

  final List<_PrepCheckItem> _checklist = [
    _PrepCheckItem(
      title: 'Start daily folic acid (400–800 mcg)',
      subtitle: 'Begin at least 1 month before trying to conceive',
      icon: Icons.medication_liquid_rounded,
      accent: BloomColors.primary,
      tint: const Color(0xFFFFEEF4),
      checked: true,
    ),
    _PrepCheckItem(
      title: 'Schedule a preconception check-up',
      subtitle: 'Review prescriptions, thyroid & vaccine immunity',
      icon: Icons.medical_services_outlined,
      accent: const Color(0xFF2B8A8A),
      tint: const Color(0xFFE9F6F5),
    ),
    _PrepCheckItem(
      title: 'Track cycle & fertile signals',
      subtitle: 'Log period dates, cervical mucus or LH strips',
      icon: Icons.calendar_today_rounded,
      accent: const Color(0xFFD97724),
      tint: const Color(0xFFFFF4E8),
      checked: true,
    ),
    _PrepCheckItem(
      title: 'Avoid tobacco & limit alcohol',
      subtitle: 'Supports both egg and sperm quality',
      icon: Icons.smoke_free_rounded,
      accent: const Color(0xFF7C5CBF),
      tint: const Color(0xFFF3EEFF),
    ),
    _PrepCheckItem(
      title: 'Keep caffeine under 200 mg/day',
      subtitle: 'Roughly one 12-oz cup of brewed coffee',
      icon: Icons.local_cafe_outlined,
      accent: const Color(0xFFB45D3A),
      tint: const Color(0xFFFFF1EB),
    ),
    _PrepCheckItem(
      title: 'Prioritize 7–9 hours of sleep',
      subtitle: 'Steady sleep supports regular LH surges',
      icon: Icons.bedtime_outlined,
      accent: const Color(0xFF2B8A8A),
      tint: const Color(0xFFE9F6F5),
    ),
    _PrepCheckItem(
      title: 'Discuss family & genetic history',
      subtitle: 'Ask your clinician about carrier screening',
      icon: Icons.family_restroom_rounded,
      accent: BloomColors.primary,
      tint: const Color(0xFFFFEEF4),
    ),
    _PrepCheckItem(
      title: 'Schedule a routine dental visit',
      subtitle: 'Preventive care before pregnancy',
      icon: Icons.health_and_safety_outlined,
      accent: const Color(0xFFD97724),
      tint: const Color(0xFFFFF4E8),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _arcController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
  }

  @override
  void dispose() {
    _arcController.dispose();
    super.dispose();
  }

  void _toggleChecklist(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      _checklist[index].checked = !_checklist[index].checked;
    });
  }

  void _open(BuildContext context, Widget screen) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloomState = context.watch<BloomState>();

    final resolved = bloomState.resolveOvulationAndFertility();
    final ssotStats = resolved.statistics.value!;
    final ssotOv = resolved.ovulation.value;
    final ssotFertile = resolved.fertileWindow.value;
    final dayState = resolved.dayState;

    final cyLen = ssotStats.effectiveCycleLength.clamp(21, 45);
    final pLen = ssotStats.effectivePeriodLength.clamp(2, 9);
    final ovulationDay =
        ssotOv?.estimatedCycleDay ?? (cyLen - 14).clamp(pLen + 2, cyLen - 10);
    final fertileStart = ssotFertile != null && ssotOv != null
        ? (ovulationDay - ssotOv.estimatedOvulationDate.daysSince(ssotFertile.start))
            .clamp(1, ovulationDay)
        : (ovulationDay - 5).clamp(1, ovulationDay);

    final doneCount = _checklist.where((item) => item.checked).length;
    final readinessPct = doneCount / _checklist.length;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F6),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Atmospheric Header + Readiness Arc (Refs 7 & 8) ──────────────
          SliverToBoxAdapter(
            child: _PrepHeroHeader(
              animation: _arcController,
              doneCount: doneCount,
              totalCount: _checklist.length,
              readinessPct: readinessPct,
              cyLen: cyLen,
              fertileStart: fertileStart,
              ovulationDay: ovulationDay,
              cycleDay: dayState.cycleDay.value,
              onBack: () => Navigator.of(context).pop(),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 36),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Maximise your fertile window (3 illustrated topics) ────
                const _PrepSectionTitle(
                  eyebrow: 'FERTILE WINDOW BASICS',
                  title: 'Maximise your fertile window',
                  subtitle: 'Understand timing, biomarkers & early signs.',
                ),
                const SizedBox(height: 12),
                _QuickTopicsRow(
                  onConditions: () =>
                      _open(context, const _ConceptionConditionsDetail()),
                  onWhenFertile: () => _open(
                    context,
                    _FertileWindowDetail(
                      cyLen: cyLen,
                      pLen: pLen,
                      ovDay: ovulationDay,
                      fertileStart: fertileStart,
                    ),
                  ),
                  onEarlySigns: () =>
                      _open(context, const _EarlyPregnancySigns()),
                ),
                const SizedBox(height: 24),

                // ── Essential Preconception Reads (2×2 Illustrated Grid) ───
                const _PrepSectionTitle(
                  eyebrow: 'CURATED READS',
                  title: 'Based on your conception journey',
                  subtitle: 'Evidence-based guides for body, mind & intimacy.',
                ),
                const SizedBox(height: 12),
                _PrepTopicsGrid(
                  onPreparing: () =>
                      _open(context, const _PreparingForPregnancyDetail()),
                  onStopWords: () => _open(context, const _StopWordsDetail()),
                  onOrgasm: () =>
                      _open(context, const _OrgasmConceptionDetail()),
                  onFertileDays: () =>
                      _open(context, const _FertileDaysDetail()),
                ),
                const SizedBox(height: 24),

                // ── Interactive Preconception Check-in Card (Ref 8) ────────
                _PreconceptionChecklistCard(
                  items: _checklist,
                  doneCount: doneCount,
                  onToggle: _toggleChecklist,
                ),
                const SizedBox(height: 20),

                // ── Fertility Calendar & Doctor Prep Banner (Ref 6) ────────
                _FertilityCalendarBanner(
                  onTap: () => Navigator.of(context)
                      .push(FertilityChancesScreen.route()),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HERO HEADER WITH READINESS ARC (Ref 7 + Ref 8)
// ─────────────────────────────────────────────────────────────────────────────

class _PrepHeroHeader extends StatelessWidget {
  final Animation<double> animation;
  final int doneCount;
  final int totalCount;
  final double readinessPct;
  final int cyLen;
  final int fertileStart;
  final int ovulationDay;
  final int? cycleDay;
  final VoidCallback onBack;

  const _PrepHeroHeader({
    required this.animation,
    required this.doneCount,
    required this.totalCount,
    required this.readinessPct,
    required this.cyLen,
    required this.fertileStart,
    required this.ovulationDay,
    required this.cycleDay,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final subtitle = cycleDay != null
        ? 'Cycle Day $cycleDay of $cyLen · Fertile Days $fertileStart–$ovulationDay'
        : '$cyLen-day cycle baseline · Preconception plan';

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFDCE8),
            Color(0xFFFFEEE6),
            Color(0xFFFFF9F6),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, topPad + 10, 18, 18),
        child: Column(
          children: [
            // Top bar
            Row(
              children: [
                Material(
                  color: Colors.white.withValues(alpha: 0.85),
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
                        'Getting Ready to Conceive',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _roboto(
                          17.5,
                          w: FontWeight.w800,
                          c: BloomColors.textDark,
                          ls: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _roboto(
                          12,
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

            // Readiness Arch Card (Ref 7 inspired)
            Container(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: BloomColors.primary.withValues(alpha: 0.14),
                ),
                boxShadow: [
                  BoxShadow(
                    color: BloomColors.primary.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _SideMetric(
                          value: '${cyLen}d',
                          label: 'Cycle',
                          alignEnd: false,
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 112,
                          child: AnimatedBuilder(
                            animation: animation,
                            builder: (context, _) {
                              final t = Curves.easeOutCubic
                                  .transform(animation.value);
                              return Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  Positioned.fill(
                                    child: CustomPaint(
                                      painter: _ReadinessArcPainter(
                                        progress: (readinessPct * t)
                                            .clamp(0.04, 1.0),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${(readinessPct * 100).round()}%',
                                          style: _roboto(
                                            28,
                                            w: FontWeight.w900,
                                            c: BloomColors.textDark,
                                            ls: -0.5,
                                          ),
                                        ),
                                        Text(
                                          '$doneCount of $totalCount ready',
                                          style: _roboto(
                                            11.5,
                                            w: FontWeight.w600,
                                            c: BloomColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      Expanded(
                        child: _SideMetric(
                          value: 'D$ovulationDay',
                          label: 'Est. Peak',
                          alignEnd: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // 3 Mini Progress Pillars (Ref 7 rings)
                  Row(
                    children: [
                      Expanded(
                        child: _MiniPillarPill(
                          label: 'Folate',
                          value: '400 mcg',
                          color: BloomColors.primary,
                          tint: const Color(0xFFFFEEF4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MiniPillarPill(
                          label: 'Window',
                          value: '6 days',
                          color: const Color(0xFF2B8A8A),
                          tint: const Color(0xFFE9F6F5),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MiniPillarPill(
                          label: 'Sleep',
                          value: '7–9 hrs',
                          color: const Color(0xFFD97724),
                          tint: const Color(0xFFFFF4E8),
                        ),
                      ),
                    ],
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

class _SideMetric extends StatelessWidget {
  final String value;
  final String label;
  final bool alignEnd;

  const _SideMetric({
    required this.value,
    required this.label,
    required this.alignEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: _roboto(16, w: FontWeight.w800, c: BloomColors.textDark),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _roboto(11, w: FontWeight.w500, c: BloomColors.textMuted),
        ),
      ],
    );
  }
}

class _MiniPillarPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color tint;

  const _MiniPillarPill({
    required this.label,
    required this.value,
    required this.color,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: _roboto(12.5, w: FontWeight.w800, c: color),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _roboto(10.5, w: FontWeight.w600, c: BloomColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _ReadinessArcPainter extends CustomPainter {
  final double progress;

  _ReadinessArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width * 0.44, size.height * 0.85);
    final center = Offset(size.width / 2, size.height * 0.84);
    final rect = Rect.fromCircle(center: center, radius: radius);

    const startRad = math.pi * 1.05;
    const sweepRad = math.pi * 0.90;

    final trackPaint = Paint()
      ..color = const Color(0xFFF1E8EC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startRad, sweepRad, false, trackPaint);

    final fgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFF3A76E),
          BloomColors.primary,
          Color(0xFF2B8A8A),
        ],
      ).createShader(rect);

    canvas.drawArc(rect, startRad, sweepRad * progress, false, fgPaint);
  }

  @override
  bool shouldRepaint(covariant _ReadinessArcPainter old) =>
      old.progress != progress;
}

// ─────────────────────────────────────────────────────────────────────────────
// QUICK 3 ILLUSTRATED FERTILE TOPICS ROW
// ─────────────────────────────────────────────────────────────────────────────

class _QuickTopicsRow extends StatelessWidget {
  final VoidCallback onConditions;
  final VoidCallback onWhenFertile;
  final VoidCallback onEarlySigns;

  const _QuickTopicsRow({
    required this.onConditions,
    required this.onWhenFertile,
    required this.onEarlySigns,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _QuickTopicCard(
              title: 'Conditions for conception',
              svgAsset: 'assets/images/self_care/assessments.svg',
              tint: const Color(0xFFFFEEF4),
              accent: BloomColors.primary,
              onTap: onConditions,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _QuickTopicCard(
              title: 'When am I fertile?',
              svgAsset: 'assets/images/self_care/alerts.svg',
              tint: const Color(0xFFE9F6F5),
              accent: const Color(0xFF2B8A8A),
              onTap: onWhenFertile,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _QuickTopicCard(
              title: 'Early signs of pregnancy',
              svgAsset: 'assets/images/assessments/pcos.svg',
              tint: const Color(0xFFFFF4E8),
              accent: const Color(0xFFD97724),
              onTap: onEarlySigns,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTopicCard extends StatelessWidget {
  final String title;
  final String svgAsset;
  final Color tint;
  final Color accent;
  final VoidCallback onTap;

  const _QuickTopicCard({
    required this.title,
    required this.svgAsset,
    required this.tint,
    required this.accent,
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
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withValues(alpha: 0.16)),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SvgPicture.asset(svgAsset, fit: BoxFit.contain),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: _roboto(
                  11.8,
                  w: FontWeight.w700,
                  c: BloomColors.textDark,
                  h: 1.25,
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
// 2×2 ILLUSTRATED PRECONCEPTION TOPICS GRID
// ─────────────────────────────────────────────────────────────────────────────

class _PrepTopicsGrid extends StatelessWidget {
  final VoidCallback onPreparing;
  final VoidCallback onStopWords;
  final VoidCallback onOrgasm;
  final VoidCallback onFertileDays;

  const _PrepTopicsGrid({
    required this.onPreparing,
    required this.onStopWords,
    required this.onOrgasm,
    required this.onFertileDays,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _TopicFeatureTile(
                  tag: 'PLANNING',
                  title: 'Preparing for Pregnancy',
                  subtitle: 'Nutrition, folate & 3-month prep',
                  svgAsset: 'assets/images/self_care/yoga.svg',
                  softBg: const Color(0xFFFFEEF4),
                  accent: BloomColors.primary,
                  onTap: onPreparing,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TopicFeatureTile(
                  tag: 'EMOTIONAL CARE',
                  title: 'Stop-Words for Expectant Moms',
                  subtitle: 'Supportive phrases & boundaries',
                  svgAsset: 'assets/images/self_care/mood.svg',
                  softBg: const Color(0xFFFFF4E8),
                  accent: const Color(0xFFD97724),
                  onTap: onStopWords,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _TopicFeatureTile(
                  tag: 'INTIMACY SCIENCE',
                  title: 'Orgasm and Conception',
                  subtitle: 'Oxytocin, research & myths',
                  svgAsset: 'assets/images/self_care/diary.svg',
                  softBg: const Color(0xFFF3EEFF),
                  accent: const Color(0xFF7C5CBF),
                  onTap: onOrgasm,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TopicFeatureTile(
                  tag: 'TIMING GUIDE',
                  title: 'Fertile Days',
                  subtitle: 'Day-by-day chance & frequency',
                  svgAsset: 'assets/images/self_care/hydration.svg',
                  softBg: const Color(0xFFE9F6F5),
                  accent: const Color(0xFF2B8A8A),
                  onTap: onFertileDays,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopicFeatureTile extends StatelessWidget {
  final String tag;
  final String title;
  final String subtitle;
  final String svgAsset;
  final Color softBg;
  final Color accent;
  final VoidCallback onTap;

  const _TopicFeatureTile({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.svgAsset,
    required this.softBg,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [softBg, Colors.white, Colors.white],
              stops: const [0.0, 0.52, 1.0],
            ),
            border: Border.all(color: accent.withValues(alpha: 0.16)),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.06),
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
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: accent.withValues(alpha: 0.14)),
                    ),
                    child: SvgPicture.asset(svgAsset, fit: BoxFit.contain),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: softBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Text(
                tag,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _roboto(9.8, w: FontWeight.w800, c: accent, ls: 0.7),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                style: _roboto(
                  14,
                  w: FontWeight.w800,
                  c: BloomColors.textDark,
                  h: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _roboto(
                  11.8,
                  w: FontWeight.w400,
                  c: BloomColors.textMuted,
                  h: 1.35,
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
// INTERACTIVE PRECONCEPTION CHECKLIST CARD (Ref 8)
// ─────────────────────────────────────────────────────────────────────────────

class _PrepCheckItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color tint;
  bool checked;

  _PrepCheckItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.tint,
    this.checked = false,
  });
}

class _PreconceptionChecklistCard extends StatelessWidget {
  final List<_PrepCheckItem> items;
  final int doneCount;
  final ValueChanged<int> onToggle;

  const _PreconceptionChecklistCard({
    required this.items,
    required this.doneCount,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final pct = doneCount / items.length;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: BloomColors.primary.withValues(alpha: 0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PRECONCEPTION CHECKLIST',
                      style: _roboto(
                        10.5,
                        w: FontWeight.w800,
                        c: BloomColors.primary,
                        ls: 0.9,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Your readiness steps',
                      style: _roboto(
                        17,
                        w: FontWeight.w800,
                        c: BloomColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEF4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '$doneCount/${items.length} done',
                  style: _roboto(12, w: FontWeight.w800, c: BloomColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 7,
              backgroundColor: const Color(0xFFF3ECEF),
              valueColor: const AlwaysStoppedAnimation(BloomColors.primary),
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(items.length, (i) {
            final item = items[i];
            return Padding(
              padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 9),
              child: Material(
                color: item.checked
                    ? const Color(0xFFFAF7F8)
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onToggle(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: item.checked
                            ? item.accent.withValues(alpha: 0.28)
                            : const Color(0xFFEEE7EA),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: item.tint,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.icon,
                            size: 17,
                            color: item.accent,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: _roboto(
                                  13.5,
                                  w: FontWeight.w700,
                                  c: item.checked
                                      ? BloomColors.textMuted
                                      : BloomColors.textDark,
                                ).copyWith(
                                  decoration: item.checked
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.subtitle,
                                style: _roboto(
                                  11.5,
                                  w: FontWeight.w400,
                                  c: BloomColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: item.checked
                                ? BloomColors.textDark
                                : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: item.checked
                                  ? BloomColors.textDark
                                  : const Color(0xFFD5CBD0),
                              width: 1.6,
                            ),
                          ),
                          child: item.checked
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 15,
                                  color: Colors.white,
                                )
                              : null,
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

// ─────────────────────────────────────────────────────────────────────────────
// FERTILITY CALENDAR BANNER (Ref 6 "Report for a Doctor" style)
// ─────────────────────────────────────────────────────────────────────────────

class _FertilityCalendarBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _FertilityCalendarBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE9F6F5), Color(0xFFF6FBF9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFF2B8A8A).withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Fertility Calendar',
                          style: _roboto(
                            15.5,
                            w: FontWeight.w800,
                            c: BloomColors.textDark,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.favorite_rounded,
                          size: 15,
                          color: BloomColors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'See your predicted ovulation day, 6-day fertile window, and daily probability.',
                      style: _roboto(
                        12.3,
                        w: FontWeight.w400,
                        c: BloomColors.textMuted,
                        h: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Open calendar',
                          style: _roboto(
                            12.8,
                            w: FontWeight.w700,
                            c: const Color(0xFF2B8A8A),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 15,
                          color: Color(0xFF2B8A8A),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 68,
                height: 68,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: SvgPicture.asset(
                  'assets/images/assessments/thyroid.svg',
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

class _PrepSectionTitle extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;

  const _PrepSectionTitle({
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
        const SizedBox(height: 3),
        Text(
          title,
          style: _roboto(
            18.5,
            w: FontWeight.w800,
            c: BloomColors.textDark,
            ls: -0.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: _roboto(12.5, w: FontWeight.w400, c: BloomColors.textMuted),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HOME CARD WIDGET (used in frag_home.dart)
// ─────────────────────────────────────────────────────────────────────────────

class ConceptionReadyCard extends StatelessWidget {
  const ConceptionReadyCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ConceptionPrepScreen()),
        ),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFF4E8),
                Color(0xFFFFEEF4),
                Colors.white,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: BloomColors.primary.withValues(alpha: 0.16),
            ),
            boxShadow: [
              BoxShadow(
                color: BloomColors.primary.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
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
                            'PRECONCEPTION PLAN',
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
                          'Getting ready to conceive?',
                          style: _roboto(
                            18,
                            w: FontWeight.w800,
                            c: BloomColors.textDark,
                            h: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Checklist, fertile window timing, and evidence-based prep guides.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _roboto(
                            12.5,
                            w: FontWeight.w400,
                            c: BloomColors.textMuted,
                            h: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 74,
                    height: 84,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: BloomColors.primary.withValues(alpha: 0.12),
                      ),
                    ),
                    child: SvgPicture.asset(
                      'assets/images/self_care/yoga.svg',
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: BloomColors.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'Start preparing',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _roboto(14, w: FontWeight.w700, c: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ],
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
// SUB-DETAIL SCREENS (All 7 Topics Redesigned)
// ─────────────────────────────────────────────────────────────────────────────

// ── 1. Conditions for Conception ──────────────────────────────────────────────

class _ConceptionConditionsDetail extends StatelessWidget {
  const _ConceptionConditionsDetail();

  @override
  Widget build(BuildContext context) {
    return _ConceptionTopicScaffold(
      eyebrow: 'BIOLOGY OF CONCEPTION',
      title: 'Conditions for Conception',
      subtitle:
          'Four biological milestones align during your fertile window for pregnancy to begin.',
      svgAsset: 'assets/images/self_care/assessments.svg',
      accent: BloomColors.primary,
      headerTop: const Color(0xFFFFDCE8),
      headerMid: const Color(0xFFFFF0F4),
      visualHighlight: const _ConnectedPathwayCard(
        heading: 'FOUR-STEP CONCEPTION PATHWAY',
        steps: [
          _PathStep('1', 'Ovulation', '12–24h egg window', BloomColors.primary),
          _PathStep('2', 'Transport', 'Up to 5d sperm life', Color(0xFFD97724)),
          _PathStep('3', 'Fertilization', 'Fallopian tube', Color(0xFF2B8A8A)),
          _PathStep('4', 'Implantation', 'Days 6–12 post-ov', Color(0xFF7C5CBF)),
        ],
      ),
      sections: const [
        _TopicNote(
          icon: Icons.radio_button_checked_rounded,
          title: 'Mature Egg Release (Ovulation)',
          body:
              'Each cycle, a mature egg is released from an ovarian follicle roughly 12 to 14 days before your next period. Once released, the egg remains viable for 12 to 24 hours.',
        ),
        _TopicNote(
          icon: Icons.water_drop_outlined,
          title: 'Fertile Cervical Mucus & Sperm Transport',
          body:
              'Rising estrogen produces clear, stretchy cervical mucus that nourishes and guides sperm through the cervix toward the fallopian tube, where healthy sperm can survive up to 5 days.',
        ),
        _TopicNote(
          icon: Icons.hub_outlined,
          title: 'Fertilization in the Fallopian Tube',
          body:
              'When sperm meets the egg in the fallopian tube within 12 to 24 hours of ovulation, fertilization occurs and forms a single-celled zygote carrying complete genetic material.',
        ),
        _TopicNote(
          icon: Icons.layers_outlined,
          title: 'Implantation in the Uterine Lining',
          body:
              'Over the next 3 to 5 days, the developing blastocyst travels into the uterus and implants in the progesterone-prepared endometrium about 6 to 12 days after ovulation.',
        ),
        _TopicNote(
          icon: Icons.medical_information_outlined,
          title: 'Key Factors Influencing Conception',
          body:
              'Age, cycle regularity, ovulation consistency, tubal health, sperm quality, thyroid or PCOS history, smoking, and alcohol all influence per-cycle conception odds.',
        ),
      ],
    );
  }
}

// ── 2. When Am I Fertile? ─────────────────────────────────────────────────────

class _FertileWindowDetail extends StatelessWidget {
  final int cyLen;
  final int pLen;
  final int ovDay;
  final int fertileStart;

  const _FertileWindowDetail({
    this.cyLen = 28,
    this.pLen = 5,
    this.ovDay = 14,
    this.fertileStart = 9,
  });

  @override
  Widget build(BuildContext context) {
    final safeCyLen = cyLen.clamp(21, 45);
    final safePLen = pLen.clamp(2, 9);
    final safeOvDay = ovDay.clamp(1, safeCyLen);
    final safeFertileStart = fertileStart.clamp(1, safeOvDay);

    return _ConceptionTopicScaffold(
      eyebrow: 'FERTILE WINDOW',
      title: 'When Am I Fertile?',
      subtitle:
          'Learn how your 6-day fertile window shifts with cycle length and how to confirm it with biomarkers.',
      svgAsset: 'assets/images/self_care/alerts.svg',
      accent: const Color(0xFF2B8A8A),
      headerTop: const Color(0xFFD9F3F1),
      headerMid: const Color(0xFFEEFAF9),
      visualHighlight: _CyclePhaseBreakdownCard(
        cyLen: safeCyLen,
        pLen: safePLen,
        fertileStart: safeFertileStart,
        ovDay: safeOvDay,
      ),
      sections: const [
        _TopicNote(
          icon: Icons.date_range_rounded,
          title: 'The 6-Day Fertile Window',
          body:
              'Pregnancy can occur during the 5 days leading up to ovulation plus ovulation day itself. Because sperm live up to 5 days, intercourse before ovulation is just as important as ovulation day.',
        ),
        _TopicNote(
          icon: Icons.thermostat_rounded,
          title: 'Basal Body Temperature (BBT)',
          body:
              'Progesterone released after ovulation raises resting morning temperature by roughly 0.2 to 0.5°C. Measuring immediately upon waking confirms ovulation occurred and reveals your pattern across 2 to 3 cycles.',
        ),
        _TopicNote(
          icon: Icons.opacity_rounded,
          title: 'Cervical Mucus Clarity',
          body:
              'As estrogen peaks, cervical mucus shifts from dry or creamy to clear, slippery, and stretchy (similar to raw egg whites) — a strong real-time indicator of peak fertility.',
        ),
        _TopicNote(
          icon: Icons.science_outlined,
          title: 'LH Ovulation Strips (OPKs)',
          body:
              'Ovulation predictor kits detect the surge in luteinizing hormone (LH) roughly 24 to 36 hours before egg release. Your highest-chance days are the day of a positive test and the following day.',
        ),
        _TopicNote(
          icon: Icons.timeline_rounded,
          title: 'Cycle Length & Ovulation Day',
          body:
              'Ovulation is tied to the end of your cycle rather than Day 14: the luteal phase typically lasts 12 to 14 days, so a 25-day cycle ovulates near Day 11 while a 34-day cycle ovulates near Day 20.',
        ),
      ],
    );
  }
}

// ── 3. Early Signs of Pregnancy ───────────────────────────────────────────────

class _EarlyPregnancySigns extends StatelessWidget {
  const _EarlyPregnancySigns();

  @override
  Widget build(BuildContext context) {
    return _ConceptionTopicScaffold(
      eyebrow: 'EARLY PREGNANCY',
      title: 'Early Signs of Pregnancy',
      subtitle:
          'Recognize common early hormonal changes and know when a home pregnancy test gives the clearest answer.',
      svgAsset: 'assets/images/assessments/pcos.svg',
      accent: const Color(0xFFD97724),
      headerTop: const Color(0xFFFFE5CC),
      headerMid: const Color(0xFFFFF4E8),
      visualHighlight: const _EarlySignsMeterCard(),
      sections: const [
        _TopicNote(
          icon: Icons.event_busy_rounded,
          title: 'Missed Period',
          body:
              'A missed period is the most reliable early clue in regular cycles. For the most accurate result and fewer false negatives, test on or after the first day of your missed period using first-morning urine.',
        ),
        _TopicNote(
          icon: Icons.favorite_border_rounded,
          title: 'Breast Tenderness & Fullness',
          body:
              'Rising estrogen and progesterone increase blood flow to breast tissue, causing soreness, heaviness, or sensitivity that can feel stronger than typical premenstrual changes.',
        ),
        _TopicNote(
          icon: Icons.bedtime_outlined,
          title: 'Sudden Fatigue',
          body:
              'Surging progesterone and early placental development can trigger noticeable tiredness as early as 1 to 2 weeks after a missed period. Prioritize hydration and gentle rest.',
        ),
        _TopicNote(
          icon: Icons.spa_outlined,
          title: 'Nausea (Any Time of Day)',
          body:
              'Often starting around week 6 and peaking between weeks 8 and 10, pregnancy nausea affects roughly 70% to 80% of people. Small, frequent snacks and ginger can help ease discomfort.',
        ),
        _TopicNote(
          icon: Icons.water_drop_outlined,
          title: 'Light Spotting (Implantation)',
          body:
              'Some people notice brief pink or light-brown spotting 6 to 12 days after ovulation as the embryo implants. Unlike a period, it is very light and usually resolves within 1 to 2 days.',
        ),
        _TopicNote(
          icon: Icons.schedule_rounded,
          title: 'More Frequent Urination',
          body:
              'Increased pelvic blood flow and hCG-driven kidney filtration often lead to more frequent bathroom trips starting around weeks 6 to 8.',
        ),
      ],
    );
  }
}

// ── 4. Preparing for Pregnancy ────────────────────────────────────────────────

class _PreparingForPregnancyDetail extends StatelessWidget {
  const _PreparingForPregnancyDetail();

  @override
  Widget build(BuildContext context) {
    return _ConceptionTopicScaffold(
      eyebrow: 'PRECONCEPTION ROADMAP',
      title: 'Preparing for Pregnancy',
      subtitle:
          'Evidence-based nutrition, screening, and lifestyle steps to prepare your body 1 to 3 months ahead.',
      svgAsset: 'assets/images/self_care/yoga.svg',
      accent: BloomColors.primary,
      headerTop: const Color(0xFFFFDCE8),
      headerMid: const Color(0xFFFFF0F4),
      visualHighlight: const _ConnectedPathwayCard(
        heading: '3-MONTH PRECONCEPTION TIMELINE',
        steps: [
          _PathStep('3m', 'Check-up', 'Labs & vaccines', BloomColors.primary),
          _PathStep('2m', 'Habits', 'Sleep, diet & habits', Color(0xFFD97724)),
          _PathStep('1m', 'Folate', '400–800 mcg daily', Color(0xFF2B8A8A)),
          _PathStep('Now', 'Track', 'Fertile window', Color(0xFF7C5CBF)),
        ],
      ),
      sections: const [
        _TopicNote(
          icon: Icons.medication_liquid_rounded,
          title: 'Folic Acid & Key Micronutrients',
          body:
              'Take 400 to 800 mcg of folic acid daily starting at least 1 month before conception to lower neural tube defect risk. Pair with iron, iodine, vitamin D, and omega-3 DHA as guided by your clinician.',
        ),
        _TopicNote(
          icon: Icons.restaurant_outlined,
          title: 'Balanced Preconception Nutrition',
          body:
              'Focus on whole grains, leafy greens, legumes, healthy fats, and low-mercury fish (such as salmon or sardines). Avoid high-mercury fish like swordfish, king mackerel, and tilefish.',
        ),
        _TopicNote(
          icon: Icons.directions_walk_rounded,
          title: 'Steady, Moderate Movement',
          body:
              'Aim for about 150 minutes of moderate activity per week (walking, cycling, yoga, or strength training) to support insulin sensitivity and consistent ovulation. Avoid abrupt extreme endurance loads.',
        ),
        _TopicNote(
          icon: Icons.smoke_free_rounded,
          title: 'Tobacco, Alcohol & Caffeine',
          body:
              'Avoid smoking and vaping, skip alcohol while actively trying to conceive (no level is confirmed safe in early pregnancy), and keep daily caffeine under 200 mg.',
        ),
        _TopicNote(
          icon: Icons.biotech_outlined,
          title: 'Carrier & Immunity Screening',
          body:
              'Ask your clinician about rubella and varicella immunity, baseline thyroid (TSH) testing if indicated, and optional genetic carrier screening for inherited conditions.',
        ),
      ],
    );
  }
}

// ── 5. Stop-Words for Expectant Moms ──────────────────────────────────────────

class _StopWordsDetail extends StatelessWidget {
  const _StopWordsDetail();

  @override
  Widget build(BuildContext context) {
    return _ConceptionTopicScaffold(
      eyebrow: 'EMOTIONAL WELLBEING',
      title: 'Stop-Words for Expectant Moms',
      subtitle:
          'Common phrases that can add pressure while trying to conceive — and healthier ways to reframe or respond.',
      svgAsset: 'assets/images/self_care/mood.svg',
      accent: const Color(0xFFD97724),
      headerTop: const Color(0xFFFFE5CC),
      headerMid: const Color(0xFFFFF4E8),
      sections: const [
        _TopicNote(
          icon: Icons.chat_bubble_outline_rounded,
          title: '"Just relax and it will happen"',
          reframe: 'Try: "I am here for you — however this cycle feels."',
          body:
              'Stress management supports wellbeing, but everyday stress does not cause infertility. Suggesting someone simply relax can minimize real medical factors and add guilt.',
        ),
        _TopicNote(
          icon: Icons.fact_check_outlined,
          title: '"Have you tried this viral trick?"',
          reframe: 'Try: "Ask your clinician what fits your cycle best."',
          body:
              'Unsolicited remedies like pineapple core or elevating hips after sex lack clinical proof. Evidence-based tracking (LH strips, cervical mucus, medical care) is far more helpful.',
        ),
        _TopicNote(
          icon: Icons.hourglass_bottom_rounded,
          title: '"You are running out of time"',
          reframe: 'Try: "You have options and support at every stage."',
          body:
              'Age is one factor among many, and fear-based comments create unnecessary panic. Individual ovarian reserve and medical guidance provide a much clearer picture than generalizations.',
        ),
        _TopicNote(
          icon: Icons.volunteer_activism_outlined,
          title: '"At least you know you can get pregnant"',
          reframe: 'Try: "I am so sorry for your loss. I am here with you."',
          body:
              'After a miscarriage, silver-lining phrases often feel dismissive. Pregnancy loss deserves space, compassion, and genuine acknowledgement without pressure to feel upbeat.',
        ),
        _TopicNote(
          icon: Icons.favorite_outline_rounded,
          title: '"Maybe it is not meant to be"',
          reframe: 'Try: "Your path is valid, and I support your choices."',
          body:
              'Every family-building journey looks different — natural conception, medical support, adoption, or living child-free. Respecting someone\'s goals without fatalism is the kindest stance.',
        ),
      ],
    );
  }
}

// ── 6. Orgasm and Conception ──────────────────────────────────────────────────

class _OrgasmConceptionDetail extends StatelessWidget {
  const _OrgasmConceptionDetail();

  @override
  Widget build(BuildContext context) {
    return _ConceptionTopicScaffold(
      eyebrow: 'INTIMACY & SCIENCE',
      title: 'Orgasm and Conception',
      subtitle:
          'Separating reproductive biology from common myths around pleasure, oxytocin, and conception.',
      svgAsset: 'assets/images/self_care/diary.svg',
      accent: const Color(0xFF7C5CBF),
      headerTop: const Color(0xFFE7DEFF),
      headerMid: const Color(0xFFF5F1FF),
      visualHighlight: const _ThreePillSummaryRow(
        items: [
          _SummaryPill('Not required', 'Female orgasm', Color(0xFF7C5CBF)),
          _SummaryPill('Essential', 'Sperm delivery', BloomColors.primary),
          _SummaryPill('Beneficial', 'Stress relief', Color(0xFF2B8A8A)),
        ],
      ),
      sections: const [
        _TopicNote(
          icon: Icons.science_outlined,
          title: 'What Research Says About the "Upsuck" Theory',
          body:
              'An older hypothesis suggested female orgasm pulls sperm into the uterus. Modern clinical evidence shows female orgasm is not necessary for conception, and any mechanical retention effect appears small.',
        ),
        _TopicNote(
          icon: Icons.waves_rounded,
          title: 'Oxytocin & Gentle Uterine Contractions',
          body:
              'Orgasm releases oxytocin, which produces mild, rhythmic uterine contractions. While these contractions may assist movement subtly, motile sperm already reach the fallopian tubes rapidly on their own.',
        ),
        _TopicNote(
          icon: Icons.self_improvement_rounded,
          title: 'Pleasure, Cortisol & Cycle Consistency',
          body:
              'Enjoyable intimacy lowers stress hormones and releases endorphins. Reducing performance pressure helps couples stay consistent across multiple cycles without burnout.',
        ),
        _TopicNote(
          icon: Icons.people_outline_rounded,
          title: 'Partner Ejaculation & Timing',
          body:
              'Mechanically, conception via intercourse requires sperm delivery during the fertile window. Supporting relaxed, unhurried intimacy benefits both partners.',
        ),
        _TopicNote(
          icon: Icons.check_circle_outline_rounded,
          title: 'Practical Takeaway',
          body:
              'Treat pleasure as a gift for your relationship rather than a fertility requirement. You can conceive with or without experiencing orgasm.',
        ),
      ],
    );
  }
}

// ── 7. Fertile Days Detail ────────────────────────────────────────────────────

class _FertileDaysDetail extends StatelessWidget {
  const _FertileDaysDetail();

  @override
  Widget build(BuildContext context) {
    return _ConceptionTopicScaffold(
      eyebrow: 'DAY-BY-DAY ODDS',
      title: 'Fertile Days',
      subtitle:
          'How conception probability rises across your 6-day fertile window and how often to time intercourse.',
      svgAsset: 'assets/images/self_care/hydration.svg',
      accent: const Color(0xFF2B8A8A),
      headerTop: const Color(0xFFD9F3F1),
      headerMid: const Color(0xFFEEFAF9),
      visualHighlight: const _FertileDayProbabilityChart(),
      sections: const [
        _TopicNote(
          icon: Icons.calendar_view_week_rounded,
          title: 'Peak Days Inside the 6-Day Window',
          body:
              'Conception probability climbs sharply in the final three days of the fertile window — 2 days before ovulation, 1 day before ovulation, and ovulation day itself.',
        ),
        _TopicNote(
          icon: Icons.compare_arrows_rounded,
          title: 'Sperm Lifespan vs. Egg Lifespan',
          body:
              'An egg survives only 12 to 24 hours after release, whereas sperm can remain viable for up to 5 days in fertile cervical mucus. Having sperm already present before ovulation maximizes your odds.',
        ),
        _TopicNote(
          icon: Icons.repeat_rounded,
          title: 'Recommended Intercourse Frequency',
          body:
              'Every 1 to 2 days across your fertile window delivers essentially the same pregnancy rates as daily intercourse while keeping timing manageable. Avoid prolonged abstinence to "save" sperm.',
        ),
        _TopicNote(
          icon: Icons.water_drop_rounded,
          title: 'Choosing Fertility-Friendly Lubricants',
          body:
              'Many everyday water-based or silicone lubricants can slow sperm motility. If you use lubricant, choose one clinically tested and labeled fertility-friendly (such as hydroxyethylcellulose-based formulas).',
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED EDITORIAL TOPIC SCAFFOLD + VISUAL MODULES
// ─────────────────────────────────────────────────────────────────────────────

class _TopicNote {
  final IconData icon;
  final String title;
  final String body;
  final String? reframe;

  const _TopicNote({
    required this.icon,
    required this.title,
    required this.body,
    this.reframe,
  });
}

class _ConceptionTopicScaffold extends StatefulWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final String svgAsset;
  final Color accent;
  final Color headerTop;
  final Color headerMid;
  final Widget? visualHighlight;
  final List<_TopicNote> sections;

  const _ConceptionTopicScaffold({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.svgAsset,
    required this.accent,
    required this.headerTop,
    required this.headerMid,
    required this.sections,
    this.visualHighlight,
  });

  @override
  State<_ConceptionTopicScaffold> createState() =>
      _ConceptionTopicScaffoldState();
}

class _ConceptionTopicScaffoldState extends State<_ConceptionTopicScaffold> {
  final Set<int> _expandedIndices = {0, 1};

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F6),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    widget.headerTop,
                    widget.headerMid,
                    const Color(0xFFFFF9F6),
                  ],
                  stops: const [0.0, 0.58, 1.0],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(18, topPad + 10, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Material(
                          color: Colors.white.withValues(alpha: 0.85),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.of(context).pop(),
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
                          child: Text(
                            widget.eyebrow,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _roboto(
                              11,
                              w: FontWeight.w800,
                              c: widget.accent,
                              ls: 0.9,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                style: _roboto(
                                  23,
                                  w: FontWeight.w800,
                                  c: BloomColors.textDark,
                                  h: 1.18,
                                  ls: -0.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.subtitle,
                                style: _roboto(
                                  13.2,
                                  w: FontWeight.w400,
                                  c: BloomColors.textMuted,
                                  h: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Container(
                          width: 76,
                          height: 76,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: widget.accent.withValues(alpha: 0.16),
                            ),
                          ),
                          child: SvgPicture.asset(
                            widget.svgAsset,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 36),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (widget.visualHighlight != null) ...[
                  widget.visualHighlight!,
                  const SizedBox(height: 18),
                ],
                ...List.generate(widget.sections.length, (i) {
                  final note = widget.sections[i];
                  final open = _expandedIndices.contains(i);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            if (open) {
                              _expandedIndices.remove(i);
                            } else {
                              _expandedIndices.add(i);
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: open
                                  ? widget.accent.withValues(alpha: 0.28)
                                  : const Color(0xFFEDE6E8),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: widget.headerMid,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      note.icon,
                                      size: 19,
                                      color: widget.accent,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      note.title,
                                      style: _roboto(
                                        14.8,
                                        w: FontWeight.w700,
                                        c: BloomColors.textDark,
                                        h: 1.3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    open
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
                                    color: widget.accent,
                                  ),
                                ],
                              ),
                              if (open) ...[
                                const SizedBox(height: 12),
                                Container(
                                  height: 1,
                                  color: const Color(0xFFF3ECEF),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  note.body,
                                  style: _roboto(
                                    13.4,
                                    w: FontWeight.w400,
                                    c: BloomColors.textDark,
                                    h: 1.55,
                                  ),
                                ),
                                if (note.reframe != null) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(11),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE9F6F5),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.favorite_rounded,
                                          size: 15,
                                          color: Color(0xFF2B8A8A),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            note.reframe!,
                                            style: _roboto(
                                              12.5,
                                              w: FontWeight.w700,
                                              c: const Color(0xFF1F6666),
                                              h: 1.35,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
                      ),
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

// ── Visual Module A: Connected 4-Step Pathway (Ref 1 inspired) ────────────────

class _PathStep {
  final String badge;
  final String label;
  final String sub;
  final Color color;
  const _PathStep(this.badge, this.label, this.sub, this.color);
}

class _ConnectedPathwayCard extends StatelessWidget {
  final String heading;
  final List<_PathStep> steps;

  const _ConnectedPathwayCard({
    required this.heading,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: BloomColors.primary.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: _roboto(
              10.5,
              w: FontWeight.w800,
              c: BloomColors.textMuted,
              ls: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < steps.length; i++) ...[
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: steps[i].color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: steps[i].color,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              steps[i].badge,
                              style: _roboto(
                                10,
                                w: FontWeight.w800,
                                c: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            steps[i].label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _roboto(
                              11,
                              w: FontWeight.w800,
                              c: BloomColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            steps[i].sub,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: _roboto(
                              9.5,
                              w: FontWeight.w500,
                              c: BloomColors.textMuted,
                              h: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i < steps.length - 1) const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Visual Module B: Cycle Phase Breakdown (Ref 4 inspired) ───────────────────

class _CyclePhaseBreakdownCard extends StatelessWidget {
  final int cyLen;
  final int pLen;
  final int fertileStart;
  final int ovDay;

  const _CyclePhaseBreakdownCard({
    required this.cyLen,
    required this.pLen,
    required this.fertileStart,
    required this.ovDay,
  });

  @override
  Widget build(BuildContext context) {
    final foll = math.max(1, fertileStart - pLen - 1);
    final luteal = math.max(8, cyLen - ovDay);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFF2B8A8A).withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'YOUR $cyLen-DAY FERTILE WINDOW',
                  style: _roboto(
                    10.5,
                    w: FontWeight.w800,
                    c: const Color(0xFF2B8A8A),
                    ls: 0.8,
                  ),
                ),
              ),
              Text(
                'Days $fertileStart–$ovDay',
                style: _roboto(12.5, w: FontWeight.w800, c: BloomColors.textDark),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 28,
            child: Row(
              children: [
                Expanded(
                  flex: math.max(2, pLen),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6CFD9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  flex: math.max(2, foll),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFADBB8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  flex: 7,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B8A8A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  flex: math.max(4, luteal),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7DEFF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Period (${pLen}d)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _roboto(10.5, c: BloomColors.textMuted),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Fertile (6d)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _roboto(
                    10.5,
                    w: FontWeight.w700,
                    c: const Color(0xFF2B8A8A),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Luteal (${luteal}d)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _roboto(10.5, c: BloomColors.textMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Visual Module C: Early Signs Likelihood Bars (Ref 9 inspired) ─────────────

class _EarlySignsMeterCard extends StatelessWidget {
  const _EarlySignsMeterCard();

  static const _rows = [
    ('Missed period', 'Most reliable', 0.94, Color(0xFFF06A8E)),
    ('Breast tenderness', 'Weeks 4–6', 0.76, Color(0xFF8C72D8)),
    ('Fatigue', 'Weeks 4–8', 0.72, Color(0xFF55B6A6)),
    ('Nausea', 'Weeks 6–10', 0.68, Color(0xFFE99A48)),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFD97724).withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'COMMON EARLY SIGNALS',
            style: _roboto(
              10.5,
              w: FontWeight.w800,
              c: const Color(0xFFD97724),
              ls: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < _rows.length; i++) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _rows[i].$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _roboto(13, w: FontWeight.w700, c: BloomColors.textDark),
                  ),
                ),
                Text(
                  _rows[i].$2,
                  style: _roboto(11, w: FontWeight.w600, c: BloomColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _rows[i].$3,
                minHeight: 10,
                backgroundColor: const Color(0xFFF2ECEE),
                valueColor: AlwaysStoppedAnimation(_rows[i].$4),
              ),
            ),
            if (i < _rows.length - 1) const SizedBox(height: 11),
          ],
        ],
      ),
    );
  }
}

// ── Visual Module D: 3-Pill Summary Row ───────────────────────────────────────

class _SummaryPill {
  final String value;
  final String label;
  final Color color;
  const _SummaryPill(this.value, this.label, this.color);
}

class _ThreePillSummaryRow extends StatelessWidget {
  final List<_SummaryPill> items;

  const _ThreePillSummaryRow({required this.items});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: items[i].color.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      items[i].value,
                      style: _roboto(13.5, w: FontWeight.w800, c: items[i].color),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    items[i].label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _roboto(
                      10.5,
                      w: FontWeight.w600,
                      c: BloomColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (i < items.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

// ── Visual Module E: 6-Day Probability Bar Chart (Ref 6 inspired) ─────────────

class _FertileDayProbabilityChart extends StatelessWidget {
  const _FertileDayProbabilityChart();

  static const _bars = [
    ('O-5', 10, false),
    ('O-4', 14, false),
    ('O-3', 16, false),
    ('O-2', 27, true),
    ('O-1', 31, true),
    ('Peak', 33, true),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFF2B8A8A).withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'ESTIMATED CHANCE BY DAY',
                  style: _roboto(
                    10.5,
                    w: FontWeight.w800,
                    c: const Color(0xFF2B8A8A),
                    ls: 0.8,
                  ),
                ),
              ),
              Text(
                'Peak: 27–33%',
                style: _roboto(12, w: FontWeight.w800, c: BloomColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: _bars.map((b) {
              final barH = (b.$2 / 35.0) * 64.0;
              return Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${b.$2}%',
                        style: _roboto(
                          10.5,
                          w: FontWeight.w800,
                          c: b.$3 ? BloomColors.primary : BloomColors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 22,
                      height: barH,
                      decoration: BoxDecoration(
                        color: b.$3
                            ? BloomColors.primary
                            : const Color(0xFFD6ECEA),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        b.$1,
                        style: _roboto(
                          10.5,
                          w: FontWeight.w700,
                          c: b.$3 ? BloomColors.textDark : BloomColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
