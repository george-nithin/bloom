import '../../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../../models/cycle.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../utils/fertility_utils.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'act_day_details.dart';
import 'act_log_history.dart';
import 'act_irregularity_analysis.dart';
import 'act_fertility_chances.dart';
import 'act_period_symptom_log.dart';
import 'act_period_history.dart';
import 'act_period_analytics.dart';
import '../../widgets/bloom_dialog.dart';
import 'dialogs/log_period_dialog.dart';
import 'dialogs/delete_period_dialog.dart';
import 'dialogs/confirmation_dialog.dart';
import 'calendar_widget.dart';
import 'cycle_repository.dart';
import '../../intelligence/health_intelligence_service.dart';
import 'package:provider/provider.dart';
class CycleTab extends StatefulWidget {
  const CycleTab({Key? key}) : super(key: key);

  @override
  State<CycleTab> createState() => _CycleTabState();
}

class _CycleTabState extends State<CycleTab> {
  DateTime _currentMonth = DateTime.now();
  bool _periodConfirmationDismissed = false;
  // Tracks whether the period prompt was dismissed today
  bool _periodPromptDismissedToday = false;
  String _todayKey = '';
  late final CycleRepository _cycleRepository;

  @override
  void initState() {
    super.initState();
    final bloomState = context.read<BloomState>();
    _cycleRepository = CycleRepository(bloomState);
    _todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadPromptDismissState();

    // Safety net: if user is signed in on a fresh install and calendar data hasn't
    // populated yet, trigger cloud restore so period & daily logs appear on Calendar.
    if (bloomState.currentUser != null &&
        bloomState.cycles.isEmpty &&
        bloomState.dailyLogs.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<BloomState>().fetchUserDataFromSupabase();
      });
    }
  }

  @override
  void dispose() {
    _cycleRepository.dispose();
    super.dispose();
  }

  Future<void> _loadPromptDismissState() async {
    final prefs = await SharedPreferences.getInstance();
    final dismissed = prefs.getString('period_prompt_dismissed_date');
    final confDismissed = prefs.getString('period_confirmation_dismissed_date');
    if (mounted) {
      setState(() {
        if (dismissed == _todayKey) _periodPromptDismissedToday = true;
        if (confDismissed == _todayKey) _periodConfirmationDismissed = true;
      });
    }
  }

  Future<void> _dismissPromptForToday() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('period_prompt_dismissed_date', _todayKey);
    if (mounted) setState(() => _periodPromptDismissedToday = true);
  }

  Future<void> _dismissPeriodConfirmation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('period_confirmation_dismissed_date', _todayKey);
    if (mounted) setState(() => _periodConfirmationDismissed = true);
  }

  // ─── Helpers ────────────────────────────────────────────────────────────

  bool get _isPregnancyMode => context.read<BloomState>().isPregnant;

  int? get _daysUntilPeriod {
    final next = context.read<BloomState>().getNextPredictedPeriodDate();
    if (next == null) return null;
    return next.difference(DateTime.now()).inDays;
  }

  bool get _shouldShowPeriodConfirmation {
    if (_periodConfirmationDismissed) return false;
    if (_isPregnancyMode) return false;
    final next = context.read<BloomState>().getNextPredictedPeriodDate();
    if (next == null) return false;
    final diff = next.difference(DateTime.now()).inDays;
    return diff >= 0 && diff <= 2;
  }

  /// Returns the active period cycle that contains today, or null.
  Cycle? get _activePeriodCycle {
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    for (final c in context.read<BloomState>().cycles) {
      if (c.startDate.isEmpty) continue;
      final start = DateTime.tryParse(c.startDate);
      if (start == null) continue;
      final startN = DateTime(start.year, start.month, start.day);
      final DateTime endN;
      if (c.endDate != null && c.endDate!.isNotEmpty) {
        final e = DateTime.tryParse(c.endDate!);
        endN = e != null
            ? DateTime(e.year, e.month, e.day)
            : startN.add(
                Duration(
                  days: context.read<BloomState>().pLen > 0 ? context.read<BloomState>().pLen - 1 : 4,
                ),
              );
      } else {
        endN = startN.add(
          Duration(days: context.read<BloomState>().pLen > 0 ? context.read<BloomState>().pLen - 1 : 4),
        );
      }
      if (!todayNorm.isBefore(startN) && !todayNorm.isAfter(endN)) {
        return c;
      }
    }
    return null;
  }

  /// Returns which day of the current period today is (1-indexed), or null.
  int? get _currentPeriodDay {
    final cycle = _activePeriodCycle;
    if (cycle == null) return null;
    final start = DateTime.parse(cycle.startDate);
    final today = DateTime.now();
    final startN = DateTime(start.year, start.month, start.day);
    final todayN = DateTime(today.year, today.month, today.day);
    return todayN.difference(startN).inDays + 1;
  }

  /// The rotating prompt shown during an active period.
  _PeriodPrompt? get _activePeriodPrompt {
    if (_isPregnancyMode) return null;
    if (_periodPromptDismissedToday) return null;
    final day = _currentPeriodDay;
    if (day == null) return null;
    // Rotate through 3 questions based on period day
    final prompts = [
      _PeriodPrompt(
        emoji: '😣',
        question: 'How is the pain today?',
        subtitle: 'Day $day of your period • Rate your cramps & discomfort',
        color: const Color(0xFFFF6B6B),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B6B), Color(0xFFFC5C82)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      _PeriodPrompt(
        emoji: '💧',
        question: 'How is the discharge?',
        subtitle: 'Day $day of your period • Track consistency & color',
        color: const Color(0xFFB07FD4),
        gradient: const LinearGradient(
          colors: [Color(0xFFB07FD4), Color(0xFF8A55C8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      _PeriodPrompt(
        emoji: '🩸',
        question: 'How is your flow today?',
        subtitle: 'Day $day of your period • Log your flow intensity',
        color: const Color(0xFFFC5C82),
        gradient: const LinearGradient(
          colors: [Color(0xFFFC5C82), Color(0xFFFF9A50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    ];
    // Rotate based on period day
    return prompts[(day - 1) % 3];
  }

  // ─── Delete Period Dialog ─────────────────────────────────────────────────

  void _showDeletePeriodDialog() {
    showDeletePeriodDialog(context, context.read<BloomState>(), () {
      _cycleRepository.refresh();
      if (mounted) setState(() {});
    });
  }

  // ─── Log Period Dialog ─────────────────────────────────────────────────────

  void _showLogPeriodDialog() {
    showLogPeriodDialog(context, context.read<BloomState>(), () {
      _cycleRepository.refresh();
      if (mounted) setState(() {});
    });
  }

  // ─── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.fromARGB(255, 254, 231, 231),
                Color(0xFFFBEFF6),
                Color(0xFFF5F1FB),
              ],
            ),
          ),

          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),

                // ── Header Title & Status Bar ──
                _buildTopHeader(),
                const SizedBox(height: 10),

                // ── Active period prompt (rotating snackbar-style question) ──
                if (!_isPregnancyMode && _activePeriodPrompt != null)
                  FadeInDown(
                    duration: const Duration(milliseconds: 480),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildPeriodPromptCard(_activePeriodPrompt!),
                    ),
                  ),



                // ── Upcoming period banner ──
                if (!_isPregnancyMode && _shouldShowPeriodConfirmation)
                  FadeInDown(
                    duration: const Duration(milliseconds: 600),
                    delay: const Duration(milliseconds: 100),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: PeriodConfirmationCard(
                        onDismiss: _dismissPeriodConfirmation,
                        onConfirm: _showLogPeriodDialog,
                      ),
                    ),
                  ),

                // ── Calendar Card ──
                FadeInUp(
                  duration: const Duration(milliseconds: 600),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: CalendarWidget(
                      repository: _cycleRepository,
                      onStateChanged: () {
                        _cycleRepository.refresh();
                        if (mounted) setState(() {});
                      },
                      isPregnancyMode: _isPregnancyMode,
                    ),
                  ),
                ),

                // ── Action Buttons Section ──
                FadeInUp(
                  duration: const Duration(milliseconds: 650),
                  child: _buildActionButtons(),
                ),
                const SizedBox(height: 16),

                // ── Upcoming period banner ──
                if (!_isPregnancyMode)
                  FadeInDown(
                    duration: const Duration(milliseconds: 550),
                    child: _buildUpcomingPeriodBanner(),
                  ),

                // ── Stats Section ──
                FadeInUp(
                  duration: const Duration(milliseconds: 750),
                  child: _buildCycleStats(),
                ),
                const SizedBox(height: 16),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Top Header Bar ────────────────────────────────────────────────────────

  Widget _buildTopHeader() {
    final periodDay = _currentPeriodDay;
    String badgeText = '';
    if (periodDay != null) {
      badgeText = 'Period Day $periodDay';
    } else {
      final cycles = context.watch<BloomState>().cycles;
      if (cycles.isNotEmpty) {
        final sorted = List.from(cycles)..sort((a, b) => b.startDate.compareTo(a.startDate));
        final lastStart = DateTime.tryParse(sorted.first.startDate);
        if (lastStart != null) {
          final diff = DateTime.now().difference(lastStart).inDays;
          badgeText = 'Cycle Day ${diff + 1}';
        }
      }
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (!_isPregnancyMode && badgeText.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF0F5), Color(0xFFFFE4EC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFFC0D3)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFC5C82).withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFC5C82),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  badgeText,
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFC5C82),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ─── Period Prompt Card (rotating snackbar-style) ─────────────────────────

  Widget _buildPeriodPromptCard(_PeriodPrompt prompt) {
    final activeCycle = _activePeriodCycle;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: prompt.gradient,
        boxShadow: [
          BoxShadow(
            color: prompt.color.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -25,
              top: -25,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            Positioned(
              right: 30,
              bottom: -35,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        prompt.emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prompt.question,
                          style: GoogleFonts.roboto(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          prompt.subtitle,
                          style: GoogleFonts.roboto(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () {
                            _dismissPromptForToday();
                            if (activeCycle != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PeriodSymptomLogScreen(
                                    date: DateTime.now(),
                                  ),
                                ),
                              ).then((_) => setState(() {}));
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.edit_note_rounded,
                                  size: 16,
                                  color: prompt.color,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Log Now',
                                  style: GoogleFonts.roboto(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: prompt.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _dismissPromptForToday,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: Colors.white,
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

  // ─── Upcoming Period Banner ───────────────────────────────────────────────

  Widget _buildUpcomingPeriodBanner() {
    final days = _daysUntilPeriod;
    if (days == null || days > 7 || days < 0) return const SizedBox.shrink();

    String message;
    if (days == 0)
      message = 'Your period may start today.';
    else if (days == 1)
      message = 'Your period is expected tomorrow.';
    else
      message = 'Your period is expected in $days days.';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFF0E5), Color(0xFFFFE4D0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFFFCBA0)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF7A00).withValues(alpha: 0.08),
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
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    shape: BoxShape.circle,
                  ),
                  child: const Text('🩸', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF8B4A1E),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Preparation tips:',
              style: GoogleFonts.roboto(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFB06020),
              ),
            ),
            const SizedBox(height: 4),
            ...[
              '🛍️ Stock up on period supplies',
              '💊 Have pain relief on hand',
              '🛁 Schedule some self-care time',
              '🥗 Eat iron-rich foods',
            ].map(
              (tip) => Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  children: [
                    const Icon(Icons.circle, size: 4, color: Color(0xFFB06020)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        tip,
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          color: const Color(0xFF8B4A1E),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Calendar Hero Card ──────────────────────────────────────────────────

  // ─── Quick Actions ─────────────────────────────────────────────────────────

  Widget _buildActionButtons() {
    if (_isPregnancyMode) return const SizedBox.shrink();

    final topActions = [
      _QuickAction(
        icon: Icons.water_drop_rounded,
        label: 'Log Period',
        color: const Color(0xFFFC5C82),
        gradient: const LinearGradient(
          colors: [Color(0xFFFC5C82), Color(0xFFFF7597)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: _showLogPeriodDialog,
      ),
      _QuickAction(
        icon: Icons.history_rounded,
        label: 'Log History',
        color: const Color(0xFFFF6B6B),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LogHistoryScreen(),
          ),
        ).then((_) => setState(() {})),
      ),
      _QuickAction(
        icon: Icons.history_edu_rounded,
        label: 'History',
        color: const Color(0xFFB07FD4),
        gradient: const LinearGradient(
          colors: [Color(0xFFB07FD4), Color(0xFFC89BEB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PeriodHistoryScreen(),
          ),
        ).then((_) => setState(() {})),
      ),
      _QuickAction(
        icon: Icons.bar_chart_rounded,
        label: 'Analytics',
        color: const Color(0xFFFF7A00),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF7A00), Color(0xFFFF9E43)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PeriodAnalyticsScreen(
              intelligenceService: _cycleRepository.intelligenceService,
            ),
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFFC5C82).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: Color(0xFFFC5C82),
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Quick Actions',
              style: GoogleFonts.roboto(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D1B14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: topActions.map((a) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: a == topActions.last ? 0 : 8),
                child: _buildQuickActionTile(a),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildWideActionCard(
                'Fertility',
                'Check your fertility window',
                Icons.calendar_month_rounded,
                const Color(0xFF00B09B),
                const LinearGradient(
                  colors: [Color(0xFF00B09B), Color(0xFF96C93D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FertilityChancesScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildWideActionCard(
                'Irregularity',
                'Analyze cycle patterns',
                Icons.analytics_rounded,
                const Color(0xFFFFB300),
                const LinearGradient(
                  colors: [Color(0xFFFFB300), Color(0xFFFFC107)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => IrregularityAnalysisScreen(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWideActionCard(
    String title,
    String subtitle,
    IconData icon,
    Color baseColor,
    LinearGradient gradient,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 105,
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: baseColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -15,
              bottom: -15,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: gradient,
                  boxShadow: [
                    BoxShadow(
                      color: baseColor.withValues(alpha: 0.4),
                      blurRadius: 10,
                      offset: const Offset(2, 2),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: baseColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 14, color: Colors.white),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.roboto(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2D1B14),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      color: const Color(0xFF6E5E58),
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionTile(_QuickAction action) {
    return GestureDetector(
      onTap: action.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF2E6E1)),
          boxShadow: [
            BoxShadow(
              color: action.color.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: action.gradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: action.color.withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(action.icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 6),
            Flexible(
              child: Text(
                action.label,
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D1B14),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Stats ────────────────────────────────────────────────────────────────

  Widget _buildCycleStats() {
    if (_isPregnancyMode) return _buildPregnancyStats();
    return _buildPeriodStats();
  }

  Widget _buildPeriodStats() {
    return const SizedBox.shrink();
  }
  
  // To avoid parsing error for the unused rows
  Widget _buildPeriodStatsOld() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cycle Overview',
          style: GoogleFonts.roboto(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D1B14),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statCard(
                Icons.sync_rounded,
                'Avg cycle length',
                '${context.read<BloomState>().cyLen} days',
                const Color(0xFFB07FD4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                Icons.water_drop_rounded,
                'Avg period length',
                '${context.read<BloomState>().pLen} days',
                const Color(0xFFFC5C82),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _statCard(
          Icons.history_rounded,
          'Days since last period',
          _getDaysSinceLastPeriod(),
          const Color(0xFF00B09B),
          wide: true,
        ),
      ],
    );
  }

  Widget _buildPregnancyStats() {
    return const SizedBox.shrink();
  }

  Widget _statCard(
    IconData icon,
    String title,
    String value,
    Color color, {
    bool wide = false}) {
    return Container(
      width: wide ? double.infinity : null,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF2E6E1)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D1B14).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.roboto(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFA89B94),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.roboto(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D1B14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getDaysSinceLastPeriod() {
    if (context.read<BloomState>().cycles.isEmpty) return 'Unknown';
    final sorted = List.from(context.read<BloomState>().cycles)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    final lastStart = DateTime.tryParse(sorted.first.startDate);
    if (lastStart == null) return 'Unknown';
    return '${DateTime.now().difference(lastStart).inDays} days';
  }

  // ─── Recent Log History Preview ───────────────────────────────────────────

  Widget _buildRecentLogHistory() {
    final allLogs = context.read<BloomState>().dailyLogs.values.toList();
    allLogs.sort((a, b) => b.date.compareTo(a.date));
    final recent = allLogs.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Logs',
              style: GoogleFonts.roboto(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D1B14),
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LogHistoryScreen(),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'View All',
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFC5C82),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: Color(0xFFFC5C82),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (recent.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF2E6E1)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFC5C82).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit_calendar_rounded,
                    color: Color(0xFFFC5C82),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'No logs yet — tap any calendar day to log symptoms, mood & flow!',
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      color: const Color(0xFFA89B94),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...recent.map((log) {
            DateTime? date;
            try {
              date = DateTime.parse(log.date);
            } catch (_) {
              final p = log.date.split('-');
              if (p.length == 3)
                date = DateTime(
                  int.parse(p[0]),
                  int.parse(p[1]),
                  int.parse(p[2]),
                );
            }
            if (date == null) return const SizedBox.shrink();
            return _logPreviewCard(log, date);
          }),
      ],
    );
  }

  Widget _logPreviewCard(dynamic log, DateTime date) {
    final parts = <String>[];
    if (log.isPeriodDay) parts.add('🩸 Period');
    if (log.mood != null && log.mood!.isNotEmpty) parts.add('😊 ${log.mood}');
    if (log.symptoms.isNotEmpty)
      parts.add('⚡ ${log.symptoms.length} symptom(s)');
    if (log.notes.isNotEmpty) parts.add('📖 Note');

    return GestureDetector(
      onTap: () {
        final dateStr =
            "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                DayDetailsScreen(dateStr: dateStr),
          ),
        ).then((_) => setState(() {}));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF2E6E1)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D1B14).withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFF0F5), Color(0xFFFFE4EC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFC0D3)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('d').format(date),
                    style: GoogleFonts.roboto(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFC5C82),
                    ),
                  ),
                  Text(
                    DateFormat('MMM').format(date).toUpperCase(),
                    style: GoogleFonts.roboto(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFC5C82),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE, MMM d').format(date),
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (parts.isNotEmpty)
                    Text(
                      parts.join(' · '),
                      style: GoogleFonts.roboto(
                        fontSize: 11,
                        color: const Color(0xFFA89B94),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFA89B94),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Quick Action Data Class ──────────────────────────────────────────────────

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.gradient,
    required this.onTap});
}

// ─── Period Prompt Data Class ─────────────────────────────────────────────────

class _PeriodPrompt {
  final String emoji;
  final String question;
  final String subtitle;
  final Color color;
  final LinearGradient gradient;

  const _PeriodPrompt({
    required this.emoji,
    required this.question,
    required this.subtitle,
    required this.color,
    required this.gradient});
}

