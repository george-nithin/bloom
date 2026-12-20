import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../models/partner_model.dart';
import '../../../theme/bloom_theme.dart';

/// Resolves a mood string (e.g. "Happy", "Calm", "Anxious", "Tired", "Irritable")
/// into a crisp Material icon, warm Bloom-harmonious color, pastel tint, and
/// supportive partner note — with zero emojis.
class PartnerMoodStyle {
  final IconData icon;
  final Color color;
  final Color bg;
  final String shortLabel;
  final String partnerTip;

  const PartnerMoodStyle({
    required this.icon,
    required this.color,
    required this.bg,
    required this.shortLabel,
    required this.partnerTip,
  });

  static PartnerMoodStyle resolve(String? rawMood, String partnerName) {
    final m = (rawMood ?? '').trim().toLowerCase();
    if (m.isEmpty) {
      return PartnerMoodStyle(
        icon: Icons.favorite_border_rounded,
        color: BloomColors.primary,
        bg: const Color(0xFFFFEDF4),
        shortLabel: 'Check in',
        partnerTip:
            '$partnerName hasn’t logged a mood yet today — a sweet message or warm hug can brighten her day.',
      );
    }
    if (m.contains('happy') || m.contains('great') || m.contains('joy') || m.contains('excited')) {
      return PartnerMoodStyle(
        icon: Icons.wb_sunny_rounded,
        color: const Color(0xFFE68A2E),
        bg: const Color(0xFFFFF4E4),
        shortLabel: _capitalize(rawMood!),
        partnerTip:
            '$partnerName is feeling bright today — celebrate the good energy with a fun plan or sweet note.',
      );
    }
    if (m.contains('calm') || m.contains('peace') || m.contains('steady') || m.contains('relaxed')) {
      return PartnerMoodStyle(
        icon: Icons.spa_rounded,
        color: const Color(0xFF4EB89B),
        bg: const Color(0xFFE7F7F2),
        shortLabel: _capitalize(rawMood!),
        partnerTip:
            '$partnerName is in a calm flow today — enjoy a relaxed evening or cozy conversation together.',
      );
    }
    if (m.contains('love') || m.contains('romantic') || m.contains('affection')) {
      return PartnerMoodStyle(
        icon: Icons.favorite_rounded,
        color: BloomColors.primary,
        bg: const Color(0xFFFFECF4),
        shortLabel: _capitalize(rawMood!),
        partnerTip:
            '$partnerName is feeling extra affectionate today — send a warm hug or plan a thoughtful surprise.',
      );
    }
    if (m.contains('tired') || m.contains('low') || m.contains('fatigue') || m.contains('sleepy')) {
      return PartnerMoodStyle(
        icon: Icons.bedtime_rounded,
        color: const Color(0xFFD96B8A),
        bg: const Color(0xFFFCEEF3),
        shortLabel: _capitalize(rawMood!),
        partnerTip:
            '$partnerName is running low on energy — take a small chore off her plate and let her unwind.',
      );
    }
    if (m.contains('anxious') || m.contains('stress') || m.contains('overwhelm')) {
      return PartnerMoodStyle(
        icon: Icons.air_rounded,
        color: const Color(0xFFE07A5F),
        bg: const Color(0xFFFFF0EB),
        shortLabel: _capitalize(rawMood!),
        partnerTip:
            '$partnerName could use calm reassurance today — listen warmly and keep things gentle.',
      );
    }
    if (m.contains('sad') || m.contains('sensitive') || m.contains('tender') || m.contains('emotional')) {
      return PartnerMoodStyle(
        icon: Icons.water_drop_rounded,
        color: const Color(0xFFE85D8A),
        bg: const Color(0xFFFFEEF4),
        shortLabel: _capitalize(rawMood!),
        partnerTip:
            '$partnerName is feeling tender today — extra patience, warmth, and a comforting hug mean everything.',
      );
    }
    if (m.contains('irrit') || m.contains('angry') || m.contains('frustrat')) {
      return PartnerMoodStyle(
        icon: Icons.local_fire_department_rounded,
        color: const Color(0xFFD94F6A),
        bg: const Color(0xFFFFECEF),
        shortLabel: _capitalize(rawMood!),
        partnerTip:
            'Give $partnerName gentle space and kindness today — bring her favorite treat without pressure.',
      );
    }
    return PartnerMoodStyle(
      icon: Icons.auto_awesome_rounded,
      color: BloomColors.primary,
      bg: const Color(0xFFFFEEF5),
      shortLabel: _capitalize(rawMood!),
      partnerTip:
          '$partnerName logged "${_capitalize(rawMood)}" today — a thoughtful check-in always helps.',
    );
  }

  static String _capitalize(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return trimmed;
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }
}

/// Sub-hero card for the Partner Homepage displaying her current Menstrual Cycle
/// phase or Pregnancy progress with a warm radial top-glow gradient and a crisp
/// tick-mark timeline tracker.
class PartnerSubHeroTrackerCard extends StatelessWidget {
  final PartnerData data;
  final String partnerName;
  final PartnerPrivacySettings privacy;
  final VoidCallback onTap;

  const PartnerSubHeroTrackerCard({
    super.key,
    required this.data,
    required this.partnerName,
    required this.privacy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPregnancyMode = data.isPregnant && privacy.showPregnancy;

    // Mode-specific display values
    final String pillLabel;
    final IconData pillIcon;
    final String bigMetric;
    final String headline;
    final String subtitle;
    final double progress;
    final List<String> milestones;
    final List<Color> glowColors;
    final Color accentColor;

    if (isPregnancyMode) {
      final week = (data.pregnancyWeek ?? 1).clamp(1, 40);
      final trimester = week <= 13 ? 1 : (week <= 26 ? 2 : 3);
      final trimesterLabel =
          trimester == 1 ? '1st Trimester' : (trimester == 2 ? '2nd Trimester' : '3rd Trimester');
      final weeksLeft = (40 - week).clamp(0, 40);
      final dueFormatted = _formatDateShort(data.pregnancyDueDate) ?? data.pregnancyDueDate;

      pillLabel = trimesterLabel;
      pillIcon = Icons.child_friendly_rounded;
      bigMetric = 'Week $week';
      headline = 'Week $week of Pregnancy';
      subtitle = dueFormatted != null && dueFormatted.isNotEmpty
          ? '$weeksLeft weeks to go • Due $dueFormatted'
          : '$weeksLeft weeks to go • $trimesterLabel';
      progress = (week / 40.0).clamp(0.03, 0.98);
      milestones = const ['Tri 1', 'Tri 2', 'Tri 3', 'Due'];
      glowColors = const [
        Color(0xFFF5648B),
        Color(0xFFF7A18C),
        Color(0xFFFFF5F2),
        Colors.white,
      ];
      accentColor = const Color(0xFFE84A7A);
    } else {
      final cycleLength = data.cycleLength > 0 ? data.cycleLength : 28;
      final cycleDay = data.cycleDay.clamp(1, cycleLength);
      final phaseRaw = data.cyclePhase.trim().isEmpty || data.cyclePhase == 'Unknown'
          ? 'Cycle'
          : data.cyclePhase;
      final phaseLower = phaseRaw.toLowerCase();
      final phaseLabel = phaseLower.contains('phase') ? phaseRaw : '$phaseRaw Phase';

      pillLabel = phaseLabel;
      pillIcon = _phaseIcon(phaseLower);
      bigMetric = phaseRaw.replaceAll(RegExp(r'\s*phase$', caseSensitive: false), '');

      final daysUntilNext = _daysUntilNextPeriod(data.nextPeriodDate, cycleDay, cycleLength);
      headline = _phaseHeadline(phaseLower);
      subtitle = privacy.showCyclePhase
          ? (data.nextPeriodDate != null && data.nextPeriodDate!.isNotEmpty
              ? 'Next period: ${data.nextPeriodDate} • $daysUntilNext days away'
              : 'Next period in $daysUntilNext days')
          : 'Cycle details are kept private by $partnerName';
      progress = (cycleDay / cycleLength).clamp(0.03, 0.98);
      milestones = const ['Period', 'Follicular', 'Ovulation', 'Luteal'];
      glowColors = _phaseGlowColors(phaseLower);
      accentColor = _phaseAccent(phaseLower);
    }

    return GestureDetector(
      key: const ValueKey('partner_sub_hero_tracker_card'),
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.34, 0.68, 1.0],
            colors: glowColors,
          ),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.18),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.14),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar: frosted phase/trimester pill + circular action button
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.30),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(pillIcon, size: 15, color: const Color(0xFF3A1D28)),
                        const SizedBox(width: 6),
                        Text(
                          pillLabel,
                          style: GoogleFonts.roboto(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF3A1D28),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFF23191D),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Centered big display metric over the warm top glow
              Center(
                child: Text(
                  bigMetric,
                  style: GoogleFonts.roboto(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.0,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: accentColor.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Editorial headline + subtitle
              Text(
                headline,
                style: GoogleFonts.roboto(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: BloomColors.textDark,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF7B6B68),
                ),
              ),

              const SizedBox(height: 16),

              // Tick-mark timeline ruler with active indicator needle
              SizedBox(
                height: 30,
                width: double.infinity,
                child: CustomPaint(
                  painter: _PhaseRulerPainter(
                    progress: progress,
                    accentColor: accentColor,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Milestone labels aligned across the ruler
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: milestones.map((label) {
                  return Text(
                    label,
                    style: GoogleFonts.roboto(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6B5B58),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _phaseIcon(String phaseLower) {
    if (phaseLower.contains('period') || phaseLower.contains('menstrual')) {
      return Icons.water_drop_rounded;
    }
    if (phaseLower.contains('follicular')) return Icons.eco_rounded;
    if (phaseLower.contains('ovulation')) return Icons.wb_sunny_rounded;
    if (phaseLower.contains('luteal')) return Icons.nights_stay_rounded;
    return Icons.favorite_rounded;
  }

  static String _phaseHeadline(String phaseLower) {
    if (phaseLower.contains('period') || phaseLower.contains('menstrual')) {
      return 'A slower start.';
    }
    if (phaseLower.contains('follicular')) {
      return 'Energy is rising.';
    }
    if (phaseLower.contains('ovulation')) {
      return 'Peak radiance.';
    }
    if (phaseLower.contains('luteal')) {
      return 'Gentle care & calm.';
    }
    return 'Synced with her rhythm.';
  }

  static List<Color> _phaseGlowColors(String phaseLower) {
    if (phaseLower.contains('period') || phaseLower.contains('menstrual')) {
      return const [
        Color(0xFFF65A8E),
        Color(0xFFF79DB7),
        Color(0xFFFFF4F8),
        Colors.white,
      ];
    }
    if (phaseLower.contains('follicular')) {
      return const [
        Color(0xFFF4816C),
        Color(0xFFF8B39E),
        Color(0xFFFFF7F4),
        Colors.white,
      ];
    }
    if (phaseLower.contains('ovulation')) {
      return const [
        Color(0xFFF37589),
        Color(0xFFF7B596),
        Color(0xFFFFF8F3),
        Colors.white,
      ];
    }
    return const [
      Color(0xFFE66D92),
      Color(0xFFF2AEC0),
      Color(0xFFFFF5F8),
      Colors.white,
    ];
  }

  static Color _phaseAccent(String phaseLower) {
    if (phaseLower.contains('follicular')) return const Color(0xFFE06D58);
    if (phaseLower.contains('ovulation')) return const Color(0xFFE85D75);
    return BloomColors.primary;
  }

  static int _daysUntilNextPeriod(String? nextDateStr, int cycleDay, int cycleLength) {
    if (nextDateStr != null && nextDateStr.isNotEmpty) {
      final parsed = DateTime.tryParse(nextDateStr);
      if (parsed != null) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final target = DateTime(parsed.year, parsed.month, parsed.day);
        final diff = target.difference(today).inDays;
        if (diff >= 0) return diff;
      }
    }
    return (cycleLength - cycleDay).clamp(0, cycleLength);
  }

  static String? _formatDateShort(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    final d = DateTime.tryParse(iso);
    if (d == null) return null;
    return DateFormat('MMM d').format(d);
  }
}

class _PhaseRulerPainter extends CustomPainter {
  final double progress;
  final Color accentColor;

  const _PhaseRulerPainter({
    required this.progress,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const int tickCount = 37;
    final double spacing = size.width / (tickCount - 1);
    final int activeIndex =
        (progress * (tickCount - 1)).round().clamp(0, tickCount - 1);

    final minorPaint = Paint()
      ..color = const Color(0xFFD9CDD1)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final majorPaint = Paint()
      ..color = const Color(0xFFC2B2B7)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final passedPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = const Color(0xFF23191D)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final double bottomY = size.height - 2;

    for (int i = 0; i < tickCount; i++) {
      final x = i * spacing;
      final isMajor = i % 6 == 0;
      if (i == activeIndex) {
        canvas.drawLine(Offset(x, 2), Offset(x, bottomY), activePaint);
      } else {
        final double tickHeight = isMajor ? 16 : 9;
        final paint = i < activeIndex
            ? passedPaint
            : (isMajor ? majorPaint : minorPaint);
        canvas.drawLine(
          Offset(x, bottomY - tickHeight),
          Offset(x, bottomY),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PhaseRulerPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor;
  }
}

/// Partner Mood Widget modeled after Reference Image 1:
/// - Displays her mood today prominently with a crisp gradient icon
/// - Companion avatar + rounded white speech bubble with a caring partner note
/// - 7-day horizontal strip (M T W T F S S) showing yesterday's & recent days'
///   moods as small tinted icons, with today highlighted in a Bloom rose ring.
class PartnerMoodStreakWidget extends StatefulWidget {
  final PartnerData data;
  final String partnerName;
  final PartnerPrivacySettings privacy;
  final DateTime? referenceDate;

  const PartnerMoodStreakWidget({
    super.key,
    required this.data,
    required this.partnerName,
    required this.privacy,
    this.referenceDate,
  });

  @override
  State<PartnerMoodStreakWidget> createState() =>
      _PartnerMoodStreakWidgetState();
}

class _PartnerMoodStreakWidgetState extends State<PartnerMoodStreakWidget> {
  int? _selectedDayIndex;

  String _dateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    if (!widget.privacy.showMoment) {
      return const SizedBox.shrink();
    }

    final now = widget.referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = _dateKey(today);

    // Build Mon..Sun week strip containing today
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final weekDays = List.generate(7, (i) => monday.add(Duration(days: i)));
    const dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final todayIndex = today.weekday - 1;

    // Merge today's live `moment` with `recentMoods`
    final moodsByDate = Map<String, String>.from(widget.data.recentMoods);
    if (widget.data.moment != null && widget.data.moment!.trim().isNotEmpty) {
      moodsByDate[todayKey] = widget.data.moment!.trim();
    }

    final activeIdx = _selectedDayIndex ?? todayIndex;
    final activeDate = weekDays[activeIdx];
    final activeKey = _dateKey(activeDate);
    final activeMoodRaw = moodsByDate[activeKey];
    final activeStyle =
        PartnerMoodStyle.resolve(activeMoodRaw, widget.partnerName);

    final String dayDescriptor;
    if (activeIdx == todayIndex) {
      dayDescriptor = "${widget.partnerName}'s mood today";
    } else if (activeIdx == todayIndex - 1) {
      dayDescriptor = "${widget.partnerName}'s mood yesterday";
    } else {
      dayDescriptor =
          "${widget.partnerName}'s mood on ${DateFormat('EEE, MMM d').format(activeDate)}";
    }

    return Container(
      key: const ValueKey('partner_mood_streak_widget'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF1F6), Color(0xFFFFF8F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFF6DCE6)),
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
          Text(
            'Mood Pulse',
            style: GoogleFonts.roboto(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF7B6B68),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 12),

          // Hero mood icon + label
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      activeStyle.color,
                      activeStyle.color.withValues(alpha: 0.72),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: activeStyle.color.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  activeStyle.icon,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  activeStyle.shortLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            dayDescriptor,
            style: GoogleFonts.roboto(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF7B6B68),
            ),
          ),

          const SizedBox(height: 16),

          // Companion avatar + crisp white speech bubble
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: BloomColors.primary.withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: BloomColors.primary.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/woman_flat.webp',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.favorite_rounded,
                      color: BloomColors.primary,
                      size: 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                      bottomLeft: Radius.circular(6),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    activeStyle.partnerTip,
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: BloomColors.textDark,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 7-day mood strip (M T W T F S S) showing yesterday & week history
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (i) {
                final dayDate = weekDays[i];
                final key = _dateKey(dayDate);
                final mood = moodsByDate[key];
                final isToday = i == todayIndex;
                final isSelected = i == activeIdx;
                final isFuture = dayDate.isAfter(today);
                final hasMood = mood != null && mood.isNotEmpty;
                final style = hasMood
                    ? PartnerMoodStyle.resolve(mood, widget.partnerName)
                    : null;

                return Expanded(
                  child: GestureDetector(
                    key: ValueKey('partner_mood_day_$i'),
                    onTap: isFuture
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _selectedDayIndex = i;
                            });
                          },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          dayLetters[i],
                          style: GoogleFonts.roboto(
                            fontSize: 11.5,
                            fontWeight: isToday || isSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: isToday || isSelected
                                ? BloomColors.primary
                                : const Color(0xFF9C8B85),
                          ),
                        ),
                        const SizedBox(height: 7),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasMood
                                ? style!.bg
                                : (isToday
                                    ? const Color(0xFFFFF2F7)
                                    : Colors.transparent),
                            border: Border.all(
                              color: isSelected
                                  ? BloomColors.primary
                                  : (isToday
                                      ? BloomColors.primary
                                          .withValues(alpha: 0.6)
                                      : const Color(0xFFE7DCE0)),
                              width: isSelected || isToday ? 1.8 : 1.1,
                            ),
                          ),
                          child: hasMood
                              ? Icon(
                                  style!.icon,
                                  size: 17,
                                  color: style.color,
                                )
                              : (isToday
                                  ? const Icon(
                                      Icons.favorite_rounded,
                                      size: 15,
                                      color: BloomColors.primary,
                                    )
                                  : null),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
