import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/cycle.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';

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

  int _selectedPeriodLength = 5;
  DateTime _lastPeriodDate = DateTime.now().subtract(const Duration(days: 15));

  bool _heightInCm = true;
  double _selectedHeightCm = 165.0;
  bool _weightInKg = true;
  double _selectedWeightKg = 60.0;

  int _selectedStressLevel = 2; // 0 = Extreme ... 4 = Calm

  void _nextPage() {
    if (_currentPage < 3) {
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
    
    // Create the initial cycle from Step 2
    final cycle = Cycle(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startDate: _lastPeriodDate.toIso8601String().split('T')[0],
      endDate: _lastPeriodDate.add(Duration(days: _selectedPeriodLength - 1)).toIso8601String().split('T')[0],
      periodLength: _selectedPeriodLength,
      createdAt: DateTime.now().toIso8601String(),
    );
    widget.state.addOrUpdateCycle(cycle);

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
              child: _ProgressBar(currentPage: _currentPage, total: 4),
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
            style: GoogleFonts.outfit(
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
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: BloomColors.textMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Center(
              child: _ArcDial(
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
              style: GoogleFonts.outfit(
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
class _ArcDial extends StatefulWidget {
  final int value;
  final int min;
  final int max;
  final Animation<double> pulseAnim;
  final ValueChanged<int> onChanged;

  const _ArcDial({
    required this.value,
    required this.min,
    required this.max,
    required this.pulseAnim,
    required this.onChanged,
  });

  @override
  State<_ArcDial> createState() => _ArcDialState();
}

class _ArcDialState extends State<_ArcDial>
    with SingleTickerProviderStateMixin {
  late AnimationController _numCtrl;
  late Animation<int> _numAnim;
  int _prevVal = 5;

  static const double _startRad = -200 * math.pi / 180;
  static const double _sweepRad = 220 * math.pi / 180;

  @override
  void initState() {
    super.initState();
    _prevVal = widget.value;
    _numCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _numAnim = IntTween(
      begin: widget.value,
      end: widget.value,
    ).animate(_numCtrl);
  }

  @override
  void didUpdateWidget(_ArcDial old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _numAnim = IntTween(
        begin: _prevVal,
        end: widget.value,
      ).animate(CurvedAnimation(parent: _numCtrl, curve: Curves.easeOut));
      _prevVal = widget.value;
      _numCtrl
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _numCtrl.dispose();
    super.dispose();
  }

  double _valToAngle(int val) {
    final t = (val - widget.min) / (widget.max - widget.min);
    return _startRad + t * _sweepRad;
  }

  void _handlePan(DragUpdateDetails d, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final pos = d.localPosition - center;
    double angle = math.atan2(pos.dy, pos.dx);
    if (angle > math.pi / 2) {
      angle -= 2 * math.pi;
    }
    final normalized = (angle - _startRad) / _sweepRad;
    final newVal = (widget.min + normalized * (widget.max - widget.min))
        .round()
        .clamp(widget.min, widget.max);
    if (newVal != widget.value) widget.onChanged(newVal);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(
          constraints.maxWidth,
          math.min(constraints.maxHeight, 300.0),
        );
        final size = Size(side, side);
        return GestureDetector(
          onPanUpdate: (d) => _handlePan(d, size),
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Arc track + progress
                CustomPaint(
                  size: size,
                  painter: _ArcPainter(
                    value: widget.value,
                    min: widget.min,
                    max: widget.max,
                  ),
                ),

                // Tick numbers on arc
                ...List.generate(widget.max - widget.min + 1, (i) {
                  final val = widget.min + i;
                  final angle = _valToAngle(val);
                  final radius = size.width / 2 - 20;
                  final x = size.width / 2 + radius * math.cos(angle);
                  final y = size.height / 2 + radius * math.sin(angle);
                  final isSel = val == widget.value;
                  final isNear = (val - widget.value).abs() <= 1;
                  return Positioned(
                    left: x - 15,
                    top: y - 15,
                    child: GestureDetector(
                      onTap: () => widget.onChanged(val),
                      child: AnimatedScale(
                        scale: isSel ? 1.4 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: isSel
                                ? const LinearGradient(
                                    colors: [
                                      BloomColors.gradientTop,
                                      BloomColors.gradientMid,
                                    ],
                                  )
                                : null,
                            color: isSel
                                ? null
                                : isNear
                                ? BloomColors.primaryLight.withOpacity(0.35)
                                : Colors.transparent,
                          ),
                          child: Center(
                            child: Text(
                              '$val',
                              style: GoogleFonts.outfit(
                                fontSize: isSel ? 11 : 9,
                                fontWeight: isSel
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSel
                                    ? Colors.white
                                    : BloomColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),

                // Center pulsing number
                AnimatedBuilder(
                  animation: widget.pulseAnim,
                  builder: (context, child) => Transform.scale(
                    scale: widget.pulseAnim.value,
                    child: child,
                  ),
                  child: Container(
                    width: 138,
                    height: 138,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [Color(0xFFF5EAF8), Color(0xFFEDD5F0)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: BloomColors.gradientMid.withOpacity(0.25),
                          blurRadius: 30,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: _numAnim,
                          builder: (context, _) => Text(
                            '${_numAnim.value}',
                            style: GoogleFonts.outfit(
                              fontSize: 56,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.textDark,
                              height: 1.0,
                            ),
                          ),
                        ),
                        Text(
                          widget.value == 1 ? 'day' : 'days',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: BloomColors.primary,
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
      },
    );
  }
}

class _ArcPainter extends CustomPainter {
  final int value, min, max;
  _ArcPainter({required this.value, required this.min, required this.max});

  static const double _startRad = -200 * math.pi / 180;
  static const double _sweepRad = 220 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      _startRad,
      _sweepRad,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFE8D5F0),
    );

    final progress = (value - min) / (max - min);
    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [
          BloomColors.gradientTop,
          BloomColors.gradientMid,
          BloomColors.gradientBottom,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawArc(rect, _startRad, progress * _sweepRad, false, progressPaint);

    final thumbAngle = _startRad + progress * _sweepRad;
    final tx = center.dx + radius * math.cos(thumbAngle);
    final ty = center.dy + radius * math.sin(thumbAngle);

    canvas.drawCircle(
      Offset(tx, ty),
      14,
      Paint()
        ..color = BloomColors.gradientMid.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      Offset(tx, ty),
      12,
      Paint()
        ..shader = const LinearGradient(
          colors: [BloomColors.gradientTop, BloomColors.gradientMid],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: Offset(tx, ty), radius: 12)),
    );
    canvas.drawCircle(
      Offset(tx, ty),
      5,
      Paint()..color = Colors.white.withOpacity(0.7),
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.value != value;
}

// ─────────────────────────────────────────────────────────────────
// STEP 2 — Last Period Date (Custom Calendar)
// ─────────────────────────────────────────────────────────────────
class _Step2LastPeriod extends StatefulWidget {
  final DateTime selected;
  final ValueChanged<DateTime> onChanged;
  final VoidCallback onNext;
  const _Step2LastPeriod({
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _StepLabel(step: '2', total: '4'),
          const SizedBox(height: 18),
          Text(
            'When did your last\nperiod start?',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
              height: 1.3,
            ),
          ),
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
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Calendar card
          Expanded(
            child: Container(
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
                            style: GoogleFonts.outfit(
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
                                  style: GoogleFonts.outfit(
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
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: Offset(0.12 * _slideDir, 0),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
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
                            final future = d.isAfter(DateTime.now());
                            return GestureDetector(
                              onTap: future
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
                                    style: GoogleFonts.outfit(
                                      fontSize: 13,
                                      fontWeight: sel || today
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                      color: sel
                                          ? Colors.white
                                          : future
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
              style: GoogleFonts.outfit(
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
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _StepLabel(step: '3', total: '4'),
          const SizedBox(height: 16),
          Text(
            'Help us personalize\nyour experience',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Used for relevant health insights. Always private.',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: BloomColors.textMuted,
            ),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _RulerCard(
                    label: 'Height',
                    icon: Icons.straighten_rounded,
                    displayValue: _hDisplay,
                    unitA: 'cm',
                    unitB: "ft'",
                    activeUnitIsA: widget.heightInCm,
                    onUnitToggle: widget.onHeightUnitToggle,
                    scrollController: _hScroll,
                    itemCount: ((_hMax - _hMin) / _hStep).round() + 1,
                    itemExtent: _itemExtent,
                    selectedIndex: ((widget.heightCm - _hMin) / _hStep).round(),
                    itemBuilder: (i) {
                      final val = _hMin + i * _hStep;
                      return _RulerTick(
                        label: val % 10 == 0 ? '${val.toInt()}' : null,
                        isMajor: val % 10 == 0,
                        isMid: val % 5 == 0,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RulerCard(
                    label: 'Weight',
                    icon: Icons.monitor_weight_outlined,
                    displayValue: _wDisplay,
                    unitA: 'kg',
                    unitB: 'lbs',
                    activeUnitIsA: widget.weightInKg,
                    onUnitToggle: widget.onWeightUnitToggle,
                    scrollController: _wScroll,
                    itemCount: ((_wMax - _wMin) / _wStep).round() + 1,
                    itemExtent: _itemExtent,
                    selectedIndex: ((widget.weightKg - _wMin) / _wStep).round(),
                    itemBuilder: (i) {
                      final val = _wMin + i * _wStep;
                      return _RulerTick(
                        label: val % 10 == 0 ? '${val.toInt()}' : null,
                        isMajor: val % 10 == 0,
                        isMid: val % 5 == 0,
                      );
                    },
                  ),
                ),
              ],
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
              style: GoogleFonts.outfit(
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

class _RulerCard extends StatelessWidget {
  final String label, displayValue, unitA, unitB;
  final IconData icon;
  final bool activeUnitIsA;
  final VoidCallback onUnitToggle;
  final ScrollController scrollController;
  final int itemCount, selectedIndex;
  final double itemExtent;
  final Widget Function(int) itemBuilder;

  const _RulerCard({
    required this.label,
    required this.displayValue,
    required this.icon,
    required this.unitA,
    required this.unitB,
    required this.activeUnitIsA,
    required this.onUnitToggle,
    required this.scrollController,
    required this.itemCount,
    required this.itemExtent,
    required this.selectedIndex,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: BloomColors.gradientTop.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 14),
          Icon(icon, color: BloomColors.primary, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: BloomColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              displayValue,
              key: ValueKey(displayValue),
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: BloomColors.textDark,
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Unit toggle
          GestureDetector(
            onTap: onUnitToggle,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: BloomColors.scaffoldBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: BloomColors.primaryLight.withOpacity(0.5),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    unitA,
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      fontWeight: activeUnitIsA
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: activeUnitIsA
                          ? BloomColors.primary
                          : BloomColors.textMuted,
                    ),
                  ),
                  Text(
                    ' / ',
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      color: BloomColors.textMuted,
                    ),
                  ),
                  Text(
                    unitB,
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      fontWeight: !activeUnitIsA
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: !activeUnitIsA
                          ? BloomColors.primary
                          : BloomColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
              child: Stack(
                children: [
                  ListWheelScrollView.useDelegate(
                    controller: scrollController,
                    itemExtent: itemExtent,
                    physics: const FixedExtentScrollPhysics(),
                    perspective: 0.003,
                    diameterRatio: 3.0,
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: itemCount,
                      builder: (context, i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        color: i == selectedIndex
                            ? BloomColors.gradientTop.withOpacity(0.1)
                            : Colors.transparent,
                        child: itemBuilder(i),
                      ),
                    ),
                  ),
                  // Center highlight
                  IgnorePointer(
                    child: Column(
                      children: [
                        const Spacer(),
                        Container(
                          height: itemExtent,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                BloomColors.gradientTop.withOpacity(0.12),
                                BloomColors.gradientMid.withOpacity(0.06),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                  // Fade top
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 56,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.white, Colors.white.withOpacity(0)],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Fade bottom
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 56,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Colors.white, Colors.white.withOpacity(0)],
                          ),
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

class _RulerTick extends StatelessWidget {
  final String? label;
  final bool isMajor, isMid;
  const _RulerTick({this.label, required this.isMajor, required this.isMid});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 10),
        Container(
          width: isMajor
              ? 26
              : isMid
              ? 16
              : 9,
          height: isMajor
              ? 2.5
              : isMid
              ? 2.0
              : 1.5,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: isMajor
                ? const LinearGradient(
                    colors: [BloomColors.gradientTop, BloomColors.gradientMid],
                  )
                : null,
            color: isMajor
                ? null
                : isMid
                ? BloomColors.primaryLight
                : const Color(0xFFDDD0E8),
          ),
        ),
        const Spacer(),
        if (label != null) ...[
          Text(
            label!,
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ],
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
      style: GoogleFonts.outfit(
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
              style: GoogleFonts.outfit(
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
            style: GoogleFonts.outfit(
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
            style: GoogleFonts.outfit(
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
                            style: GoogleFonts.outfit(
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
              style: GoogleFonts.outfit(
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
