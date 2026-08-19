import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/pregnancy_week_detail.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';

import 'week_detail/theme/week_detail_theme.dart';
import 'week_detail/painters/week_detail_painters.dart';
import 'week_detail/widgets/week_detail_sections.dart';
import 'package:provider/provider.dart';

// ─── Screen ──────────────────────────────────────────────────────────────────

class WeekDetailScreen extends StatefulWidget {
  final int week;
  const WeekDetailScreen({Key? key, required this.week})
      : super(key: key);

  @override
  State<WeekDetailScreen> createState() => _WeekDetailScreenState();
}

class _WeekDetailScreenState extends State<WeekDetailScreen>
    with TickerProviderStateMixin {
  PregnancyWeekDetail? _detail;
  bool _loading = true;
  final Map<String, bool> _checkedItems = {};
  final Map<String, bool> _cartItems = {};

  // Tab state
  int _selectedTab = 0;
  // Nullable to avoid LateInitializationError on hot-reload / early builds
  AnimationController? _tabAnimController;
  Animation<double> _tabFadeAnim = const AlwaysStoppedAnimation(1.0);

  // Reveal timer (kept for SizeCard entry animation)
  int _visibleCount = 0;
  bool _revealStarted = false;
  Timer? _revealTimer;

  static const _tabs = [
    _TabItem(emoji: '👶', label: 'Baby'),
    _TabItem(emoji: '🤰', label: 'Mom'),
    _TabItem(emoji: '🌿', label: 'Wellness'),
    _TabItem(emoji: '📋', label: 'Plan'),
  ];

  @override
  void initState() {
    super.initState();
    final ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _tabAnimController = ctrl;
    _tabFadeAnim = CurvedAnimation(
      parent: ctrl,
      curve: Curves.easeOut,
    );
    ctrl.forward();
    _load();
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    _tabAnimController?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final detail = await context.read<BloomState>().fetchWeekDetail(widget.week);
    if (mounted) {
      setState(() {
        _detail = detail;
        _loading = false;
      });
      _startReveal(1); // just trigger the size card
    }
  }

  void _startReveal(int total) {
    if (_revealStarted || total <= 0) return;
    _revealStarted = true;
    _revealTimer = Timer.periodic(const Duration(milliseconds: 65), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _visibleCount++);
      if (_visibleCount >= total) t.cancel();
    });
  }

  void _switchTab(int index) {
    if (index == _selectedTab) return;
    final ctrl = _tabAnimController;
    if (ctrl == null) {
      setState(() => _selectedTab = index);
      return;
    }
    ctrl.reverse().then((_) {
      if (!mounted) return;
      setState(() => _selectedTab = index);
      ctrl.forward();
    });
  }

  // ─── Tab content builders ─────────────────────────────────────────────────

  List<Widget> _babyTabContent(PregnancyWeekDetail d, Color tc, Color tl) => [
        SizeCard(
          week: widget.week,
          detail: d,
          trimesterColor: tc,
          trimesterLight: tl,
        ),
        if (d.overview != null) OverviewCard(text: d.overview!),
        if (d.babyDevelopment != null)
          _SectionWrapper(
            title: 'Baby Development',
            emoji: '👶',
            color: tc,
            child: _bodyText(d.babyDevelopment!),
          ),
        if (d.hormones != null) HormonesSection(text: d.hormones!),
        if (d.mythVsFact.isNotEmpty) MythFactSection(items: d.mythVsFact),
        if (d.redFlags.isNotEmpty) RedFlagsSection(items: d.redFlags),
      ];

  List<Widget> _momTabContent(PregnancyWeekDetail d, Color tc) => [
        if (d.mothersBody != null)
          _SectionWrapper(
            title: "Mother's Body",
            emoji: '🤰',
            color: tc,
            child: _bodyText(d.mothersBody!),
          ),
        if (d.symptoms.isNotEmpty) SymptomsSection(items: d.symptoms),
        if (d.mentalHealth != null)
          MentalHealthSection(text: d.mentalHealth!, week: widget.week),
        if (d.partnerTips != null)
          BulletSection(
            title: 'Partner Tips',
            text: d.partnerTips!,
            color: const Color(0xFF6BBFB5),
            emoji: '🤝',
          ),
        if (d.specialConditions != null)
          BulletSection(
            title: 'Special Conditions',
            text: d.specialConditions!,
            color: const Color(0xFFFF9950),
            emoji: '⚠️',
          ),
        if (context.read<BloomState>().isAdult && d.sexAndIntimacy != null)
          BulletSection(
            title: 'Sex & Intimacy',
            text: d.sexAndIntimacy!,
            color: const Color(0xFFFF7E98),
            emoji: '💑',
          ),
      ];

  List<Widget> _wellnessTabContent(PregnancyWeekDetail d) => [
        if (d.nutrition != null)
          BulletSection(
            title: 'Nutrition',
            text: d.nutrition!,
            color: const Color(0xFF6BCB9B),
            emoji: '🥗',
          ),
        if (d.exercise != null)
          BulletSection(
            title: 'Exercise',
            text: d.exercise!,
            color: const Color(0xFF5BA4CF),
            emoji: '🏃',
          ),
        if (d.sleep != null) SleepSection(text: d.sleep!),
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
      ];

  List<Widget> _planTabContent(PregnancyWeekDetail d, Color tc) => [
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
        if (d.references.isNotEmpty) ReferencesSection(items: d.references),
        if (d.checklist.isEmpty && d.shopping.isEmpty && d.references.isEmpty)
          _EmptyTabPlaceholder(
            emoji: '📋',
            message: 'No plan items for this week yet.',
          ),
      ];

  // ─── Main build ───────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final trimesterColor = TrimesterHelper.colorForWeek(widget.week);
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      body: _loading
          ? Center(child: CircularProgressIndicator(color: trimesterColor))
          : _detail == null
              ? _buildEmpty(trimesterColor)
              : _buildContent(),
    );
  }

  Widget _buildEmpty(Color trimesterColor) {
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
    final tc = TrimesterHelper.colorForWeek(widget.week);
    final tl = TrimesterHelper.lightForWeek(widget.week);

    final tabContents = [
      _babyTabContent(d, tc, tl),
      _momTabContent(d, tc),
      _wellnessTabContent(d),
      _planTabContent(d, tc),
    ];
    final sections = tabContents[_selectedTab];

    return CustomScrollView(
      slivers: [
        // ── Hero AppBar ──
        _WeekDetailAppBar(
          week: widget.week,
          trimesterColor: tc,
          trimesterLabel: TrimesterHelper.labelForWeek(widget.week),
          fruitEmoji: d.fruitEmoji,
        ),

        // ── Sticky Tab Bar ──
        SliverPersistentHeader(
          pinned: true,
          delegate: _TabBarDelegate(
            tabs: _tabs,
            selectedIndex: _selectedTab,
            color: tc,
            onTap: _switchTab,
          ),
        ),

        // ── Tab content ──
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 48),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              FadeTransition(
                opacity: _tabFadeAnim,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (sections.isEmpty)
                      _EmptyTabPlaceholder(
                        emoji: _tabs[_selectedTab].emoji,
                        message:
                            'No ${_tabs[_selectedTab].label} info for this week yet.',
                      ),
                    ...sections,
                  ],
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  // ── Helpers ──
  Widget _bodyText(String text) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          text,
          style: AppTextStyles.sf(fontSize: 14, height: 1.6),
        ),
      );
}

// ─── Sticky Tab Bar Delegate ──────────────────────────────────────────────────

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final List<_TabItem> tabs;
  final int selectedIndex;
  final Color color;
  final ValueChanged<int> onTap;

  const _TabBarDelegate({
    required this.tabs,
    required this.selectedIndex,
    required this.color,
    required this.onTap});

  @override
  double get minExtent => 72;
  @override
  double get maxExtent => 72;

  @override
  bool shouldRebuild(_TabBarDelegate old) =>
      old.selectedIndex != selectedIndex || old.color != color;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final tab = tabs[i];
          final isSelected = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? color : const Color(0xFFF7F4F2),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withOpacity(0.30),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : [],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(tab.emoji, style: const TextStyle(fontSize: 18)),
                      const SizedBox(height: 2),
                      Text(
                        tab.label,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color:
                              isSelected ? Colors.white : const Color(0xFF888080),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ─── Generic Section Wrapper ──────────────────────────────────────────────────

class _SectionWrapper extends StatelessWidget {
  final String title;
  final String emoji;
  final Color color;
  final Widget child;

  const _SectionWrapper({
    required this.title,
    required this.emoji,
    required this.color,
    required this.child});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.black.withOpacity(0.05),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 20)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2D1B14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

// ─── Empty Placeholder ────────────────────────────────────────────────────────

class _EmptyTabPlaceholder extends StatelessWidget {
  final String emoji;
  final String message;
  const _EmptyTabPlaceholder({required this.emoji, required this.message});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 52)),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.sf(
                fontSize: 14,
                color: BloomColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Tab Item Data ────────────────────────────────────────────────────────────

class _TabItem {
  final String emoji;
  final String label;
  const _TabItem({required this.emoji, required this.label});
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
    this.fruitEmoji});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return SliverAppBar(
      expandedHeight: 220,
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
              colors: [
                trimesterColor,
                trimesterColor.withValues(alpha: 0.72),
              ],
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
                      const SizedBox(height: 8),
                      Text(
                        "You're doing amazing 💫",
                        style: AppTextStyles.sf(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 24),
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
