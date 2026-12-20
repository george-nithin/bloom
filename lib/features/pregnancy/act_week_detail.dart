import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/pregnancy_week_detail.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';

import 'week_detail/theme/week_detail_theme.dart';
import 'week_detail/sections/sex_intimacy_section.dart';
import 'week_detail/widgets/bloom_guidance_chat_screen.dart';
import 'week_detail/widgets/week_detail_sections.dart';
import 'week_detail/widgets/week_detail_sheets.dart';

// ─── Screen ──────────────────────────────────────────────────────────────────

class WeekDetailScreen extends StatefulWidget {
  final int week;
  final int initialTab;
  const WeekDetailScreen({super.key, required this.week, this.initialTab = 0});

  @override
  State<WeekDetailScreen> createState() => _WeekDetailScreenState();
}

class _WeekDetailScreenState extends State<WeekDetailScreen>
    with TickerProviderStateMixin {
  late int _currentWeek;
  PregnancyWeekDetail? _detail;
  bool _loading = true;
  bool _hasError = false;
  final Map<String, bool> _checkedItems = {};
  final Map<String, bool> _cartItems = {};

  late int _selectedTab;

  static const _tabs = [
    _TabItem(icon: Icons.child_care_rounded, label: 'Baby'),
    _TabItem(icon: Icons.pregnant_woman_rounded, label: 'Mom'),
    _TabItem(icon: Icons.spa_rounded, label: 'Wellness'),
  ];

  @override
  void initState() {
    super.initState();
    _currentWeek = widget.week.clamp(1, 40);
    _selectedTab = widget.initialTab.clamp(0, _tabs.length - 1);
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _hasError = false;
      });
    }
    try {
      final detail =
          await context.read<BloomState>().fetchWeekDetail(_currentWeek);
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

  void _stepWeek(int delta) {
    final next = (_currentWeek + delta).clamp(1, 40);
    if (next == _currentWeek) return;
    setState(() => _currentWeek = next);
    _load();
  }

  void _selectWeek(int week) {
    final next = week.clamp(1, 40);
    if (next == _currentWeek) return;
    setState(() => _currentWeek = next);
    _load();
  }

  void _switchTab(int index) {
    if (index == _selectedTab) return;
    setState(() => _selectedTab = index);
  }

  // ─── Tab content builders ─────────────────────────────────────────────────

  List<Widget> _babyTabContent(PregnancyWeekDetail d) => [
        if (d.babyDevelopment != null) BabyDevelopmentSection(detail: d),
        BabyHeroOverview(
          week: _currentWeek,
          detail: d,
          overviewText: d.overview,
          showSizeHero: false,
        ),
        if (d.hormones != null) HormonesSection(text: d.hormones!),
        if (d.mythVsFact.isNotEmpty) MythFactSection(items: d.mythVsFact),
        if (d.redFlags.isNotEmpty) RedFlagsSection(items: d.redFlags),
      ];

  List<Widget> _momTabContent(PregnancyWeekDetail d, Color tc) {
    final guideTiles = <Widget>[
      if (d.mentalHealth != null &&
          parseGuidanceMessages(d.mentalHealth!).isNotEmpty)
        Builder(
          builder: (ctx) {
            final tips = parseGuidanceMessages(d.mentalHealth!);
            return BloomGuidanceGridTile(
              key: const ValueKey('mental_health_chat_card'),
              title: 'Mental Health',
              subtitle: tips.first,
              icon: Icons.psychology_rounded,
              messageCount: tips.length,
              theme: BloomGuidanceTheme.mentalHealth,
              onTap: () => openBloomGuidanceChat(
                ctx,
                title: 'Mental Health',
                headerTag: 'Week $_currentWeek\nMind & Mood',
                subtitle:
                    'Gentle emotional support and grounding tips tailored for Week $_currentWeek.',
                icon: Icons.psychology_rounded,
                messages: tips,
                theme: BloomGuidanceTheme.mentalHealth,
                bottomActionLabel: 'Book specialist',
                onBottomAction: () {
                  Navigator.of(ctx).pop();
                  showModalBottomSheet<void>(
                    context: ctx,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (_) => TherapyBookingSheet(week: _currentWeek),
                  );
                },
              ),
            );
          },
        ),
      if (d.partnerTips != null &&
          parseGuidanceMessages(d.partnerTips!).isNotEmpty)
        Builder(
          builder: (ctx) {
            final tips = parseGuidanceMessages(d.partnerTips!);
            return BloomGuidanceGridTile(
              key: const ValueKey('partner_tips_chat_card'),
              title: 'Partner Tips',
              subtitle: tips.first,
              icon: Icons.handshake_rounded,
              messageCount: tips.length,
              theme: BloomGuidanceTheme.partnerTips,
              onTap: () => openBloomGuidanceChat(
                ctx,
                title: 'Partner Tips',
                headerTag: 'Bloom Guide\nFor Your Partner',
                subtitle:
                    'Thoughtful ways to stay connected and supportive together this week.',
                icon: Icons.handshake_rounded,
                messages: tips,
                theme: BloomGuidanceTheme.partnerTips,
              ),
            );
          },
        ),
      if (d.specialConditions != null &&
          parseGuidanceMessages(d.specialConditions!).isNotEmpty)
        Builder(
          builder: (ctx) {
            final notes = parseGuidanceMessages(d.specialConditions!);
            return BloomGuidanceGridTile(
              key: const ValueKey('special_conditions_chat_card'),
              title: 'Special Conditions',
              subtitle: notes.first,
              icon: Icons.health_and_safety_rounded,
              messageCount: notes.length,
              theme: BloomGuidanceTheme.specialConditions,
              onTap: () => openBloomGuidanceChat(
                ctx,
                title: 'Special Conditions',
                headerTag: 'Week $_currentWeek\nCare Guide',
                subtitle:
                    'Key health conditions to keep in mind and discuss with your provider.',
                icon: Icons.health_and_safety_rounded,
                messages: notes,
                theme: BloomGuidanceTheme.specialConditions,
              ),
            );
          },
        ),
      if (d.lifestyle != null &&
          parseGuidanceMessages(d.lifestyle!).isNotEmpty)
        Builder(
          builder: (ctx) {
            final tips = parseGuidanceMessages(d.lifestyle!);
            return BloomGuidanceGridTile(
              key: const ValueKey('lifestyle_chat_card'),
              title: 'Lifestyle',
              subtitle: tips.first,
              icon: Icons.spa_rounded,
              messageCount: tips.length,
              theme: BloomGuidanceTheme.lifestyle,
              onTap: () => openBloomGuidanceChat(
                ctx,
                title: 'Lifestyle',
                headerTag: 'Week $_currentWeek\nDaily Habits',
                subtitle:
                    'Simple everyday adjustments to help you feel balanced and comfortable.',
                icon: Icons.spa_rounded,
                messages: tips,
                theme: BloomGuidanceTheme.lifestyle,
              ),
            );
          },
        ),
    ];

    return [
      if (d.mothersBody != null)
        _MothersBodyHeroSection(
          week: _currentWeek,
          text: d.mothersBody!,
          color: tc,
          onSelectWeek: _selectWeek,
        ),
      if (d.symptoms.isNotEmpty) SymptomsSection(items: d.symptoms),
      if (d.mentalHealth != null)
        MentalHealthSection(
          text: d.mentalHealth!,
          week: _currentWeek,
          showTipsCard: false,
        ),
      if (guideTiles.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 2, 4, 10),
          child: Text(
            'Weekly Guides',
            style: GoogleFonts.roboto(
              fontSize: 17.5,
              fontWeight: FontWeight.w800,
              color: BloomColors.textDark,
              letterSpacing: -0.3,
            ),
          ),
        ),
        GridView(
          key: const ValueKey('mom_guides_2x2_grid'),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 192,
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: guideTiles,
        ),
        const SizedBox(height: 14),
      ],
      if (context.read<BloomState>().isAdult && d.sexAndIntimacy != null)
        SexIntimacySection(text: d.sexAndIntimacy!, week: _currentWeek),
    ];
  }

  List<Widget> _wellnessTabContent(PregnancyWeekDetail d) => [
        if (d.nutrition != null)
          NutritionSection(text: d.nutrition!, week: _currentWeek),
        if (d.exercise != null)
          BulletSection(
            title: 'Exercise & Movement',
            text: d.exercise!,
            color: const Color(0xFF4CA89E),
            icon: Icons.directions_run_rounded,
          ),
        if (d.sleep != null) SleepSection(text: d.sleep!),
        if (d.medicalCare != null)
          MedicalCareSection(
            text: d.medicalCare!,
            color: const Color(0xFF5BA4CF),
            checkedItems: _checkedItems,
            week: _currentWeek,
          ),
      ];

  List<Widget> _planTabContent(PregnancyWeekDetail d) => [
        if (d.checklist.isNotEmpty)
          ChecklistSection(
            title: 'Weekly Checklist',
            items: d.checklist,
            color: const Color(0xFF56A86B),
            checkedItems: _checkedItems,
          ),
        if (d.shopping.isNotEmpty)
          ShoppingSection(
            title: 'Essentials & Shopping',
            items: d.shopping,
            color: const Color(0xFF9B6BC9),
            cartItems: _cartItems,
          ),
        if (d.references.isNotEmpty) ReferencesSection(items: d.references),
        if (d.checklist.isEmpty && d.shopping.isEmpty && d.references.isEmpty)
          const _EmptyTabPlaceholder(
            icon: Icons.checklist_rounded,
            message: 'No plan items for this week yet.',
          ),
      ];

  // ─── Main build ───────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final trimesterColor = TrimesterHelper.colorForWeek(_currentWeek);
    final trimesterLabel = TrimesterHelper.labelForWeek(_currentWeek);
    final progress = (_currentWeek / 40.0).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: BloomColors.textDark,
                size: 16,
              ),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _WeekStepButton(
                key: const ValueKey('prev_week_btn'),
                icon: Icons.chevron_left_rounded,
                enabled: _currentWeek > 1,
                onTap: () => _stepWeek(-1),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [BloomColors.primary, Color(0xFFFF7A90)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds),
                    child: Text(
                      'Week $_currentWeek',
                      style: GoogleFonts.roboto(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  Text(
                    '$trimesterLabel · ${(progress * 100).round()}%',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: BloomColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              _WeekStepButton(
                key: const ValueKey('next_week_btn'),
                icon: Icons.chevron_right_rounded,
                enabled: _currentWeek < 40,
                onTap: () => _stepWeek(1),
              ),
            ],
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(68.0),
          child: Container(
            color: Colors.white,
            child: Column(
              children: [
                // Subtle 40-week linear progress indicator
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 3.5,
                      backgroundColor: const Color(0xFFF6E7EC),
                      valueColor: AlwaysStoppedAnimation<Color>(trimesterColor),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Modern Bloom Pill Segmented Control
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9EFF3),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: BloomColors.primary.withValues(alpha: 0.08),
                      ),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: List.generate(_tabs.length, (i) {
                        final tab = _tabs[i];
                        final isSelected = i == _selectedTab;
                        return Expanded(
                          child: GestureDetector(
                            key: ValueKey('week_detail_tab_${tab.label.toLowerCase()}'),
                            onTap: () => _switchTab(i),
                            behavior: HitTestBehavior.opaque,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? const LinearGradient(
                                        colors: [
                                          BloomColors.primary,
                                          Color(0xFFFF6E9C),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      )
                                    : null,
                                color: isSelected ? null : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: BloomColors.primary
                                              .withValues(alpha: 0.25),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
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
                                    size: 15,
                                    color: isSelected
                                        ? Colors.white
                                        : BloomColors.textMuted,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      tab.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.roboto(
                                        fontSize: 12.5,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? Colors.white
                                            : BloomColors.textMuted,
                                      ),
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
              ],
            ),
          ),
        ),
      ),
      body: _loading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    color: trimesterColor,
                    strokeWidth: 2.8,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Loading Week $_currentWeek...',
                    style: AppTextStyles.sf(
                      fontSize: 13,
                      color: BloomColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : _detail == null
              ? _buildEmpty()
              : _buildContent(),
    );
  }

  Widget _buildEmpty() {
    final trimesterColor = TrimesterHelper.colorForWeek(_currentWeek);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF1E4E8)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: trimesterColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _hasError
                      ? Icons.cloud_off_rounded
                      : Icons.auto_stories_rounded,
                  size: 30,
                  color: trimesterColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _hasError
                    ? 'Couldn\'t load Week $_currentWeek'
                    : 'No details yet for Week $_currentWeek',
                style: AppTextStyles.sf(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: BloomColors.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _hasError
                    ? 'Please check your connection and try again.'
                    : 'Check back soon — our team is adding weekly guidance.',
                style: AppTextStyles.sf(
                  fontSize: 13.5,
                  color: BloomColors.textMuted,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              if (_hasError) ...[
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final d = _detail!;
    final tc = TrimesterHelper.colorForWeek(_currentWeek);

    final tabContents = [
      _babyTabContent(d),
      _momTabContent(d, tc),
      _wellnessTabContent(d),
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

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      child: ListView(
        key: ValueKey('week_${_currentWeek}_tab_$_selectedTab'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
        children: sections,
      ),
    );
  }
}

class _WeekStepButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _WeekStepButton({
    super.key,
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFFFFF0F5) : const Color(0xFFF5F2F3),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled ? BloomColors.primary : const Color(0xFFD0C4C8),
        ),
      ),
    );
  }
}

// ─── Modern Mother's Body Hero Section (Scalloped Badge + Wavy Week Bump) ───

class _MothersBodyHeroSection extends StatelessWidget {
  final int week;
  final String text;
  final Color color;
  final ValueChanged<int>? onSelectWeek;

  const _MothersBodyHeroSection({
    required this.week,
    required this.text,
    required this.color,
    this.onSelectWeek,
  });

  List<int> _visibleWeeks() {
    // 7-week window centered cleanly so the active week sits prominently on the left-center bump
    int start = (week - 1).clamp(1, 34);
    if (week >= 35) start = 34;
    return List.generate(7, (i) => start + i);
  }

  @override
  Widget build(BuildContext context) {
    final weeks = _visibleWeeks();
    final activeIdx = weeks.indexOf(week).clamp(0, weeks.length - 1);
    final bumpFrac = (activeIdx + 0.5) / weeks.length;

    return Container(
      key: const ValueKey('mothers_body_bump_hero'),
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFF2E2E8)),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.07),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Upper Atmospheric Art Canvas with Scalloped Badge & Wavy Cut ─
          SizedBox(
            height: 220,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // Soft pastel blush-lavender background
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFFF5E6F2),
                          Color(0xFFFCEBF3),
                          Color(0xFFFFF3EC),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),

                // Soft glowing organic aura + maternal illustration on the right
                Positioned(
                  right: -12,
                  top: 12,
                  bottom: 6,
                  width: 196,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.9),
                              const Color(0xFFE7C6E8).withValues(alpha: 0.45),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Image.asset(
                          'assets/images/pregnancy/yourbody.webp',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.pregnant_woman_rounded,
                            size: 86,
                            color: BloomColors.primary.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Warm scalloped starburst callout badge on the left (matching reference)
                Positioned(
                  left: 16,
                  top: 34,
                  child: SizedBox(
                    width: 146,
                    height: 146,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(138, 138),
                          painter: _ScallopedBadgePainter(),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 26, 20, 14),
                          child: Text(
                            'How your body is adapting',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.roboto(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.25,
                            ),
                          ),
                        ),
                        // Glowing orb icon perched on top of the scalloped badge
                        Positioned(
                          top: -4,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const RadialGradient(
                                colors: [Color(0xFFFFE0B5), Color(0xFFF4895F)],
                                center: Alignment(-0.2, -0.25),
                                radius: 0.9,
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.75),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFF4895F)
                                      .withValues(alpha: 0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.pregnant_woman_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // White wavy bottom cutout curving up right over the active week bump
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -1,
                  height: 36,
                  child: CustomPaint(
                    painter: _TopWaveCutoutPainter(bumpFrac: bumpFrac),
                  ),
                ),
              ],
            ),
          ),

          // ── Signature Wavy "Bump" Gradient Ribbon + Week Numbers ──────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Column(
              children: [
                SizedBox(
                  height: 46,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _WavyBumpRibbonPainter(bumpFrac: bumpFrac),
                  ),
                ),
                const SizedBox(height: 2),
                // 7 interactive week columns underneath
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(weeks.length, (i) {
                    final w = weeks[i];
                    final isActive = w == week;
                    return Expanded(
                      child: GestureDetector(
                        key: ValueKey('mom_bump_week_$w'),
                        onTap: () => onSelectWeek?.call(w),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          children: [
                            // Small indicator dot
                            Container(
                              width: isActive ? 6 : 3.5,
                              height: isActive ? 6 : 3.5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isActive
                                    ? const Color(0xFFF07B56)
                                    : BloomColors.textMuted
                                        .withValues(alpha: 0.45),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '$w',
                              style: GoogleFonts.roboto(
                                fontSize: isActive ? 28 : 16,
                                fontWeight: isActive
                                    ? FontWeight.w800
                                    : FontWeight.w700,
                                color: isActive
                                    ? const Color(0xFFF07B56)
                                    : BloomColors.textMuted
                                        .withValues(alpha: 0.42),
                                height: 1.0,
                              ),
                            ),
                            if (isActive) ...[
                              const SizedBox(height: 3),
                              Text(
                                'Week',
                                style: GoogleFonts.roboto(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFF07B56),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          // ── Weekly Mother's Body Description ──────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Text(
              text,
              style: AppTextStyles.sf(
                fontSize: 14,
                height: 1.6,
                color: BloomColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws the soft 8-lobe scalloped starburst badge matching the reference.
class _ScallopedBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.47;
    const lobes = 8;
    const steps = 120;

    Path buildScallop(double baseR, double amp) {
      final path = Path();
      for (int i = 0; i <= steps; i++) {
        final theta = (i / steps) * 2 * math.pi;
        final r = baseR + amp * math.cos(lobes * theta);
        final x = center.dx + r * math.cos(theta);
        final y = center.dy + r * math.sin(theta);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      return path;
    }

    final outerPath = buildScallop(outerR, 5.5);
    final rect = Rect.fromCircle(center: center, radius: outerR + 6);

    // Warm apricot → Bloom coral gradient fill
    canvas.drawPath(
      outerPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFC778), Color(0xFFF48562), BloomColors.primary],
          stops: [0.0, 0.58, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );

    // Subtle inner scalloped outline
    final innerPath = buildScallop(outerR - 6, 4.5);
    canvas.drawPath(
      innerPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// White curved cutout along the bottom of the top pastel canvas, rising over [bumpFrac].
class _TopWaveCutoutPainter extends CustomPainter {
  final double bumpFrac;
  const _TopWaveCutoutPainter({required this.bumpFrac});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bumpX = (w * bumpFrac).clamp(w * 0.16, w * 0.84);
    final span = w * 0.16;

    final path = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.62)
      ..lineTo((bumpX - span).clamp(0.0, w), h * 0.62)
      ..cubicTo(
        bumpX - span * 0.52,
        h * 0.62,
        bumpX - span * 0.44,
        h * 0.08,
        bumpX,
        h * 0.08,
      )
      ..cubicTo(
        bumpX + span * 0.44,
        h * 0.08,
        bumpX + span * 0.52,
        h * 0.62,
        (bumpX + span).clamp(0.0, w),
        h * 0.62,
      )
      ..lineTo(w, h * 0.62)
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _TopWaveCutoutPainter oldDelegate) =>
      oldDelegate.bumpFrac != bumpFrac;
}

/// Thick rounded gradient ribbon that arches upward into a smooth "bump" at [bumpFrac].
class _WavyBumpRibbonPainter extends CustomPainter {
  final double bumpFrac;
  const _WavyBumpRibbonPainter({required this.bumpFrac});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final baseY = h * 0.68;
    final peakY = h * 0.28;
    final bumpX = (w * bumpFrac).clamp(w * 0.16, w * 0.84);
    final span = w * 0.16;

    final path = Path()
      ..moveTo(12, baseY)
      ..lineTo((bumpX - span).clamp(12.0, w - 12), baseY)
      ..cubicTo(
        bumpX - span * 0.50,
        baseY,
        bumpX - span * 0.42,
        peakY,
        bumpX,
        peakY,
      )
      ..cubicTo(
        bumpX + span * 0.42,
        peakY,
        bumpX + span * 0.50,
        baseY,
        (bumpX + span).clamp(12.0, w - 12),
        baseY,
      )
      ..lineTo(w - 12, baseY);

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFC5A2D6), // Soft lavender-plum
          Color(0xFFE6789C), // Bloom rose
          Color(0xFFF3895E), // Warm coral
          Color(0xFFFFC168), // Warm golden peach
        ],
        stops: [0.0, 0.36, 0.72, 1.0],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);

    // Subtle 3-bar grip mark on the right side of the ribbon (matching reference)
    final gripX = w * 0.80;
    if ((gripX - bumpX).abs() > span * 0.85) {
      final gripPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(gripX - 4, baseY - 3.5),
        Offset(gripX - 4, baseY + 3.5),
        gripPaint,
      );
      canvas.drawLine(
        Offset(gripX, baseY - 5.5),
        Offset(gripX, baseY + 5.5),
        gripPaint,
      );
      canvas.drawLine(
        Offset(gripX + 4, baseY - 3.5),
        Offset(gripX + 4, baseY + 3.5),
        gripPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavyBumpRibbonPainter oldDelegate) =>
      oldDelegate.bumpFrac != bumpFrac;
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
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF0F5),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: BloomColors.primary),
            ),
            const SizedBox(height: 14),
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
