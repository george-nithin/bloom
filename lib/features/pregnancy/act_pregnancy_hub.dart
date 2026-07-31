import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../state/bloom_state.dart';
import 'widgets/baby_growth_background.dart';
import '../../models/pregnancy_models.dart';
import 'act_pregnancy_session_details.dart';
import '../cycle/act_daily_health_log.dart';
import '../doctors/act_doctor_list.dart';
import 'act_all_pregnancy_sessions.dart';
import 'act_week_detail.dart';
import '../../services/analytics_service.dart';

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
    AnalyticsService.logEvent(eventType: 'open_pregnancy_hub');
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
      // backgroundColor: const Color.fromARGB(255, 255, 253, 255),
      // extendBodyBehindAppBar: true,
      // appBar: AppBar(
      //   backgroundColor: Colors.transparent,
      //   elevation: 0,
      //   automaticallyImplyLeading: false,
      // ),
      body: SafeArea(
        child: Container(
          padding: EdgeInsets.all(8),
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
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildArcCalendar(isPregnant, week, day),
                if (isPregnant) ...[
                  const SizedBox(height: 12),
                  _buildBabyGrowthInfo(week, day),

                  const SizedBox(height: 16),
                  _buildActionCards(context),
                  const SizedBox(height: 28),
                  _buildKnowledgeBase(),
                  const SizedBox(height: 40),
                ],
              ],
            ),
          ),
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
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            "Toggle the switch above if you are expecting!",
            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  // =========================================================
  //  MODERN GRADIENT WEEK CALENDAR (with hub title + toggle)
  // =========================================================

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
            // Decorative curved lines
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: CustomPaint(
                size: const Size(double.infinity, 1),
                painter: _CurvedLinePainter(
                  color: Colors.white.withOpacity(0.15),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Row 1: Title + Toggle ──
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
                      // Toggle button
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
                            borderRadius: BorderRadius.circular(14),
                            color: isPregnant
                                ? Colors.white.withOpacity(0.35)
                                : Colors.white.withOpacity(0.20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.6),
                              width: 1.5,
                            ),
                          ),
                          child: Stack(
                            children: [
                              AnimatedAlign(
                                duration: const Duration(milliseconds: 250),
                                alignment: isPregnant
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.15),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // ── Row 2: Month selector (← Month Year →) + large day ──
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Month + Year tappable label
                      GestureDetector(
                        onTap: _showMonthPicker,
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
                              color: Colors.white.withOpacity(0.85),
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      // Big selected day number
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

                  // ── Row 3: Day labels ──
                  Row(
                    children: [
                      // left arrow placeholder for alignment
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
                                        : Colors.white.withOpacity(0.70),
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

                  // ── Row 4: ← Dates → ──
                  Row(
                    children: [
                      // Previous week arrow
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
                            color: Colors.white.withOpacity(0.20),
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      // Date numbers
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
                                            ).withOpacity(0.55),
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
                      // Next week arrow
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
                            color: Colors.white.withOpacity(0.20),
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

                  // ── Not pregnant placeholder inside card ──
                  if (!isPregnant) ...[
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        'Toggle the switch above to start tracking your pregnancy! 🌸',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.90),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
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

  // =========================================================
  //  WEEK-BASED BABY GROWTH IMAGE
  // =========================================================

  /// Maps a pregnancy week to an asset path.
  String _babyGrowthAsset(int week) {
    if (week >= 1 && week <= 6) {
      return 'assets/images/week$week.svg';
    } else if (week < 1) {
      return 'assets/images/week1.svg';
    }

    // Calculate month for weeks after 6.
    // Week 7-10 = Month 1, Week 11-14 = Month 2, etc. (4 weeks per month)
    int month = ((week - 7) ~/ 4) + 1;

    // Bound the month between 1 and 10
    if (month < 1) month = 1;
    if (month > 10) month = 10;

    return 'assets/images/$month.svg';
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

  Map<String, String> _getWeekProgressData(int week) {
    if (week <= 4) {
      return {
        "size": "Poppy seed 🔴",
        "length": "0.1 cm",
        "weight": "< 1 g",
        "baby":
            "The blastocyst is settling into its new home inside the uterus, dividing rapidly into cells that will form the embryo and placenta.",
        "mom":
            "You might feel early symptoms like mild fatigue, tingling breasts, or slight bloating. Your body is starting to produce pregnancy hormones.",
      };
    }
    if (week <= 8) {
      return {
        "size": "Raspberry 🍇",
        "length": "1.6 cm",
        "weight": "1 g",
        "baby":
            "Baby's heart is beating twice as fast as yours! Tiny hands and feet are developing webbed fingers and toes, and the neural tube is fully formed.",
        "mom":
            "Morning sickness and food cravings might start kicking in. Your blood volume is beginning to increase to support baby's growth.",
      };
    }
    if (week <= 12) {
      return {
        "size": "Plum 🍑",
        "length": "5.4 cm",
        "weight": "14 g",
        "baby":
            "Baby can now open and close their fists and curl their toes! Brain structure is fully formed, and vocal cords are starting to develop.",
        "mom":
            "Your uterus is now the size of a grapefruit. You may notice your skin glowing (or breaking out) due to increased blood flow and hormones.",
      };
    }
    if (week <= 16) {
      return {
        "size": "Avocado 🥑",
        "length": "11.6 cm",
        "weight": "100 g",
        "baby":
            "Baby's eyes and ears are moving into their final positions. Their skeleton is beginning to harden from cartilage to bone, and they are practicing sucking motions.",
        "mom":
            "Welcome to the second trimester! You might feel a surge of energy. Your belly is starting to show, and you might feel tiny flutters (quickening).",
      };
    }
    if (week <= 20) {
      return {
        "size": "Banana 🍌",
        "length": "25.6 cm",
        "weight": "300 g",
        "baby":
            "Baby's skin is covered with a protective waxy coating called vernix caseosa. Their hearing is developing rapidly, and they can hear your heartbeat!",
        "mom":
            "You are halfway there! You may experience minor backaches as your center of gravity shifts. It's a great time for an anatomy scan.",
      };
    }
    if (week <= 24) {
      return {
        "size": "Cantaloupe 🍈",
        "length": "30.0 cm",
        "weight": "600 g",
        "baby":
            "Baby's lungs are developing surfactant, which will help them breathe after birth. Their taste buds are active, and they start to show distinct sleep cycles.",
        "mom":
            "You might feel baby's hiccups as rhythmic thumps. Keep hydrated as you might experience swelling in your ankles and feet.",
      };
    }
    if (week <= 28) {
      return {
        "size": "Eggplant 🍆",
        "length": "37.6 cm",
        "weight": "1000 g",
        "baby":
            "Baby can now open their eyes and blink! Their brain is active with sleep patterns, and they are packing on healthy fat under their skin.",
        "mom":
            "Entering the third trimester! You might feel more breathless as your uterus pushes against your diaphragm. Try to rest with your feet elevated.",
      };
    }
    if (week <= 32) {
      return {
        "size": "Pineapple 🍍",
        "length": "42.4 cm",
        "weight": "1700 g",
        "baby":
            "Baby is practicing breathing movements, swallowing amniotic fluid, and kicking vigorously. They are shedding their fine body hair (lanugo).",
        "mom":
            "Heartburn and Braxton Hicks contractions might become more common. Your body is preparing for labor by releasing the hormone relaxin.",
      };
    }
    if (week <= 36) {
      return {
        "size": "Honeydew Melon 🍈",
        "length": "47.4 cm",
        "weight": "2600 g",
        "baby":
            "Baby is getting plump and taking up most of the space inside the womb. They are likely turning head-down in preparation for birth.",
        "mom":
            "The baby might 'drop' lower into your pelvis, making it easier to breathe but increasing pressure on your bladder. You'll need frequent restroom visits.",
      };
    }
    return {
      "size": "Pumpkin 🎃",
      "length": "51.2 cm",
      "weight": "3400 g",
      "baby":
          "Baby is fully developed and ready to meet the world! Their lungs and brain are continuing to mature until delivery day.",
      "mom":
          "You are at full term! Rest as much as possible, keep your hospital bag packed, and watch for signs of labor like contractions or water breaking.",
    };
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

  Widget _buildBabyBodyChanges(int week) {
    final data = _getWeekProgressData(week);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFDE8E8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF7E98).withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(
                Icons.child_care_rounded,
                color: Color(0xFFFF7E98),
                size: 22,
              ),
              SizedBox(width: 8),
              Text(
                "Development & Body Changes",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D1B14),
                ),
              ),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFFDE8E8)),

          // Size, Weight, Length Metrics
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetricColumn("Fetal Size", data["size"]!),
              _buildMetricColumn("Est. Length", data["length"]!),
              _buildMetricColumn("Est. Weight", data["weight"]!),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFFDE8E8)),

          // Fetal Changes
          const Text(
            "BABY'S DEVELOPMENT",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: Color(0xFFFF7E98),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data["baby"]!,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0xFF2D1B14),
            ),
          ),
          const SizedBox(height: 16),

          // Mom Changes
          const Text(
            "MATERNAL BODY CHANGES",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: Color(0xFFFF7E98),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data["mom"]!,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0xFF2D1B14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricColumn(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFFA89B94)),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D1B14),
          ),
        ),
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
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "Stage: ${stage.label}",
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
              const SizedBox(height: 16),
              Text(
                "Hook this sheet up to your real fetal-development content "
                "(size comparisons, milestones, tips) keyed by week.",
                style: TextStyle(color: Colors.grey[600]),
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
                  child: Text("Close", style: TextStyle(color: Colors.white)),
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
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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
                      style: TextStyle(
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
                  style: TextStyle(color: Colors.grey),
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
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          session.category ?? 'General',
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          AnalyticsService.logEvent(
            eventType: 'view_pregnancy_session',
            targetId: session.id,
            targetName: session.title,
          );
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
                      child: Text(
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

class FlowerClipper extends CustomClipper<Path> {
  final int petals;
  FlowerClipper({this.petals = 8});

  @override
  Path getClip(Size size) {
    final path = Path();
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double maxRadius = size.width / 2;

    for (int i = 0; i <= 360; i++) {
      double angle = i * math.pi / 180;
      double r = maxRadius * (0.82 + 0.18 * math.cos(petals * angle));
      double x = cx + r * math.cos(angle);
      double y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class FlowerBorderPainter extends CustomPainter {
  final int petals;
  final Color color;
  final double strokeWidth;
  FlowerBorderPainter({
    this.petals = 8,
    required this.color,
    this.strokeWidth = 4.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double maxRadius = size.width / 2;

    final path = Path();
    for (int i = 0; i <= 360; i++) {
      double angle = i * math.pi / 180;
      double r = maxRadius * (0.82 + 0.18 * math.cos(petals * angle));
      double x = cx + r * math.cos(angle);
      double y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Draws two subtle curved lines used as decoration in the gradient calendar card.
class _CurvedLinePainter extends CustomPainter {
  final Color color;
  const _CurvedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // First arc
    final path1 = Path();
    path1.moveTo(0, 0);
    path1.quadraticBezierTo(size.width / 2, -18, size.width, 0);
    canvas.drawPath(path1, paint);

    // Second arc slightly offset
    final path2 = Path();
    path2.moveTo(0, 12);
    path2.quadraticBezierTo(size.width / 2, -6, size.width, 12);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
