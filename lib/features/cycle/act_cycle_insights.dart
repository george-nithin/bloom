import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/bloom_theme.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../yoga/act_yoga_home.dart';
import '../../models/yoga_models.dart';
import '../yoga/act_workout_player.dart';
import 'act_mood_checkin.dart';
import 'package:provider/provider.dart';

class CycleInsightsScreen extends StatefulWidget {
  final int dayNumber;
  final String phase;
  final String phaseDateRange;
  final String pregnancyChanceLabel;

  const CycleInsightsScreen({
    Key? key,
    required this.dayNumber,
    required this.phase,
    this.phaseDateRange = "",
    this.pregnancyChanceLabel = ""}) : super(key: key);

  @override
  State<CycleInsightsScreen> createState() => _CycleInsightsScreenState();
}

enum _IllustrationStyle { moon, bloom, sun, leaf }

/// Every drawn motif used by `_IllustratedIcon` across the whole screen —
/// mood, physical symptoms, the hero illustration, and the toolkit grid all
/// pull from this single shared set so the whole page reads as one
/// consistent illustration system instead of mixed emoji/system icons.
enum _Motif {
  cramp,
  backPain,
  tenderness,
  fatigue,
  bloating,
  acne,
  headache,
  cravings,
  glow,
  resilience,
  digestion,
  libido,
  moonRest,
  leafCalm,
  sunBurst,
  sparkle,
  waterDrop,
  bolt,
  heart,
  journal,
  breath,
  meal}

class _CycleInsightsScreenState extends State<CycleInsightsScreen>
    with TickerProviderStateMixin {
  static const int _cycleLength = 28;

  late final AnimationController _entranceController;
  late final AnimationController _floatController;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _floatController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  final Map<String, Map<String, dynamic>> _phaseData = {
    'menstruation': {
      'title': 'The Menstrual Phase',
      'subtitle': 'The "Winter" of your cycle',
      'gradient': const [Color(0xFFFFD7D2), Color(0xFFFFF1EE)],
      'accent': const Color(0xFFE85D75),
      'description':
          "All your hormone levels drop to their lowest point. This sudden drop signals the uterus to shed its lining.",
      'energy': "Low. You might feel tired, withdrawn, or crave extra sleep.",
      'mood':
          "Reflective, quiet, intuitive. Some people feel relief as PMS symptoms fade.",
      'physical':
          "Cramping, lower back ache, pelvic heaviness, breast tenderness.",
      'support':
          "Rest. This is not the time to push through exhaustion. Go to bed early.",
      'nutrition':
          "Warm, comforting, nutrient-dense foods. Think soups, stews, root vegetables. Replenish iron with dark leafy greens, beans, or red meat.",
      'movement':
          "Keep it gentle. Stretching, walking, restorative yoga. Avoid high-intensity workouts on heavy flow days.",
      'energyPercent': 0.25,
      'energyChip': 'Low Energy',
      'moodChip': 'Quiet Mind',
      'physicalChip': 'Rest & Restore',
      'fertilityDefault': 'Low',
      'hormoneNote':
          "Estrogen and progesterone are both at their lowest — that drop is what triggers your period.",
      'journeyGroup': 0,
      'illustrationStyle': _IllustrationStyle.moon,
      'moodMotifs': [_Motif.fatigue, _Motif.moonRest, _Motif.breath],
      'physicalIcons': [
        {'motif': _Motif.cramp, 'asset': 'assets/images/pregnancy/symptoms/cramps.png', 'label': 'Cramping'},
        {'motif': _Motif.backPain, 'asset': 'assets/images/pregnancy/symptoms/backpain.png', 'label': 'Lower Back'},
        {'motif': _Motif.tenderness, 'asset': 'assets/images/pregnancy/symptoms/breasttenderness.png', 'label': 'Tenderness'},
      ]},
    'follicular phase': {
      'title': 'The Follicular Phase',
      'subtitle': 'The "Spring" of your cycle',
      'gradient': const [Color(0xFFDCEFD3), Color(0xFFF1F8EC)],
      'accent': const Color(0xFF6BAA5C),
      'description':
          "Your pituitary gland releases FSH to stimulate the ovaries. Estrogen rises, which starts thickening the uterine lining again.",
      'energy':
          "Rising. You feel lighter, more refreshed, and ready to take on new things.",
      'mood': "Optimistic, creative, outgoing, focused. Brain fog lifts.",
      'physical':
          "Skin might clear up and look glowing. You feel stronger and more resilient.",
      'support':
          "Great time for brainstorming, starting new projects, and socializing.",
      'nutrition':
          "Lighter, vibrant, fresh foods. Salads, fermented foods, lean proteins, and complex carbs to fuel your activity.",
      'movement':
          "Capitalize on rising energy. Running, hiking, strength training, dancing.",
      'energyPercent': 0.68,
      'energyChip': 'Moderate Energy',
      'moodChip': 'Gentle Mind',
      'physicalChip': 'Listen to Your Body',
      'fertilityDefault': 'Moderate',
      'hormoneNote':
          "Estrogen is beginning to rise, helping improve energy, focus, and mood while preparing your body for ovulation.",
      'journeyGroup': 1,
      'illustrationStyle': _IllustrationStyle.bloom,
      'moodMotifs': [_Motif.sparkle, _Motif.leafCalm, _Motif.glow],
      'physicalIcons': [
        {'motif': _Motif.glow, 'asset': 'assets/images/pregnancy/symptoms/clear-skin.png', 'label': 'Clearer Skin'},
        {'motif': _Motif.resilience, 'asset': 'assets/images/pregnancy/symptoms/resilience.png', 'label': 'Resilience'},
        {'motif': _Motif.bolt, 'asset': 'assets/images/pregnancy/symptoms/physicalstrength.png', 'label': 'Strength'},
      ]},
    'ovulation': {
      'title': 'The Ovulation Phase',
      'subtitle': 'The "Summer" of your cycle',
      'gradient': const [Color(0xFFD9C7F0), Color(0xFFF1E9FA)],
      'accent': const Color(0xFF7B5EA7),
      'description':
          "Estrogen peaks, triggering a surge in LH, which causes the dominant follicle to burst and release a mature egg. This is your fertile window.",
      'energy': "Peak! You might feel electric, confident, and highly social.",
      'mood': "Magnetic, communicative, outwardly focused.",
      'physical':
          "Heightened libido. Cervical fluid becomes wet, slippery, and clear to help sperm travel.",
      'support':
          "Schedule important meetings, dates, presentations, or difficult conversations. Your communication skills are sharpest here.",
      'nutrition':
          "Raw veggies, fiber-rich foods (to help clear excess estrogen), seeds, and lighter meals.",
      'movement':
          "High-intensity workouts, group fitness classes, anything that lets you burn off extra energy.",
      'energyPercent': 0.92,
      'energyChip': 'Peak Energy',
      'moodChip': 'Magnetic Mind',
      'physicalChip': 'Body Awareness',
      'fertilityDefault': 'High',
      'hormoneNote':
          "Estrogen has peaked and triggered an LH surge — this is your fertile window.",
      'journeyGroup': 2,
      'illustrationStyle': _IllustrationStyle.sun,
      'moodMotifs': [_Motif.sparkle, _Motif.heart, _Motif.sunBurst],
      'physicalIcons': [
        {'motif': _Motif.libido, 'asset': 'assets/images/pregnancy/symptoms/increased-libido.png', 'label': 'Libido Up'},
        {'motif': _Motif.waterDrop, 'asset': 'assets/images/pregnancy/symptoms/discharge.png', 'label': 'Fertile Signs'},
        {'motif': _Motif.sunBurst, 'asset': 'assets/images/pregnancy/symptoms/clear-skin.png', 'label': 'Peak Glow'},
      ]},
    'luteal phase': {
      'title': 'The Luteal Phase',
      'subtitle': 'The "Autumn" of your cycle',
      'gradient': const [Color(0xFFFFEDD2), Color(0xFFFFF9EE)],
      'accent': const Color(0xFFF2A65A),
      'description':
          "The ruptured follicle transforms into the corpus luteum, pumping out Progesterone. Progesterone stabilizes the uterine lining and acts as a natural sedative.",
      'energy':
          "Declining. You may feel sluggish or unmotivated as your period approaches.",
      'mood':
          "Sensitive, irritable, anxious, or critical. The inner critic can get loud.",
      'physical':
          "Bloating, breast swelling/tenderness, headaches, changes in digestion, acne breakouts, food cravings.",
      'support':
          "Focus on deep, solo work. Edit, organize, declutter, finish up existing tasks. Decline unnecessary social invitations.",
      'nutrition':
          "Complex carbohydrates to support serotonin levels. Magnesium-rich foods to help with cramping and anxiety. Reduce caffeine and salt.",
      'movement':
          "Transition from intense cardio to Pilates, strength training, and eventually yoga or walking.",
      'energyPercent': 0.40,
      'energyChip': 'Declining Energy',
      'moodChip': 'Sensitive Mind',
      'physicalChip': 'Extra Care',
      'fertilityDefault': 'Low',
      'hormoneNote':
          "Progesterone rises to stabilize the uterine lining, then falls sharply if you don't conceive.",
      'journeyGroup': 3,
      'illustrationStyle': _IllustrationStyle.leaf,
      'moodMotifs': [_Motif.fatigue, _Motif.breath, _Motif.tenderness],
      'physicalIcons': [
        {'motif': _Motif.bloating, 'asset': 'assets/images/pregnancy/symptoms/bloating.png', 'label': 'Bloating'},
        {'motif': _Motif.tenderness, 'asset': 'assets/images/pregnancy/symptoms/breasttenderness.png', 'label': 'Tenderness'},
        {'motif': _Motif.headache, 'asset': 'assets/images/pregnancy/symptoms/headache.png', 'label': 'Headaches'},
      ]},
    'early luteal phase': {
      'title': 'The Early Luteal Phase',
      'subtitle': 'The "Early Autumn" of your cycle',
      'gradient': const [Color(0xFFFFEDD2), Color(0xFFFFF9EE)],
      'accent': const Color(0xFFF2A65A),
      'description':
          "The ruptured follicle transforms into the corpus luteum, pumping out Progesterone. Progesterone stabilizes the uterine lining and acts as a natural sedative.",
      'energy':
          "Still feeling okay, but energy starts to level out and shift inward.",
      'mood': "More inclined to wrap things up rather than start new things.",
      'physical':
          "Slight changes in digestion or breast tenderness might begin.",
      'support':
          "Focus on deep, solo work. Edit, organize, declutter, finish up existing tasks. Decline unnecessary social invitations.",
      'nutrition':
          "Complex carbohydrates to support serotonin levels. Magnesium-rich foods to help with cramping and anxiety. Reduce caffeine and salt.",
      'movement':
          "Transition from intense cardio to Pilates, strength training, and eventually yoga or walking.",
      'energyPercent': 0.55,
      'energyChip': 'Steady Energy',
      'moodChip': 'Focused Mind',
      'physicalChip': 'Stay Grounded',
      'fertilityDefault': 'Low',
      'hormoneNote':
          "Progesterone is climbing, gently settling your energy and mood inward.",
      'journeyGroup': 3,
      'illustrationStyle': _IllustrationStyle.leaf,
      'moodMotifs': [_Motif.leafCalm, _Motif.journal, _Motif.breath],
      'physicalIcons': [
        {'motif': _Motif.digestion, 'asset': 'assets/images/pregnancy/symptoms/constipation.png', 'label': 'Digestion Shift'},
        {'motif': _Motif.tenderness, 'asset': 'assets/images/pregnancy/symptoms/breasttenderness.png', 'label': 'Tenderness Begins'},
        {'motif': _Motif.leafCalm, 'asset': 'assets/images/pregnancy/symptoms/resilience.png', 'label': 'Grounding'},
      ]},
    'late luteal phase': {
      'title': 'The Late Luteal Phase',
      'subtitle': 'The "Late Autumn" of your cycle (PMS)',
      'gradient': const [Color(0xFFFFEDD2), Color(0xFFFFF9EE)],
      'accent': const Color(0xFFF2A65A),
      'description':
          "If you don't get pregnant, the corpus luteum breaks down, progesterone drops sharply, and PMS begins.",
      'energy': "Declining. You may feel sluggish or unmotivated.",
      'mood': "Sensitive, irritable, anxious, or critical.",
      'physical':
          "Bloating, breast swelling/tenderness, headaches, changes in digestion, acne breakouts, food cravings.",
      'support':
          "Focus on deep, solo work. Edit, organize, declutter, finish up existing tasks. Decline unnecessary social invitations.",
      'nutrition':
          "Complex carbohydrates to support serotonin levels. Magnesium-rich foods to help with cramping and anxiety. Reduce caffeine and salt.",
      'movement':
          "Transition from intense cardio to Pilates, strength training, and eventually yoga or walking.",
      'energyPercent': 0.30,
      'energyChip': 'Low Energy',
      'moodChip': 'Tender Mind',
      'physicalChip': 'Extra Care',
      'fertilityDefault': 'Very Low',
      'hormoneNote':
          "Progesterone drops sharply now, which is what brings on PMS symptoms.",
      'journeyGroup': 3,
      'illustrationStyle': _IllustrationStyle.leaf,
      'moodMotifs': [_Motif.fatigue, _Motif.moonRest, _Motif.tenderness],
      'physicalIcons': [
        {'motif': _Motif.bloating, 'asset': 'assets/images/pregnancy/symptoms/bloating.png', 'label': 'Bloating'},
        {'motif': _Motif.acne, 'asset': 'assets/images/pregnancy/symptoms/acne.png', 'label': 'Breakouts'},
        {'motif': _Motif.cravings, 'asset': 'assets/images/pregnancy/symptoms/food cravings.png', 'label': 'Cravings'},
      ]}};

  Map<String, dynamic> _getPhaseData() {
    String key = widget.phase.toLowerCase();
    
    // Normalize phase names that might come with ' phase' suffix from the home screen
    if (key == 'menstrual phase') key = 'menstruation';
    if (key == 'ovulation phase') key = 'ovulation';

    if (_phaseData.containsKey(key)) {
      return _phaseData[key]!;
    }
    // Default fallback
    return {
      'title': widget.phase,
      'subtitle': 'Understanding your rhythm',
      'gradient': const [Color(0xFFEADFF5), Color(0xFFF5D0E8)],
      'accent': BloomColors.primary,
      'description': "Listen to your body today.",
      'energy': "Variable.",
      'mood': "Check in with yourself.",
      'physical': "Varies day to day.",
      'support': "Take it easy and track your symptoms.",
      'nutrition': "Eat balanced, whole foods.",
      'movement': "Move in a way that feels good to you today.",
      'energyPercent': 0.5,
      'energyChip': 'Balanced Energy',
      'moodChip': 'Check In',
      'physicalChip': 'Listen to Your Body',
      'fertilityDefault': '—',
      'hormoneNote': "Every cycle is a little different — tune in today.",
      'journeyGroup': 0,
      'illustrationStyle': _IllustrationStyle.bloom,
      'moodMotifs': [_Motif.leafCalm, _Motif.heart, _Motif.sunBurst],
      'physicalIcons': [
        {'motif': _Motif.breath, 'label': 'Listen In'},
        {'motif': _Motif.heart, 'label': 'Self Care'},
        {'motif': _Motif.waterDrop, 'label': 'Stay Hydrated'},
      ]};
  }

  void _showNutritionSheet(BuildContext context, Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: BloomColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  _IllustratedIcon(
                    motif: _Motif.meal,
                    color: data['accent'],
                    size: 48,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "Nutrition",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                "What to eat",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: data['accent'],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                data['nutrition'],
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade800,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              BloomDarkButton(
                label: "Got it",
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("$feature is coming soon 💛")));
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    final data = _getPhaseData();
    final List<Color> gradient = data['gradient'];
    final Color accent = data['accent'];

    final int nextPeriodIn = (_cycleLength - widget.dayNumber).clamp(
      0,
      _cycleLength,
    );
    // Typical 28-day hormone levels (0 to 1 normalized)
    const List<double> estrogenData = [
      0.15, 0.15, 0.15, 0.16, 0.17, // 1-5
      0.20, 0.25, 0.35, 0.50, 0.70, // 6-10
      0.90, 1.00, 0.60, 0.30, 0.25, // 11-15
      0.30, 0.35, 0.40, 0.50, 0.60, // 16-20
      0.65, 0.60, 0.50, 0.40, 0.30, // 21-25
      0.20, 0.15, 0.15              // 26-28
    ];
    const List<double> progesteroneData = [
      0.05, 0.05, 0.05, 0.05, 0.05, // 1-5
      0.05, 0.05, 0.05, 0.05, 0.05, // 6-10
      0.06, 0.08, 0.10, 0.15, 0.25, // 11-15
      0.40, 0.60, 0.80, 0.95, 1.00, // 16-20
      0.95, 0.85, 0.70, 0.50, 0.30, // 21-25
      0.15, 0.08, 0.05              // 26-28
    ];

    int safeDayIndex = (widget.dayNumber - 1).clamp(0, 27);
    double estrogenLevel = estrogenData[safeDayIndex];
    double progesteroneLevel = progesteroneData[safeDayIndex];
    // Energy level based on estrogen and progesterone balance
    double energyLevel = ((estrogenLevel * 0.7) + ((1 - progesteroneLevel) * 0.3)).clamp(0.0, 1.0);

    // Map the cycle progress into 4 equal percentage sections (0-25%, 25-50%, 50-75%, 75-100%)
    double progressPercent = 0.0;
    if (widget.dayNumber <= 5) {
      // Menstrual (1-5)
      progressPercent = 0.0 + ((widget.dayNumber) / 5.0) * 0.25;
    } else if (widget.dayNumber <= 13) {
      // Follicular (6-13)
      progressPercent = 0.25 + ((widget.dayNumber - 5) / 8.0) * 0.25;
    } else if (widget.dayNumber <= 17) {
      // Ovulation (14-17)
      progressPercent = 0.50 + ((widget.dayNumber - 13) / 4.0) * 0.25;
    } else {
      // Luteal (18-28)
      progressPercent = 0.75 + ((widget.dayNumber - 17) / 11.0) * 0.25;
    }
    final String fertilityLabel = widget.pregnancyChanceLabel.isNotEmpty
        ? widget.pregnancyChanceLabel
        : data['fertilityDefault'];

    return Scaffold(
      backgroundColor: BloomColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(context),
              const SizedBox(height: 20),
              _FadeSlideIn(
                controller: _entranceController,
                start: 0.0,
                end: 0.45,
                child: _buildHeroCard(
                  context,
                  data,
                  gradient,
                  accent,
                  fertilityLabel,
                  nextPeriodIn,
                ),
              ),
              const SizedBox(height: 32),
              _FadeSlideIn(
                controller: _entranceController,
                start: 0.1,
                end: 0.55,
                child: _sectionHeader(
                  "How You Might Feel",
                  Icons.favorite_rounded,
                  const Color(0xFFCB6FA9),
                  "Insights based on your current phase",
                ),
              ),
              const SizedBox(height: 16),
              _FadeSlideIn(
                controller: _entranceController,
                start: 0.15,
                end: 0.7,
                child: _buildFeelSection(data, energyLevel),
              ),
              const SizedBox(height: 32),
              _FadeSlideIn(
                controller: _entranceController,
                start: 0.25,
                end: 0.7,
                child: _sectionHeader(
                  "What's Happening Inside",
                  Icons.biotech_rounded,
                  const Color(0xFF7B5EA7),
                  "A quick look at your body's inner world",
                ),
              ),
              const SizedBox(height: 16),
              _FadeSlideIn(
                controller: _entranceController,
                start: 0.3,
                end: 0.75,
                child: _buildInsideSection(data, progressPercent, nextPeriodIn),
              ),
              _buildRecommendedYoga(data['title']),
              const SizedBox(height: 32),
              _FadeSlideIn(
                controller: _entranceController,
                start: 0.4,
                end: 0.85,
                child: _sectionHeader(
                  "Your Toolkit",
                  Icons.auto_awesome_rounded,
                  const Color(0xFFE07A3E),
                  "Resources to support you every day",
                ),
              ),
              const SizedBox(height: 16),
              _FadeSlideIn(
                controller: _entranceController,
                start: 0.45,
                end: 0.95,
                child: _buildToolkitGrid(context, data),
              ),
              const SizedBox(height: 24),
              _buildFooterNote(),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Top bar
  // ---------------------------------------------------------------------
  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        _circleIconButton(
          icon: Icons.arrow_back_ios_new,
          onTap: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  "Cycle Insights",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BloomColors.textDark,
                  ),
                ),
                SizedBox(width: 6),
                Text("🌸", style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.ios_share, size: 16, color: BloomColors.textDark),
              SizedBox(width: 6),
              Text(
                "Share",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: BloomColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Icon(icon, size: 16, color: BloomColors.textDark),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Hero card
  // ---------------------------------------------------------------------
  Widget _buildHeroCard(
    BuildContext context,
    Map<String, dynamic> data,
    List<Color> gradient,
    Color accent,
    String fertilityLabel,
    int nextPeriodIn,
  ) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [gradient.first, gradient.last],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        children: [
          // soft decorative glow, modern depth touch
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.18),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['subtitle'] ?? "Understand Your\nBody Today",
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              height: 1.15,
                              color: BloomColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            data['description'] ?? "Everything changes throughout your cycle — here's what your body is experiencing today and how to support it.",
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.4,
                              color: BloomColors.textDark.withOpacity(0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _HeroIllustration(
                        accent: accent,
                        style: data['illustrationStyle'],
                        floatAnimation: _floatController,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _FadeSlideIn(
                        controller: _entranceController,
                        start: 0.15,
                        end: 0.5,
                        child: _heroChip(
                          icon: Icons.calendar_today_rounded,
                          iconColor: accent,
                          label: "Today · Day ${widget.dayNumber}",
                          value: data['title'].toString().replaceFirst(
                            'The ',
                            '',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _FadeSlideIn(
                        controller: _entranceController,
                        start: 0.22,
                        end: 0.57,
                        child: _heroChip(
                          icon: Icons.favorite_rounded,
                          iconColor: const Color(0xFF7B5EA7),
                          label: "Fertility Chance",
                          value: fertilityLabel,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _FadeSlideIn(
                        controller: _entranceController,
                        start: 0.29,
                        end: 0.64,
                        child: _heroChip(
                          icon: Icons.water_drop_rounded,
                          iconColor: const Color(0xFFE85D75),
                          label: "Next Period In",
                          value: "$nextPeriodIn days",
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroChip({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 12, color: iconColor),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: BloomColors.textDark.withOpacity(0.6),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: BloomColors.textDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Shared section header (modernized: icon badge instead of raw emoji)
  // ---------------------------------------------------------------------
  Widget _sectionHeader(
    String title,
    IconData icon,
    Color iconColor,
    String trailing,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 15, color: iconColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: BloomColors.textDark,
            ),
          ),
        ),
        Flexible(
          child: Text(
            trailing,
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 10.5, color: Colors.grey.shade500),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // "How You Might Feel" section — 2 cards on row one, 1 full-width below
  // ---------------------------------------------------------------------
  Widget _buildFeelSection(Map<String, dynamic> data, double energyLevel) {
    final List<_Motif> moodMotifs = List<_Motif>.from(data['moodMotifs']);
    final List<Map<String, dynamic>> physicalIcons =
        List<Map<String, dynamic>>.from(data['physicalIcons']);

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _EnergyBankCard(
                  percent: energyLevel,
                  description: data['energy'],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FeelCard(
                  label: "MOOD",
                  title: "Emotional State",
                  description: data['mood'],
                  chipLabel: data['moodChip'],
                  baseColor: const Color(0xFFCB6FA9),
                  visual: _MoodIllustrationRow(
                    motifs: moodMotifs,
                    color: const Color(0xFFCB6FA9),
                    floatAnimation: _floatController,
                  ),
                  chipIcon: Icons.favorite_rounded,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _FeelCard(
          label: "PHYSICAL",
          title: "Physical Changes",
          description: data['physical'],
          chipLabel: data['physicalChip'],
          baseColor: const Color(0xFF3F9E96),
          visual: _PulseMotif(
            motif: physicalIcons.first['motif'] as _Motif,
            assetPath: physicalIcons.first['asset'] as String?,
            color: const Color(0xFF3F9E96),
            pulse: _pulseController,
          ),
          footer: _PhysicalIconGrid(
            items: physicalIcons,
            color: const Color(0xFF3F9E96),
            entrance: _entranceController,
          ),
          chipIcon: Icons.eco_rounded,
          wide: true,
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // "What's Happening Inside" section — 2 cards on row one, 1 full-width below
  // ---------------------------------------------------------------------
  Widget _buildInsideSection(
    Map<String, dynamic> data,
    double progressPercent,
    int nextPeriodIn,
  ) {
    return Column(
      children: [
        _CycleProgressCard(
          percent: progressPercent,
          nextPeriodIn: nextPeriodIn,
          dayNumber: widget.dayNumber,
        ),
        const SizedBox(height: 12),
        _insideCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Today's Hormonal Activity",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  GestureDetector(
                    onTap: () {
                      _showHormoneInfoSheet(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.question_mark_rounded,
                        size: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                data['hormoneNote'],
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 100,
                width: double.infinity,
                child: _HormoneChart(pulse: _pulseController, progressPercent: progressPercent),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _legendDot(const Color(0xFFE85D75), "Estrogen"),
                  const SizedBox(width: 14),
                  _legendDot(const Color(0xFF7B5EA7), "Progesterone"),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _insideCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Toolkit section
  // ---------------------------------------------------------------------
  Widget _buildToolkitGrid(BuildContext context, Map<String, dynamic> data) {
    final items = <_ToolkitItem>[
      _ToolkitItem(
        title: "Move With\nYour Body",
        description: data['movement'] ?? "Choose workouts designed for your current hormone levels and energy.",
        motif: _Motif.resilience,
        color: const Color(0xFF6BAA5C),
        buttonLabel: "Explore Yoga",
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => YogaHomeScreen(),
            ),
          );
        },
      ),
      _ToolkitItem(
        title: "Fuel Your\nCycle",
        description: data['nutrition'] ?? "Foods rich in iron, magnesium, and healthy fats can help reduce symptoms and improve recovery.",
        motif: _Motif.meal,
        color: const Color(0xFFE07A3E),
        buttonLabel: "View Nutrition",
        onTap: () => _showNutritionSheet(context, data),
      ),
      _ToolkitItem(
        title: "Reflect\nToday",
        description:
            "Track your mood, symptoms, and thoughts to better understand your cycle over time.",
        motif: _Motif.journal,
        color: const Color(0xFF7B5EA7),
        buttonLabel: "Open Journal",
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MoodCheckinScreen(),
            ),
          );
        },
      ),
      _ToolkitItem(
        title: "Self-Care\nIdeas",
        description: data['support'] ?? "Simple activities designed to help you feel calmer, more rested, and emotionally balanced.",
        motif: _Motif.heart,
        color: const Color(0xFF4A76D4),
        buttonLabel: "View Tips",
        onTap: () => _showComingSoon(context, "Self-care tips"),
      ),
      _ToolkitItem(
        title: "Take a Deep\nBreath",
        description:
            "2-minute guided breathing exercises to reduce stress and improve relaxation.",
        motif: _Motif.breath,
        color: const Color(0xFF9B7FD4),
        buttonLabel: "Start Exercise",
        onTap: () => _showComingSoon(context, "Breathing exercises"),
      ),
      _ToolkitItem(
        title: "Stay\nHydrated",
        description: "Hydration supports hormone balance and reduces fatigue.",
        motif: _Motif.waterDrop,
        color: const Color(0xFF3FA9B0),
        buttonLabel: "Track Water",
        onTap: () => _showComingSoon(context, "Water tracking"),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.92,
      ),
      itemBuilder: (context, index) => _ToolkitCard(item: items[index]),
    );
  }

  Widget _buildFooterNote() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Text("🌸", style: TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "Every body is unique. These insights are here to guide you, not define you.",
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ),
          const Icon(Icons.favorite, size: 16, color: Color(0xFFE85D75)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Recommended yoga (kept from original, lightly restyled)
  // ---------------------------------------------------------------------
  Widget _buildRecommendedYoga(String currentPhaseTitle) {
    String searchPhase = currentPhaseTitle.toLowerCase();
    
    final matchingSessions = context.read<BloomState>().exercises
        .where((s) => (s.menstrualCycle?.containsKey(searchPhase) ?? false) && s.menstrualCycle![searchPhase]!.status != 'avoid')
        .toList();

    if (matchingSessions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        const Text(
          "Recommended Yoga",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: BloomColors.textDark,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 112,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: matchingSessions.length,
            itemBuilder: (context, index) {
              final session = matchingSessions[index];
              final hasImage = session.imageUrl.isNotEmpty || session.thumbnailUrl.isNotEmpty;
              final displayImage = session.imageUrl.isNotEmpty ? session.imageUrl : session.thumbnailUrl;
              final int durationMinutes = session.durationOptionsSeconds.isNotEmpty ? session.durationOptionsSeconds.first ~/ 60 : 0;
              return GestureDetector(
                onTap: () {
                  final tempWorkout = YogaWorkout(
                    id: session.id,
                    title: session.name,
                    durationMinutes: durationMinutes,
                    difficulty: session.difficulty.isNotEmpty ? session.difficulty : 'All Levels',
                    calories: 100,
                    equipment: session.equipmentRequired ? session.equipment.join(", ") : 'Mat',
                    illustration: hasImage ? displayImage : '🧘',
                    exercises: [],
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          WorkoutPlayerScreen(workout: tempWorkout),
                    ),
                  );
                },
                child: Container(
                  width: 220,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child:
                              hasImage
                              ? Image.network(
                                  displayImage,
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Text(
                                    "🧘",
                                    style: TextStyle(fontSize: 28),
                                  ),
                                )
                              : const Text(
                                  "🧘",
                                  style: TextStyle(fontSize: 28),
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              session.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "$durationMinutes min",
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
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
}

// ===========================================================================
// Small helper models & widgets
// ===========================================================================

class _ToolkitItem {
  final String title;
  final String description;
  final _Motif motif;
  final Color color;
  final String buttonLabel;
  final VoidCallback onTap;

  _ToolkitItem({
    required this.title,
    required this.description,
    required this.motif,
    required this.color,
    required this.buttonLabel,
    required this.onTap});
}

/// Fades in and slides up a child, driven by a shared entrance controller
/// and an `Interval` so sections can stagger in one after another instead
/// of all popping in at once.
class _FadeSlideIn extends StatelessWidget {
  final Animation<double> controller;
  final double start;
  final double end;
  final Widget child;

  const _FadeSlideIn({
    required this.controller,
    required this.child,
    this.start = 0.0,
    this.end = 1.0});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    final curved = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: curved,
      child: child,
      builder: (context, child) {
        return Opacity(
          opacity: curved.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - curved.value) * 22),
            child: child,
          ),
        );
      },
    );
  }
}

/// ---------------------------------------------------------------------
/// Illustrated icon system — a soft gradient blob badge with a small
/// hand-drawn motif inside. Used for mood, physical symptoms, the hero
/// illustration, and the toolkit grid so the whole page shares one
/// consistent illustration language instead of mixed emoji/system icons.
/// ---------------------------------------------------------------------
class _IllustratedIcon extends StatelessWidget {
  final _Motif? motif;
  final String? assetPath;
  final Color color;
  final double size;
  const _IllustratedIcon({
    this.motif,
    this.assetPath,
    required this.color,
    this.size = 44});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withOpacity(0.24), color.withOpacity(0.1)],
        ),
      ),
      padding: EdgeInsets.all(assetPath != null ? size * 0.15 : size * 0.24),
      child: assetPath != null
          ? Image.asset(assetPath!, width: size * 0.7, height: size * 0.7)
          : (motif != null ? CustomPaint(
              painter: _MotifPainter(motif: motif!, color: color),
            ) : const SizedBox.shrink()),
    );
  }
}

class _MotifPainter extends CustomPainter {
  final _Motif motif;
  final Color color;
  _MotifPainter({required this.motif, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    final w = size.width;
    final h = size.height;
    final c = Offset(w / 2, h / 2);

    switch (motif) {
      case _Motif.cramp:
        final path = Path()
          ..moveTo(0, h * 0.5)
          ..lineTo(w * 0.2, h * 0.25)
          ..lineTo(w * 0.4, h * 0.7)
          ..lineTo(w * 0.6, h * 0.25)
          ..lineTo(w * 0.8, h * 0.7)
          ..lineTo(w, h * 0.5);
        canvas.drawPath(path, stroke);
        break;

      case _Motif.backPain:
        final path = Path();
        for (double t = 0; t <= 1; t += 0.02) {
          final angle = t * math.pi * 3.2;
          final r = (w * 0.42) * (1 - t * 0.85);
          final x = c.dx + r * math.cos(angle);
          final y = c.dy + r * math.sin(angle);
          if (t == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        canvas.drawPath(path, stroke);
        break;

      case _Motif.tenderness:
      case _Motif.heart:
        _drawHeart(canvas, c, w * 0.34, fill);
        break;

      case _Motif.fatigue:
        final eye = Path()
          ..moveTo(w * 0.15, h * 0.55)
          ..quadraticBezierTo(w * 0.28, h * 0.4, w * 0.4, h * 0.55);
        canvas.drawPath(eye, stroke);
        final zPaint = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.09
          ..strokeCap = StrokeCap.round;
        final zPath = Path()
          ..moveTo(w * 0.58, h * 0.3)
          ..lineTo(w * 0.82, h * 0.3)
          ..lineTo(w * 0.58, h * 0.55)
          ..lineTo(w * 0.82, h * 0.55);
        canvas.drawPath(zPath, zPaint);
        break;

      case _Motif.bloating:
        final rect = Rect.fromCenter(
          center: c,
          width: w * 0.7,
          height: h * 0.7,
        );
        canvas.drawArc(rect, math.pi * 0.15, math.pi * 1.7, false, stroke);
        final wave = Path()
          ..moveTo(w * 0.25, h * 0.55)
          ..quadraticBezierTo(w * 0.4, h * 0.4, w * 0.5, h * 0.55)
          ..quadraticBezierTo(w * 0.6, h * 0.7, w * 0.75, h * 0.55);
        canvas.drawPath(wave, stroke);
        break;

      case _Motif.acne:
        final dots = [
          Offset(w * 0.35, h * 0.35),
          Offset(w * 0.62, h * 0.3),
          Offset(w * 0.45, h * 0.6),
          Offset(w * 0.68, h * 0.62),
        ];
        for (final d in dots) {
          canvas.drawCircle(d, w * 0.06, fill);
        }
        break;

      case _Motif.headache:
        canvas.drawCircle(c, w * 0.36, stroke);
        _drawBolt(canvas, size, fill);
        break;

      case _Motif.cravings:
        final base = Path()
          ..addOval(Rect.fromCircle(center: c, radius: w * 0.32));
        final bite = Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(c.dx + w * 0.26, c.dy - h * 0.2),
              radius: w * 0.16,
            ),
          );
        final result = Path.combine(PathOperation.difference, base, bite);
        canvas.drawPath(result, fill);
        break;

      case _Motif.glow:
      case _Motif.sunBurst:
        canvas.drawCircle(c, w * 0.2, fill);
        for (int i = 0; i < 8; i++) {
          final angle = (i / 8) * 2 * math.pi;
          final start = Offset(
            c.dx + w * 0.3 * math.cos(angle),
            c.dy + w * 0.3 * math.sin(angle),
          );
          final end = Offset(
            c.dx + w * 0.44 * math.cos(angle),
            c.dy + w * 0.44 * math.sin(angle),
          );
          canvas.drawLine(start, end, stroke);
        }
        break;

      case _Motif.resilience:
        final path = Path()
          ..moveTo(w * 0.15, h * 0.7)
          ..lineTo(w * 0.4, h * 0.35)
          ..lineTo(w * 0.55, h * 0.55)
          ..lineTo(w * 0.85, h * 0.25);
        canvas.drawPath(path, stroke);
        break;

      case _Motif.digestion:
        final path = Path()
          ..moveTo(w * 0.15, h * 0.5)
          ..quadraticBezierTo(w * 0.35, h * 0.3, w * 0.5, h * 0.5)
          ..quadraticBezierTo(w * 0.65, h * 0.7, w * 0.85, h * 0.5);
        canvas.drawPath(path, stroke);
        _drawArrowHead(canvas, Offset(w * 0.85, h * 0.5), w * 0.08, fill);
        break;

      case _Motif.libido:
        _drawHeart(
          canvas,
          Offset(c.dx - w * 0.1, c.dy + h * 0.02),
          w * 0.2,
          fill,
        );
        _drawHeart(
          canvas,
          Offset(c.dx + w * 0.14, c.dy - h * 0.06),
          w * 0.2,
          Paint()..color = color.withOpacity(0.55),
        );
        break;

      case _Motif.moonRest:
        final outer = Path()
          ..addOval(Rect.fromCircle(center: c, radius: w * 0.32));
        final innerCircle = Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(c.dx + w * 0.14, c.dy - h * 0.05),
              radius: w * 0.28,
            ),
          );
        final moon = Path.combine(PathOperation.difference, outer, innerCircle);
        canvas.drawPath(moon, fill);
        break;

      case _Motif.leafCalm:
        final leaf = Path()
          ..moveTo(c.dx, h * 0.78)
          ..quadraticBezierTo(w * 0.15, h * 0.4, c.dx, h * 0.2)
          ..quadraticBezierTo(w * 0.85, h * 0.4, c.dx, h * 0.78)
          ..close();
        canvas.drawPath(leaf, fill);
        canvas.drawLine(
          Offset(c.dx, h * 0.75),
          Offset(c.dx, h * 0.28),
          Paint()
            ..color = Colors.white.withOpacity(0.6)
            ..strokeWidth = w * 0.03,
        );
        break;

      case _Motif.sparkle:
        _drawStar4(canvas, c, w * 0.34, fill);
        break;

      case _Motif.waterDrop:
        final drop = Path()
          ..moveTo(c.dx, h * 0.18)
          ..quadraticBezierTo(w * 0.82, h * 0.55, c.dx, h * 0.85)
          ..quadraticBezierTo(w * 0.18, h * 0.55, c.dx, h * 0.18)
          ..close();
        canvas.drawPath(drop, fill);
        break;

      case _Motif.bolt:
        _drawBolt(canvas, size, fill);
        break;

      case _Motif.journal:
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: w * 0.56, height: h * 0.7),
          Radius.circular(w * 0.06),
        );
        canvas.drawRRect(rect, stroke);
        canvas.drawLine(
          Offset(w * 0.36, h * 0.42),
          Offset(w * 0.64, h * 0.42),
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.36, h * 0.56),
          Offset(w * 0.58, h * 0.56),
          stroke,
        );
        break;

      case _Motif.breath:
        canvas.drawCircle(c, w * 0.2, stroke);
        canvas.drawCircle(
          c,
          w * 0.32,
          Paint()
            ..color = color.withOpacity(0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.05,
        );
        break;

      case _Motif.meal:
        final bowl = Path()
          ..moveTo(w * 0.2, h * 0.55)
          ..quadraticBezierTo(w * 0.5, h * 0.85, w * 0.8, h * 0.55)
          ..lineTo(w * 0.72, h * 0.55)
          ..quadraticBezierTo(w * 0.5, h * 0.72, w * 0.28, h * 0.55)
          ..close();
        canvas.drawPath(bowl, fill);
        final steam1 = Path()
          ..moveTo(w * 0.4, h * 0.42)
          ..quadraticBezierTo(w * 0.34, h * 0.28, w * 0.42, h * 0.16);
        final steam2 = Path()
          ..moveTo(w * 0.58, h * 0.42)
          ..quadraticBezierTo(w * 0.64, h * 0.28, w * 0.56, h * 0.16);
        canvas.drawPath(steam1, stroke);
        canvas.drawPath(steam2, stroke);
        break;
    }
  }

  void _drawHeart(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    path.moveTo(center.dx, center.dy + r * 0.6);
    path.cubicTo(
      center.dx - r * 1.3,
      center.dy - r * 0.4,
      center.dx - r * 0.4,
      center.dy - r * 1.2,
      center.dx,
      center.dy - r * 0.4,
    );
    path.cubicTo(
      center.dx + r * 0.4,
      center.dy - r * 1.2,
      center.dx + r * 1.3,
      center.dy - r * 0.4,
      center.dx,
      center.dy + r * 0.6,
    );
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawStar4(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      final outer = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      final innerAngle = angle + math.pi / 4;
      final inner = Offset(
        center.dx + r * 0.35 * math.cos(innerAngle),
        center.dy + r * 0.35 * math.sin(innerAngle),
      );
      if (i == 0) {
        path.moveTo(outer.dx, outer.dy);
      } else {
        path.lineTo(outer.dx, outer.dy);
      }
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawBolt(Canvas canvas, Size size, Paint paint) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * 0.55, h * 0.15)
      ..lineTo(w * 0.3, h * 0.55)
      ..lineTo(w * 0.46, h * 0.55)
      ..lineTo(w * 0.4, h * 0.85)
      ..lineTo(w * 0.68, h * 0.42)
      ..lineTo(w * 0.5, h * 0.42)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawArrowHead(Canvas canvas, Offset tip, double size, Paint paint) {
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - size, tip.dy - size * 0.7)
      ..lineTo(tip.dx - size * 0.5, tip.dy + size * 0.2)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MotifPainter oldDelegate) =>
      oldDelegate.motif != motif || oldDelegate.color != color;
}

/// Creative, phase-specific hero illustration — the center icon is now one
/// of the illustrated motifs (moon / bloom / sun / leaf), and the whole
/// thing floats and gently rocks instead of sitting static.
class _HeroIllustration extends StatelessWidget {
  final Color accent;
  final _IllustrationStyle style;
  final Animation<double> floatAnimation;
  const _HeroIllustration({
    required this.accent,
    required this.style,
    required this.floatAnimation});

  _Motif get _centerMotif {
    switch (style) {
      case _IllustrationStyle.moon:
        return _Motif.moonRest;
      case _IllustrationStyle.bloom:
        return _Motif.sparkle;
      case _IllustrationStyle.sun:
        return _Motif.sunBurst;
      case _IllustrationStyle.leaf:
        return _Motif.leafCalm;
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return AspectRatio(
      aspectRatio: 1,
      child: AnimatedBuilder(
        animation: floatAnimation,
        builder: (context, child) {
          final t = floatAnimation.value * 2 * math.pi;
          final dy = math.sin(t) * 4;
          final rot = math.sin(t) * 0.045;
          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform.rotate(angle: rot, child: child),
          );
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.35),
              ),
            ),
            CustomPaint(
              size: Size.infinite,
              painter: _IllustrationMotifPainter(style: style, color: accent),
            ),
            _IllustratedIcon(motif: _centerMotif, color: accent, size: 66),
          ],
        ),
      ),
    );
  }
}

class _IllustrationMotifPainter extends CustomPainter {
  final _IllustrationStyle style;
  final Color color;
  _IllustrationMotifPainter({required this.style, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    switch (style) {
      case _IllustrationStyle.moon:
        _paintStars(canvas, size);
        break;
      case _IllustrationStyle.bloom:
        _paintPetals(canvas, size);
        break;
      case _IllustrationStyle.sun:
        _paintRays(canvas, center, size);
        break;
      case _IllustrationStyle.leaf:
        _paintFallingLeaves(canvas, size);
        break;
    }
  }

  void _paintStars(Canvas canvas, Size size) {
    final positions = [
      Offset(size.width * 0.78, size.height * 0.22),
      Offset(size.width * 0.2, size.height * 0.7),
      Offset(size.width * 0.68, size.height * 0.82),
    ];
    final sizes = [7.0, 4.0, 5.0];
    for (int i = 0; i < positions.length; i++) {
      _drawStar(canvas, positions[i], sizes[i], color.withOpacity(0.8));
    }
  }

  void _drawStar(Canvas canvas, Offset center, double r, Color color) {
    final path = Path();
    for (int i = 0; i < 4; i++) {
      final angle = (i * math.pi / 2);
      final outer = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      final innerAngle = angle + math.pi / 4;
      final inner = Offset(
        center.dx + (r * 0.35) * math.cos(innerAngle),
        center.dy + (r * 0.35) * math.sin(innerAngle),
      );
      if (i == 0) {
        path.moveTo(outer.dx, outer.dy);
      } else {
        path.lineTo(outer.dx, outer.dy);
      }
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _paintPetals(Canvas canvas, Size size) {
    final positions = [
      Offset(size.width * 0.78, size.height * 0.2),
      Offset(size.width * 0.18, size.height * 0.32),
      Offset(size.width * 0.72, size.height * 0.78),
      Offset(size.width * 0.25, size.height * 0.75),
    ];
    for (int i = 0; i < positions.length; i++) {
      final paint = Paint()..color = color.withOpacity(0.55 - i * 0.06);
      canvas.save();
      canvas.translate(positions[i].dx, positions[i].dy);
      canvas.rotate(i * 0.7);
      final oval = Rect.fromCenter(center: Offset.zero, width: 10, height: 5);
      canvas.drawOval(oval, paint);
      canvas.restore();
    }
  }

  void _paintRays(Canvas canvas, Offset center, Size size) {
    final radius = size.width * 0.42;
    final paint = Paint()
      ..color = color.withOpacity(0.5)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 8; i++) {
      final angle = (i / 8) * 2 * math.pi;
      final start = Offset(
        center.dx + radius * 0.72 * math.cos(angle),
        center.dy + radius * 0.72 * math.sin(angle),
      );
      final end = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawLine(start, end, paint);
    }
  }

  void _paintFallingLeaves(Canvas canvas, Size size) {
    final positions = [
      Offset(size.width * 0.8, size.height * 0.25),
      Offset(size.width * 0.2, size.height * 0.35),
      Offset(size.width * 0.7, size.height * 0.8),
    ];
    for (int i = 0; i < positions.length; i++) {
      final paint = Paint()..color = color.withOpacity(0.55 - i * 0.1);
      canvas.save();
      canvas.translate(positions[i].dx, positions[i].dy);
      canvas.rotate(i * 0.9);
      final path = Path()
        ..moveTo(0, -6)
        ..quadraticBezierTo(6, 0, 0, 6)
        ..quadraticBezierTo(-6, 0, 0, -6);
      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _IllustrationMotifPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.color != color;
}

/// A single "how you might feel" card with a small decorative visual,
/// a description, and a pill chip. Supports a `wide` (full-width, horizontal
/// layout) variant, plus an optional `footer` row shown under the chip
/// (used by the Physical card for its illustrated symptom icons).
class _FeelCard extends StatelessWidget {
  final String label;
  final String title;
  final String description;
  final String chipLabel;
  final Color baseColor;
  final Widget visual;
  final IconData chipIcon;
  final bool wide;
  final Widget? footer;

  const _FeelCard({
    required this.label,
    required this.title,
    required this.description,
    required this.chipLabel,
    required this.baseColor,
    required this.visual,
    required this.chipIcon,
    this.wide = false,
    this.footer});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: baseColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(chipIcon, size: 11, color: baseColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              chipLabel,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
                color: baseColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    final labelText = Text(
      label,
      style: TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.6,
        color: baseColor,
      ),
    );

    final titleText = Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 14,
        color: BloomColors.textDark,
      ),
    );

    if (wide) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: baseColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: baseColor.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: 56, height: 56, child: visual),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      labelText,
                      const SizedBox(height: 4),
                      titleText,
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.35,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      chip,
                    ],
                  ),
                ),
              ],
            ),
            if (footer != null) ...[const SizedBox(height: 14), footer!],
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: baseColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: baseColor.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          labelText,
          const SizedBox(height: 8),
          SizedBox(height: 60, width: double.infinity, child: visual),
          const SizedBox(height: 10),
          titleText,
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              fontSize: 11,
              height: 1.35,
              color: Colors.grey.shade600,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          chip,
        ],
      ),
    );
  }
}

/// Energy visual: five lightning-bolt bars that light up in sequence based
/// on the energy percent (like a signal-strength meter), each popping in
/// with its own delay, plus a gently pulsing percentage readout.
class _EnergyMeter extends StatelessWidget {
  final double percent;
  final Color color;
  final Animation<double> pulse;
  const _EnergyMeter({
    required this.percent,
    required this.color,
    required this.pulse});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    final lit = (percent * 5).clamp(0, 5).round();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (int i = 0; i < 5; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: i < lit ? 1.0 : 0.0),
              duration: Duration(milliseconds: 500 + i * 120),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: 0.6 + 0.4 * value,
                  child: Icon(
                    Icons.bolt_rounded,
                    size: 13.0 + i * 2.6,
                    color: i < lit
                        ? color.withOpacity(0.45 + 0.55 * value)
                        : color.withOpacity(0.15),
                  ),
                );
              },
            ),
          ),
        const SizedBox(width: 8),
        AnimatedBuilder(
          animation: pulse,
          builder: (context, _) {
            final scale = 1.0 + pulse.value * 0.07;
            return Transform.scale(
              scale: scale,
              child: Text(
                "${(percent * 100).round()}%",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Mood visual: a row of illustrated icon badges (phase-specific motifs),
/// each bobbing up and down.
class _MoodIllustrationRow extends StatelessWidget {
  final List<_Motif> motifs;
  final Color color;
  final Animation<double> floatAnimation;
  const _MoodIllustrationRow({
    required this.motifs,
    required this.color,
    required this.floatAnimation});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return AnimatedBuilder(
      animation: floatAnimation,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(motifs.length, (i) {
            final t = floatAnimation.value * 2 * math.pi + i * 2.1;
            final dy = math.sin(t) * 6;
            return Transform.translate(
              offset: Offset(0, dy),
              child: _IllustratedIcon(
                motif: motifs[i],
                color: color,
                size: 34,
              ),
            );
          }),
        );
      },
    );
  }
}

/// A single softly pulsing illustrated icon — used as the compact
/// "physical changes" visual next to the icon-grid footer.
class _PulseMotif extends StatelessWidget {
  final _Motif motif;
  final String? assetPath;
  final Color color;
  final Animation<double> pulse;
  const _PulseMotif({
    required this.motif,
    this.assetPath,
    required this.color,
    required this.pulse});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return AnimatedBuilder(
      animation: pulse,
      builder: (context, _) {
        final scale = 1.0 + pulse.value * 0.08;
        return Transform.scale(
          scale: scale,
          child: _IllustratedIcon(motif: motif, assetPath: assetPath, color: color, size: 56),
        );
      },
    );
  }
}

/// Grid of illustrated symptom icons with a label underneath each — one
/// pops in after another as the section enters, similar to a symptom
/// picker layout but built from Bloom's own illustration set.
class _PhysicalIconGrid extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final Color color;
  final Animation<double> entrance;
  const _PhysicalIconGrid({
    required this.items,
    required this.color,
    required this.entrance});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(items.length, (i) {
        final startT = (0.5 + i * 0.14).clamp(0.0, 1.0);
        final endT = (0.85 + i * 0.14).clamp(0.0, 1.0);
        final curved = CurvedAnimation(
          parent: entrance,
          curve: Interval(startT, endT, curve: Curves.easeOutBack),
        );
        return AnimatedBuilder(
          animation: curved,
          builder: (context, _) {
            final v = curved.value.clamp(0.0, 1.0);
            return Opacity(
              opacity: v,
              child: Transform.scale(
                scale: 0.7 + 0.3 * v,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _IllustratedIcon(
                      motif: items[i]['motif'] as _Motif,
                      assetPath: items[i]['asset'] as String?,
                      color: color,
                      size: 46,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      items[i]['label'] as String,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

/// Decorative dual-curve "hormone activity" chart (Estrogen / Progesterone),
/// with a softly pulsing "today" marker on the estrogen curve.
class _HormoneChart extends StatelessWidget {
  final Animation<double> pulse;
  final double progressPercent;
  const _HormoneChart({required this.pulse, required this.progressPercent});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return AnimatedBuilder(
      animation: pulse,
      builder: (context, _) {
        return CustomPaint(
          painter: _HormoneChartPainter(pulseValue: pulse.value, progressPercent: progressPercent),
        );
      },
    );
  }
}

class _HormoneChartPainter extends CustomPainter {
  final double pulseValue;
  final double progressPercent;
  _HormoneChartPainter({required this.pulseValue, required this.progressPercent});

  @override
  void paint(Canvas canvas, Size size) {
    final estrogenColor = const Color(0xFFE85D75);
    final progesteroneColor = const Color(0xFF7B5EA7);

    Path buildCurve(List<Offset> points) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
        path.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
      }
      path.lineTo(points.last.dx, points.last.dy);
      return path;
    }

    final w = size.width;
    final h = size.height;

    final estrogenPoints = [
      Offset(0, h * 0.75),
      Offset(w * 0.25, h * 0.55),
      Offset(w * 0.5, h * 0.15),
      Offset(w * 0.72, h * 0.35),
      Offset(w, h * 0.7),
    ];
    final progesteronePoints = [
      Offset(0, h * 0.85),
      Offset(w * 0.3, h * 0.8),
      Offset(w * 0.55, h * 0.6),
      Offset(w * 0.8, h * 0.3),
      Offset(w, h * 0.35),
    ];

    final estrogenPaint = Paint()
      ..color = estrogenColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    final progesteronePaint = Paint()
      ..color = progesteroneColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final estrogenPath = buildCurve(estrogenPoints);
    final progesteronePath = buildCurve(progesteronePoints);
    
    canvas.drawPath(estrogenPath, estrogenPaint);
    canvas.drawPath(progesteronePath, progesteronePaint);

    final metrics = estrogenPath.computeMetrics().toList();
    if (metrics.isNotEmpty) {
      final metric = metrics.first;
      // Approximate the x position along the curve based on cycle progress
      final pos = metric.getTangentForOffset(metric.length * progressPercent)?.position ?? estrogenPoints[2];

      final pulseRadius = 4.5 + pulseValue * 1.5;
      canvas.drawCircle(
        pos,
        pulseRadius,
        Paint()..color = estrogenColor,
      );
      canvas.drawCircle(
        pos,
        8 + pulseValue * 3,
        Paint()
          ..color = estrogenColor.withOpacity(0.25 - pulseValue * 0.1)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HormoneChartPainter oldDelegate) =>
      oldDelegate.pulseValue != pulseValue;
}

/// Vertical stepper showing the four broad cycle phases with the current
/// one highlighted.
class _CycleJourney extends StatelessWidget {
  final int currentGroup;
  const _CycleJourney({required this.currentGroup});

  static const _phases = [
    {"name": "Menstrual", "range": "Days 1 – 5"},
    {"name": "Follicular", "range": "Days 6 – 13"},
    {"name": "Ovulation", "range": "Days 14 – 16"},
    {"name": "Luteal", "range": "Days 17 – 28"},
  ];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Your Cycle Journey",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < _phases.length; i++)
          _journeyRow(
            _phases[i]["name"]!,
            _phases[i]["range"]!,
            isCurrent: i == currentGroup,
            isLast: i == _phases.length - 1,
          ),
      ],
    );
  }

  Widget _journeyRow(
    String name,
    String range, {
    required bool isCurrent,
    required bool isLast}) {
    final color = isCurrent ? const Color(0xFF7B5EA7) : Colors.grey.shade400;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: isCurrent ? 10 : 7,
                height: isCurrent ? 10 : 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              if (!isLast)
                Container(width: 1.5, height: 20, color: Colors.grey.shade200),
            ],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                    color: isCurrent
                        ? const Color(0xFF7B5EA7)
                        : BloomColors.textDark,
                  ),
                ),
                Text(
                  range,
                  style: TextStyle(fontSize: 9.5, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular percent-complete ring used in the Cycle Progress card.
class _ProgressRing extends StatelessWidget {
  final double percent;
  final Color color;
  final String centerText;
  const _ProgressRing({
    required this.percent,
    required this.color,
    required this.centerText});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return CustomPaint(
      painter: _ProgressRingPainter(percent: percent, color: color),
      child: Center(
        child: centerText.isNotEmpty 
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  centerText,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  "completed",
                  style: TextStyle(fontSize: 7.5, color: Colors.grey.shade500),
                ),
              ],
            )
          : const SizedBox.shrink(),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double percent;
  final Color color;
  _ProgressRingPainter({required this.percent, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final bgPaint = Paint()
      ..color = color.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, bgPaint);

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    final sweep = 2 * math.pi * percent.clamp(0.0, 1.0);
    canvas.drawArc(rect, -math.pi / 2, sweep, false, fgPaint);
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) =>
      oldDelegate.percent != percent || oldDelegate.color != color;
}

/// Toolkit card with an illustrated icon badge and a tactile tap-down
/// scale animation.
class _ToolkitCard extends StatefulWidget {
  final _ToolkitItem item;
  const _ToolkitCard({required this.item});

  @override
  State<_ToolkitCard> createState() => _ToolkitCardState();
}

class _ToolkitCardState extends State<_ToolkitCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    final item = widget.item;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: item.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: item.color.withOpacity(0.07),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: item.color.withOpacity(0.15)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _IllustratedIcon(motif: item.motif, color: item.color, size: 40),
              const SizedBox(height: 8),
              Text(
                item.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14.5,
                  height: 1.15,
                  color: BloomColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  item.description,
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.3,
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: item.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        item.buttonLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 12,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showHormoneInfoSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Hormonal Guide",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Understanding how Estrogen and Progesterone impact your body.",
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [
                  _buildHormoneSection(
                    title: "Estrogen",
                    color: const Color(0xFF6B4EE0),
                    values: [0.1, 0.15, 0.25, 0.6, 0.85, 0.4, 0.2, 0.1],
                    highText:
                        "High Energy, Glowing Skin, High Libido, Sharp Focus",
                    mediumText: "Balanced Mood, Steady Energy, Feeling Social",
                    lowText: "Fatigue, Headaches, Low Mood, Dry Skin",
                  ),
                  const SizedBox(height: 24),
                  _buildHormoneSection(
                    title: "Progesterone",
                    color: const Color(0xFFF2895A),
                    values: [0.05, 0.1, 0.1, 0.15, 0.4, 0.8, 0.9, 0.2],
                    highText: "Calm, Sleepy, Increased Appetite, Bloating",
                    mediumText: "Relaxed, Grounded, Steady Heart Rate",
                    lowText: "Anxiety, Spotting, Sleep Issues, Irritability",
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildHormoneSection({
  required String title,
  required Color color,
  required List<double> values,
  required String highText,
  required String mediumText,
  required String lowText}) {
  return Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.grey.shade100),
      boxShadow: [
        BoxShadow(
          color: color.withOpacity(0.08),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.auto_awesome, color: color, size: 16),
            ),
          ],
        ),
        const SizedBox(height: 32),
        SizedBox(
          height: 100,
          width: double.infinity,
          child: CustomPaint(
            painter: _SymmetricalFunnelChartPainter(values, color),
          ),
        ),
        const SizedBox(height: 40),
        _buildLevelIndicator("High", highText, color),
        const SizedBox(height: 16),
        _buildLevelIndicator("Medium", mediumText, color.withOpacity(0.6)),
        const SizedBox(height: 16),
        _buildLevelIndicator("Low", lowText, color.withOpacity(0.3)),
      ],
    ),
  );
}

Widget _buildLevelIndicator(String level, String description, Color color) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 10,
        height: 10,
        margin: const EdgeInsets.only(top: 4),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              level,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _SymmetricalFunnelChartPainter extends CustomPainter {
  final List<double> values;
  final Color baseColor;

  _SymmetricalFunnelChartPainter(this.values, this.baseColor);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final double stepX = size.width / (values.length - 1);
    final double centerY = size.height / 2;

    void drawFunnel(Color color, double scaleY) {
      final path = Path();
      path.moveTo(0, centerY - (values[0] * centerY * scaleY));
      for (int i = 0; i < values.length - 1; i++) {
        final x1 = i * stepX;
        final y1 = centerY - (values[i] * centerY * scaleY);
        final x2 = (i + 1) * stepX;
        final y2 = centerY - (values[i + 1] * centerY * scaleY);

        path.cubicTo(x1 + stepX / 2, y1, x1 + stepX / 2, y2, x2, y2);
      }

      path.lineTo(size.width, centerY + (values.last * centerY * scaleY));
      for (int i = values.length - 2; i >= 0; i--) {
        final x1 = (i + 1) * stepX;
        final y1 = centerY + (values[i + 1] * centerY * scaleY);
        final x2 = i * stepX;
        final y2 = centerY + (values[i] * centerY * scaleY);

        path.cubicTo(x1 - stepX / 2, y1, x1 - stepX / 2, y2, x2, y2);
      }
      path.close();

      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      canvas.drawPath(path, paint);
    }

    // Outer glow layer
    drawFunnel(baseColor.withOpacity(0.15), 1.0);
    // Middle layer
    drawFunnel(baseColor.withOpacity(0.4), 0.65);
    // Inner solid core
    drawFunnel(baseColor, 0.3);

    // Draw vertical marker lines like in the reference
    final markerPaint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final indices = [2, 4, 6]; // Add a few vertical lines
    for (var idx in indices) {
      if (idx < values.length) {
        final x = idx * stepX;
        final yOffset = values[idx] * centerY * 1.0;
        canvas.drawLine(
          Offset(x, centerY - yOffset),
          Offset(x, centerY + yOffset),
          markerPaint,
        );

        // Draw tiny dots at the end of the lines
        canvas.drawCircle(
          Offset(x, centerY - yOffset),
          2.5,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(x, centerY + yOffset),
          2.5,
          Paint()..color = Colors.white,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _CycleProgressCard extends StatelessWidget {
  final double percent;
  final int nextPeriodIn;
  final int dayNumber;

  const _CycleProgressCard({
    required this.percent,
    required this.nextPeriodIn,
    required this.dayNumber});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    Color mainColor;

    if (percent <= 0.35) {
      mainColor = const Color(0xFFE85D75); // Red/Pink
    } else if (percent <= 0.65) {
      mainColor = const Color(0xFFF2A65A); // Orange
    } else {
      mainColor = const Color(0xFF6BAA5C); // Green
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: mainColor.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.0, 0.2),
                    radius: 0.85,
                    colors: [
                      mainColor.withOpacity(0.85),
                      mainColor.withOpacity(0.3),
                      Colors.white.withOpacity(0.0),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Cycle Progress",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.add, size: 16, color: mainColor),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.4),
                            width: 1,
                          ),
                        ),
                      ),
                      Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.6),
                            width: 1.5,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 88,
                        width: 88,
                        child: _ProgressRing(
                          percent: percent,
                          color: Colors.white,
                          centerText: "",
                        ),
                      ),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: mainColor.withOpacity(0.3),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            "${(percent * 100).round()}%",
                            style: TextStyle(
                              color: mainColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, size: 13, color: Colors.black87),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Day $dayNumber",
                              style: const TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              "$nextPeriodIn days until next period",
                              style: TextStyle(
                                fontSize: 9,
                                color: Colors.grey.shade700,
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
        ],
      ),
    );
  }
}

class _EnergyBankCard extends StatelessWidget {
  final double percent;
  final String description;

  const _EnergyBankCard({required this.percent, required this.description});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    Color mainColor;
    Color lightColor;
    Color textColor = Colors.white;

    if (percent <= 0.35) {
      mainColor = const Color(0xFFE85D75); // Red
      lightColor = const Color(0xFFFCF0F1);
    } else if (percent <= 0.65) {
      mainColor = const Color(0xFFF2A65A); // Orange
      lightColor = const Color(0xFFFFF9EE);
      textColor = Colors.white;
    } else {
      mainColor = const Color(0xFF6BAA5C); // Green
      lightColor = const Color(0xFFF1F8EC);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [mainColor, lightColor],
          stops: const [0.3, 1.0],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.bolt_rounded,
                color: textColor.withOpacity(0.9),
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                "Energy Bank",
                style: TextStyle(
                  color: textColor.withOpacity(0.9),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "${(percent * 100).round()}%",
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w800,
              fontSize: 38,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Text(
              description,
              style: TextStyle(
                color: Colors.black87.withOpacity(0.65),
                fontSize: 11,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 22,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: mainColor.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: List.generate(20, (index) {
                bool active = (index / 20) < percent;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: active ? mainColor : mainColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
