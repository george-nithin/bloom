import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/cycle.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../widgets/bloom_controls.dart';

// ─────────────────────────────────────────────────────────────────
// ONBOARDING SCREEN
// ─────────────────────────────────────────────────────────────────
class OnboardingScreen extends StatefulWidget {
  final BloomState state;
  const OnboardingScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool _isPregnant = false;

  int _selectedPeriodLength = 5;
  DateTime _lastPeriodDate = DateTime.now().subtract(const Duration(days: 15));
  DateTime _dob = DateTime.now().subtract(const Duration(days: 365 * 25)); // Default to 25yo

  bool _heightInCm = true;
  double _selectedHeightCm = 165.0;
  bool _weightInKg = true;
  double _selectedWeightKg = 60.0;

  int _selectedStressLevel = 2; // 0 = Extreme ... 4 = Calm

  void _nextPage() {
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() {
    widget.state.updateHeightWeight(_selectedHeightCm, _selectedWeightKg);
    widget.state.updateStressLevel(_selectedStressLevel);
    widget.state.updateCyclePreferences(_selectedPeriodLength);
    widget.state.updateDob(_dob.toIso8601String().split('T')[0]);
    
    if (_isPregnant) {
      widget.state.updatePregnancyState(true, _lastPeriodDate);
    } else {
      // Create the initial cycle from Step 2
      final cycle = Cycle(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        startDate: _lastPeriodDate.toIso8601String().split('T')[0],
        endDate: _lastPeriodDate.add(Duration(days: _selectedPeriodLength - 1)).toIso8601String().split('T')[0],
        periodLength: _selectedPeriodLength,
        createdAt: DateTime.now().toIso8601String(),
      );
      widget.state.addOrUpdateCycle(cycle);
      widget.state.updatePregnancyState(false, null);
    }

    widget.state.completeOnboarding();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: _ProgressBar(currentPage: _currentPage, total: 5),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                children: [
                  _Step1PeriodLength(
                    selected: _selectedPeriodLength,
                    onChanged: (v) => setState(() => _selectedPeriodLength = v),
                    onNext: _nextPage,
                  ),
                  _Step2LastPeriod(
                    isPregnant: _isPregnant,
                    onPregnantChanged: (v) => setState(() => _isPregnant = v),
                    selected: _lastPeriodDate,
                    onChanged: (d) => setState(() => _lastPeriodDate = d),
                    onNext: _nextPage,
                  ),
                  _Step3HeightWeight(
                    heightCm: _selectedHeightCm,
                    weightKg: _selectedWeightKg,
                    heightInCm: _heightInCm,
                    weightInKg: _weightInKg,
                    onHeightChanged: (v) =>
                        setState(() => _selectedHeightCm = v),
                    onWeightChanged: (v) =>
                        setState(() => _selectedWeightKg = v),
                    onHeightUnitToggle: () =>
                        setState(() => _heightInCm = !_heightInCm),
                    onWeightUnitToggle: () =>
                        setState(() => _weightInKg = !_weightInKg),
                    onNext: _nextPage,
                  ),
                  _Step4StressLevel(
                    selected: _selectedStressLevel,
                    onChanged: (v) => setState(() => _selectedStressLevel = v),
                    onNext: _nextPage,
                  ),
                  _Step5DOB(
                    selected: _dob,
                    onChanged: (d) => setState(() => _dob = d),
                    onNext: _finishOnboarding,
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

// ─────────────────────────────────────────────────────────────────
// PROGRESS BAR
// ─────────────────────────────────────────────────────────────────
class _ProgressBar extends StatelessWidget {
  final int currentPage;
  final int total;
  const _ProgressBar({required this.currentPage, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final active = i <= currentPage;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            height: 4,
            margin: EdgeInsets.only(right: i < total - 1 ? 6 : 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: active
                  ? const LinearGradient(
                      colors: [
                        BloomColors.gradientTop,
                        BloomColors.gradientMid,
                      ],
                    )
                  : null,
              color: active ? null : const Color(0xFFE4D9F0),
            ),
          ),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// STEP 1 — Period Length (Arc Dial)
// ─────────────────────────────────────────────────────────────────
class _Step1PeriodLength extends StatefulWidget {
  final int selected;
  final ValueChanged<int> onChanged;
  final VoidCallback onNext;
  const _Step1PeriodLength({
    required this.selected,
    required this.onChanged,
    required this.onNext,
  });

  @override
  State<_Step1PeriodLength> createState() => _Step1PeriodLengthState();
}

class _Step1PeriodLengthState extends State<_Step1PeriodLength>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(
      begin: 0.97,
      end: 1.03,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28.0),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _StepLabel(step: '1', total: '4'),
          const SizedBox(height: 20),
          Text(
            'How many days does your\nperiod usually last?',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'This helps us predict your cycle phases\nand personalize your experience.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: BloomColors.textMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Center(
              child: ArcDial(
                value: widget.selected,
                min: 1,
                max: 15,
                pulseAnim: _pulseAnim,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  widget.onChanged(v);
                },
              ),
            ),
          ),
          _InsightBadge(
            icon: Icons.auto_awesome_rounded,
            text: 'Most cycles last 1–10 days. The average is 5 days.',
          ),
          const SizedBox(height: 20),
          BloomDarkButton(
            label: 'Continue',
            onPressed: widget.onNext,
            height: 54,
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: widget.onNext,
            child: Text(
              "I'm not sure",
              style: GoogleFonts.inter(
                fontSize: 13,
                color: BloomColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// ARC DIAL
// ─────────────────────────────────────────────────────────────────



// ─────────────────────────────────────────────────────────────────
// STEP 2 — Last Period Date (Custom Calendar)
// ─────────────────────────────────────────────────────────────────
class _Step2LastPeriod extends StatefulWidget {
  final bool isPregnant;
  final ValueChanged<bool> onPregnantChanged;
  final DateTime selected;
  final ValueChanged<DateTime> onChanged;
  final VoidCallback onNext;
  const _Step2LastPeriod({
    required this.isPregnant,
    required this.onPregnantChanged,
    required this.selected,
    required this.onChanged,
    required this.onNext,
  });

  @override
  State<_Step2LastPeriod> createState() => _Step2LastPeriodState();
}

class _Step2LastPeriodState extends State<_Step2LastPeriod>
    with SingleTickerProviderStateMixin {
  late DateTime _viewMonth;
  late AnimationController _slideCtrl;
  int _slideDir = 1;

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _viewMonth = DateTime(widget.selected.year, widget.selected.month);
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void didUpdateWidget(_Step2LastPeriod oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected.month != oldWidget.selected.month ||
        widget.selected.year != oldWidget.selected.year) {
      _viewMonth = DateTime(widget.selected.year, widget.selected.month);
    }
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  void _changeMonth(int dir) {
    setState(() {
      _slideDir = dir;
      _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + dir);
    });
    _slideCtrl
      ..reset()
      ..forward();
    HapticFeedback.lightImpact();
  }

  List<DateTime?> _buildDays() {
    final first = DateTime(_viewMonth.year, _viewMonth.month, 1);
    final last = DateTime(_viewMonth.year, _viewMonth.month + 1, 0);
    final pad = (first.weekday - 1) % 7;
    return [
      ...List.filled(pad, null),
      ...List.generate(
        last.day,
        (i) => DateTime(_viewMonth.year, _viewMonth.month, i + 1),
      ),
    ];
  }

  bool _isToday(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  bool _isSel(DateTime d) =>
      d.year == widget.selected.year &&
      d.month == widget.selected.month &&
      d.day == widget.selected.day;

  @override
  Widget build(BuildContext context) {
    final days = _buildDays();
    final selStr =
        '${widget.selected.day} ${_months[widget.selected.month - 1]} ${widget.selected.year}';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _StepLabel(step: '2', total: '4'),
          const SizedBox(height: 18),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: BloomColors.primaryLight.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: BloomColors.primaryLight.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF9A9E), Color(0xFFFECFEF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF9A9E).withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.pregnant_woman_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'I am pregnant',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ],
                ),
                Switch(
                  value: widget.isPregnant,
                  onChanged: widget.onPregnantChanged,
                  activeThumbColor: BloomColors.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          Text(
            widget.isPregnant 
                ? 'When was the first day\nof your last period?'
                : 'When did your last\nperiod start?',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
              height: 1.3,
            ),
          ),
          if (widget.isPregnant) ...[
            const SizedBox(height: 8),
            Text(
              'This helps us calculate your due date.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: BloomColors.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Selected date hero pill
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Container(
              key: ValueKey(selStr),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [BloomColors.gradientTop, BloomColors.gradientMid],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: BloomColors.gradientMid.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Text(
                selStr,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Calendar card
          Container(
            height: 380, // Fixed height instead of Expanded
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: BloomColors.gradientTop.withOpacity(0.15),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Month nav
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _MonthNavBtn(
                          icon: Icons.chevron_left_rounded,
                          onTap: () => _changeMonth(-1),
                        ),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: Offset(0.2 * _slideDir, 0),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          ),
                          child: Text(
                            '${_months[_viewMonth.month - 1]} ${_viewMonth.year}',
                            key: ValueKey(
                              '${_viewMonth.month}${_viewMonth.year}',
                            ),
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: BloomColors.textDark,
                            ),
                          ),
                        ),
                        _MonthNavBtn(
                          icon: Icons.chevron_right_rounded,
                          onTap: () => _changeMonth(1),
                        ),
                      ],
                    ),
                  ),

                  // Day headers
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: _days
                          .map(
                            (d) => Expanded(
                              child: Center(
                                child: Text(
                                  d,
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: BloomColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Grid
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: child,
                        ),
                        child: GridView.count(
                          key: ValueKey(
                            '${_viewMonth.month}${_viewMonth.year}',
                          ),
                          crossAxisCount: 7,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: days.map((d) {
                            if (d == null) return const SizedBox.shrink();
                            final sel = _isSel(d);
                            final today = _isToday(d);
                            
                            // Last Period must be in the past (or today)
                            final now = DateTime.now();
                            final isFuture = d.isAfter(DateTime(now.year, now.month, now.day));
                            final disabled = isFuture;

                            return GestureDetector(
                              onTap: disabled
                                  ? null
                                  : () {
                                      HapticFeedback.selectionClick();
                                      widget.onChanged(d);
                                    },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: sel
                                      ? const LinearGradient(
                                          colors: [
                                            BloomColors.gradientTop,
                                            BloomColors.gradientMid,
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        )
                                      : null,
                                  color: sel
                                      ? null
                                      : today
                                      ? BloomColors.primaryLight.withOpacity(
                                          0.25,
                                        )
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    '${d.day}',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: sel || today
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                      color: sel
                                          ? Colors.white
                                          : disabled
                                          ? BloomColors.textMuted.withOpacity(
                                              0.35,
                                            )
                                          : today
                                          ? BloomColors.primary
                                          : BloomColors.textDark,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            const SizedBox(height: 12),
          _InsightBadge(
            icon: Icons.lightbulb_outline_rounded,
            text: 'This helps us calculate your next cycle and fertile window.',
          ),
          const SizedBox(height: 14),
          BloomDarkButton(
            label: 'Continue',
            onPressed: widget.onNext,
            height: 54,
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: widget.onNext,
            child: Text(
              "I'm not sure",
              style: GoogleFonts.inter(
                fontSize: 13,
                color: BloomColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _MonthNavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MonthNavBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: BloomColors.scaffoldBg,
        ),
        child: Icon(icon, color: BloomColors.primary, size: 22),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// STEP 3 — Height & Weight (Ruler Wheels)
// ─────────────────────────────────────────────────────────────────
class _Step3HeightWeight extends StatefulWidget {
  final double heightCm, weightKg;
  final bool heightInCm, weightInKg;
  final ValueChanged<double> onHeightChanged, onWeightChanged;
  final VoidCallback onHeightUnitToggle, onWeightUnitToggle, onNext;

  const _Step3HeightWeight({
    required this.heightCm,
    required this.weightKg,
    required this.heightInCm,
    required this.weightInKg,
    required this.onHeightChanged,
    required this.onWeightChanged,
    required this.onHeightUnitToggle,
    required this.onWeightUnitToggle,
    required this.onNext,
  });

  @override
  State<_Step3HeightWeight> createState() => _Step3HeightWeightState();
}

class _Step3HeightWeightState extends State<_Step3HeightWeight> {
  late ScrollController _hScroll, _wScroll;

  static const double _hMin = 100, _hMax = 220, _hStep = 1;
  static const double _wMin = 30, _wMax = 200, _wStep = 0.5;
  static const double _itemExtent = 44.0;

  @override
  void initState() {
    super.initState();
    _hScroll = ScrollController(
      initialScrollOffset: ((widget.heightCm - _hMin) / _hStep) * _itemExtent,
    );
    _wScroll = ScrollController(
      initialScrollOffset: ((widget.weightKg - _wMin) / _wStep) * _itemExtent,
    );
    _hScroll.addListener(_onHScroll);
    _wScroll.addListener(_onWScroll);
  }

  void _onHScroll() {
    final idx = (_hScroll.offset / _itemExtent).round();
    final val = (_hMin + idx * _hStep).clamp(_hMin, _hMax);
    if (val != widget.heightCm) {
      HapticFeedback.selectionClick();
      widget.onHeightChanged(val);
    }
  }

  void _onWScroll() {
    final idx = (_wScroll.offset / _itemExtent).round();
    final val = (_wMin + idx * _wStep).clamp(_wMin, _wMax);
    if (val != widget.weightKg) {
      HapticFeedback.selectionClick();
      widget.onWeightChanged(val);
    }
  }

  @override
  void dispose() {
    _hScroll.removeListener(_onHScroll);
    _wScroll.removeListener(_onWScroll);
    _hScroll.dispose();
    _wScroll.dispose();
    super.dispose();
  }

  String get _hDisplay {
    if (widget.heightInCm) return '${widget.heightCm.toStringAsFixed(0)} cm';
    final inches = widget.heightCm / 2.54;
    return "${inches ~/ 12}' ${(inches % 12).round()}\"";
  }

  String get _wDisplay => widget.weightInKg
      ? '${widget.weightKg.toStringAsFixed(1)} kg'
      : '${(widget.weightKg * 2.20462).toStringAsFixed(1)} lbs';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _StepLabel(step: '3', total: '4'),
          const SizedBox(height: 16),
          Text(
            'Help us personalize\nyour experience',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  BubbleRulerCard(
                    label: 'Weight',
                    displayValue: _wDisplay,
                    bgColor: BloomColors.buttonDark, // Dark color
                    scrollController: _wScroll,
                    itemCount: ((_wMax - _wMin) / _wStep).round() + 1,
                    itemExtent: _itemExtent,
                    itemBuilder: (i) {
                      final val = _wMin + i * _wStep;
                      return HorizontalRulerTick(
                        label: val % 1 == 0 ? '${val.toInt()}' : null,
                        isMajor: val % 1 == 0,
                        isMid: val % 0.5 == 0,
                      );
                    },
                  ),
                  const SizedBox(height: 48), // increased space to accommodate the notch
                  BubbleRulerCard(
                    label: 'Height',
                    displayValue: _hDisplay,
                    bgColor: BloomColors.buttonDarkSecond, // Dark color
                    scrollController: _hScroll,
                    itemCount: ((_hMax - _hMin) / _hStep).round() + 1,
                    itemExtent: _itemExtent,
                    itemBuilder: (i) {
                      final val = _hMin + i * _hStep;
                      return HorizontalRulerTick(
                        label: val % 10 == 0 ? '${val.toInt()}' : null,
                        isMajor: val % 10 == 0,
                        isMid: val % 5 == 0,
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _InsightBadge(
            icon: Icons.lock_outline_rounded,
            text: 'Your data is encrypted and never shared with anyone.',
          ),
          const SizedBox(height: 14),
          BloomDarkButton(
            label: 'Continue',
            onPressed: widget.onNext,
            height: 54,
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: widget.onNext,
            child: Text(
              'Skip for now',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: BloomColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}



// ─────────────────────────────────────────────────────────────────
// SHARED HELPERS

// ─────────────────────────────────────────────────────────────────
class _StepLabel extends StatelessWidget {
  final String step, total;
  const _StepLabel({required this.step, required this.total});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Step $step of $total',
      style: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: BloomColors.textMuted,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _InsightBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InsightBadge({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            BloomColors.gradientTop.withOpacity(0.1),
            BloomColors.gradientBottom.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BloomColors.primaryLight.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: BloomColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: BloomColors.textDark,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// STEP 4 — Stress Level (Vertical Slider + Blob Emojis)
// ─────────────────────────────────────────────────────────────────
class _StressLevelData {
  final String label;
  final Color color;
  final _BlobShape shape;
  final _BlobMood mood;
  const _StressLevelData(this.label, this.color, this.shape, this.mood);
}

const List<_StressLevelData> _stressLevels = [
  _StressLevelData(
    'Extreme',
    Color(0xFFF0653C),
    _BlobShape.spiky,
    _BlobMood.angry,
  ),
  _StressLevelData(
    'High',
    Color(0xFFF2955A),
    _BlobShape.wavy,
    _BlobMood.worried,
  ),
  _StressLevelData(
    'Neutral',
    Color(0xFFB79ED6),
    _BlobShape.circle,
    _BlobMood.neutral,
  ),
  _StressLevelData(
    'Mild',
    Color(0xFF7FC98A),
    _BlobShape.blob,
    _BlobMood.content,
  ),
  _StressLevelData(
    'Calm',
    Color(0xFF7AAEE8),
    _BlobShape.drop,
    _BlobMood.sleepy,
  ),
];

class _Step4StressLevel extends StatefulWidget {
  final int selected; // 0 = Extreme ... 4 = Calm
  final ValueChanged<int> onChanged;
  final VoidCallback onNext;
  const _Step4StressLevel({
    required this.selected,
    required this.onChanged,
    required this.onNext,
  });

  @override
  State<_Step4StressLevel> createState() => _Step4StressLevelState();
}

class _Step4StressLevelState extends State<_Step4StressLevel>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  final GlobalKey _trackKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(
      begin: 0.9,
      end: 1.15,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _handleDrag(Offset globalPos) {
    final box = _trackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final local = box.globalToLocal(globalPos);
    final h = box.size.height;
    final t = (local.dy / h).clamp(0.0, 1.0);
    final idx = (t * (_stressLevels.length - 1)).round().clamp(
      0,
      _stressLevels.length - 1,
    );
    if (idx != widget.selected) {
      HapticFeedback.selectionClick();
      widget.onChanged(idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28.0),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _StepLabel(step: '4', total: '4'),
          const SizedBox(height: 20),
          Text(
            'How would you rate your\nstress level?',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "This helps us tailor tips and reminders\nto how you're really feeling.",
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: BloomColors.textMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GestureDetector(
              onVerticalDragUpdate: (d) => _handleDrag(d.globalPosition),
              onTapUp: (d) => _handleDrag(d.globalPosition),
              behavior: HitTestBehavior.opaque,
              child: Column(
                key: _trackKey,
                children: List.generate(_stressLevels.length, (i) {
                  final data = _stressLevels[i];
                  final isSel = i == widget.selected;
                  return Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Label
                        SizedBox(
                          width: 66,
                          child: Text(
                            data.label,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: isSel
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSel
                                  ? BloomColors.textDark
                                  : BloomColors.textMuted.withOpacity(0.6),
                            ),
                          ),
                        ),
                        // Track segment
                        Expanded(
                          child: Center(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  height: 4,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4),
                                    color: i <= widget.selected
                                        ? data.color.withOpacity(0.9)
                                        : const Color(0xFFEDE3F2),
                                  ),
                                ),
                                if (isSel)
                                  AnimatedBuilder(
                                    animation: _pulseAnim,
                                    builder: (context, child) =>
                                        Transform.scale(
                                          scale: _pulseAnim.value,
                                          child: child,
                                        ),
                                    child: Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: data.color.withOpacity(0.25),
                                      ),
                                    ),
                                  ),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: isSel ? 22 : 12,
                                  height: isSel ? 22 : 12,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border: Border.all(
                                      color: data.color,
                                      width: isSel ? 4 : 2,
                                    ),
                                    boxShadow: isSel
                                        ? [
                                            BoxShadow(
                                              color: data.color.withOpacity(
                                                0.4,
                                              ),
                                              blurRadius: 10,
                                              offset: const Offset(0, 3),
                                            ),
                                          ]
                                        : [],
                                  ),
                                  child: isSel
                                      ? Center(
                                          child: Icon(
                                            Icons.swap_vert_rounded,
                                            size: 12,
                                            color: data.color,
                                          ),
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Blob emoji
                        AnimatedScale(
                          scale: isSel ? 1.15 : 0.9,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutBack,
                          child: _BlobEmoji(
                            shape: data.shape,
                            mood: data.mood,
                            color: isSel ? data.color : const Color(0xFFE0DCE6),
                            size: 44,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _InsightBadge(
            icon: Icons.spa_outlined,
            text: "We'll use this to suggest calming rituals on tougher days.",
          ),
          const SizedBox(height: 20),
          BloomDarkButton(
            label: "Let's bloom! \u{1F338}",
            onPressed: widget.onNext,
            height: 54,
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: widget.onNext,
            child: Text(
              'Skip',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: BloomColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// BLOB EMOJI — playful hand-drawn style faces
// ─────────────────────────────────────────────────────────────────
enum _BlobShape { spiky, wavy, circle, blob, drop }

enum _BlobMood { angry, worried, neutral, content, sleepy }

class _BlobEmoji extends StatelessWidget {
  final _BlobShape shape;
  final _BlobMood mood;
  final Color color;
  final double size;
  const _BlobEmoji({
    required this.shape,
    required this.mood,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BlobPainter(shape: shape, mood: mood, color: color),
      ),
    );
  }
}

class _BlobPainter extends CustomPainter {
  final _BlobShape shape;
  final _BlobMood mood;
  final Color color;
  _BlobPainter({required this.shape, required this.mood, required this.color});

  Path _blobPath(Size size) {
    final w = size.width, h = size.height;
    final path = Path();
    switch (shape) {
      case _BlobShape.spiky:
        final pts = <Offset>[
          Offset(w * 0.5, h * 0.02),
          Offset(w * 0.62, h * 0.22),
          Offset(w * 0.90, h * 0.18),
          Offset(w * 0.78, h * 0.42),
          Offset(w * 0.98, h * 0.58),
          Offset(w * 0.74, h * 0.66),
          Offset(w * 0.80, h * 0.92),
          Offset(w * 0.5, h * 0.78),
          Offset(w * 0.22, h * 0.94),
          Offset(w * 0.24, h * 0.68),
          Offset(w * 0.02, h * 0.56),
          Offset(w * 0.20, h * 0.40),
          Offset(w * 0.10, h * 0.20),
          Offset(w * 0.38, h * 0.24),
        ];
        path.moveTo(pts.first.dx, pts.first.dy);
        for (final p in pts.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
        path.close();
        break;
      case _BlobShape.wavy:
        path.moveTo(w * 0.5, h * 0.05);
        path.cubicTo(w * 0.78, h * 0.0, w * 0.98, h * 0.28, w * 0.92, h * 0.5);
        path.cubicTo(w * 1.02, h * 0.7, w * 0.86, h * 0.96, w * 0.62, h * 0.92);
        path.cubicTo(w * 0.5, h * 1.05, w * 0.22, h * 1.0, w * 0.2, h * 0.8);
        path.cubicTo(w * -0.02, h * 0.68, w * 0.0, h * 0.34, w * 0.2, h * 0.22);
        path.cubicTo(w * 0.22, h * 0.02, w * 0.4, h * 0.0, w * 0.5, h * 0.05);
        path.close();
        break;
      case _BlobShape.circle:
        path.addOval(Rect.fromLTWH(0, 0, w, h));
        break;
      case _BlobShape.blob:
        path.moveTo(w * 0.5, h * 0.02);
        path.cubicTo(w * 0.82, h * 0.0, w * 1.0, h * 0.30, w * 0.96, h * 0.55);
        path.cubicTo(w * 1.0, h * 0.82, w * 0.74, h * 1.0, w * 0.48, h * 0.98);
        path.cubicTo(w * 0.2, h * 1.0, w * 0.0, h * 0.78, w * 0.04, h * 0.5);
        path.cubicTo(w * 0.0, h * 0.24, w * 0.2, h * 0.02, w * 0.5, h * 0.02);
        path.close();
        break;
      case _BlobShape.drop:
        path.moveTo(w * 0.5, h * 0.04);
        path.cubicTo(w * 0.72, h * 0.02, w * 0.86, h * 0.2, w * 0.84, h * 0.4);
        path.cubicTo(w * 1.02, h * 0.46, w * 1.0, h * 0.78, w * 0.8, h * 0.86);
        path.cubicTo(
          w * 0.76,
          h * 1.02,
          w * 0.34,
          h * 1.04,
          w * 0.24,
          h * 0.88,
        );
        path.cubicTo(
          w * 0.02,
          h * 0.86,
          w * -0.04,
          h * 0.56,
          w * 0.16,
          h * 0.42,
        );
        path.cubicTo(w * 0.1, h * 0.2, w * 0.3, h * 0.02, w * 0.5, h * 0.04);
        path.close();
        break;
    }
    return path;
  }

  void _paintFace(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final eyeColor = Colors.black.withOpacity(0.75);
    final strokePaint = Paint()
      ..color = eyeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;
    final dotPaint = Paint()..color = eyeColor;

    final leftEye = Offset(w * 0.36, h * 0.44);
    final rightEye = Offset(w * 0.64, h * 0.44);

    switch (mood) {
      case _BlobMood.angry:
        canvas.drawLine(
          Offset(w * 0.28, h * 0.32),
          Offset(w * 0.42, h * 0.38),
          strokePaint,
        );
        canvas.drawLine(
          Offset(w * 0.72, h * 0.32),
          Offset(w * 0.58, h * 0.38),
          strokePaint,
        );
        canvas.drawCircle(leftEye, w * 0.045, dotPaint);
        canvas.drawCircle(rightEye, w * 0.045, dotPaint);
        final mouth = Path()
          ..moveTo(w * 0.34, h * 0.62)
          ..lineTo(w * 0.42, h * 0.7)
          ..lineTo(w * 0.5, h * 0.62)
          ..lineTo(w * 0.58, h * 0.7)
          ..lineTo(w * 0.66, h * 0.62);
        canvas.drawPath(mouth, strokePaint);
        break;
      case _BlobMood.worried:
        canvas.drawCircle(leftEye, w * 0.05, dotPaint);
        canvas.drawCircle(rightEye, w * 0.05, dotPaint);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * 0.36, h * 0.32), radius: w * 0.06),
          math.pi * 1.1,
          math.pi * 0.6,
          false,
          strokePaint,
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * 0.64, h * 0.32), radius: w * 0.06),
          math.pi * 1.3,
          math.pi * 0.6,
          false,
          strokePaint,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.66),
            width: w * 0.14,
            height: h * 0.1,
          ),
          dotPaint,
        );
        break;
      case _BlobMood.neutral:
        canvas.drawCircle(leftEye, w * 0.045, dotPaint);
        canvas.drawCircle(rightEye, w * 0.045, dotPaint);
        canvas.drawLine(
          Offset(w * 0.36, h * 0.64),
          Offset(w * 0.64, h * 0.64),
          strokePaint,
        );
        break;
      case _BlobMood.content:
        canvas.drawCircle(leftEye, w * 0.045, dotPaint);
        canvas.drawCircle(rightEye, w * 0.045, dotPaint);
        final smile = Path()
          ..moveTo(w * 0.34, h * 0.6)
          ..quadraticBezierTo(w * 0.5, h * 0.76, w * 0.66, h * 0.6);
        canvas.drawPath(smile, strokePaint);
        break;
      case _BlobMood.sleepy:
        final leftArc = Path()
          ..moveTo(w * 0.28, h * 0.44)
          ..quadraticBezierTo(w * 0.36, h * 0.34, w * 0.44, h * 0.44);
        final rightArc = Path()
          ..moveTo(w * 0.56, h * 0.44)
          ..quadraticBezierTo(w * 0.64, h * 0.34, w * 0.72, h * 0.44);
        canvas.drawPath(leftArc, strokePaint);
        canvas.drawPath(rightArc, strokePaint);
        final smile = Path()
          ..moveTo(w * 0.36, h * 0.6)
          ..quadraticBezierTo(w * 0.5, h * 0.72, w * 0.64, h * 0.6);
        canvas.drawPath(smile, strokePaint);
        break;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _blobPath(size);
    final fillPaint = Paint()..color = color;
    canvas.drawPath(path, fillPaint);
    _paintFace(canvas, size);
  }

  @override
  bool shouldRepaint(_BlobPainter old) =>
      old.shape != shape || old.mood != mood || old.color != color;
}

// ─────────────────────────────────────────────────────────────────
// STEP 5 — Date of Birth
// ─────────────────────────────────────────────────────────────────
class _Step5DOB extends StatefulWidget {
  final DateTime selected;
  final ValueChanged<DateTime> onChanged;
  final VoidCallback onNext;

  const _Step5DOB({
    required this.selected,
    required this.onChanged,
    required this.onNext,
  });

  @override
  State<_Step5DOB> createState() => _Step5DOBState();
}

class _Step5DOBState extends State<_Step5DOB> {
  bool _is18Plus = false;

  void _handleFinish(BuildContext context) {
    final ageInDays = DateTime.now().difference(widget.selected).inDays;
    final ageInYears = ageInDays / 365.25;

    if (ageInYears >= 18 && !_is18Plus) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Confirm Age',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600),
          ),
          content: Text(
            'Your date of birth indicates you are 18 or older, but you didn\'t check the box. Are you 18 or older?',
            style: GoogleFonts.inter(color: BloomColors.textDark),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('No', style: GoogleFonts.inter(color: BloomColors.textMuted)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() => _is18Plus = true);
                widget.onNext();
              },
              child: Text('Yes, I am', style: GoogleFonts.inter(color: BloomColors.primary, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    } else {
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _StepLabel(step: '5', total: '5'),
          const SizedBox(height: 16),
          Text(
            'When is your birthday?',
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We use this to tailor content and insights to your life stage.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: BloomColors.textMuted,
            ),
          ),
          const SizedBox(height: 32),
          
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: widget.selected,
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: BloomColors.primary,
                                onPrimary: Colors.white,
                                onSurface: BloomColors.textDark,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null && picked != widget.selected) {
                        widget.onChanged(picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: BloomColors.primary.withValues(alpha: 0.3)),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: BloomColors.primary.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cake_outlined, color: BloomColors.primary),
                          const SizedBox(width: 12),
                          Text(
                            "${widget.selected.year}-${widget.selected.month.toString().padLeft(2, '0')}-${widget.selected.day.toString().padLeft(2, '0')}",
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: BloomColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Checkbox(
                        value: _is18Plus,
                        onChanged: (val) {
                          setState(() {
                            _is18Plus = val ?? false;
                          });
                        },
                        activeColor: BloomColors.primary,
                      ),
                      Text(
                        'I am 18 years or older',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),
          _InsightBadge(
            icon: Icons.shield_outlined,
            text: 'Your data is private and used only to personalize your experience.',
          ),
          const SizedBox(height: 14),
          BloomDarkButton(
            label: 'Finish',
            onPressed: () => _handleFinish(context),
            height: 54,
          ),
          const SizedBox(height: 26),
        ],
      ),
    );
  }
}
