import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../state/bloom_state.dart';
import '../../utils/fertility_utils.dart';
import '../../intelligence/health_intelligence_service.dart';
import '../../intelligence/models/health_data_snapshot.dart';

class FertilityChancesScreen extends StatefulWidget {
  final BloomState state;
  const FertilityChancesScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<FertilityChancesScreen> createState() => _FertilityChancesScreenState();
}

class _FertilityChancesScreenState extends State<FertilityChancesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _gaugeController;
  late Animation<double> _gaugeAnim;
  DateTime _currentMonth = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  late PageController _weekPageController;

  // Week strip: 7 days centered on today
  List<DateTime> _weekDays = [];

  @override
  void initState() {
    super.initState();
    _gaugeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _gaugeAnim = CurvedAnimation(parent: _gaugeController, curve: Curves.easeOutCubic);
    _gaugeController.forward();
    _weekPageController = PageController(viewportFraction: 1.0);
    _buildWeekDays(_selectedDay);
  }

  @override
  void dispose() {
    _gaugeController.dispose();
    _weekPageController.dispose();
    super.dispose();
  }

  void _buildWeekDays(DateTime center) {
    final start = center.subtract(const Duration(days: 3));
    _weekDays = List.generate(7, (i) => start.add(Duration(days: i)));
  }

  // ── Fertility data for a date ──────────────────────────────────────────────

  _FertilityData _getData(DateTime date) {
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final log = widget.state.getDailyLog(dateStr);

    bool inCycle = false;
    for (var c in widget.state.cycles) {
      if (c.startDate.isEmpty) continue;
      final s = DateTime.tryParse(c.startDate);
      if (s == null) continue;
      final sN = DateTime(s.year, s.month, s.day);
      final DateTime eN;
      if (c.endDate != null && c.endDate!.isNotEmpty) {
        final e = DateTime.tryParse(c.endDate!);
        eN = e != null ? DateTime(e.year, e.month, e.day) : sN.add(Duration(days: widget.state.pLen > 0 ? widget.state.pLen - 1 : 4));
      } else {
        eN = sN.add(Duration(days: widget.state.pLen > 0 ? widget.state.pLen - 1 : 4));
      }
      final dN = DateTime(date.year, date.month, date.day);
      if (!dN.isBefore(sN) && !dN.isAfter(eN)) { inCycle = true; break; }
    }

    FertilityPrediction? pred;
    try {
      pred = FertilityUtils.predictForDate(
        date: date,
        state: widget.state,
      );
    } catch (_) {}

    return _FertilityData.fromPrediction(pred);
  }

  @override
  Widget build(BuildContext context) {
    final selectedData = _getData(_selectedDay);
    final nextOvu = widget.state.getNextOvulationDate();
    final today = DateTime.now();
    final daysToOvu = nextOvu != null ? nextOvu.difference(today).inDays : null;

    return Scaffold(
      backgroundColor: const Color(0xFFFBF5FF),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Gradient SliverAppBar ──
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: const Color(0xFFB07FD4),
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 16),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeroHeader(selectedData, daysToOvu),
            ),
            title: Text(
              'Fertility Insights',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18),
            ),
            centerTitle: true,
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // ── AI Daily Insights ──
                  _buildDailyInsights(),

                  // ── Week strip ──
                  _buildWeekStrip(),
                  const SizedBox(height: 24),

                  // ── Selected day detail card ──
                  _buildDayDetailCard(selectedData),
                  const SizedBox(height: 24),

                  // ── Month header ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('MMMM yyyy').format(_currentMonth),
                        style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14)),
                      ),
                      Row(
                        children: [
                          _navBtn(Icons.chevron_left, () => setState(() {
                            _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
                          })),
                          const SizedBox(width: 6),
                          _navBtn(Icons.chevron_right, () => setState(() {
                            _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
                          })),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── Legend ──
                  _buildLegend(),
                  const SizedBox(height: 12),

                  // ── Month calendar grid ──
                  _buildMonthGrid(),
                  const SizedBox(height: 24),

                  // ── Tips ──
                  _buildTipsSection(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Hero Header with gauge ─────────────────────────────────────────────────

  Widget _buildHeroHeader(_FertilityData data, int? daysToOvu) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7B4FA6), Color(0xFFFC5C82)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Gauge
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _gaugeAnim,
                      builder: (_, __) => CustomPaint(
                        size: const Size(160, 100),
                        painter: _ArcGaugePainter(
                          progress: _gaugeAnim.value * data.gaugeValue,
                          color: data.gaugeColor,
                        ),
                        child: SizedBox(
                          width: 160,
                          height: 100,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${(data.gaugeValue * 100).toInt()}%',
                                style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              Text(
                                'fertility score',
                                style: GoogleFonts.inter(fontSize: 11, color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Right stats column
              Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _heroPill('Today', data.label, data.labelColor),
                    const SizedBox(height: 10),
                    _heroPill(
                      '🥚 Ovulation',
                      daysToOvu == null
                          ? '—'
                          : daysToOvu == 0
                              ? 'Today!'
                              : daysToOvu > 0
                                  ? 'in $daysToOvu d'
                                  : '${-daysToOvu}d ago',
                      Colors.white,
                    ),
                    const SizedBox(height: 10),
                    _heroPill(
                      'Cycle day',
                      _getTodayCycleDay(),
                      Colors.white,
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

  Widget _heroPill(String label, String value, Color valueColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 10, color: Colors.white60)),
          const SizedBox(height: 2),
          Text(value, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: valueColor)),
        ],
      ),
    );
  }

  String _getTodayCycleDay() {
    final data = _getData(DateTime.now());
    if (data.cycleDay == null || data.cycleDay! <= 0) return '—';
    return 'Day ${data.cycleDay}';
  }

  // ── AI Daily Insights ──────────────────────────────────────────────────────

  Widget _buildDailyInsights() {
    final snapshot = HealthDataSnapshot.fromBloomState(widget.state);
    final intelligence = HealthIntelligenceService.fromSnapshot(snapshot);

    // Calculate cycle phase for the selected day
    String phase = 'follicular';
    if (widget.state.cycles.isNotEmpty) {
      final cyLen = widget.state.cyLen > 0 ? widget.state.cyLen : 28;
      final pLen = widget.state.pLen > 0 ? widget.state.pLen : 5;
      final sorted = [...widget.state.cycles]
        ..sort((a, b) => b.startDate.compareTo(a.startDate));
      final lastStart = DateTime.tryParse(sorted.first.startDate);
      if (lastStart != null) {
        final day = _selectedDay.difference(lastStart).inDays + 1;
        if (day <= pLen) phase = 'menstrual';
        else if (day <= 13) phase = 'follicular';
        else if (day <= 16) phase = 'ovulation';
        else if (day <= cyLen) phase = 'luteal';
      }
    }

    final insights = intelligence.insights(phase);
    final recs = intelligence.recommendations(phase);
    final stability = intelligence.stability.score;

    if (insights.isEmpty && recs.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8D5FF), width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFB07FD4).withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('✨', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 8),
                Text(
                  'Daily Intelligence',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E1B2E),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8A55C8).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${stability.toStringAsFixed(0)}% confident',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF8A55C8),
                    ),
                  ),
                ),
              ],
            ),
            if (insights.isNotEmpty) ...[
              const SizedBox(height: 12),
              ...insights.take(2).map((insight) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(insight.icon, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        insight.text,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF374151),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
            ],
            if (recs.isNotEmpty) ...[
              const SizedBox(height: 6),
              ...recs.take(2).map((rec) => Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBF5FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Text(rec.icon, style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        rec.text,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF374151),
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }

  // ── Week strip ─────────────────────────────────────────────────────────────

  Widget _buildWeekStrip() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('This Week', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: _weekDays.map((day) {
              final data = _getData(day);
              final isSelected = day.year == _selectedDay.year &&
                  day.month == _selectedDay.month &&
                  day.day == _selectedDay.day;
              final isToday = day.year == DateTime.now().year &&
                  day.month == DateTime.now().month &&
                  day.day == DateTime.now().day;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDay = day;
                      _gaugeController.reset();
                      _gaugeController.forward();
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? data.bgColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          DateFormat('EEE').format(day).substring(0, 2),
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white70 : const Color(0xFFA89B94),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${day.day}',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : (isToday ? const Color(0xFFFC5C82) : const Color(0xFF2D1B14)),
                          ),
                        ),
                        const SizedBox(height: 5),
                        // Fertility dot
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white.withValues(alpha: 0.6) : data.dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        // Week navigation arrows
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => setState(() {
                final newCenter = _weekDays[3].subtract(const Duration(days: 7));
                _buildWeekDays(newCenter);
              }),
              child: const Icon(Icons.chevron_left, color: Color(0xFFA89B94), size: 20),
            ),
            const SizedBox(width: 6),
            Text(
              '${DateFormat('MMM d').format(_weekDays.first)} – ${DateFormat('MMM d').format(_weekDays.last)}',
              style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFA89B94)),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => setState(() {
                final newCenter = _weekDays[3].add(const Duration(days: 7));
                _buildWeekDays(newCenter);
              }),
              child: const Icon(Icons.chevron_right, color: Color(0xFFA89B94), size: 20),
            ),
          ],
        ),
      ],
    );
  }

  // ── Selected Day Detail Card ───────────────────────────────────────────────

  Widget _buildDayDetailCard(_FertilityData data) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [data.bgColor.withValues(alpha: 0.85), data.bgColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: data.bgColor.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          // Big emoji
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(child: Text(data.emoji, style: const TextStyle(fontSize: 26))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, MMM d').format(_selectedDay),
                  style: GoogleFonts.inter(fontSize: 11, color: Colors.white70),
                ),
                Text(
                  data.label,
                  style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  data.description,
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withValues(alpha: 0.85), height: 1.4),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Chance badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(data.chanceEmoji, style: const TextStyle(fontSize: 16)),
                Text(
                  data.chance,
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Legend ─────────────────────────────────────────────────────────────────

  Widget _buildLegend() {
    final items = [
      ('Peak', const Color(0xFFFC5C82)),
      ('High', const Color(0xFFFFB3CD)),
      ('Medium', const Color(0xFFFFE082)),
      ('Period', const Color(0xFFCE93D8)),
      ('Low', const Color(0xFFE0E0E0)),
    ];
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: items.map((item) => Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: item.$2.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: item.$2.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Container(width: 7, height: 7, decoration: BoxDecoration(color: item.$2, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(item.$1, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF2D1B14))),
            ],
          ),
        )).toList(),
      ),
    );
  }

  // ── Month Grid ─────────────────────────────────────────────────────────────

  Widget _buildMonthGrid() {
    final daysInMonth = DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month);
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final firstOffset = firstDay.weekday % 7;
    final today = DateTime.now();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 14, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          // Weekday headers
          Row(
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((d) => Expanded(
              child: Center(child: Text(d, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFFA89B94)))),
            )).toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: daysInMonth + firstOffset,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 2,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (_, index) {
              if (index < firstOffset) return const SizedBox.shrink();
              final day = index - firstOffset + 1;
              final date = DateTime(_currentMonth.year, _currentMonth.month, day);
              final data = _getData(date);
              final isToday = date.year == today.year && date.month == today.month && date.day == today.day;
              final isSelected = date.year == _selectedDay.year && date.month == _selectedDay.month && date.day == _selectedDay.day;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDay = date;
                    _buildWeekDays(date);
                    _gaugeController.reset();
                    _gaugeController.forward();
                  });
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? data.bgColor
                            : data.bgColor.withValues(alpha: data.bgColor == const Color(0xFFE0E0E0) ? 0 : 0.55),
                        shape: BoxShape.circle,
                        border: isToday ? Border.all(color: const Color(0xFF2D1B14), width: 2) : null,
                      ),
                      child: Center(
                        child: Text(
                          '$day',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: (isSelected || isToday) ? FontWeight.bold : FontWeight.normal,
                            color: isSelected
                                ? Colors.white
                                : (data.bgColor == const Color(0xFFE0E0E0) || data.bgColor == Colors.transparent)
                                    ? const Color(0xFF2D1B14)
                                    : data.textColor,
                          ),
                        ),
                      ),
                    ),
                    if (data.miniIcon.isNotEmpty)
                      Text(data.miniIcon, style: const TextStyle(fontSize: 8)),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _navBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6)],
        ),
        child: Icon(icon, size: 18, color: const Color(0xFFA89B94)),
      ),
    );
  }

  // ── Tips section ───────────────────────────────────────────────────────────

  Widget _buildTipsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Understanding Your Fertility',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
        const SizedBox(height: 12),
        _tipCard(
          color: const Color(0xFFFC5C82),
          emoji: '🥚',
          title: 'Peak — Ovulation Day',
          body: 'Your egg is released. This is your highest chance of conception. Ideally try today!',
        ),
        const SizedBox(height: 10),
        _tipCard(
          color: const Color(0xFFB07FD4),
          emoji: '💗',
          title: 'High — Fertile Window',
          body: 'The 5 days before ovulation. Sperm can survive 3–5 days, so timing now counts.',
        ),
        const SizedBox(height: 10),
        _tipCard(
          color: const Color(0xFFFFB300),
          emoji: '🌙',
          title: 'Medium — Pre-fertile',
          body: 'Slightly outside the core fertile window. Pregnancy is still possible.',
        ),
        const SizedBox(height: 10),
        _tipCard(
          color: const Color(0xFF9E9E9E),
          emoji: '📊',
          title: 'Low — Outside Window',
          body: 'Lowest chance of conception, but cycles vary. Keep logging for better accuracy.',
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3E0),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFFCC80)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('⚕️', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'These predictions are based on your logged cycles and average lengths. For personalised advice, always consult your healthcare provider.',
                  style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF8B6914), height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tipCard({required Color color, required String emoji, required String title, required String body}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Text(emoji, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
                const SizedBox(height: 3),
                Text(body, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFA89B94), height: 1.4)),
              ],
            ),
          ),
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
          ),
        ],
      ),
    );
  }
}

// ── Fertility Data Model ───────────────────────────────────────────────────────

class _FertilityData {
  final String label;
  final String description;
  final String chance;
  final String chanceEmoji;
  final String emoji;
  final String miniIcon;
  final Color bgColor;
  final Color dotColor;
  final Color textColor;
  final Color gaugeColor;
  final Color labelColor;
  final double gaugeValue;
  final int? cycleDay;

  const _FertilityData({
    required this.label,
    required this.description,
    required this.chance,
    required this.chanceEmoji,
    required this.emoji,
    required this.miniIcon,
    required this.bgColor,
    required this.dotColor,
    required this.textColor,
    required this.gaugeColor,
    required this.labelColor,
    required this.gaugeValue,
    this.cycleDay,
  });

  factory _FertilityData.fromPrediction(FertilityPrediction? pred) {
    if (pred == null) {
      return const _FertilityData(
        label: 'Unknown',
        description: 'Log more cycle data for accurate predictions.',
        chance: 'Unknown',
        chanceEmoji: '❓',
        emoji: '📊',
        miniIcon: '',
        bgColor: Color(0xFFE0E0E0),
        dotColor: Color(0xFFBDBDBD),
        textColor: Color(0xFF616161),
        gaugeColor: Color(0xFFBDBDBD),
        labelColor: Colors.white,
        gaugeValue: 0.05,
      );
    }

    final double dynamicGaugeValue = (pred.aiScore / 100.0).clamp(0.05, 1.0);

    switch (pred.status) {
      case FertilityStatus.ovulation:
        return _FertilityData(
          label: 'Peak Fertility',
          description: 'Ovulation day! This is your highest chance of conception.',
          chance: 'Very High',
          chanceEmoji: '🔥',
          emoji: '🥚',
          miniIcon: '🥚',
          bgColor: const Color(0xFFFC5C82),
          dotColor: const Color(0xFFFC5C82),
          textColor: Colors.white,
          gaugeColor: const Color(0xFFFC5C82),
          labelColor: Colors.white,
          gaugeValue: dynamicGaugeValue,
          cycleDay: pred.cycleDay,
        );
      case FertilityStatus.high:
        return _FertilityData(
          label: 'High Fertility',
          description: 'Inside your fertile window. Great time for conception.',
          chance: 'High',
          chanceEmoji: '💗',
          emoji: '💗',
          miniIcon: '💗',
          bgColor: const Color(0xFFFFB3CD),
          dotColor: const Color(0xFFFC5C82),
          textColor: const Color(0xFFD03060),
          gaugeColor: const Color(0xFFFC7FAB),
          labelColor: Colors.white,
          gaugeValue: dynamicGaugeValue,
          cycleDay: pred.cycleDay,
        );
      case FertilityStatus.medium:
        return _FertilityData(
          label: 'Medium Fertility',
          description: 'Pre-fertile phase. Sperm can survive until your fertile window.',
          chance: 'Medium',
          chanceEmoji: '🌙',
          emoji: '🌙',
          miniIcon: '·',
          bgColor: const Color(0xFFFFE082),
          dotColor: const Color(0xFFFFB300),
          textColor: const Color(0xFF8B6914),
          gaugeColor: const Color(0xFFFFB300),
          labelColor: const Color(0xFF8B6914),
          gaugeValue: dynamicGaugeValue,
          cycleDay: pred.cycleDay,
        );
      case FertilityStatus.loggedPeriod:
        return _FertilityData(
          label: 'Period Day',
          description: 'Your logged period. Very low chance of conception.',
          chance: 'Very Low',
          chanceEmoji: '🩸',
          emoji: '🩸',
          miniIcon: '🩸',
          bgColor: const Color(0xFFCE93D8),
          dotColor: const Color(0xFFAB47BC),
          textColor: Colors.white,
          gaugeColor: const Color(0xFFAB47BC),
          labelColor: Colors.white,
          gaugeValue: dynamicGaugeValue,
          cycleDay: pred.cycleDay,
        );
      case FertilityStatus.predictedPeriod:
        return _FertilityData(
          label: 'Expected Period',
          description: 'Period is expected around this time. Very low fertility.',
          chance: 'Very Low',
          chanceEmoji: '🩸',
          emoji: '📅',
          miniIcon: '·',
          bgColor: const Color(0xFFE1BEE7),
          dotColor: const Color(0xFFAB47BC),
          textColor: const Color(0xFF7B1FA2),
          gaugeColor: const Color(0xFFCE93D8),
          labelColor: const Color(0xFF7B1FA2),
          gaugeValue: dynamicGaugeValue,
          cycleDay: pred.cycleDay,
        );
      default:
        return _FertilityData(
          label: 'Low Fertility',
          description: 'Outside your fertile window. Low chance of conception.',
          chance: 'Low',
          chanceEmoji: '📊',
          emoji: '🌿',
          miniIcon: '',
          bgColor: const Color(0xFFE0E0E0),
          dotColor: const Color(0xFFBDBDBD),
          textColor: const Color(0xFF616161),
          gaugeColor: const Color(0xFFBDBDBD),
          labelColor: const Color(0xFF424242),
          gaugeValue: dynamicGaugeValue,
          cycleDay: pred.cycleDay,
        );
    }
  }
}

// ── Arc Gauge Painter ─────────────────────────────────────────────────────────

class _ArcGaugePainter extends CustomPainter {
  final double progress; // 0.0 – 1.0
  final Color color;

  _ArcGaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.9;
    final radius = size.width * 0.46;

    const startAngle = math.pi;
    const sweepAngle = math.pi;

    // Track
    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // Progress
    final progPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      startAngle,
      sweepAngle * progress,
      false,
      progPaint,
    );

    // Thumb dot
    final thumbAngle = startAngle + sweepAngle * progress;
    final thumbX = cx + radius * math.cos(thumbAngle);
    final thumbY = cy + radius * math.sin(thumbAngle);
    final thumbPaint = Paint()..color = color;
    canvas.drawCircle(Offset(thumbX, thumbY), 8, thumbPaint);
    final thumbInner = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(thumbX, thumbY), 4, thumbInner);
  }

  @override
  bool shouldRepaint(_ArcGaugePainter old) =>
      old.progress != progress || old.color != color;
}
