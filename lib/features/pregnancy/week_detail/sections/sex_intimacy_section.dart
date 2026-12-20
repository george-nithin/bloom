import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theme/bloom_theme.dart';
import '../theme/week_detail_theme.dart';

class _TrimesterIntimacyStage {
  final String label;
  final String range;
  final String statusTitle;
  final String statusSubtitle;
  final String guidance;
  final Color color;
  final int flex;

  const _TrimesterIntimacyStage({
    required this.label,
    required this.range,
    required this.statusTitle,
    required this.statusSubtitle,
    required this.guidance,
    required this.color,
    required this.flex,
  });
}

/// Modern segmented summary card for Sex & Intimacy across trimesters
/// (showing when intimacy is generally safe vs when to pause/avoid).
class SexIntimacySection extends StatefulWidget {
  final String text;
  final int week;

  const SexIntimacySection({
    super.key,
    required this.text,
    required this.week,
  });

  @override
  State<SexIntimacySection> createState() => _SexIntimacySectionState();
}

class _SexIntimacySectionState extends State<SexIntimacySection> {
  late int _selectedStageIndex;

  static const List<_TrimesterIntimacyStage> _stages = [
    _TrimesterIntimacyStage(
      label: '1st Tri',
      range: 'Wks 1–13',
      statusTitle: 'Usually Safe',
      statusSubtitle: '1st Trimester · Listen to Comfort',
      guidance:
          'Generally safe in a healthy pregnancy. Nausea or fatigue may lower drive — go at your own pace.',
      color: Color(0xFFF6B4CA),
      flex: 13,
    ),
    _TrimesterIntimacyStage(
      label: '2nd Tri',
      range: 'Wks 14–27',
      statusTitle: 'Most Comfortable',
      statusSubtitle: '2nd Trimester · Generally Safe',
      guidance:
          'Often the most comfortable window as energy returns and blood flow increases. Use cushioned or side-lying positions as your bump grows.',
      color: BloomColors.primary,
      flex: 14,
    ),
    _TrimesterIntimacyStage(
      label: '3rd Tri',
      range: 'Wks 28–36',
      statusTitle: 'Gentle & Modified',
      statusSubtitle: '3rd Trimester · Side-Lying Best',
      guidance:
          'Still safe unless your doctor advises otherwise. Avoid lying flat on your back; side-by-side or upright positions reduce belly pressure.',
      color: Color(0xFFF0947D),
      flex: 9,
    ),
    _TrimesterIntimacyStage(
      label: 'Pause / Avoid',
      range: 'Wks 37+ / Risk',
      statusTitle: 'Avoid If Advised',
      statusSubtitle: 'Stop If Bleeding, Pain, or Water Breaks',
      guidance:
          'Avoid penetrative sex if your water has broken, you have unexplained bleeding, placenta previa, preterm labor signs, or your provider advises pelvic rest.',
      color: Color(0xFF7D2E57),
      flex: 6,
    ),
  ];

  int _stageForWeek(int week) {
    if (week <= 13) return 0;
    if (week <= 27) return 1;
    if (week <= 36) return 2;
    return 3;
  }

  @override
  void initState() {
    super.initState();
    _selectedStageIndex = _stageForWeek(widget.week);
  }

  @override
  void didUpdateWidget(covariant SexIntimacySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.week != widget.week) {
      _selectedStageIndex = _stageForWeek(widget.week);
    }
  }

  List<String> _parsePoints(String raw) {
    final bulletPrefix = RegExp(r'^[\s•◦▪▫‣⁃\-\*–—●]+');
    return raw
        .split(RegExp(r'\n+|(?<=[.!?])\s+'))
        .map((s) => s.replaceFirst(bulletPrefix, '').trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final week = widget.week.clamp(1, 40);
    final currentStageIdx = _stageForWeek(week);
    final stage = _stages[_selectedStageIndex];
    final weekNotes = _parsePoints(widget.text);

    return Container(
      key: const ValueKey('sex_intimacy_summary_card'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFF2E4E9)),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top subtle pill handle (matching reference summary sheet aesthetic)
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE7D8DE),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // ── Header Row: Week Mini Badge | Title | Circular Rose Icon ──────
          Row(
            children: [
              // Mini calendar-style week badge
              Container(
                width: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5F8),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: BloomColors.primary.withValues(alpha: 0.2),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        'WK',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.roboto(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.primary,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      color: BloomColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        '$week',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.roboto(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Text(
                  'Sex & Intimacy',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.textDark,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [BloomColors.primary, Color(0xFFFF7A90)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: BloomColors.primary.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/images/pregnancy/partners.webp',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.favorite_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // ── Centered Hero Status Headline ─────────────────────────────────
          Text(
            stage.statusTitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: BloomColors.textDark,
              letterSpacing: -0.6,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            stage.statusSubtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: stage.color,
            ),
          ),

          const SizedBox(height: 18),

          // ── Inset Segmented Trimester Bar Container ───────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF6F8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF3E6EB)),
            ),
            child: Column(
              children: [
                // 4 proportional rounded trimester blocks (interactive!)
                Row(
                  children: List.generate(_stages.length, (i) {
                    final s = _stages[i];
                    final isSelected = i == _selectedStageIndex;
                    final isCurrent = i == currentStageIdx;
                    return Expanded(
                      flex: s.flex,
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: i == _stages.length - 1 ? 0 : 6,
                        ),
                        child: GestureDetector(
                          key: ValueKey('intimacy_stage_$i'),
                          onTap: () => setState(() => _selectedStageIndex = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 44,
                            decoration: BoxDecoration(
                              color: s.color.withValues(
                                alpha: isSelected ? 1.0 : 0.72,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: isSelected
                                  ? Border.all(
                                      color: BloomColors.textDark
                                          .withValues(alpha: 0.28),
                                      width: 2,
                                    )
                                  : null,
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: s.color.withValues(alpha: 0.32),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : [],
                            ),
                            alignment: Alignment.center,
                            child: isCurrent
                                ? Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),

                // 4 Stage Legend Columns underneath (matching Awake / REM / Core / Deep)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(_stages.length, (i) {
                    final s = _stages[i];
                    final isSelected = i == _selectedStageIndex;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedStageIndex = i),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    s.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.roboto(
                                      fontSize: 11,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? BloomColors.textDark
                                          : BloomColors.textMuted,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: s.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.range,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.roboto(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: BloomColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // ── Selected Stage Guidance Note ──────────────────────────────────
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: stage.color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: stage.color.withValues(alpha: 0.18)),
            ),
            child: Text(
              stage.guidance,
              style: AppTextStyles.sf(
                fontSize: 13.5,
                height: 1.5,
                color: BloomColors.textDark,
              ),
            ),
          ),

          if (weekNotes.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF8FA),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF2E4E9)),
              ),
              child: Text(
                weekNotes.join(' '),
                style: AppTextStyles.sf(
                  fontSize: 13.5,
                  height: 1.5,
                  color: BloomColors.textMuted,
                ),
              ),
            ),
          ],

          const SizedBox(height: 14),

          // ── Footer Summary Row (Where you can vs Where you can't) ─────────
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 16,
                      color: Color(0xFF429659),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'CAN: LOW-RISK',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.roboto(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Icon(
                      Icons.do_not_disturb_on_outlined,
                      size: 16,
                      color: Color(0xFF7D2E57),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'AVOID: BLEEDING / PAIN',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.roboto(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                          letterSpacing: 0.2,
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
