import 'dart:async';
import 'package:flutter/material.dart';

import '../../models/pregnancy_week_detail.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';

import 'week_detail/theme/week_detail_theme.dart';
import 'week_detail/painters/week_detail_painters.dart';
import 'week_detail/widgets/week_detail_sections.dart';

class WeekDetailScreen extends StatefulWidget {
  final BloomState state;
  final int week;
  const WeekDetailScreen({Key? key, required this.state, required this.week})
    : super(key: key);
  @override
  State<WeekDetailScreen> createState() => _WeekDetailScreenState();
}

class _WeekDetailScreenState extends State<WeekDetailScreen> {
  PregnancyWeekDetail? _detail;
  bool _loading = true;
  final Map<String, bool> _checkedItems = {};
  final Map<String, bool> _cartItems = {};
  int _visibleCount = 0;
  bool _revealStarted = false;
  Timer? _revealTimer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final detail = await widget.state.fetchWeekDetail(widget.week);
    if (mounted) {
      setState(() {
        _detail = detail;
        _loading = false;
      });
    }
  }

  void _startReveal(int total) {
    if (_revealStarted || total <= 0) return;
    _revealStarted = true;
    _revealTimer = Timer.periodic(const Duration(milliseconds: 65), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _visibleCount++);
      if (_visibleCount >= total) t.cancel();
    });
  }

  Widget _reveal(int index, Widget child) {
    final visible = index < _visibleCount;
    return AnimatedSlide(
      offset: visible ? Offset.zero : const Offset(0, 0.08),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 420),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimesterColor = TrimesterHelper.colorForWeek(widget.week);
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      body: _loading
          ? Center(child: CircularProgressIndicator(color: trimesterColor))
          : _detail == null
          ? _buildEmpty()
          : _buildContent(),
    );
  }

  Widget _buildEmpty() {
    final trimesterColor = TrimesterHelper.colorForWeek(widget.week);
    return CustomScrollView(
      slivers: [
        _WeekDetailAppBar(
          week: widget.week,
          trimesterColor: trimesterColor,
          trimesterLabel: TrimesterHelper.labelForWeek(widget.week),
          fruitEmoji: null,
        ),
        SliverFillRemaining(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('📋', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 16),
                Text(
                  'No details yet for Week ${widget.week}',
                  style: AppTextStyles.sf(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Check back soon — our team is adding content!',
                  style: AppTextStyles.sf(color: BloomColors.textMuted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    final d = _detail!;
    final trimesterColor = TrimesterHelper.colorForWeek(widget.week);
    final trimesterLight = TrimesterHelper.lightForWeek(widget.week);

    final children = <Widget>[
      SizeCard(
        week: widget.week,
        detail: d,
        trimesterColor: trimesterColor,
        trimesterLight: trimesterLight,
      ),
      if (d.overview != null) OverviewCard(text: d.overview!),
      if (d.babyDevelopment != null)
        BabyDevelopmentSection(text: d.babyDevelopment!, week: widget.week),
      if (d.mothersBody != null) MothersBodySection(text: d.mothersBody!),
      if (d.hormones != null) HormonesSection(text: d.hormones!),
      if (d.symptoms.isNotEmpty) SymptomsSection(items: d.symptoms),
      if (d.nutrition != null) NutritionSection(text: d.nutrition!),
      if (d.exercise != null)
        BulletSection(
          title: 'Exercise',
          text: d.exercise!,
          color: const Color(0xFF5BA4CF),
          emoji: '🏃',
        ),
      if (d.sleep != null) SleepSection(text: d.sleep!),
      if (d.mentalHealth != null)
        MentalHealthSection(text: d.mentalHealth!, week: widget.week),
      if (d.lifestyle != null)
        BulletSection(
          title: 'Lifestyle',
          text: d.lifestyle!,
          color: const Color(0xFF6BCB9B),
          emoji: '🌿',
        ),
      if (d.medicalCare != null)
        MedicalCareSection(
          text: d.medicalCare!,
          color: const Color(0xFF5BA4CF),
          checkedItems: _checkedItems,
          week: widget.week,
        ),
      if (d.checklist.isNotEmpty)
        ChecklistSection(
          title: 'Checklist',
          items: d.checklist,
          color: const Color(0xFF6BCB9B),
          checkedItems: _checkedItems,
        ),
      if (d.shopping.isNotEmpty)
        ShoppingSection(
          title: 'Shopping List',
          items: d.shopping,
          color: const Color(0xFFB07FD4),
          cartItems: _cartItems,
        ),
      if (d.partnerTips != null)
        BulletSection(
          title: 'Partner Tips',
          text: d.partnerTips!,
          color: const Color(0xFF6BBFB5),
          emoji: '🤝',
        ),
      if (d.mythVsFact.isNotEmpty) MythFactSection(items: d.mythVsFact),
      if (d.redFlags.isNotEmpty) RedFlagsSection(items: d.redFlags),
      if (d.references.isNotEmpty) ReferencesSection(items: d.references),
      if (d.specialConditions != null)
        BulletSection(
          title: 'Special Conditions',
          text: d.specialConditions!,
          color: const Color(0xFFFF9950),
          emoji: '⚠️',
        ),
      if (widget.state.isAdult && d.sexAndIntimacy != null)
        BulletSection(
          title: 'Sex & Intimacy',
          text: d.sexAndIntimacy!,
          color: const Color(0xFFFF7E98),
          emoji: '💑',
        ),
    ];

    _startReveal(children.length);

    return CustomScrollView(
      slivers: [
        _WeekDetailAppBar(
          week: widget.week,
          trimesterColor: trimesterColor,
          trimesterLabel: TrimesterHelper.labelForWeek(widget.week),
          fruitEmoji: d.fruitEmoji,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _reveal(index, children[index]),
              childCount: children.length,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Local App Bar ──────────────────────────────────────────────────────────

class _WeekDetailAppBar extends StatelessWidget {
  final int week;
  final Color trimesterColor;
  final String trimesterLabel;
  final String? fruitEmoji;
  const _WeekDetailAppBar({
    required this.week,
    required this.trimesterColor,
    required this.trimesterLabel,
    this.fruitEmoji,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 230,
      pinned: true,
      backgroundColor: trimesterColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'Week $week',
          style: AppTextStyles.sf(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [trimesterColor, trimesterColor.withValues(alpha: 0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: BlobBackgroundPainter()),
              ),
              Center(
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 12),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.5, end: 1.0),
                        duration: const Duration(milliseconds: 650),
                        curve: Curves.elasticOut,
                        builder: (context, value, child) =>
                            Transform.scale(scale: value, child: child),
                        child: Text(
                          fruitEmoji ?? '🤰',
                          style: const TextStyle(fontSize: 56),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          trimesterLabel,
                          style: AppTextStyles.sf(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "You're doing amazing 💫",
                        style: AppTextStyles.sf(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
