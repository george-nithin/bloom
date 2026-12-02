import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/pregnancy_week_detail.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';

import 'week_detail/theme/week_detail_theme.dart';
import 'week_detail/sections/partner_tips_section.dart';
import 'week_detail/sections/special_conditions_section.dart';
import 'week_detail/widgets/week_detail_sections.dart';
import 'package:provider/provider.dart';

// ─── Screen ──────────────────────────────────────────────────────────────────

class WeekDetailScreen extends StatefulWidget {
  final int week;
  final int initialTab;
  const WeekDetailScreen({Key? key, required this.week, this.initialTab = 0})
      : super(key: key);

  @override
  State<WeekDetailScreen> createState() => _WeekDetailScreenState();
}

class _WeekDetailScreenState extends State<WeekDetailScreen>
    with TickerProviderStateMixin {
  PregnancyWeekDetail? _detail;
  bool _loading = true;
  bool _hasError = false;
  final Map<String, bool> _checkedItems = {};
  final Map<String, bool> _cartItems = {};

  // Tab state
  late int _selectedTab;

  static const _tabs = [
    _TabItem(icon: Icons.child_care, label: 'Baby'),
    _TabItem(icon: Icons.pregnant_woman, label: 'Mom'),
    _TabItem(icon: Icons.spa, label: 'Wellness'),
    _TabItem(icon: Icons.checklist, label: 'Plan'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() { _loading = true; _hasError = false; });
    try {
      final detail =
          await context.read<BloomState>().fetchWeekDetail(widget.week);
      if (mounted) {
        setState(() {
          _detail = detail;
          _loading = false;
          _hasError = detail == null;
        });
      }
    } catch (e) {
      debugPrint('WeekDetailScreen._load error: $e');
      if (mounted) {
        setState(() {
          _loading = false;
          _hasError = true;
        });
      }
    }
  }

  void _switchTab(int index) {
    if (index == _selectedTab) return;
    setState(() => _selectedTab = index);
  }

  // ─── Tab content builders ─────────────────────────────────────────────────

  List<Widget> _babyTabContent(PregnancyWeekDetail d, Color tc, Color tl) => [
        // ── Trimester Gradient Hero with 3 Stacked Action Cards ──
        BabyHeroOverview(
          week: widget.week,
          detail: d,
          overviewText: d.overview,
        ),
        if (d.babyDevelopment != null) BabyDevelopmentSection(detail: d),
        if (d.hormones != null) HormonesSection(text: d.hormones!),
        if (d.mythVsFact.isNotEmpty) MythFactSection(items: d.mythVsFact),
        if (d.redFlags.isNotEmpty) RedFlagsSection(items: d.redFlags),
      ];

  List<Widget> _momTabContent(PregnancyWeekDetail d, Color tc) => [
        if (d.mothersBody != null)
          _MothersBodyHeroSection(
            week: widget.week,
            text: d.mothersBody!,
            color: tc,
          ),
        if (d.symptoms.isNotEmpty) SymptomsSection(items: d.symptoms),
        if (d.mentalHealth != null)
          MentalHealthSection(text: d.mentalHealth!, week: widget.week),
        if (d.partnerTips != null)
          PartnerTipsSection(text: d.partnerTips!),
        if (d.specialConditions != null)
          SpecialConditionsSection(text: d.specialConditions!),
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
          NutritionSection(
            text: d.nutrition!,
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
          LifestyleSection(
            text: d.lifestyle!,
            color: const Color(0xFF6BCB9B),
            week: widget.week,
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
            icon: Icons.checklist,
            message: 'No plan items for this week yet.',
          ),
      ];

  // ─── Main build ───────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final trimesterColor = TrimesterHelper.colorForWeek(widget.week);

    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: BloomColors.textDark,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Week ${widget.week}',
          style: GoogleFonts.roboto(
            color: BloomColors.textDark,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56.0),
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: List.generate(_tabs.length, (i) {
                  final tab = _tabs[i];
                  final isSelected = i == _selectedTab;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _switchTab(i),
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : [],
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              tab.icon,
                              size: 16,
                              color: isSelected
                                  ? BloomColors.textDark
                                  : Colors.grey.shade500,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tab.label,
                              style: GoogleFonts.roboto(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected
                                    ? BloomColors.textDark
                                    : Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: trimesterColor))
          : _detail == null
              ? _buildEmpty()
              : _buildContent(),
    );
  }

  Widget _buildEmpty() {
    final trimesterColor = TrimesterHelper.colorForWeek(widget.week);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _hasError ? '⚠️' : '📋',
              style: const TextStyle(fontSize: 56),
            ),
            const SizedBox(height: 16),
            Text(
              _hasError
                  ? 'Couldn\'t load Week ${widget.week}'
                  : 'No details yet for Week ${widget.week}',
              style: AppTextStyles.sf(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: BloomColors.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _hasError
                  ? 'Please check your connection and try again.'
                  : 'Check back soon — our team is adding content!',
              style: AppTextStyles.sf(color: BloomColors.textMuted),
              textAlign: TextAlign.center,
            ),
            if (_hasError) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: trimesterColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ],
        ),
      ),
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

    if (sections.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
        children: [
          _EmptyTabPlaceholder(
            icon: _tabs[_selectedTab].icon,
            message: 'No ${_tabs[_selectedTab].label} info for this week yet.',
          ),
        ],
      );
    }

    // Baby tab: first item is the full-bleed hero — no horizontal padding on
    // the ListView; each subsequent section gets its own horizontal padding.
    if (_selectedTab == 0) {
      return ListView(
        padding: const EdgeInsets.only(bottom: 48),
        children: [
          sections[0], // BabyHeroOverview — full-bleed, no extra padding
          ...sections.skip(1).map(
                (s) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: s,
                ),
              ),
        ],
      );
    }

    // All other tabs keep the standard padding.
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
      children: sections,
    );
  }
}

// ─── Mother's Body Hero Section ──────────────────────────────────────────────

class _MothersBodyHeroSection extends StatelessWidget {
  final int week;
  final String text;
  final Color color;

  const _MothersBodyHeroSection({
    required this.week,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Text(
              "What's happening to your body in Week $week?",
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color.withValues(alpha: 0.9),
                height: 1.2,
              ),
            ),
          ),
          // Illustration slot
          SizedBox(
            height: 180,
            child: Image.asset(
              'assets/images/pregnancy/moms_body/week_$week.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.pregnant_woman_rounded,
                        size: 64,
                        color: color.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Illustration coming soon',
                        style: TextStyle(
                          fontSize: 12,
                          color: color.withValues(alpha: 0.6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                text,
                style: AppTextStyles.sf(fontSize: 14, height: 1.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Empty Placeholder ────────────────────────────────────────────────────────

class _EmptyTabPlaceholder extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyTabPlaceholder({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 52, color: BloomColors.textMuted),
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
  final IconData icon;
  final String label;
  const _TabItem({required this.icon, required this.label});
}
