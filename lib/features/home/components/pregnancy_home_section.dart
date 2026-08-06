
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../state/bloom_state.dart';
import '../../pregnancy/widgets/baby_growth_background.dart';
import '../../pregnancy/act_week_detail.dart';
import '../../cycle/act_daily_health_log.dart';
import '../../doctors/act_doctor_list.dart';
import '../../../services/analytics_service.dart';

class PregnancyHomeSection extends StatefulWidget {
  final BloomState state;
  const PregnancyHomeSection({Key? key, required this.state}) : super(key: key);

  @override
  State<PregnancyHomeSection> createState() => _PregnancyHomeSectionState();
}

class _PregnancyHomeSectionState extends State<PregnancyHomeSection> {
  DateTime _selectedDate = DateTime.now();
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.state.fetchPregnancyDataFromSupabase();
    });
  }

  int _calculatePregnancyWeek() {
    if (widget.state.pregnancyStartDate == null) return 0;
    final diff = _selectedDate
        .difference(widget.state.pregnancyStartDate!)
        .inDays;
    return diff >= 0 ? (diff ~/ 7) : 0;
  }

  int _calculatePregnancyDay() {
    if (widget.state.pregnancyStartDate == null) return 0;
    final diff = _selectedDate
        .difference(widget.state.pregnancyStartDate!)
        .inDays;
    return diff >= 0 ? (diff % 7) : 0;
  }

  @override
  Widget build(BuildContext context) {
    bool isPregnant = widget.state.isPregnant;
    if (!isPregnant) return const SizedBox.shrink();
    
    int week = _calculatePregnancyWeek();
    int day = _calculatePregnancyDay();

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFFFC0CC),
            Color(0xFFE8B8FF),
            Color(0xFFFFF0F5),
            Color(0xFFFFFFFF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          _buildArcCalendar(isPregnant, week, day),
          const SizedBox(height: 12),
          _buildBabyGrowthInfo(week, day),
          const SizedBox(height: 16),
          _buildActionCards(context),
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
          colors: [Color(0xFFE8A0BF), Color(0xFFC77DBA), Color(0xFF9B59B6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB56EB5).withOpacity(0.45),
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
                          if (confirm != true) return;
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
                              await widget.state.updatePregnancyState(
                                true,
                                pickedDate,
                              );
                              setState(() {
                                _selectedDate = DateTime.now();
                                _displayedMonth = DateTime(
                                  _selectedDate.year,
                                  _selectedDate.month,
                                );
                              });
                            }
                          } else {
                            await widget.state.updatePregnancyState(
                              false,
                              null,
                            );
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
                                      color: Colors.black.withValues(alpha: 0.1),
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
                                        color: Colors.black.withValues(alpha: 0.15),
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
                      GestureDetector(
                        onTap: () => _showMonthPicker(),
                        child: Row(
                          children: [
                            Text(
                              DateFormat('MMMM yyyy').format(_displayedMonth),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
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
                      const Spacer(),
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

  Widget _buildBabyGrowthInfo(int week, int day) {
    final stage = _fallbackStage(week);
    final assetPath = _babyGrowthAsset(week);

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
            color: Color(0xFF2D1B14),
          ),
        ),
        Text(
          stage.label.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: Color(0xFFFF7E98),
          ),
        ),
        const SizedBox(height: 16),
        _buildDetailsButton(week, day),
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
          MaterialPageRoute(
            builder: (_) => WeekDetailScreen(state: widget.state, week: week),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF7E98), Color(0xFFFF9950)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF7E98).withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            const Text(
              "View Baby Details",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCards(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _IllustratedActionCard(
              backgroundColor: const Color(0xFF3D7BF5),
              icon: Icons.psychology_alt,
              label: "Log symptoms",
              labelColor: const Color(0xFFE85DA0),
              onTap: () {
                AnalyticsService.logEvent(eventType: 'open_symptom_log');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        DailyHealthLogScreen(state: widget.state),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _AppointmentActionCard(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DoctorListScreen(state: widget.state),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _IllustratedActionCard extends StatelessWidget {
  final Color backgroundColor;
  final IconData icon;
  final String label;
  final Color labelColor;
  final VoidCallback onTap;

  const _IllustratedActionCard({
    required this.backgroundColor,
    required this.icon,
    required this.label,
    required this.labelColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Center(child: Icon(icon, color: Colors.white, size: 44)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: labelColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentActionCard extends StatelessWidget {
  final VoidCallback onTap;
  const _AppointmentActionCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFB8C6D8), Color(0xFFE8ECF1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(
              child: Icon(Icons.local_hospital, size: 46, color: Colors.white),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 22, 12, 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.0),
                    Colors.black.withValues(alpha: 0.55),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Doctors\nAppointment",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE85DA0), Color(0xFFFF9950)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        "Set appointment",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ],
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
