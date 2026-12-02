import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../models/pregnancy_week_detail.dart';
import '../../../../theme/bloom_theme.dart';

class OverviewCard extends StatefulWidget {
  final String text;
  final PregnancyWeekDetail detail;

  const OverviewCard({Key? key, required this.text, required this.detail}) : super(key: key);

  @override
  State<OverviewCard> createState() => _OverviewCardState();
}

class _OverviewCardState extends State<OverviewCard> {
  int _selectedCategory = 0;

  static const List<_OverviewCategory> _categories = [
    _OverviewCategory(
      label: 'Overview',
      icon: Icons.visibility_rounded,
      pillTag: 'Weekly Glance',
    ),
    _OverviewCategory(
      label: 'Baby',
      icon: Icons.child_care_rounded,
      pillTag: 'Baby Growth',
    ),
    _OverviewCategory(
      label: 'Mom',
      icon: Icons.favorite_rounded,
      pillTag: 'Mother Body',
    ),
    _OverviewCategory(
      label: 'Timeline',
      icon: Icons.wb_sunny_rounded,
      pillTag: 'Timeline',
    ),
    _OverviewCategory(
      label: 'Wellness',
      icon: Icons.spa_rounded,
      pillTag: 'Self Care',
    ),
    _OverviewCategory(
      label: 'Milestone',
      icon: Icons.pan_tool_alt_rounded,
      pillTag: 'Key Milestone',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    final progressPct = (detail.weekNumber / 40.0).clamp(0.0, 1.0);
    final weightPct = ((detail.babyWeightG ?? 0) / 3500.0).clamp(0.05, 1.0);
    final lengthPct = ((detail.babyLengthCm ?? 0) / 51.0).clamp(0.05, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFDFDAFD), // Soft atmospheric lavender header
            Color(0xFFECE7FE),
            Color(0xFFF7F4FF),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: const Color(0xFFD6CEFD).withValues(alpha: 0.7),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C6CE6).withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 18),

          // ── Header Title & Subtitle ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: Color(0xFF4C3886),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'This week at a glance',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2E214D),
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Week ${detail.weekNumber}',
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF5B459B),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // ── Category Icon Bar (like reference image top row) ────────────────
          SizedBox(
            height: 64,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final cat = _categories[i];
                final isSelected = i == _selectedCategory;

                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.85)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: const Color(0xFF6B58A6).withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ]
                          : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          cat.icon,
                          size: 20,
                          color: isSelected
                              ? const Color(0xFF1E1730)
                              : const Color(0xFF77689A),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cat.label,
                          style: GoogleFonts.roboto(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFF1E1730)
                                : const Color(0xFF77689A),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 14),

          // ── The Centerpiece White Porcelain Card (Reference Image Center) ────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Colors.white,
                    Color(0xFFFCFAF7),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
                border: Border.all(
                  color: Colors.white,
                  width: 1.5,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.0, 0.04),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: _buildPerspectiveContent(
                  _selectedCategory,
                  detail,
                  progressPct,
                  weightPct,
                  lengthPct,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Perspective Content View ───────────────────────────────────────────────
  Widget _buildPerspectiveContent(
    int categoryIndex,
    PregnancyWeekDetail detail,
    double progressPct,
    double weightPct,
    double lengthPct,
  ) {
    switch (categoryIndex) {
      case 0:
        return _buildOverviewPerspective(detail);
      case 1:
        return _buildBabyPerspective(detail, weightPct, lengthPct);
      case 2:
        return _buildMomPerspective(detail);
      case 3:
        return _buildTimelinePerspective(detail, progressPct);
      case 4:
        return _buildWellnessPerspective(detail);
      case 5:
        return _buildMilestonePerspective(detail);
      default:
        return _buildOverviewPerspective(detail);
    }
  }

  // ── 0. Overview Perspective ──
  Widget _buildOverviewPerspective(PregnancyWeekDetail detail) {
    final headline = _extractHeadline(widget.text, detail.weekNumber);

    return Column(
      key: const ValueKey('overview_perspective'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Floating Glowing Pill Tag
        _buildGlowingPillTag('Overview'),
        const SizedBox(height: 20),

        // Large Editorial Serif Headline
        Text(
          headline,
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 24,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1E1724),
            height: 1.3,
            letterSpacing: -0.4,
          ),
        ),

        const SizedBox(height: 18),

        // Detailed overview narrative
        Text(
          widget.text,
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 13.5,
            color: const Color(0xFF5A5260),
            height: 1.6,
          ),
        ),

        const SizedBox(height: 22),

        // Quick bottom chips
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (detail.fruitSizeName != null)
              _buildMiniChip(
                icon: detail.fruitEmoji ?? '🥑',
                label: 'Size: ${detail.fruitSizeName}',
                color: const Color(0xFFE8F5E9),
                textColor: const Color(0xFF2E7D32),
              ),
            const SizedBox(width: 8),
            _buildMiniChip(
              icon: '🌱',
              label: 'Trimester ${((detail.weekNumber - 1) ~/ 13) + 1}',
              color: const Color(0xFFEDE7F6),
              textColor: const Color(0xFF512DA8),
            ),
          ],
        ),
      ],
    );
  }

  // ── 1. Baby Perspective ──
  Widget _buildBabyPerspective(
    PregnancyWeekDetail detail,
    double weightPct,
    double lengthPct,
  ) {
    return Column(
      key: const ValueKey('baby_perspective'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildGlowingPillTag('Baby Growth'),
        const SizedBox(height: 20),

        Text(
          'Your baby is the size of a ${detail.fruitSizeName ?? 'sweet little miracle'}',
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 23,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1E1724),
            height: 1.3,
            letterSpacing: -0.3,
          ),
        ),

        const SizedBox(height: 20),

        // Metrics Row
        Row(
          children: [
            Expanded(
              child: _buildMetricMiniCard(
                label: 'WEIGHT',
                value: detail.babyWeightG != null && detail.babyWeightG! > 0
                    ? '${detail.babyWeightG?.toStringAsFixed(0)}g'
                    : '~${(detail.weekNumber * 25)}g',
                subtitle: 'Target: ~3500g',
                color: const Color(0xFFFF9800),
                icon: Icons.scale_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricMiniCard(
                label: 'LENGTH',
                value: detail.babyLengthCm != null && detail.babyLengthCm! > 0
                    ? '${detail.babyLengthCm?.toStringAsFixed(1)}cm'
                    : '~${(detail.weekNumber * 1.25).toStringAsFixed(1)}cm',
                subtitle: 'Target: ~51cm',
                color: const Color(0xFF4CAF50),
                icon: Icons.straighten_rounded,
              ),
            ),
          ],
        ),

        if (detail.babyDevelopment != null) ...[
          const SizedBox(height: 16),
          Text(
            detail.babyDevelopment!,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.roboto(
              fontSize: 13,
              color: const Color(0xFF5A5260),
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }

  // ── 2. Mom Perspective ──
  Widget _buildMomPerspective(PregnancyWeekDetail detail) {
    return Column(
      key: const ValueKey('mom_perspective'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildGlowingPillTag('Mother Body'),
        const SizedBox(height: 20),

        Text(
          'Embrace the miraculous changes in your body',
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 23,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1E1724),
            height: 1.3,
            letterSpacing: -0.3,
          ),
        ),

        const SizedBox(height: 16),

        Text(
          detail.mothersBody ??
              'Your hormones and body adapt gracefully each day to nourish new life. Honor your rest and natural rhythms.',
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 13.5,
            color: const Color(0xFF5A5260),
            height: 1.6,
          ),
        ),
      ],
    );
  }

  // ── 3. Timeline Perspective ──
  Widget _buildTimelinePerspective(
    PregnancyWeekDetail detail,
    double progressPct,
  ) {
    final remainingWeeks = (40 - detail.weekNumber).clamp(0, 40);

    return Column(
      key: const ValueKey('timeline_perspective'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildGlowingPillTag('Pregnancy Timeline'),
        const SizedBox(height: 20),

        Text(
          'Week ${detail.weekNumber} of 40',
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 25,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1E1724),
            height: 1.25,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          '$remainingWeeks weeks until you meet your little one',
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 13.5,
            color: const Color(0xFF6E6577),
          ),
        ),

        const SizedBox(height: 22),

        // Progress Bar
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progressPct,
            minHeight: 10,
            backgroundColor: const Color(0xFFEEEAF8),
            valueColor: const AlwaysStoppedAnimation(Color(0xFF7C6CE6)),
          ),
        ),

        const SizedBox(height: 10),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${(progressPct * 100).toInt()}% completed',
              style: GoogleFonts.roboto(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF7C6CE6),
              ),
            ),
            Text(
              'Day ${(detail.weekNumber * 7)} of 280',
              style: GoogleFonts.roboto(
                fontSize: 12,
                color: const Color(0xFF8C8296),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── 4. Wellness Perspective ──
  Widget _buildWellnessPerspective(PregnancyWeekDetail detail) {
    return Column(
      key: const ValueKey('wellness_perspective'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildGlowingPillTag('Mindful Care'),
        const SizedBox(height: 20),

        Text(
          'Prioritize calm, nourishment & joy today',
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 23,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1E1724),
            height: 1.3,
          ),
        ),

        const SizedBox(height: 16),

        Text(
          detail.nutrition ??
              detail.mentalHealth ??
              'Hydrate generously, take peaceful breaths, and allow yourself moments of pure relaxation.',
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 13.5,
            color: const Color(0xFF5A5260),
            height: 1.6,
          ),
        ),
      ],
    );
  }

  // ── 5. Milestone Perspective ──
  Widget _buildMilestonePerspective(PregnancyWeekDetail detail) {
    return Column(
      key: const ValueKey('milestone_perspective'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildGlowingPillTag('Key Milestone'),
        const SizedBox(height: 20),

        Text(
          'A remarkable chapter of formation and vitality',
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 23,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1E1724),
            height: 1.3,
          ),
        ),

        const SizedBox(height: 16),

        Text(
          'Every single day brings millions of new neural connections and steady structural development.',
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 13.5,
            color: const Color(0xFF5A5260),
            height: 1.6,
          ),
        ),
      ],
    );
  }

  // ─── Helpers & Components ───────────────────────────────────────────────────

  Widget _buildGlowingPillTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFB4A2).withValues(alpha: 0.45),
            blurRadius: 14,
            spreadRadius: 1,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: const Color(0xFFFFE0D6).withValues(alpha: 0.8),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.roboto(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF3B2E48),
        ),
      ),
    );
  }

  Widget _buildMiniChip({
    required String icon,
    required String label,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricMiniCard({
    required String label,
    required String value,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.roboto(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Icon(icon, size: 14, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.roboto(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: GoogleFonts.roboto(
              fontSize: 11,
              color: BloomColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  String _extractHeadline(String text, int week) {
    if (text.isEmpty) return 'Welcome to Week $week of your pregnancy journey';
    // If text has sentences, pick the most impactful first sentence
    final sentences = text.split(RegExp(r'(?<=[.!?])\s+'));
    if (sentences.isNotEmpty) {
      final first = sentences.first.trim();
      if (first.length < 80) return first;
    }
    return 'What wonderful milestones await in Week $week?';
  }
}

class _OverviewCategory {
  final String label;
  final IconData icon;
  final String pillTag;

  const _OverviewCategory({
    required this.label,
    required this.icon,
    required this.pillTag,
  });
}
