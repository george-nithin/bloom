import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../domain/reproductive/reproductive.dart';
import '../../../state/bloom_state.dart';
import '../../pregnancy/widgets/baby_growth_background.dart';
import '../../pregnancy/act_week_detail.dart';
import '../../cycle/act_daily_health_log.dart';
import '../../doctors/act_doctor_list.dart';
import '../../../services/analytics_service.dart';
import 'package:provider/provider.dart';

class PregnancyHomeSection extends StatefulWidget {
  const PregnancyHomeSection({Key? key}) : super(key: key);

  @override
  State<PregnancyHomeSection> createState() => _PregnancyHomeSectionState();
}

class _PregnancyHomeSectionState extends State<PregnancyHomeSection> {
  DateTime _selectedDate = DateTime.now();
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    final today = context.read<BloomState>().currentReproductiveDate;
    _selectedDate = DateTime(today.year, today.month, today.day);
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BloomState>().fetchPregnancyDataFromSupabase();
    });
  }

  GestationalAge? _resolveGestationalAge(BloomState state) {
    final asOf = CalendarDate.fromDateTime(_selectedDate);
    return state.resolvePregnancyStatus(asOf: asOf).value?.gestationalAge;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final bool isPregnant = state.isPregnant;
    if (!isPregnant) return const SizedBox.shrink();

    final ga = _resolveGestationalAge(state);
    final int completedWeeks = ga?.completedWeeks ?? 0;
    final int day = ga?.daysIntoWeek ?? 0;
    final int displayWeek = (ga?.displayWeek ?? 1).clamp(1, 40);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFF4A982), // warm terracotta
            Color(0xFFF9C4A1), // soft apricot
            Color(0xFFFDE8D0), // peach cream
            Color(0xFFFFF5EE), // seashell white
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: _FloatingParticles()),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
            child: Column(
              children: [
                _buildArcCalendar(isPregnant, completedWeeks, day),
                const SizedBox(height: 12),
                _buildBabyGrowthInfo(
                  completedWeeks,
                  day,
                  displayWeek: displayWeek,
                ),
                const SizedBox(height: 20),
                _buildInsightsRow(context, displayWeek),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArcCalendar(bool isPregnant, int week, int day) {
    final today = _selectedDate;
    final weekStart = today.subtract(Duration(days: (today.weekday - 1) % 7));
    final List<DateTime> weekDays = List.generate(
      7,
      (i) => weekStart.add(Duration(days: i)),
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFFD4895A), Color(0xFFE8A87C), Color(0xFFF5C4A0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4895A).withOpacity(0.45),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: CustomPaint(
                size: const Size(double.infinity, 1),
                painter: _CurvedLinePainter(
                  color: Colors.white.withValues(alpha: 0.15),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Pregnancy Hub',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () async {
                          final val = !isPregnant;
                          bool? confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Confirm Switch'),
                              content: Text(
                                val
                                    ? 'Switch to Pregnancy Tracker? This will pause menstrual cycle tracking.'
                                    : 'Switch back to Menstrual Cycle Tracking? Pregnancy Tracker will be turned off.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  child: const Text('Yes, switch'),
                                ),
                              ],
                            ),
                          );
                          if (confirm != true || !mounted || !context.mounted)
                            return;
                          if (val) {
                            final DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now().subtract(
                                const Duration(days: 300),
                              ),
                              lastDate: DateTime.now(),
                              helpText: 'Select First Day of Last Period',
                            );
                            if (pickedDate != null) {
                              if (!mounted || !context.mounted) return;
                              await context
                                  .read<BloomState>()
                                  .updatePregnancyState(true, pickedDate);
                              if (!mounted) return;
                              setState(() {
                                _selectedDate = DateTime.now();
                                _displayedMonth = DateTime(
                                  _selectedDate.year,
                                  _selectedDate.month,
                                );
                              });
                            }
                          } else {
                            await context
                                .read<BloomState>()
                                .updatePregnancyState(false, null);
                            if (!mounted) return;
                            setState(() {});
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 58,
                          height: 28,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: isPregnant
                                ? Colors.white.withValues(alpha: 0.95)
                                : Colors.black.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: isPregnant
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.1,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Stack(
                            children: [
                              AnimatedAlign(
                                duration: const Duration(milliseconds: 250),
                                alignment: isPregnant
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isPregnant
                                        ? const Color(0xFFC77DBA)
                                        : Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.15,
                                        ),
                                        blurRadius: 2,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: isPregnant
                                      ? const Icon(
                                          Icons.child_care_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _showMonthPicker(),
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  DateFormat(
                                    'MMMM yyyy',
                                  ).format(_displayedMonth),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Colors.white.withValues(alpha: 0.85),
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${today.day}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const SizedBox(width: 28),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: weekDays.map((d) {
                            final isSel =
                                d.day == today.day &&
                                d.month == today.month &&
                                d.year == today.year;
                            return SizedBox(
                              width: 32,
                              child: Center(
                                child: Text(
                                  DateFormat('E').format(d),
                                  style: TextStyle(
                                    color: isSel
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.70),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(width: 28),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => setState(() {
                          _selectedDate = _selectedDate.subtract(
                            const Duration(days: 7),
                          );
                          _displayedMonth = DateTime(
                            _selectedDate.year,
                            _selectedDate.month,
                          );
                        }),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.20),
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: weekDays.map((d) {
                            final isSel =
                                d.day == today.day &&
                                d.month == today.month &&
                                d.year == today.year;
                            return GestureDetector(
                              onTap: () => setState(() {
                                _selectedDate = d;
                                _displayedMonth = DateTime(d.year, d.month);
                              }),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 32,
                                height: 32,
                                decoration: isSel
                                    ? BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color.fromARGB(255, 222, 26, 26),
                                            Color.fromARGB(255, 211, 118, 4),
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(
                                              0xFF9B59B6,
                                            ).withValues(alpha: 0.55),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      )
                                    : null,
                                child: Center(
                                  child: Text(
                                    '${d.day}',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isSel ? 16 : 14,
                                      fontWeight: isSel
                                          ? FontWeight.w800
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() {
                          _selectedDate = _selectedDate.add(
                            const Duration(days: 7),
                          );
                          _displayedMonth = DateTime(
                            _selectedDate.year,
                            _selectedDate.month,
                          );
                        }),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.20),
                          ),
                          child: const Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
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

  Future<void> _showMonthPicker() async {
    final months = List.generate(
      12,
      (i) => DateTime(_displayedMonth.year, i + 1),
    );
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 2,
            ),
            itemCount: 12,
            itemBuilder: (context, index) {
              final m = months[index];
              final isSelected = m.month == _displayedMonth.month;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _displayedMonth = m;
                    final daysInMonth = DateTime(m.year, m.month + 1, 0).day;
                    final clampedDay = _selectedDate.day.clamp(1, daysInMonth);
                    _selectedDate = DateTime(m.year, m.month, clampedDay);
                  });
                  Navigator.pop(context);
                },
                child: Container(
                  margin: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFFF7E98)
                        : const Color(0xFFFFF0E6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    DateFormat('MMM').format(m),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _babyGrowthAsset(int week) {
    if (week >= 1 && week <= 6) {
      return 'assets/images/week$week.svg';
    } else if (week < 1) {
      return 'assets/images/week1.svg';
    }
    int month = ((week - 7) ~/ 4) + 1;
    if (month < 1) month = 1;
    if (month > 10) month = 10;
    return 'assets/images/$month.svg';
  }

  ({String label, double scale, IconData icon}) _fallbackStage(int week) {
    if (week <= 8) return (label: 'Embryo', scale: 0.35, icon: Icons.circle);
    if (week <= 13)
      return (label: 'Early Fetus', scale: 0.5, icon: Icons.child_care);
    if (week <= 20)
      return (label: 'Growing Fetus', scale: 0.65, icon: Icons.child_care);
    if (week <= 27)
      return (label: 'Active Fetus', scale: 0.8, icon: Icons.child_care);
    if (week <= 36)
      return (label: 'Late Fetus', scale: 0.92, icon: Icons.child_care);
    return (label: 'Full Term Baby', scale: 1.0, icon: Icons.child_friendly);
  }

  Widget _buildBabyGrowthInfo(int week, int day, {int? displayWeek}) {
    final targetDisplayWeek = displayWeek ?? (week + 1).clamp(1, 40);
    final stage = _fallbackStage(targetDisplayWeek);
    final assetPath = _babyGrowthAsset(targetDisplayWeek);

    return Column(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, anim) =>
              ScaleTransition(scale: anim, child: child),
          child: Stack(
            key: ValueKey(week),
            alignment: Alignment.center,
            children: [
              const SizedBox(
                width: 240,
                height: 240,
                child: BabyGrowthBackground(),
              ),
              SizedBox(
                width: 140,
                height: 140,
                child: SvgPicture.asset(assetPath, fit: BoxFit.contain),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          "$week weeks, $day days",
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Color(0xFF5C2E0A),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          stage.label.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: Color(0xFFB05A2A),
          ),
        ),
        const SizedBox(height: 16),
        _buildDetailsButton(targetDisplayWeek, day),
      ],
    );
  }

  Widget _buildDetailsButton(int week, int day) {
    return GestureDetector(
      onTap: () {
        AnalyticsService.logEvent(
          eventType: 'view_pregnancy_week',
          targetName: 'Week $week',
        );
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WeekDetailScreen(week: week)),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: const Color(0xFFD4895A).withValues(alpha: 0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD4895A).withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          'Details',
          style: TextStyle(
            color: const Color(0xFFB05A2A),
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildInsightsRow(BuildContext context, int week) {
    final insightCards = [
      _InsightCardData(
        title: 'Log your\nsymptoms',
        imagePath: 'assets/images/pregnancy/symptoms.webp',
        bgColor: const Color(0xFFFFF0F3), // Very pale pink
        accentColor: const Color(0xFFD86475),

        isAction: true,
        onTap: () {
          AnalyticsService.logEvent(eventType: 'open_symptom_log');
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DailyHealthLogScreen()),
          );
        },
      ),
      _InsightCardData(
        title: 'Set\nappointment',
        imagePath: 'assets/images/pregnancy/appointment.webp',
        bgColor: const Color(0xFFF0F7FF), // Very pale blue
        accentColor: const Color(0xFF6A9BCF),
        isAction: false,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DoctorListScreen()),
        ),
      ),
      _InsightCardData(
        title: 'Your baby\nat $week weeks',
        imagePath: 'assets/images/pregnancy/yourbaby.webp',
        bgColor: const Color(0xFFFFF7ED), // Very pale orange
        accentColor: const Color(0xFFD69A55),
        isAction: false,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WeekDetailScreen(week: week, initialTab: 0),
          ),
        ),
      ),
      _InsightCardData(
        title: 'Your body\nat $week weeks',
        imagePath: 'assets/images/pregnancy/yourbody.webp',
        bgColor: const Color(0xFFFFF0F3), // Very pale pink
        accentColor: const Color(0xFFD86475),
        isAction: false,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WeekDetailScreen(week: week, initialTab: 1),
          ),
        ),
      ),
      _InsightCardData(
        title: 'Nutrition\nthis week',
        imagePath: 'assets/images/pregnancy/nutrition.webp',
        bgColor: const Color(0xFFF4F9F1), // Very pale green
        accentColor: const Color(0xFF75A977),
        isAction: false,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WeekDetailScreen(week: week, initialTab: 2),
          ),
        ),
      ),
      _InsightCardData(
        title: 'Symptoms\nto watch',
        imagePath: 'assets/images/pregnancy/symptoms.webp',
        bgColor: const Color(0xFFFFF0F3), // Very pale pink
        accentColor: const Color(0xFFD86475),
        isAction: false,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WeekDetailScreen(week: week, initialTab: 1),
          ),
        ),
      ),
      _InsightCardData(
        title: 'Baby\nmovements',
        imagePath: 'assets/images/pregnancy/babymovement.webp',
        bgColor: const Color(0xFFFFF7ED), // Very pale orange
        accentColor: const Color(0xFFD69A55),
        isAction: false,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WeekDetailScreen(week: week, initialTab: 0),
          ),
        ),
      ),
      _InsightCardData(
        title: 'Self care\nfor mom',
        imagePath: 'assets/images/pregnancy/selfcare.webp',
        bgColor: const Color(0xFFF8F0FA), // Very pale purple
        accentColor: const Color(0xFFA579B0),
        isAction: false,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WeekDetailScreen(week: week, initialTab: 2),
          ),
        ),
      ),
      _InsightCardData(
        title: 'Partner\ntips',
        imagePath: 'assets/images/pregnancy/partners.webp',
        bgColor: const Color(0xFFF0FAFB), // Very pale cyan
        accentColor: const Color(0xFF5AB6C3),
        isAction: false,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WeekDetailScreen(week: week, initialTab: 1),
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'My daily insights',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF5C2E0A),
                  ),
                ),
                TextSpan(
                  text: '  ·  Today',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFB07050),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 140, // Reduced height as requested
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: insightCards.length,
            itemBuilder: (context, i) => _InsightCard(data: insightCards[i]),
          ),
        ),
      ],
    );
  }
}

// ─── Insight Card Data Model ──────────────────────────────────────────────────

class _InsightCardData {
  final String title;
  final String imagePath;
  final Color bgColor;
  final Color accentColor;
  final bool isAction;
  final VoidCallback onTap;

  const _InsightCardData({
    required this.title,
    required this.imagePath,
    required this.bgColor,
    required this.accentColor,
    required this.isAction,
    required this.onTap,
  });
}

// ─── Insight Card Widget ──────────────────────────────────────────────────────

class _InsightCard extends StatelessWidget {
  final _InsightCardData data;
  const _InsightCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: data.onTap,
      child: Container(
        width: 110,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: data.bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: data.isAction
                ? const Color(0xFFE85DA0).withOpacity(0.25)
                : data.accentColor.withOpacity(0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: data.isAction ? _buildActionContent() : _buildInsightContent(),
      ),
    );
  }

  Widget _buildActionContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E1B2E),
              height: 1.25,
            ),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Image.asset(
                data.imagePath,
                width: 40,
                height: 40,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox(width: 40, height: 40),
              ),
              Container(
                width: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFE85DA0),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE85DA0).withOpacity(0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.add_rounded, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInsightContent() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Top image
          Container(
            height: 70,
            width: double.infinity,
            decoration: BoxDecoration(color: data.bgColor),
            child: Center(
              child: Image.asset(
                data.imagePath,
                width: 54,
                height: 54,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox(width: 54, height: 54),
              ),
            ),
          ),
          // Bottom label
          Expanded(
            child: Container(
              width: double.infinity,
              color: data.bgColor,
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
              child: Center(
                child: Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: data.accentColor,
                    height: 1.25,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurvedLinePainter extends CustomPainter {
  final Color color;
  const _CurvedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final path1 = Path();
    path1.moveTo(0, 0);
    path1.quadraticBezierTo(size.width / 2, -18, size.width, 0);
    canvas.drawPath(path1, paint);

    final path2 = Path();
    path2.moveTo(0, 12);
    path2.quadraticBezierTo(size.width / 2, -6, size.width, 12);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Floating Particles ───────────────────────────────────────────────────────

class _FloatingParticles extends StatefulWidget {
  const _FloatingParticles({Key? key}) : super(key: key);

  @override
  _FloatingParticlesState createState() => _FloatingParticlesState();
}

class _FloatingParticlesState extends State<_FloatingParticles>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(painter: _ParticlePainter(_controller.value));
      },
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final double progress;
  _ParticlePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    // Use a fixed random seed to keep particle starting positions consistent
    final random = math.Random(42);

    for (int i = 0; i < 40; i++) {
      // Starting positions (0 to 1)
      final startX = random.nextDouble();
      final startY = random.nextDouble();

      // Speed multipliers
      final speedY = 0.5 + random.nextDouble() * 0.5;

      // Calculate current position (particles float upwards)
      double currentY = startY - (progress * speedY);

      // Wrap around
      currentY = currentY % 1.0;
      if (currentY < 0) currentY += 1.0;

      // Small horizontal drift based on sine wave
      final drift = math.sin((progress * math.pi * 2) + i) * 0.05;
      double currentX = startX + drift;

      final radius = 1.0 + random.nextDouble() * 2.5; // 1 to 3.5 px radius

      canvas.drawCircle(
        Offset(currentX * size.width, currentY * size.height),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
