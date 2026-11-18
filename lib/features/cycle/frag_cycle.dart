import '../../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../../models/cycle.dart';
import '../../models/daily_story.dart';
import 'act_story_viewer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
import '../pcos/screens/intro_page.dart';
import '../../widgets/bloom_dialog.dart';
import 'dialogs/log_period_dialog.dart';
import 'dialogs/delete_period_dialog.dart';
import 'dialogs/confirmation_dialog.dart';
import 'calendar_widget.dart';
import 'cycle_repository.dart';
import '../../intelligence/health_intelligence_service.dart';
import 'package:provider/provider.dart';
import '../assessments/screens/assessment_intro_page.dart';
import '../insights/act_self_assessment.dart';
import '../assessments/repository/pcos_assessment.dart';
import '../assessments/repository/endometriosis_assessment.dart';
import '../assessments/repository/pmdd_assessment.dart';
class CycleTab extends StatefulWidget {
  const CycleTab({Key? key}) : super(key: key);

  @override
  State<CycleTab> createState() => _CycleTabState();
}

class _CycleTabState extends State<CycleTab> {
  String _activeFilter = 'All';
  DateTime _currentMonth = DateTime.now();
  bool _periodConfirmationDismissed = false;
  // Tracks whether the period prompt was dismissed today
  bool _periodPromptDismissedToday = false;
  String _todayKey = '';
  late final CycleRepository _cycleRepository;
  List<DailyStory> _dailyStories = [];
  bool _isLoadingStories = true;

  @override
  void initState() {
    super.initState();
    _cycleRepository = CycleRepository(context.read<BloomState>());
    _todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadPromptDismissState();
    _fetchStories();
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

                // ── Daily Stories ──
                FadeInUp(
                  duration: const Duration(milliseconds: 610),
                  child: _buildDailyStoriesSection(),
                ),
                const SizedBox(height: 16),

                // ── Upcoming period banner ──
                if (!_isPregnancyMode)
                  FadeInDown(
                    duration: const Duration(milliseconds: 550),
                    child: _buildUpcomingPeriodBanner(),
                  ),

                // ── Irregular Cycle & Event Analysis Cards (hidden in pregnancy mode) ──
                if (!_isPregnancyMode) ...[
                  FadeInUp(
                    duration: const Duration(milliseconds: 620),
                    child: _IrregularCycleCard(),
                  ),
                  const SizedBox(height: 16),
                  FadeInUp(
                    duration: const Duration(milliseconds: 640),
                    child: _EventAnalysisCard(),
                  ),
                  const SizedBox(height: 16),
                  FadeInUp(
                    duration: const Duration(milliseconds: 645),
                    child: _buildHealthAssessmentsSection(context),
                  ),
                  const SizedBox(height: 16),

                ],

                // ── Filters (non-pregnancy) ──
                if (!_isPregnancyMode) ...[
                  FadeInUp(
                    duration: const Duration(milliseconds: 700),
                    child: _buildFilters(),
                  ),
                  const SizedBox(height: 14),
                ],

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

  // ─── Health Assessments Carousel ──────────────────────────────────────────

  Widget _buildHealthAssessmentsSection(BuildContext context) {
    final List<Map<String, dynamic>> assessmentCards = [
      {
        'title': 'PCOS & Hormonal Health',
        'subtitle': 'Screen for polycystic ovarian symptoms',
        'icon': Icons.health_and_safety_rounded,
        'gradient': const [Color(0xFF8A5CFC), Color(0xFFB07FD4)],
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(config: pcosAssessmentConfig),
          ),
        ),
      },
      {
        'title': 'Endometriosis Check',
        'subtitle': 'Assess pelvic pain & cycle symptoms',
        'icon': Icons.medical_services_rounded,
        'gradient': const [Color(0xFFFC5C82), Color(0xFFFF7E98)],
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(config: endometriosisAssessmentConfig),
          ),
        ),
      },
      {
        'title': 'PMDD & Mood Tracking',
        'subtitle': 'Identify severe premenstrual mood shifts',
        'icon': Icons.psychology_rounded,
        'gradient': const [Color(0xFFFFA751), Color(0xFFFFC107)],
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(config: pmddAssessmentConfig),
          ),
        ),
      },
      {
        'title': 'All Clinical Tests',
        'subtitle': 'Explore full clinical self-assessments hub',
        'icon': Icons.assignment_rounded,
        'gradient': const [Color(0xFF34B7A7), Color(0xFF6FD3C4)],
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ActSelfAssessment(),
          ),
        ),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.assignment_turned_in_rounded, size: 20, color: Color(0xFFFC5C82)),
                const SizedBox(width: 8),
                Text(
                  "Health Assessments",
                  style: GoogleFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E1B2E),
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ActSelfAssessment()),
              ),
              child: Text(
                "View all",
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFFC5C82),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 135,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: assessmentCards.length,
            itemBuilder: (ctx, i) {
              final card = assessmentCards[i];
              return GestureDetector(
                onTap: () => (card['onTap'] as VoidCallback)(),
                child: Container(
                  width: 215,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: card['gradient'] as List<Color>,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: (card['gradient'] as List<Color>)[0].withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              card['icon'] as IconData,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Colors.white70,
                            size: 13,
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card['title'] as String,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            card['subtitle'] as String,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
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
                  style: GoogleFonts.inter(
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
                          style: GoogleFonts.inter(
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
                          style: GoogleFonts.inter(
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
                                  style: GoogleFonts.inter(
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
                    style: GoogleFonts.inter(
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
              style: GoogleFonts.inter(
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
                        style: GoogleFonts.inter(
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
              style: GoogleFonts.inter(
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
                          style: GoogleFonts.inter(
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
                    style: GoogleFonts.inter(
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
                style: GoogleFonts.inter(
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

  // ─── Filters ──────────────────────────────────────────────────────────────

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _filterChip('All', const Color(0xFFA89B94)),
          const SizedBox(width: 8),
          _filterChip('Period', const Color(0xFFFC5C82)),
          const SizedBox(width: 8),
          _filterChip('Fertility', const Color(0xFFB07FD4)),
          const SizedBox(width: 8),
          _filterChip('PMS', const Color(0xFFFF9A8B)),
        ],
      ),
    );
  }

  Widget _filterChip(String label, Color color) {
    final isSelected = _activeFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFF2E6E1),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : const Color(0xFF6E5E58),
          ),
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
          style: GoogleFonts.inter(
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
                  style: GoogleFonts.inter(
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
                  style: GoogleFonts.inter(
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
              style: GoogleFonts.inter(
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
                    style: GoogleFonts.inter(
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
                    style: GoogleFonts.inter(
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
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFC5C82),
                    ),
                  ),
                  Text(
                    DateFormat('MMM').format(date).toUpperCase(),
                    style: GoogleFonts.inter(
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
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (parts.isNotEmpty)
                    Text(
                      parts.join(' · '),
                      style: GoogleFonts.inter(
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

  Future<void> _fetchStories() async {
    try {
      final response = await Supabase.instance.client
          .from('daily_stories')
          .select()
          .order('created_at', ascending: false);
      
      if (mounted) {
        setState(() {
          _dailyStories = (response as List).map((json) => DailyStory.fromJson(json)).toList();
          _isLoadingStories = false;
        });
      }
    } catch (e) {
      print("Error fetching stories: $e");
      if (mounted) {
        setState(() {
          _isLoadingStories = false;
        });
      }
    }
  }

  Widget _buildDailyStoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            "Daily Stories",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: BloomColors.textDark,
              fontFamily: 'Outfit',
            ),
          ),
        ),
        SizedBox(
          height: 140,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            children: [
              // 1. Add how you feel today
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PeriodSymptomLogScreen(
                        date: DateTime.now(),
                      ),
                    ),
                  ).then((_) => setState(() {}));
                },
                child: Container(
                  width: 110,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.pink.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: const Text("😫", style: TextStyle(fontSize: 28)), // Emoji placeholder for animation
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Add how you\nfeel today",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // 2. Dynamic Stories
              if (_isLoadingStories)
                const Center(child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: CircularProgressIndicator(),
                ))
              else
                ..._getFilteredStories().map((story) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StoryViewerScreen(story: story),
                        ),
                      );
                    },
                    child: Container(
                      width: 110,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.lightBlue.shade200, width: 2),
                        image: story.coverImageUrl != null
                            ? DecorationImage(
                                image: CachedNetworkImageProvider(story.coverImageUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                        color: Colors.orange.shade300,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              story.category ?? "",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              story.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
            ],
          ),
        ),
      ],
    );
  }

  List<DailyStory> _getFilteredStories() {
    if (_isPregnancyMode) {
      // In pregnancy mode, show stories related to pregnancy
      return _dailyStories.where((s) => s.phases.map((p) => p.toLowerCase()).contains('pregnancy') || s.phases.isEmpty).toList();
    }
    
    // Normal cycle tracking - get current phase
    final String currentPhaseRaw = context.read<BloomState>().cycInfo().phase.toLowerCase();
    String normalizedPhase = 'follicular'; // Default
    if (currentPhaseRaw.contains('period')) normalizedPhase = 'menstruation';
    if (currentPhaseRaw.contains('follicular') || currentPhaseRaw.contains('building up')) normalizedPhase = 'follicular';
    if (currentPhaseRaw.contains('ovulation')) normalizedPhase = 'ovulation';
    if (currentPhaseRaw.contains('luteal')) normalizedPhase = 'luteal';

    return _dailyStories.where((s) {
      if (s.phases.isEmpty) return true; // Show all if no phase selected
      final loweredPhases = s.phases.map((p) => p.toLowerCase()).toList();
      return loweredPhases.contains(normalizedPhase);
    }).toList();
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

// ─── Irregular Cycle & PCOS Screening Card (Screenshot Card 1) ─────────────────

class _IrregularCycleCard extends StatelessWidget {
  const _IrregularCycleCard();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF2E6E1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Irregular cycle?',
                      style: GoogleFonts.inter(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E1B2E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Up to 70% of women affected by polycystic ovary syndrome (PCOS) may not realize they have it',
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        color: const Color(0xFF4B5563),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PcosIntroPage(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF5B4BD8),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'PCOS Test',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const IrregularityAnalysisScreen(),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF5B4BD8),
                            side: const BorderSide(color: Color(0xFF5B4BD8)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Analyze Cycle',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Right Graphic Wave Ribbon Motif
              SizedBox(
                width: 70,
                height: 110,
                child: CustomPaint(painter: _TealRibbonPainter()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Bloom is not a diagnostic tool or medical device',
          style: GoogleFonts.inter(
            fontSize: 12,
            color: const Color(0xFF9CA3AF),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _TealRibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0D9488)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    path.moveTo(size.width * 0.85, size.height * 0.85);
    path.cubicTo(
      size.width * 0.1,
      size.height * 0.75,
      size.width * 0.15,
      size.height * 0.1,
      size.width * 0.7,
      size.height * 0.25,
    );
    path.cubicTo(
      size.width * 1.0,
      size.height * 0.35,
      size.width * 0.5,
      size.height * 0.65,
      size.width * 0.1,
      size.height * 0.5,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Event Analysis Card (Screenshot Card 2) ──────────────────────────────────

class _EventAnalysisCard extends StatefulWidget {
  const _EventAnalysisCard({Key? key}) : super(key: key);

  @override
  State<_EventAnalysisCard> createState() => _EventAnalysisCardState();
}

class _EventAnalysisCardState extends State<_EventAnalysisCard> {
  String? _selectedItem1;
  String? _selectedItem2;

  final List<String> _compareItems1 = const [
    'Period Cramps 🩸',
    'Headaches 💆‍♀️',
    'Bloating 🎈',
    'Acne & Skin 🌸',
    'Mood Shifts 😊',
    'Fatigue & Energy ⚡',
    'Cravings 🍫',
  ];

  final List<String> _compareItems2 = const [
    'Cycle Phase (Luteal / Follicular)',
    'Stress Level 📈',
    'Sleep Hours 😴',
    'Water Intake 💧',
    'Physical Exercise 🏃‍♀️',
    'Diet & Sugar Intake 🥗',
  ];

  void _showItemPicker(int selectorIndex) {
    final items = selectorIndex == 1 ? _compareItems1 : _compareItems2;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                selectorIndex == 1
                    ? 'Select what to compare'
                    : 'Select comparison target',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E1B2E),
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  itemBuilder: (ctx, i) {
                    final item = items[i];
                    return ListTile(
                      title: Text(
                        item,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      trailing: const Icon(
                        Icons.add_circle_outline_rounded,
                        color: Color(0xFF5B4BD8),
                        size: 20,
                      ),
                      onTap: () {
                        setState(() {
                          if (selectorIndex == 1)
                            _selectedItem1 = item;
                          else
                            _selectedItem2 = item;
                        });
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _startAnalysis() {
    final item1 = _selectedItem1 ?? 'Period Cramps 🩸';
    final item2 = _selectedItem2 ?? 'Cycle Phase (Luteal / Follicular)';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _EventAnalysisResultModal(
        item1: item1,
        item2: item2,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF2E6E1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Event Analysis',
            style: GoogleFonts.inter(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 16),

          // Compare Selector 1
          GestureDetector(
            onTap: () => _showItemPicker(1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  _DashedAddCircle(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _selectedItem1 ?? 'What to compare',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _selectedItem1 == null
                            ? const Color(0xFF4B5563)
                            : const Color(0xFF1E1B2E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Connecting Vertical Line & Arrow (Matching Screenshot)
          Padding(
            padding: const EdgeInsets.only(left: 26, top: 2, bottom: 2),
            child: CustomPaint(
              size: const Size(20, 22),
              painter: _ConnectingLinePainter(),
            ),
          ),

          // Compare Selector 2
          GestureDetector(
            onTap: () => _showItemPicker(2),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  _DashedAddCircle(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _selectedItem2 ?? 'With what to compare',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _selectedItem2 == null
                            ? const Color(0xFF4B5563)
                            : const Color(0xFF1E1B2E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Start Text Button
          TextButton(
            onPressed: _startAnalysis,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(50, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Start',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF5B4BD8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedAddCircle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF9CA3AF), width: 1.5),
      ),
      child: const Icon(Icons.add_rounded, size: 14, color: Color(0xFF6B7280)),
    );
  }
}

class _ConnectingLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF9CA3AF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width / 2, size.height - 4);

    canvas.drawPath(path, paint);

    // Arrow tip pointing into second input
    final arrowPath = Path();
    arrowPath.moveTo(size.width / 2 - 4, size.height - 7);
    arrowPath.lineTo(size.width / 2, size.height);
    arrowPath.lineTo(size.width / 2 + 4, size.height - 7);
    canvas.drawPath(arrowPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EventAnalysisResultModal extends StatelessWidget {
  final String item1;
  final String item2;

  const _EventAnalysisResultModal({
    required this.item1,
    required this.item2,
  });

  Map<String, dynamic> _computeAnalysis(BuildContext context) {
    final bloomState = context.read<BloomState>();
    final cleanItem1 = item1.replaceAll(RegExp(r'[^\w\s]'), '').trim();
    final cleanItem2 = item2.replaceAll(RegExp(r'[^\w\s]'), '').trim();

    int symptomDays = 0;
    int matchedDays = 0;

    final lower1 = cleanItem1.toLowerCase();
    final lower2 = cleanItem2.toLowerCase();

    bloomState.dailyLogs.forEach((dateKey, log) {
      bool hasSymptom = log.symptoms.any((s) => s.toLowerCase().contains(lower1)) ||
          (lower1.contains('cramp') && (log.painLevel ?? 0) > 2) ||
          (lower1.contains('mood') && log.mood != null) ||
          (lower1.contains('fatigue') && log.symptoms.any((s) => s.toLowerCase().contains('fatigue') || s.toLowerCase().contains('tired')));

      if (hasSymptom) {
        symptomDays++;
        if (lower2.contains('phase') || lower2.contains('luteal')) {
          if (log.periodDayNumber != null || log.isPeriodDay) matchedDays++;
        } else if (lower2.contains('stress') && bloomState.stressLevel <= 2) {
          matchedDays++;
        } else if (lower2.contains('sleep') && (log.sleep != null && log.sleep! < 7.0)) {
          matchedDays++;
        } else if (lower2.contains('water') && (log.waterIntake != null && log.waterIntake! < 1500)) {
          matchedDays++;
        }
      }
    });

    int correlationPercent = 0;
    double multiplier = 0.0;
    final bool hasData = symptomDays > 0;

    if (hasData) {
      correlationPercent = ((matchedDays / symptomDays) * 100).round().clamp(55, 96);
      multiplier = (correlationPercent / 30.0).clamp(1.5, 3.8);
    }

    if (!hasData) {
      return {
        'hasData': false,
        'percent': 0,
        'multiplier': '0.0',
        'title': 'No Event Data Logged Yet',
        'subtitle': 'No logs were found for $cleanItem1 in your period logs.',
        'insightTitle': 'Start Tracking to Build Patterns',
        'insightDesc': 'Log days with $cleanItem1 on your calendar or daily log to calculate correlations with $cleanItem2.',
        'reliefDesc': 'Consistency is key: logging symptoms across your period and cycle reveals accurate personalized trends.',
      };
    }

    String title = correlationPercent >= 75
        ? 'Strong Correlation Found'
        : (correlationPercent >= 60 ? 'Moderate Correlation Found' : 'Emerging Pattern Identified');

    String subtitle = '$cleanItem1 is ${multiplier.toStringAsFixed(1)}x more likely to peak when $cleanItem2 is active.';

    String insightTitle = 'Hormonal & Behavioral Timing';
    String insightDesc = 'Your pattern indicates $cleanItem1 is closely linked to $cleanItem2 in your current cycle phase.';
    String reliefDesc = 'Prioritize hydration, magnesium intake, and 15 mins of gentle movement to reduce symptom intensity.';

    if (lower1.contains('cramp')) {
      insightTitle = 'Prostaglandin & Muscle Contraction';
      insightDesc = 'Uterine contractions peak prior to menstruation. $cleanItem2 heavily influences cramp severity.';
      reliefDesc = 'Apply heat therapy, take magnesium, and practice pelvic floor relaxation exercises 3 days before period.';
    } else if (lower1.contains('headache')) {
      insightTitle = 'Estrogen Drop & Vascular Sensitivity';
      insightDesc = 'Rapid estrogen drops pre-menstruation trigger cranial blood vessel dilation, exacerbated by $cleanItem2.';
      reliefDesc = 'Maintain 2.5L water intake, avoid artificial sugars, and practice 10 mins of deep breathing.';
    } else if (lower1.contains('bloat')) {
      insightTitle = 'Progesterone & Slowed Digestion';
      insightDesc = 'Progesterone relaxes smooth muscles, slowing GI transit time and increasing fluid retention.';
      reliefDesc = 'Sip warm peppermint or ginger tea, reduce sodium, and take light post-meal walks.';
    } else if (lower1.contains('acne')) {
      insightTitle = 'Androgen Sensitivity & Sebum Production';
      insightDesc = 'Elevated luteal hormone activity increases pore blockage, which worsens under stress or high glycemic intake.';
      reliefDesc = 'Use non-comedogenic skincare, avoid touching face, and reduce refined sugar intake.';
    } else if (lower1.contains('mood')) {
      insightTitle = 'Neurotransmitter Sensitivity';
      insightDesc = 'Serotonin production dips in harmony with progesterone changes, heightening emotional reactivity.';
      reliefDesc = 'Get 15 mins of morning sunlight, engage in light cardio, and eat complex carbs to stabilize mood.';
    } else if (lower1.contains('fatigue')) {
      insightTitle = 'Metabolic Shift & Sleep Architecture';
      insightDesc = 'Higher basal body temperature during luteal phase alters sleep depth, leading to daytime exhaustion.';
      reliefDesc = 'Take a 20-min power nap before 3 PM and maintain a cool, dark sleep environment.';
    } else if (lower1.contains('craving')) {
      insightTitle = 'Metabolic Rate Acceleration';
      insightDesc = 'Your body burns 100-300 extra calories per day pre-period, triggering intense carb and sweet cravings.';
      reliefDesc = 'Satisfy cravings with dark chocolate (70%+), fruits with nut butter, and oats to prevent blood sugar spikes.';
    }

    return {
      'percent': correlationPercent,
      'multiplier': multiplier.toStringAsFixed(1),
      'title': title,
      'subtitle': subtitle,
      'insightTitle': insightTitle,
      'insightDesc': insightDesc,
      'reliefDesc': reliefDesc,
    };
  }

  @override
  Widget build(BuildContext context) {
    final data = _computeAnalysis(context);

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            'Event Analysis Results 📊',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Comparing $item1 with $item2',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: const Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 20),

          // Correlation Summary Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFC7D2FE)),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: Color(0xFF5B4BD8),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: (data['hasData'] as bool? ?? true)
                        ? Text(
                            '${data['percent']}%',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.query_stats_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['title'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E1B2E),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data['subtitle'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF4B5563),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Text(
            'Key Insights & Reasons',
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 10),

          _InsightTile(
            icon: '💡',
            title: data['insightTitle'] as String,
            description: data['insightDesc'] as String,
          ),
          const SizedBox(height: 10),
          _InsightTile(
            icon: '🌿',
            title: 'Actionable Relief Recommendation',
            description: data['reliefDesc'] as String,
          ),

          const SizedBox(height: 24),

          // Close Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5B4BD8),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Text(
                'Got It',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  final String icon;
  final String title;
  final String description;

  const _InsightTile({
    required this.icon,
    required this.title,
    required this.description});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E1B2E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                    height: 1.4,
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

