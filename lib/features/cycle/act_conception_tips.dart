import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../theme/bloom_theme.dart';
import 'package:provider/provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MAIN SCREEN: All About Conception — Tips & Advice
// ─────────────────────────────────────────────────────────────────────────────

class ConceptionTipsScreen extends StatefulWidget {
  const ConceptionTipsScreen({Key? key}) : super(key: key);

  @override
  State<ConceptionTipsScreen> createState() => _ConceptionTipsScreenState();
}

class _ConceptionTipsScreenState extends State<ConceptionTipsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  int _activeCategory = 0;

  final List<_Category> _categories = [
    _Category(label: 'Fertility', emoji: '🌸'),
    _Category(label: 'Nutrition', emoji: '🥗'),
    _Category(label: 'Lifestyle', emoji: '🧘'),
    _Category(label: 'Medical', emoji: '🏥'),
    _Category(label: 'Intimacy', emoji: '💑'),
  ];

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  List<_TipData> get _activeTips {
    switch (_activeCategory) {
      case 0:
        return _fertilityTips;
      case 1:
        return _nutritionTips;
      case 2:
        return _lifestyleTips;
      case 3:
        return _medicalTips;
      case 4:
        return _intimacyTips;
      default:
        return _fertilityTips;
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Scaffold(
      backgroundColor: const Color(0xFFFBF5FF),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Hero SliverAppBar ──────────────────────────────────────
          SliverAppBar(
            expandedHeight: 240,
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
              'All About Conception',
              style: GoogleFonts.roboto(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 16),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHero(),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // ── Category tabs ──────────────────────────────────────
                SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    itemBuilder: (ctx, i) {
                      final selected = i == _activeCategory;
                      return GestureDetector(
                        onTap: () => setState(() => _activeCategory = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 0),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFF5B4BD8)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xFF5B4BD8)
                                  : const Color(0xFFE5E7EB),
                            ),
                            boxShadow: selected
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF5B4BD8)
                                          .withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _categories[i].emoji,
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _categories[i].label,
                                style: GoogleFonts.roboto(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? Colors.white
                                      : const Color(0xFF374151),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // ── Featured tip card ──────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _FeaturedTipCard(tip: _activeTips.first),
                ),

                const SizedBox(height: 16),

                // ── Remaining tips ─────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: _activeTips
                        .skip(1)
                        .map((tip) => _TipListCard(tip: tip))
                        .toList(),
                  ),
                ),

                const SizedBox(height: 24),

                // ── Myth vs Fact section ───────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _MythVsFactSection(),
                ),

                const SizedBox(height: 24),

                // ── Cycle stats card ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _ConceptionStatsCard(),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF7C3AED),
                Color(0xFF5B4BD8),
                Color(0xFF4338CA),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Floating sperm/egg decoration elements
              ...List.generate(8, (i) {
                final progress = (_anim.value + i / 8) % 1.0;
                final x = (i * 40.0 + 10) % (MediaQuery.of(context).size.width - 40);
                final y = 240 - 240 * progress;
                final scale = 0.5 + progress * 0.5;
                return Positioned(
                  left: x,
                  top: y.clamp(-20, 250),
                  child: Opacity(
                    opacity: math.sin(progress * math.pi).clamp(0, 0.5),
                    child: Transform.scale(
                      scale: scale,
                      child: Text(
                        i % 2 == 0 ? '🌸' : '✨',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                );
              }),

              // Large decorative circles
              Positioned(
                right: -40,
                bottom: -40,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.06),
                  ),
                ),
              ),
              Positioned(
                left: -20,
                top: -20,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),

              // Text content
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
                        'FOR YOU',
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
                      'All about conception:\ntips and advice',
                      style: GoogleFonts.roboto(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Science-backed guidance for your TTC journey',
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.8),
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
}

// ─────────────────────────────────────────────────────────────────────────────
// DATA MODELS
// ─────────────────────────────────────────────────────────────────────────────

class _Category {
  final String label;
  final String emoji;
  const _Category({required this.label, required this.emoji});
}

class _TipData {
  final String emoji;
  final String title;
  final String summary;
  final String detail;
  final Color accentColor;

  const _TipData({
    required this.emoji,
    required this.title,
    required this.summary,
    required this.detail,
    this.accentColor = const Color(0xFF5B4BD8)});
}

// ─────────────────────────────────────────────────────────────────────────────
// TIP CONTENT DATA
// ─────────────────────────────────────────────────────────────────────────────

const _fertilityTips = [
  _TipData(
    emoji: '🌸',
    title: 'Know Your Ovulation Window',
    summary:
        'Your 6-day fertile window starts 5 days before ovulation. This is your prime conception opportunity each cycle.',
    detail:
        'Use a combination of methods to pinpoint ovulation: OPKs (ovulation predictor kits) detect the LH surge 24–36 hours before egg release; BBT (basal body temperature) charting confirms ovulation retroactively; cervical mucus monitoring shows fertile-quality mucus (clear and stretchy) as ovulation approaches. Together, these methods create a comprehensive picture of your fertility.',
    accentColor: Color(0xFFEC4899),
  ),
  _TipData(
    emoji: '📊',
    title: 'Track Your Cycle Consistently',
    summary:
        'A minimum of 3 cycles of data reveals your unique ovulation pattern.',
    detail:
        'Use your cycle tracking app every day — even on days when nothing seems to be happening. Log your temperature, cervical mucus, mood, energy, and symptoms. Over 3 months, patterns emerge that help you predict your most fertile days with much greater accuracy than calendar calculations alone.',
    accentColor: Color(0xFF7C3AED),
  ),
  _TipData(
    emoji: '⏰',
    title: 'Timing Intercourse Strategically',
    summary:
        'Have sex every 1–2 days during your fertile window for best results.',
    detail:
        'Research shows that couples who have sex every 1–2 days during the fertile window have higher conception rates than those who try to target only ovulation day. This approach ensures live sperm are always present in the reproductive tract as ovulation approaches, accounting for variability in ovulation timing.',
    accentColor: Color(0xFFDB2777),
  ),
  _TipData(
    emoji: '🔁',
    title: 'Understand Cycle Variability',
    summary:
        'Even regular cycles can vary by several days each month. Don\'t rely on averages alone.',
    detail:
        'A 28-day cycle is an average, not a rule. Your own cycle may regularly be 26 or 32 days, and can vary by 2–5 days from month to month due to stress, illness, travel, or hormonal fluctuations. This is why tracking multiple biomarkers (not just dates) is far more reliable than calendar-based predictions.',
    accentColor: Color(0xFF2563EB),
  ),
];

const _nutritionTips = [
  _TipData(
    emoji: '🥗',
    title: 'Eat a Fertility-Supportive Diet',
    summary:
        'A "fertility diet" rich in plants, whole grains, and healthy fats supports hormonal balance.',
    detail:
        'The Harvard Nurses\' Health Study found that women who ate more plant-based protein, high-fat dairy, whole grains, and iron-rich plant foods had lower rates of ovulatory infertility. Reduce trans fats, refined carbohydrates, and sugary beverages. Focus on: leafy greens (folate), oily fish (omega-3), avocados (healthy fats), and berries (antioxidants).',
    accentColor: Color(0xFF059669),
  ),
  _TipData(
    emoji: '💊',
    title: 'Start Prenatal Vitamins Now',
    summary:
        'Folic acid, vitamin D, and iron are especially important before conception.',
    detail:
        'Folic acid (400–800 mcg/day) is the most critical preconception supplement — it reduces the risk of neural tube defects by 70% when taken before and during early pregnancy. Also consider: Vitamin D (many are deficient; supports egg quality), CoQ10 (antioxidant for egg quality, especially after 35), and omega-3s (DHA for fetal brain development). Always consult your doctor first.',
    accentColor: Color(0xFF7C3AED),
  ),
  _TipData(
    emoji: '💧',
    title: 'Stay Well Hydrated',
    summary:
        'Good hydration improves cervical mucus quality and overall reproductive health.',
    detail:
        'Adequate water intake (8–10 glasses/day) is essential for producing fertile-quality cervical mucus that helps sperm travel. Dehydration thickens cervical mucus, making it harder for sperm to penetrate. Hydration also supports optimal uterine lining development and overall cellular health. Avoid excessive caffeine (> 200 mg/day), which may affect implantation.',
    accentColor: Color(0xFF0EA5E9),
  ),
  _TipData(
    emoji: '🐟',
    title: 'Choose Fertility-Friendly Proteins',
    summary:
        'Plant proteins and low-mercury fish are preferable during preconception.',
    detail:
        'Research suggests substituting one serving of animal protein with plant protein daily may reduce ovulatory infertility risk. Opt for legumes, nuts, seeds, tofu, and eggs. When eating fish, choose low-mercury options: salmon, sardines, trout, and tilapia are excellent choices. Limit high-mercury fish (swordfish, shark, king mackerel) which can accumulate in the body.',
    accentColor: Color(0xFF2563EB),
  ),
];

const _lifestyleTips = [
  _TipData(
    emoji: '🧘',
    title: 'Manage Stress Actively',
    summary:
        'Chronic stress can suppress ovulation. Build daily stress-relief habits.',
    detail:
        'High cortisol levels can inhibit the pituitary hormones needed to trigger ovulation (FSH and LH), potentially delaying or suppressing it. Practice: meditation (even 10 min/day reduces cortisol), yoga (especially restorative styles), journaling, nature walks, and social connection. Seeking counseling or joining a TTC support group can significantly reduce emotional burden.',
    accentColor: Color(0xFFDB2777),
  ),
  _TipData(
    emoji: '🏃',
    title: 'Exercise in Moderation',
    summary:
        'Moderate exercise supports fertility; excessive exercise can disrupt your cycle.',
    detail:
        'The sweet spot: 30–45 minutes of moderate-intensity exercise most days. This supports healthy body weight, insulin sensitivity, and hormonal balance. However, very high-intensity or excessive endurance exercise (marathon training, intense CrossFit) can suppress ovulation, especially if combined with low body fat. If your period becomes irregular or disappears, reduce intensity.',
    accentColor: Color(0xFFEA580C),
  ),
  _TipData(
    emoji: '🛌',
    title: 'Prioritize 7–9 Hours of Sleep',
    summary:
        'Sleep quality directly affects the hormones that regulate your cycle.',
    detail:
        'Your reproductive hormones (FSH, LH, estrogen, progesterone) are regulated by the hypothalamus, which is sensitive to sleep patterns. Poor or irregular sleep disrupts these hormonal cascades, potentially affecting ovulation timing. Melatonin produced during deep sleep also has antioxidant effects that protect egg quality. Keep a consistent sleep schedule — even on weekends.',
    accentColor: Color(0xFF7C3AED),
  ),
  _TipData(
    emoji: '🚭',
    title: 'Eliminate Harmful Substances',
    summary:
        'Smoking, excessive alcohol, and recreational drugs all negatively impact fertility.',
    detail:
        'Smoking accelerates the depletion of your ovarian reserve (eggs) by years, increases miscarriage risk, and affects egg quality. Alcohol disrupts hormone levels and may impair implantation — no safe amount has been established during conception attempts. Recreational drugs (cannabis, opioids, cocaine) can suppress ovulation and affect sperm quality. Discuss all medications with your doctor.',
    accentColor: Color(0xFFDC2626),
  ),
];

const _medicalTips = [
  _TipData(
    emoji: '🏥',
    title: 'Get a Pre-Conception Check-up',
    summary:
        'A pre-conception appointment helps identify and address health issues before trying.',
    detail:
        'Schedule a pre-conception visit with your OB/GYN or GP. They will: review your medical and family history, check for infections (STIs, rubella immunity), assess thyroid function (hypothyroidism affects fertility), review current medications for safety, update vaccinations, and discuss genetic screening options. This visit is one of the most impactful steps you can take.',
    accentColor: Color(0xFF059669),
  ),
  _TipData(
    emoji: '🦋',
    title: 'Screen for Thyroid Disorders',
    summary:
        'Undiagnosed thyroid issues are a common and treatable cause of cycle irregularity.',
    detail:
        'The thyroid gland regulates metabolism and directly affects reproductive hormones. Both hypothyroidism (underactive) and hyperthyroidism (overactive) can cause irregular periods, anovulation, and increased miscarriage risk. A simple TSH blood test can identify thyroid dysfunction. When treated (often with medication), fertility often normalizes quickly.',
    accentColor: Color(0xFF7C3AED),
  ),
  _TipData(
    emoji: '🩺',
    title: 'Understand PCOS and Endometriosis',
    summary:
        'These conditions affect millions of women and are major but treatable causes of fertility challenges.',
    detail:
        'PCOS (Polycystic Ovary Syndrome) affects 6–12% of women of reproductive age and disrupts ovulation. Signs include irregular periods, excess androgen (acne, facial hair), and ovarian cysts on ultrasound. Endometriosis affects ~10% and causes tissue similar to the uterine lining to grow outside the uterus, affecting egg quality and implantation. Both can be managed with lifestyle changes and medical treatment.',
    accentColor: Color(0xFFEC4899),
  ),
  _TipData(
    emoji: '⏳',
    title: 'Know When to See a Specialist',
    summary:
        'Seeking help early is smart, not a sign of failure.',
    detail:
        'See a fertility specialist (reproductive endocrinologist) if: you\'ve been trying for 12 months under 35, or 6 months over 35; you have irregular or absent periods; you\'ve had 2 or more miscarriages; you have a history of pelvic inflammatory disease, endometriosis, or PCOS; or your partner has known fertility concerns. Early evaluation can save months of uncertainty.',
    accentColor: Color(0xFF2563EB),
  ),
];

const _intimacyTips = [
  _TipData(
    emoji: '💑',
    title: 'Keep Intimacy Enjoyable',
    summary:
        'TTC sex doesn\'t have to feel like a chore. Maintaining connection matters.',
    detail:
        'The pressure of timed intercourse can strain relationships and create performance anxiety. Maintain non-procreative intimacy throughout the month. Communicate openly with your partner about emotional needs. Consider making "regular" sex versus "timed" sex — having some spontaneous intimacy disconnected from fertility monitoring can help preserve the joy of your relationship.',
    accentColor: Color(0xFFEC4899),
  ),
  _TipData(
    emoji: '🌡️',
    title: 'Avoid Lubricants That Harm Sperm',
    summary:
        'Many common lubricants impair sperm motility significantly.',
    detail:
        'Studies show that commercial lubricants — including water-based, oil-based, and saliva — can reduce sperm motility by 60–100%. If you need lubrication, choose products specifically labeled "sperm-friendly" or "fertility-compatible" such as Pre-Seed, Conceive Plus, or YES Baby. Natural options like canola oil or raw egg whites are also thought to be less harmful to sperm.',
    accentColor: Color(0xFF7C3AED),
  ),
  _TipData(
    emoji: '🚿',
    title: 'Post-Sex Positioning is a Myth',
    summary:
        'You don\'t need to lie with your legs up. Sperm reach the cervix within seconds.',
    detail:
        'Sperm reach the cervical mucus within 15 seconds of ejaculation. While lying down briefly post-sex won\'t hurt, there\'s no scientific evidence that special positions (legs elevated, hips elevated) improve conception rates. Likewise, rushing to the bathroom won\'t wash out sperm already in the cervix. Focus on what\'s evidence-based: timing and sperm-friendly conditions.',
    accentColor: Color(0xFF059669),
  ),
  _TipData(
    emoji: '💬',
    title: 'Communicate Through the TTC Journey',
    summary:
        'Open communication with your partner prevents emotional distance.',
    detail:
        'The TTC journey can bring unexpected emotions: grief after negative tests, anxiety around fertile windows, and feelings of inadequacy. Couples who talk openly about these feelings report higher relationship satisfaction. Share your emotional experience, not just the logistics. Consider couples therapy or TTC support groups — they normalize the emotional rollercoaster and build resilience.',
    accentColor: Color(0xFFDB2777),
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// FEATURED TIP CARD
// ─────────────────────────────────────────────────────────────────────────────

class _FeaturedTipCard extends StatefulWidget {
  final _TipData tip;
  const _FeaturedTipCard({required this.tip});

  @override
  State<_FeaturedTipCard> createState() => _FeaturedTipCardState();
}

class _FeaturedTipCardState extends State<_FeaturedTipCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              widget.tip.accentColor.withOpacity(0.15),
              widget.tip.accentColor.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: widget.tip.accentColor.withOpacity(0.3), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: widget.tip.accentColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(widget.tip.emoji,
                      style: const TextStyle(fontSize: 28)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: widget.tip.accentColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '⭐ TOP TIP',
                          style: GoogleFonts.roboto(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: widget.tip.accentColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.tip.title,
                        style: GoogleFonts.roboto(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1E1B2E),
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: widget.tip.accentColor,
                  size: 22,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.tip.summary,
              style: GoogleFonts.roboto(
                fontSize: 13.5,
                color: const Color(0xFF374151),
                height: 1.5,
              ),
            ),
            if (_expanded) ...[
              const SizedBox(height: 14),
              Container(
                height: 1,
                color: widget.tip.accentColor.withOpacity(0.2),
              ),
              const SizedBox(height: 14),
              Text(
                widget.tip.detail,
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  color: const Color(0xFF4B5563),
                  height: 1.65,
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
// TIP LIST CARD
// ─────────────────────────────────────────────────────────────────────────────

class _TipListCard extends StatefulWidget {
  final _TipData tip;
  const _TipListCard({required this.tip});

  @override
  State<_TipListCard> createState() => _TipListCardState();
}

class _TipListCardState extends State<_TipListCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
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
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: widget.tip.accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(widget.tip.emoji,
                        style: const TextStyle(fontSize: 20)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.tip.title,
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E1B2E),
                    ),
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: widget.tip.accentColor,
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 12),
              Text(
                widget.tip.summary,
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: widget.tip.accentColor,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.tip.detail,
                style: GoogleFonts.roboto(
                  fontSize: 12.5,
                  color: const Color(0xFF4B5563),
                  height: 1.6,
                ),
              ),
            ] else ...[
              const SizedBox(height: 6),
              Text(
                widget.tip.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.roboto(
                  fontSize: 12.5,
                  color: const Color(0xFF6B7280),
                  height: 1.4,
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
// MYTH VS FACT SECTION
// ─────────────────────────────────────────────────────────────────────────────

class _MythVsFactSection extends StatefulWidget {
  const _MythVsFactSection();

  @override
  State<_MythVsFactSection> createState() => _MythVsFactSectionState();
}

class _MythVsFactSectionState extends State<_MythVsFactSection> {
  int _revealed = -1;

  final _myths = [
    _MythFact(
      myth: 'You can get pregnant any day of the month.',
      fact:
          'You can only conceive during a 6-day window each cycle — the 5 days before ovulation and ovulation day itself.',
    ),
    _MythFact(
      myth: 'Stress causes infertility.',
      fact:
          'While chronic extreme stress may affect ovulation, normal day-to-day stress does not cause infertility. Infertility itself causes stress — not the other way around for most people.',
    ),
    _MythFact(
      myth: 'You need to have sex every day when TTC.',
      fact:
          'Every other day during the fertile window is just as effective and more sustainable. Daily sex doesn\'t significantly deplete sperm count in healthy men.',
    ),
    _MythFact(
      myth: 'Legs up after sex improves your chances.',
      fact:
          'Sperm reach the cervical canal within 15 seconds. Post-sex positions don\'t improve pregnancy rates in any clinical study.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B2E),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🔍', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Text(
                'Myth vs. Fact',
                style: GoogleFonts.roboto(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Tap a myth to reveal the truth',
            style: GoogleFonts.roboto(
              fontSize: 12,
              color: Colors.white.withOpacity(0.55),
            ),
          ),
          const SizedBox(height: 16),
          ..._myths.asMap().entries.map((e) {
            final i = e.key;
            final item = e.value;
            final isRevealed = _revealed == i;
            return GestureDetector(
              onTap: () => setState(() => _revealed = isRevealed ? -1 : i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isRevealed
                      ? const Color(0xFF059669).withOpacity(0.15)
                      : Colors.white.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isRevealed
                        ? const Color(0xFF059669).withOpacity(0.4)
                        : Colors.white.withOpacity(0.1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isRevealed ? '✅' : '❌',
                            style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isRevealed ? item.fact : item.myth,
                            style: GoogleFonts.roboto(
                              fontSize: 13,
                              color: isRevealed
                                  ? const Color(0xFF6EE7B7)
                                  : Colors.white.withOpacity(0.75),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (!isRevealed) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Tap to reveal fact →',
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          color: const Color(0xFF7C3AED).withOpacity(0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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

class _MythFact {
  final String myth;
  final String fact;
  const _MythFact({required this.myth, required this.fact});
}

// ─────────────────────────────────────────────────────────────────────────────
// STATS CARD
// ─────────────────────────────────────────────────────────────────────────────

class _ConceptionStatsCard extends StatelessWidget {
  const _ConceptionStatsCard();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3E8FF), Color(0xFFFCE7F3)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDDD6FE), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📈 Did You Know?',
            style: GoogleFonts.roboto(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatBubble(
                value: '30%',
                label: 'Chance per cycle\nunder age 30',
                color: const Color(0xFF7C3AED),
              ),
              const SizedBox(width: 12),
              _StatBubble(
                value: '85%',
                label: 'Couples conceive\nwithin 1 year',
                color: const Color(0xFFDB2777),
              ),
              const SizedBox(width: 12),
              _StatBubble(
                value: '6',
                label: 'Days in your\nfertile window',
                color: const Color(0xFF059669),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Text('💡', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Couples who track their fertile window have up to 3× better conception rates than those who don\'t.',
                    style: GoogleFonts.roboto(
                      fontSize: 13,
                      color: const Color(0xFF374151),
                      height: 1.4,
                    ),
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

class _StatBubble extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatBubble({
    required this.value,
    required this.label,
    required this.color});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.roboto(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF374151),
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HOME CARD WIDGET (used in frag_home.dart)
// ─────────────────────────────────────────────────────────────────────────────

class ConceptionTipsCard extends StatelessWidget {
  const ConceptionTipsCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ConceptionTipsScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF5B4BD8), Color(0xFF7C3AED)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF5B4BD8).withOpacity(0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'FOR YOU',
                      style: GoogleFonts.roboto(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'All about\nconception:\ntips and advice',
                    style: GoogleFonts.roboto(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Read more',
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF5B4BD8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Sperm + egg illustration
            Column(
              children: [
                const SizedBox(height: 8),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.15),
                      ),
                    ),
                    const Text('🥚', style: TextStyle(fontSize: 40)),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('🌸', style: TextStyle(fontSize: 24)),
                const Text('✨', style: TextStyle(fontSize: 18)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
