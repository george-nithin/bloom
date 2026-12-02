import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../theme/bloom_theme.dart';
import 'package:provider/provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MAIN SCREEN: Getting Ready to Conceive
// ─────────────────────────────────────────────────────────────────────────────

class ConceptionPrepScreen extends StatefulWidget {
  const ConceptionPrepScreen({Key? key}) : super(key: key);

  @override
  State<ConceptionPrepScreen> createState() => _ConceptionPrepScreenState();
}

class _ConceptionPrepScreenState extends State<ConceptionPrepScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgAnim;

  @override
  void initState() {
    super.initState();
    _bgAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Scaffold(
      backgroundColor: const Color(0xFFFBF5FF),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Hero SliverAppBar ──────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: const Color(0xFF5B4BD8),
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.white, size: 16),
              ),
            ),
            title: Text(
              'Getting Ready to Conceive',
              style: GoogleFonts.roboto(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 16),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeroHeader(),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Maximize fertile window section ──────────────────
                  Text(
                    'Maximise your fertile window',
                    style: GoogleFonts.roboto(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E1B2E),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3 quick chips
                  Row(
                    children: [
                      _QuickChip(
                        emoji: '🌸',
                        label: 'Conditions for conception',
                        color: const Color(0xFFF3E8FF),
                        borderColor: const Color(0xFFD8B4FE),
                        onTap: () => _navigate(
                            context, const _ConceptionConditionsDetail()),
                      ),
                      const SizedBox(width: 10),
                      _QuickChip(
                        emoji: '📅',
                        label: 'When am I fertile?',
                        color: const Color(0xFFEDE9FE),
                        borderColor: const Color(0xFFC4B5FD),
                        onTap: () => _navigate(
                            context, const _FertileWindowDetail()),
                      ),
                      const SizedBox(width: 10),
                      _QuickChip(
                        emoji: '🤰',
                        label: 'Early signs of pregnancy',
                        color: const Color(0xFFFCE7F3),
                        borderColor: const Color(0xFFF9A8D4),
                        onTap: () => _navigate(
                            context, const _EarlyPregnancySigns()),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ── Based on your cycle section ───────────────────────
                  Text(
                    'Based on your current cycle',
                    style: GoogleFonts.roboto(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E1B2E),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2×2 grid of article cards
                  _ArticleGrid(),

                  const SizedBox(height: 28),

                  // ── Personalized tips section ─────────────────────────
                  _PersonalizedTipsSection(),

                  const SizedBox(height: 28),

                  // ── Checklist card ────────────────────────────────────
                  _PreConceptionChecklist(),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroHeader() {
    return AnimatedBuilder(
      animation: _bgAnim,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.lerp(
                  Alignment.topLeft, Alignment.bottomRight, _bgAnim.value * 0.3)!,
              end: Alignment.lerp(
                  Alignment.bottomRight, Alignment.topLeft, _bgAnim.value * 0.3)!,
              colors: const [
                Color(0xFF7C3AED),
                Color(0xFF5B4BD8),
                Color(0xFF4338CA),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Decorative circles
              Positioned(
                right: -30,
                top: -30,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              Positioned(
                right: 40,
                bottom: 20,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.07),
                  ),
                ),
              ),
              // Floating hearts
              ...List.generate(6, (i) {
                final t = (_bgAnim.value + i / 6) % 1.0;
                final x = (i * 55.0 + 20) % 300;
                final y = 260 * (1 - t) - 20;
                return Positioned(
                  left: x,
                  top: y,
                  child: Opacity(
                    opacity: math.sin(t * math.pi).clamp(0, 0.4),
                    child: const Text('💜', style: TextStyle(fontSize: 14)),
                  ),
                );
              }),
              // Main content
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'PERSONALIZED PLAN',
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Getting ready\nto conceive',
                      style: GoogleFonts.roboto(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Here\'s your expert-backed plan\nto prepare with confidence',
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.85),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _navigate(BuildContext context, Widget screen) {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => screen));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// QUICK CHIP WIDGET
// ─────────────────────────────────────────────────────────────────────────────

class _QuickChip extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final Color borderColor;
  final VoidCallback onTap;

  const _QuickChip({
    required this.emoji,
    required this.label,
    required this.color,
    required this.borderColor,
    required this.onTap});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF4C1D95),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2×2 ARTICLE GRID
// ─────────────────────────────────────────────────────────────────────────────

class _ArticleGrid extends StatelessWidget {
  const _ArticleGrid();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    final cards = [
      _GridCardData(
        title: 'Preparing for Pregnancy',
        gradient: [const Color(0xFFFFB6C1), const Color(0xFFE88CA0)],
        emoji: '🌷',
        screen: const _PreparingForPregnancyDetail(),
      ),
      _GridCardData(
        title: 'Stop-Words for Expectant Moms',
        gradient: [const Color(0xFF5C3A1E), const Color(0xFF8B5E3C)],
        emoji: '📚',
        screen: const _StopWordsDetail(),
      ),
      _GridCardData(
        title: 'Orgasm and Conception',
        gradient: [const Color(0xFF7C3AED), const Color(0xFF6D28D9)],
        emoji: '✨',
        screen: const _OrgasmConceptionDetail(),
      ),
      _GridCardData(
        title: 'Fertile Days',
        gradient: [const Color(0xFF4C1D95), const Color(0xFF7C3AED)],
        emoji: '📆',
        screen: const _FertileDaysDetail(),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 0.85,
      children: cards.map((card) => _ArticleGridCard(data: card)).toList(),
    );
  }
}

class _GridCardData {
  final String title;
  final List<Color> gradient;
  final String emoji;
  final Widget screen;
  const _GridCardData({
    required this.title,
    required this.gradient,
    required this.emoji,
    required this.screen});
}

class _ArticleGridCard extends StatelessWidget {
  final _GridCardData data;
  const _ArticleGridCard({required this.data});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => data.screen)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: data.gradient,
          ),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: data.gradient.first.withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.emoji, style: const TextStyle(fontSize: 32)),
                  const Spacer(),
                  Text(
                    data.title,
                    style: GoogleFonts.roboto(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'Read more',
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 9, color: Colors.white.withOpacity(0.8)),
                    ],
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

// ─────────────────────────────────────────────────────────────────────────────
// PERSONALIZED TIPS SECTION
// ─────────────────────────────────────────────────────────────────────────────

class _PersonalizedTipsSection extends StatelessWidget {
  const _PersonalizedTipsSection();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    final tips = [
      _TipItem(
        icon: '🥗',
        title: 'Start Prenatal Vitamins',
        body:
            'Begin taking folic acid (400–800 mcg/day) at least 1 month before trying. It reduces the risk of neural tube defects by up to 70%.',
        color: const Color(0xFFD1FAE5),
        accent: const Color(0xFF059669),
      ),
      _TipItem(
        icon: '📊',
        title: 'Track Basal Body Temperature',
        body:
            'Your BBT rises ~0.2°C after ovulation. Tracking it daily first thing in the morning reveals your unique ovulation pattern within 2–3 cycles.',
        color: const Color(0xFFEDE9FE),
        accent: const Color(0xFF7C3AED),
      ),
      _TipItem(
        icon: '🧘',
        title: 'Manage Stress Levels',
        body:
            'High cortisol can suppress LH surges, delaying ovulation. Aim for 20 min of mindfulness or yoga daily — it lowers cortisol by up to 26%.',
        color: const Color(0xFFFCE7F3),
        accent: const Color(0xFFDB2777),
      ),
      _TipItem(
        icon: '🛌',
        title: 'Prioritize Sleep',
        body:
            'Melatonin produced during deep sleep protects egg quality. Aim for 7–9 hours and keep a consistent sleep schedule to regulate your cycle.',
        color: const Color(0xFFFEF3C7),
        accent: const Color(0xFFD97706),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Expert Tips For You',
          style: GoogleFonts.roboto(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1E1B2E),
          ),
        ),
        const SizedBox(height: 14),
        ...tips.map((tip) => _TipCard(tip: tip)).toList(),
      ],
    );
  }
}

class _TipItem {
  final String icon;
  final String title;
  final String body;
  final Color color;
  final Color accent;
  const _TipItem({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
    required this.accent});
}

class _TipCard extends StatefulWidget {
  final _TipItem tip;
  const _TipCard({required this.tip});

  @override
  State<_TipCard> createState() => _TipCardState();
}

class _TipCardState extends State<_TipCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.tip.color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: widget.tip.accent.withOpacity(0.2), width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(widget.tip.icon,
                    style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.tip.title,
                    style: GoogleFonts.roboto(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E1B2E),
                    ),
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: widget.tip.accent,
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 10),
              Text(
                widget.tip.body,
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  color: const Color(0xFF374151),
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PRE-CONCEPTION CHECKLIST
// ─────────────────────────────────────────────────────────────────────────────

class _PreConceptionChecklist extends StatefulWidget {
  const _PreConceptionChecklist();

  @override
  State<_PreConceptionChecklist> createState() =>
      _PreConceptionChecklistState();
}

class _PreConceptionChecklistState extends State<_PreConceptionChecklist> {
  final List<_CheckItem> _items = [
    _CheckItem('Schedule a pre-conception doctor visit'),
    _CheckItem('Start folic acid supplementation'),
    _CheckItem('Stop smoking and limit alcohol'),
    _CheckItem('Review medications with your doctor'),
    _CheckItem('Track your cycle for 2–3 months'),
    _CheckItem('Maintain a healthy body weight (BMI 18.5–24.9)'),
    _CheckItem('Get dental check-up (gum health affects fertility)'),
    _CheckItem('Discuss family history with your GP'),
  ];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    final done = _items.where((i) => i.checked).length;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5B4BD8).withOpacity(0.1),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pre-Conception Checklist',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E1B2E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$done of ${_items.length} completed',
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: const Color(0xFF5B4BD8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: done / _items.length,
                      backgroundColor: const Color(0xFFE5E7EB),
                      color: const Color(0xFF5B4BD8),
                      strokeWidth: 4,
                    ),
                    Text(
                      '${((done / _items.length) * 100).round()}%',
                      style: GoogleFonts.roboto(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF5B4BD8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: done / _items.length,
              backgroundColor: const Color(0xFFE5E7EB),
              color: const Color(0xFF5B4BD8),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 16),
          ..._items.asMap().entries.map((e) {
            final idx = e.key;
            final item = e.value;
            return GestureDetector(
              onTap: () => setState(() => _items[idx].checked = !item.checked),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: item.checked
                            ? const Color(0xFF5B4BD8)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: item.checked
                              ? const Color(0xFF5B4BD8)
                              : const Color(0xFFD1D5DB),
                          width: 2,
                        ),
                      ),
                      child: item.checked
                          ? const Icon(Icons.check_rounded,
                              size: 14, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.label,
                        style: GoogleFonts.roboto(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: item.checked
                              ? const Color(0xFF9CA3AF)
                              : const Color(0xFF374151),
                          decoration: item.checked
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}

class _CheckItem {
  final String label;
  bool checked;
  _CheckItem(this.label, {this.checked = false});
}

// ─────────────────────────────────────────────────────────────────────────────
// HOME CARD WIDGET (used in frag_home.dart)
// ─────────────────────────────────────────────────────────────────────────────

class ConceptionReadyCard extends StatelessWidget {
  const ConceptionReadyCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ConceptionPrepScreen()),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF5B4BD8).withOpacity(0.12),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Banner
            Container(
              height: 160,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF7C3AED), Color(0xFF5B4BD8), Color(0xFF4338CA)],
                ),
              ),
              child: Stack(
                children: [
                  // Decorative circles
                  Positioned(
                    right: -30,
                    top: -30,
                    child: Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 50,
                    bottom: -20,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Getting ready\nto conceive? 🌸',
                          style: GoogleFonts.roboto(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Here\'s your\n',
                          style: GoogleFonts.roboto(
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.85),
                          ),
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'personalized ',
                                style: GoogleFonts.roboto(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              TextSpan(
                                text: 'expert-backed plan\nto prepare with confidence',
                                style: GoogleFonts.roboto(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // CTA Button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Container(
                width: double.infinity,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5B4BD8), Color(0xFF7C3AED)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5B4BD8).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Start preparing →',
                    style: GoogleFonts.roboto(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SUB-DETAIL SCREENS
// ─────────────────────────────────────────────────────────────────────────────

// ── 1. Conditions for Conception ──────────────────────────────────────────────

class _ConceptionConditionsDetail extends StatelessWidget {
  const _ConceptionConditionsDetail();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return _DetailScaffold(
      title: 'Conditions for Conception',
      heroEmoji: '🌸',
      heroGradient: [const Color(0xFFEC4899), const Color(0xFF8B5CF6)],
      heroSubtitle:
          'Understanding what needs to happen for a successful pregnancy.',
      sections: [
        _DetailSection(
          icon: '🥚',
          title: 'A Healthy Egg Must Be Released',
          body:
              'Each cycle, one or more eggs mature in the ovaries and are released during ovulation — typically around day 14 of a 28-day cycle. The egg survives only 12–24 hours, so timing is critical. Signs of ovulation include a clear, stretchy cervical mucus (like raw egg whites) and a slight rise in basal body temperature.',
        ),
        _DetailSection(
          icon: '🏊',
          title: 'Sperm Must Reach the Egg',
          body:
              'For conception, millions of sperm travel through the cervix and uterus to reach the fallopian tube. Only a few hundred reach the egg. Healthy sperm can survive up to 5 days in the female reproductive tract, which is why having sex in the days before ovulation can also lead to pregnancy.',
        ),
        _DetailSection(
          icon: '🔬',
          title: 'Fertilization Must Occur',
          body:
              'One sperm penetrates the egg and fertilization takes place in the fallopian tube. This creates a zygote — a single cell that contains your future baby\'s complete DNA. Fertilization typically happens within 12–24 hours of the egg being released.',
        ),
        _DetailSection(
          icon: '🏠',
          title: 'Implantation in the Uterus',
          body:
              'The fertilized egg (now called a blastocyst) travels to the uterus over 3–5 days. It must implant in the uterine lining (endometrium) to establish a pregnancy. Implantation occurs about 6–12 days after ovulation. Signs may include light spotting and mild cramping.',
        ),
        _DetailSection(
          icon: '⚠️',
          title: 'Factors That Affect Conception',
          body:
              'Age (fertility declines after 35), cycle regularity, sperm quality, underlying conditions like PCOS or endometriosis, lifestyle factors (smoking, alcohol, BMI), and stress levels all play significant roles in the likelihood of conception each cycle.',
        ),
      ],
    );
  }
}

// ── 2. When Am I Fertile? ─────────────────────────────────────────────────────

class _FertileWindowDetail extends StatelessWidget {
  const _FertileWindowDetail();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return _DetailScaffold(
      title: 'When Am I Fertile?',
      heroEmoji: '📅',
      heroGradient: [const Color(0xFF6D28D9), const Color(0xFF4338CA)],
      heroSubtitle:
          'Your fertile window is the key to maximizing your chances.',
      sections: [
        _DetailSection(
          icon: '🪟',
          title: 'Your Fertile Window',
          body:
              'You can only get pregnant during your "fertile window" — the 5 days before ovulation plus the day of ovulation itself. That\'s 6 days total. Sperm can live up to 5 days inside the female body, which is why having sex before ovulation can still result in pregnancy.',
        ),
        _DetailSection(
          icon: '🌡️',
          title: 'Basal Body Temperature (BBT)',
          body:
              'Your BBT is your temperature at complete rest. After ovulation, progesterone causes a slight rise of 0.2–0.5°C. Track your BBT every morning before getting out of bed, using a dedicated thermometer. After 2–3 cycles, you\'ll see a pattern that reveals when you ovulate.',
        ),
        _DetailSection(
          icon: '💧',
          title: 'Cervical Mucus Changes',
          body:
              'As you approach ovulation, your cervical mucus becomes clear, slippery, and stretchy — like raw egg whites. This "fertile-quality" mucus helps sperm swim through the cervix. Dry or absent mucus indicates low fertility; thick, white mucus indicates the luteal phase.',
        ),
        _DetailSection(
          icon: '📱',
          title: 'OPKs (Ovulation Predictor Kits)',
          body:
              'OPKs detect the surge in Luteinizing Hormone (LH) that triggers ovulation, which typically occurs 24–36 hours after the positive test. For best results, test at the same time daily (afternoon is often most reliable). Your most fertile days are the day of your positive OPK and the day after.',
        ),
        _DetailSection(
          icon: '📈',
          title: 'Cycle Length and Ovulation Timing',
          body:
              'Ovulation doesn\'t always occur on day 14. It varies by cycle length: if your cycle is 24 days, you ovulate around day 10; if it\'s 35 days, around day 21. The luteal phase (after ovulation) is typically 12–16 days. Use multiple methods together for the most accurate prediction.',
        ),
      ],
    );
  }
}

// ── 3. Early Signs of Pregnancy ───────────────────────────────────────────────

class _EarlyPregnancySigns extends StatelessWidget {
  const _EarlyPregnancySigns();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return _DetailScaffold(
      title: 'Early Signs of Pregnancy',
      heroEmoji: '🤰',
      heroGradient: [const Color(0xFFDB2777), const Color(0xFFEC4899)],
      heroSubtitle: 'Know what to look for in the early weeks.',
      sections: [
        _DetailSection(
          icon: '⏰',
          title: 'Missed Period',
          body:
              'A missed period is the most common and reliable early sign. If your cycle is regular and you\'re late by a week or more, it\'s time to take a pregnancy test. Home tests can detect hCG (pregnancy hormone) as early as 10 days after conception.',
        ),
        _DetailSection(
          icon: '🤢',
          title: 'Nausea & Morning Sickness',
          body:
              'Despite the name, pregnancy nausea can occur at any time of day. It typically starts around 6 weeks and peaks at 8–10 weeks. It\'s caused by rising hCG and estrogen levels. About 70–80% of pregnant people experience it. Small, frequent meals and ginger can help.',
        ),
        _DetailSection(
          icon: '😴',
          title: 'Extreme Fatigue',
          body:
              'Feeling unusually exhausted in the first trimester is very common. Your body is working hard to build the placenta and support rapid fetal development. Progesterone levels also surge, which can make you feel sleepy. Rest as much as possible.',
        ),
        _DetailSection(
          icon: '🩸',
          title: 'Implantation Bleeding',
          body:
              'About 6–12 days after fertilization, you may notice light spotting (pink or brown) when the embryo attaches to the uterine lining. This is completely normal and is often mistaken for a light period. It lasts 1–3 days and is much lighter than a typical period.',
        ),
        _DetailSection(
          icon: '💛',
          title: 'Breast Tenderness',
          body:
              'Your breasts may feel sore, swollen, or tingly — similar to premenstrual symptoms but often more intense. This is caused by surging estrogen and progesterone preparing your breasts for feeding. The sensitivity often eases after the first trimester.',
        ),
        _DetailSection(
          icon: '🚽',
          title: 'Frequent Urination',
          body:
              'The pregnancy hormone hCG increases blood flow to the kidneys, making them more efficient — which means more trips to the bathroom. This typically starts around 6–8 weeks. It\'s a normal part of pregnancy and continues throughout.',
        ),
      ],
    );
  }
}

// ── 4. Preparing for Pregnancy ────────────────────────────────────────────────

class _PreparingForPregnancyDetail extends StatelessWidget {
  const _PreparingForPregnancyDetail();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return _DetailScaffold(
      title: 'Preparing for Pregnancy',
      heroEmoji: '🌷',
      heroGradient: [const Color(0xFFFFB6C1), const Color(0xFFE88CA0)],
      heroSubtitle: 'A holistic guide to getting your body and mind ready.',
      sections: [
        _DetailSection(
          icon: '💊',
          title: 'Prenatal Vitamins & Supplements',
          body:
              'Start folic acid (400–800 mcg) at least 1 month before trying. It dramatically reduces the risk of neural tube defects. Also consider vitamin D, iron, iodine, and omega-3 fatty acids. Discuss with your doctor before starting any new supplements.',
        ),
        _DetailSection(
          icon: '🥦',
          title: 'Nutrition & Diet',
          body:
              'A "fertility diet" emphasizes complex carbohydrates, plant-based proteins, healthy fats, and iron-rich foods. Avoid high-mercury fish (swordfish, tilefish). Increase leafy greens, legumes, avocados, and berries. Staying well hydrated also improves cervical mucus quality.',
        ),
        _DetailSection(
          icon: '🏃',
          title: 'Exercise & Body Weight',
          body:
              'Moderate exercise (150 min/week of brisk walking, swimming, or cycling) supports hormonal balance and a healthy BMI. Both being underweight (BMI < 18.5) and overweight (BMI > 30) can affect ovulation. Avoid extreme endurance training, which can suppress ovulation.',
        ),
        _DetailSection(
          icon: '🚭',
          title: 'Quit Smoking & Limit Alcohol',
          body:
              'Smoking accelerates ovarian aging and reduces egg quality significantly. Even passive smoking affects fertility. Alcohol can disrupt hormonal signaling — it\'s safest to avoid it entirely when trying to conceive, as there is no known safe amount in early pregnancy.',
        ),
        _DetailSection(
          icon: '🧬',
          title: 'Genetic Screening',
          body:
              'Before conceiving, consider carrier screening to understand your risk of passing on inherited conditions like cystic fibrosis, spinal muscular atrophy, or sickle cell disease. This is a simple blood test. Understanding your carrier status helps you make informed family planning decisions.',
        ),
      ],
    );
  }
}

// ── 5. Stop-Words for Expectant Moms ─────────────────────────────────────────

class _StopWordsDetail extends StatelessWidget {
  const _StopWordsDetail();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return _DetailScaffold(
      title: 'Stop-Words for Expectant Moms',
      heroEmoji: '📚',
      heroGradient: [const Color(0xFF5C3A1E), const Color(0xFF8B5E3C)],
      heroSubtitle:
          'Things to avoid saying (or hearing) when trying to conceive.',
      sections: [
        _DetailSection(
          icon: '🙅',
          title: '"Just Relax and It Will Happen"',
          body:
              'While stress management is helpful, telling someone to "just relax" minimizes real medical and emotional challenges. Stress does not cause infertility — but infertility causes stress. Seeking support, whether through therapy, support groups, or community, is valid and encouraged.',
        ),
        _DetailSection(
          icon: '🚫',
          title: '"Have You Tried [Insert Myth Here]?"',
          body:
              'Standing on your head after sex, only eating pineapple core, having sex every day — many TTC myths circulate online. Evidence-based methods (OPKs, BBT tracking, timed intercourse, medical evaluation) are far more effective. Always verify health advice with a qualified provider.',
        ),
        _DetailSection(
          icon: '⏳',
          title: '"You\'re Running Out of Time"',
          body:
              'Age matters, but this phrase creates unnecessary panic. Women in their late 30s and early 40s conceive healthy pregnancies every day, often with some additional support. Knowing your AMH (Anti-Müllerian Hormone) level gives a far more personal picture of your ovarian reserve than age alone.',
        ),
        _DetailSection(
          icon: '💪',
          title: '"At Least You Know You Can Get Pregnant"',
          body:
              'Often said after a miscarriage, this can feel dismissive. Pregnancy loss is grief. One in four pregnancies ends in miscarriage. Acknowledging the loss — rather than looking for silver linings — is what hurting people actually need.',
        ),
        _DetailSection(
          icon: '🤐',
          title: '"Maybe It\'s Not Meant to Be"',
          body:
              'Fertility treatment, adoption, surrogacy, and child-free living are all valid paths. But no one should be told that their desire for biological children is somehow cosmically wrong. Respecting someone\'s journey — and their chosen path — is the most supportive approach.',
        ),
      ],
    );
  }
}

// ── 6. Orgasm and Conception ──────────────────────────────────────────────────

class _OrgasmConceptionDetail extends StatelessWidget {
  const _OrgasmConceptionDetail();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return _DetailScaffold(
      title: 'Orgasm and Conception',
      heroEmoji: '✨',
      heroGradient: [const Color(0xFF7C3AED), const Color(0xFF6D28D9)],
      heroSubtitle:
          'Understanding the science behind pleasure and fertility.',
      sections: [
        _DetailSection(
          icon: '🔬',
          title: 'The Upsuck Theory',
          body:
              'One older theory proposed that female orgasm "sucks up" sperm toward the uterus, aiding conception. While this has been debated, current research does not find strong evidence that orgasm is necessary for conception. However, it may contribute slightly to sperm retention.',
        ),
        _DetailSection(
          icon: '❤️',
          title: 'Oxytocin & Uterine Contractions',
          body:
              'During orgasm, the body releases oxytocin, which triggers uterine contractions. Some researchers suggest these rhythmic contractions may help move sperm toward the fallopian tubes. The contractions can last up to 45 minutes after orgasm, potentially extending this effect.',
        ),
        _DetailSection(
          icon: '😊',
          title: 'Pleasure and Stress Reduction',
          body:
              'Sexual pleasure and physical intimacy reduce cortisol levels and trigger endorphin release. Since high stress can suppress ovulation in some people, maintaining a positive, enjoyable experience during the TTC journey may support a more regular cycle — even if the direct mechanical effect on sperm transport is small.',
        ),
        _DetailSection(
          icon: '💑',
          title: 'Partner\'s Orgasm Matters More Mechanically',
          body:
              'The male partner\'s orgasm is mechanically essential for conception through intercourse (sperm delivery). Female orgasm is not mechanically required — but it contributes to relationship satisfaction and reduces TTC-related anxiety, both of which support long-term fertility journey wellbeing.',
        ),
        _DetailSection(
          icon: '📝',
          title: 'Practical Takeaway',
          body:
              'Don\'t turn sex into a purely clinical exercise. Prioritizing mutual pleasure, emotional connection, and intimacy is not just good for your relationship — it reduces the performance pressure that can make the TTC journey feel stressful. Enjoy the journey together.',
        ),
      ],
    );
  }
}

// ── 7. Fertile Days Detail ────────────────────────────────────────────────────

class _FertileDaysDetail extends StatelessWidget {
  const _FertileDaysDetail();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return _DetailScaffold(
      title: 'Fertile Days',
      heroEmoji: '📆',
      heroGradient: [const Color(0xFF4C1D95), const Color(0xFF7C3AED)],
      heroSubtitle:
          'Understanding your most fertile days in each cycle.',
      sections: [
        _DetailSection(
          icon: '🗓️',
          title: 'The 6-Day Fertile Window',
          body:
              'Your fertile window spans 6 days: the 5 days before ovulation and ovulation day itself. The two most fertile days are the day before and day of ovulation. Having sex on these days gives you the highest chance of conception — about 20–30% per cycle for a healthy couple.',
        ),
        _DetailSection(
          icon: '📊',
          title: 'Probability by Day',
          body:
              '• 5 days before ovulation: ~10% chance\n• 4 days before: ~14%\n• 3 days before: ~16%\n• 2 days before: ~27%\n• 1 day before ovulation: ~31% (peak!)\n• Ovulation day: ~33% (peak!)\n• Day after: drops sharply as egg degrades\n\nThese are population averages; individual results vary.',
        ),
        _DetailSection(
          icon: '🧬',
          title: 'Sperm Lifespan vs. Egg Lifespan',
          body:
              'An egg lives only 12–24 hours after ovulation. Sperm, however, can survive 3–5 days in fertile cervical mucus. This asymmetry means sex before ovulation (not just on ovulation day) is crucial. Having sex every 1–2 days during the fertile window ensures live sperm are always present.',
        ),
        _DetailSection(
          icon: '🤝',
          title: 'How Often Should You Have Sex?',
          body:
              'Every other day during your fertile window is generally recommended — it maintains sperm quality while keeping intimacy sustainable. Daily sex is also fine for most couples and doesn\'t significantly reduce sperm count in healthy males. Avoid reducing frequency to "save up" sperm.',
        ),
        _DetailSection(
          icon: '🔁',
          title: 'Lubricants and Sperm Motility',
          body:
              'Many commercial lubricants (including water-based ones) can impair sperm motility. If you need lubrication, choose a sperm-friendly option labeled as "fertility-compatible" (like Pre-Seed or Conceive Plus). Natural options like egg whites or canola oil are also thought to be sperm-safe.',
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED DETAIL SCAFFOLD — used by all sub-screens
// ─────────────────────────────────────────────────────────────────────────────

class _DetailSection {
  final String icon;
  final String title;
  final String body;
  const _DetailSection({
    required this.icon,
    required this.title,
    required this.body});
}

class _DetailScaffold extends StatelessWidget {
  final String title;
  final String heroEmoji;
  final List<Color> heroGradient;
  final String heroSubtitle;
  final List<_DetailSection> sections;

  const _DetailScaffold({
    required this.title,
    required this.heroEmoji,
    required this.heroGradient,
    required this.heroSubtitle,
    required this.sections});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Scaffold(
      backgroundColor: const Color(0xFFFBF5FF),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: heroGradient.last,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.white, size: 16),
              ),
            ),
            title: Text(
              title,
              style: GoogleFonts.roboto(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 16),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: heroGradient,
                  ),
                ),
                child: Stack(
                  children: [
                    // Circles
                    Positioned(
                      right: -30,
                      top: -30,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.06),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 90, 20, 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(heroEmoji,
                              style: const TextStyle(fontSize: 40)),
                          const SizedBox(height: 8),
                          Text(
                            heroSubtitle,
                            style: GoogleFonts.roboto(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
              child: Column(
                children: sections
                    .map((s) => _SectionCard(section: s))
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatefulWidget {
  final _DetailSection section;
  const _SectionCard({required this.section});

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return GestureDetector(
      onTap: () => setState(() => _open = !_open),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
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
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(widget.section.icon,
                        style: const TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.section.title,
                    style: GoogleFonts.roboto(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E1B2E),
                      height: 1.3,
                    ),
                  ),
                ),
                Icon(
                  _open
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: const Color(0xFF5B4BD8),
                ),
              ],
            ),
            if (_open) ...[
              const SizedBox(height: 14),
              Container(
                height: 1,
                color: const Color(0xFFF3E8FF),
              ),
              const SizedBox(height: 14),
              Text(
                widget.section.body,
                style: GoogleFonts.roboto(
                  fontSize: 13.5,
                  color: const Color(0xFF374151),
                  height: 1.6,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
