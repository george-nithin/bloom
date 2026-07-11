import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../state/bloom_state.dart';
import '../../models/pregnancy_models.dart';
import 'act_pregnancy_session_details.dart';
import '../cycle/act_daily_health_log.dart';
import '../doctors/act_doctor_list.dart';
import 'act_all_pregnancy_sessions.dart';
import 'act_week_detail.dart';

class PregnancyHubScreen extends StatefulWidget {
  final BloomState state;
  const PregnancyHubScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<PregnancyHubScreen> createState() => _PregnancyHubScreenState();
}

class _PregnancyHubScreenState extends State<PregnancyHubScreen> {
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
    int week = _calculatePregnancyWeek();
    int day = _calculatePregnancyDay();

    return Scaffold(
      // backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          "Pregnancy Hub",
          style: GoogleFonts.outfit(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          Switch(
            value: isPregnant,
            activeColor: const Color(0xFFFF7E98),
            onChanged: (val) async {
              bool? confirm = await showDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Confirm Switch'),
                    content: Text(val 
                        ? 'Are you sure you want to switch to Pregnancy Tracker? This will pause your menstrual cycle tracking.'
                        : 'Are you sure you want to switch back to Menstrual Cycle Tracking? This will turn off the Pregnancy Tracker.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Yes, switch'),
                      ),
                    ],
                  );
                },
              );

              if (confirm != true) return;

              if (val) {
                final DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now().subtract(const Duration(days: 300)),
                  lastDate: DateTime.now(),
                  helpText: 'Select First Day of Last Period',
                );
                if (pickedDate != null) {
                  await widget.state.updatePregnancyState(true, pickedDate);
                  setState(() {
                    _selectedDate = DateTime.now();
                    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month);
                  });
                }
              } else {
                await widget.state.updatePregnancyState(false, null);
                setState(() {});
              }
            },
          ),
        ],
      ),
      body: !isPregnant
          ? _buildNotPregnantState()
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildArcCalendar(),
                  const SizedBox(height: 12),
                  _buildBabyGrowthInfo(week, day),
                  const SizedBox(height: 24),
                  _buildActionCards(context),
                  const SizedBox(height: 28),
                  _buildKnowledgeBase(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildNotPregnantState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.favorite_border, size: 80, color: Color(0xFFFF7E98)),
          const SizedBox(height: 16),
          Text(
            "Pregnancy Tracker is Off",
            style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            "Toggle the switch above if you are expecting!",
            style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  // =========================================================
  //  ARC / CIRCULAR-MOTION CALENDAR
  // =========================================================

  Widget _buildArcCalendar() {
    final daysInMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      0,
    ).day;
    final centerDay =
        _selectedDate.month == _displayedMonth.month &&
            _selectedDate.year == _displayedMonth.year
        ? _selectedDate.day
        : 1;

    final List<DateTime> days = [];
    for (int d = 1; d <= daysInMonth; d++) {
      days.add(DateTime(_displayedMonth.year, _displayedMonth.month, d));
    }

    return Column(
      children: [
        // Month selector header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Colors.black54),
                onPressed: () => _shiftMonth(-1),
              ),
              GestureDetector(
                onTap: _showMonthPicker,
                child: Row(
                  children: [
                    Text(
                      DateFormat('MMMM').format(_displayedMonth),
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.black54,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.black54),
                onPressed: () => _shiftMonth(1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Horizontally scrollable day strip
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: days.length,
            itemBuilder: (context, index) {
              final date = days[index];
              final isSelected =
                  date.year == _selectedDate.year &&
                  date.month == _selectedDate.month &&
                  date.day == _selectedDate.day;

              return GestureDetector(
                onTap: () => setState(() => _selectedDate = date),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isSelected ? 56 : 44,
                    height: isSelected ? 56 : 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? const Color(0xFFFF9950)
                          : Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(
                            isSelected ? 0.15 : 0.05,
                          ),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: isSelected
                          ? Text(
                              "${date.day}",
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('E').format(date).substring(0, 1),
                                  style: GoogleFonts.outfit(
                                    color: Colors.grey[400],
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "${date.day}",
                                  style: GoogleFonts.outfit(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _shiftMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
      );
      // keep selection sane within the new month
      final daysInMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + 1,
        0,
      ).day;
      final clampedDay = _selectedDate.day.clamp(1, daysInMonth);
      _selectedDate = DateTime(
        _displayedMonth.year,
        _displayedMonth.month,
        clampedDay,
      );
    });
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
                    style: GoogleFonts.outfit(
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

  // =========================================================
  //  WEEK-BASED BABY GROWTH IMAGE
  // =========================================================

  /// Maps a pregnancy week to an asset path. Drop matching images into
  /// assets/images/baby_growth/ (named week_1.png ... week_42.png, or the
  /// stage names below) and they'll be picked up automatically.
  String _babyGrowthAsset(int week) {
    final clamped = week.clamp(1, 42);
    return 'assets/images/baby_growth/week_$clamped.png';
  }

  /// Fallback stage label + visual scale used only if the asset above is missing,
  /// so the UI still communicates growth even without real photography.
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
          child: Container(
            key: ValueKey(week),
            height: 210,
            width: 210,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0xFFFFE1EA), Color(0xFFFFF0E6)],
              ),
            ),
            child: ClipOval(
              child: Image.asset(
                assetPath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Graceful fallback until real week-by-week art is added.
                  return Center(
                    child: Icon(
                      stage.icon,
                      size: 110 * stage.scale + 40,
                      color: const Color(0xFFFF7E98),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          "$week weeks, $day days",
          style: GoogleFonts.outfit(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          stage.label,
          style: GoogleFonts.outfit(fontSize: 14, color: Colors.grey[600]),
        ),
        const SizedBox(height: 12),
        _buildDetailsButton(week, day),
      ],
    );
  }

  Widget _buildDetailsButton(int week, int day) {
    return GestureDetector(
      onTap: () {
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
              color: const Color(0xFFFF7E98).withOpacity(0.35),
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
            Text(
              "View Baby Details",
              style: GoogleFonts.outfit(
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

  void _showBabyDetailsSheet(int week, int day) {
    final stage = _fallbackStage(week);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Week $week · Day $day",
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Stage: ${stage.label}",
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Hook this sheet up to your real fetal-development content "
                "(size comparisons, milestones, tips) keyed by week.",
                style: GoogleFonts.outfit(color: Colors.grey[600]),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7E98),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    "Close",
                    style: GoogleFonts.outfit(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // =========================================================
  //  ACTION CARDS (styled after the log-symptoms / appointment reference)
  // =========================================================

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

  Widget _buildKnowledgeBase() {
    final sessions = widget.state.pregnancySessions;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Pregnancy Knowledge",
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () => _showAllSessions(context, sessions),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  children: [
                    Text(
                      "View all",
                      style: GoogleFonts.outfit(
                        color: const Color(0xFFFF7E98),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: Color(0xFFFF7E98),
                      size: 18,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          sessions.isEmpty
              ? Text(
                  "No sessions available yet.",
                  style: GoogleFonts.outfit(color: Colors.grey),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sessions.length > 3 ? 3 : sessions.length,
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    return _buildSessionTile(session);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildSessionTile(PregnancySession session) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFB07FD4).withOpacity(0.2),
          child: const Icon(Icons.book, color: Color(0xFFB07FD4)),
        ),
        title: Text(
          session.title,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          session.category ?? 'General',
          style: GoogleFonts.outfit(color: Colors.grey[600], fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PregnancySessionDetailsScreen(
                state: widget.state,
                session: session,
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAllSessions(BuildContext context, List<PregnancySession> sessions) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AllPregnancySessionsScreen(state: widget.state),
      ),
    );
  }
}

/// Card styled after the "Log symptoms" reference: bold flat color block,
/// a large centered icon/illustration, and a colored label beneath it.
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
              color: Colors.black.withOpacity(0.05),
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
                style: GoogleFonts.outfit(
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

/// Card styled after the "Doctors Appointment" reference: a photo/gradient
/// backdrop with a title and a gradient pill button overlaid at the bottom.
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
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Backdrop: swap for Image.asset('assets/images/doctor_appointment.png')
          // once you have real photography; falls back to a soft gradient + icon.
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
                    Colors.black.withOpacity(0.0),
                    Colors.black.withOpacity(0.55),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Doctors\nAppointment",
                    style: GoogleFonts.outfit(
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
                      child: Text(
                        "Set appointment",
                        style: GoogleFonts.outfit(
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
