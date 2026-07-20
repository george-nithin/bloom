import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/bloom_theme.dart';
import '../../state/bloom_state.dart';
import '../yoga/act_yoga_home.dart';
import '../../models/yoga_models.dart';
import '../yoga/act_workout_player.dart';
import 'act_mood_checkin.dart';

class CycleInsightsScreen extends StatefulWidget {
  final BloomState state;
  final int dayNumber;
  final String phase;
  final String phaseDateRange;
  final String pregnancyChanceLabel;

  const CycleInsightsScreen({
    Key? key,
    required this.state,
    required this.dayNumber,
    required this.phase,
    this.phaseDateRange = "",
    this.pregnancyChanceLabel = "",
  }) : super(key: key);

  @override
  State<CycleInsightsScreen> createState() => _CycleInsightsScreenState();
}

enum _IllustrationStyle { moon, bloom, sun, leaf }

class _CycleInsightsScreenState extends State<CycleInsightsScreen> {
  // Assume a standard 28-day cycle for the journey / progress visuals.
  static const int _cycleLength = 28;

  // Phase Data mapped from the educational guide, extended with the
  // extra bits the visual design needs (gauge %, chips, hormone note,
  // illustration style).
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
    },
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
    },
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
    },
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
    },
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
    },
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
    },
  };

  Map<String, dynamic> _getPhaseData() {
    String key = widget.phase.toLowerCase();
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
    };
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
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: data['accent'].withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Text("🥗", style: TextStyle(fontSize: 24)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "Nutrition for ${data['title']}",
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
    final data = _getPhaseData();
    final List<Color> gradient = data['gradient'];
    final Color accent = data['accent'];

    final int nextPeriodIn = (_cycleLength - widget.dayNumber).clamp(
      0,
      _cycleLength,
    );
    final double progressPercent = (widget.dayNumber / _cycleLength).clamp(
      0.0,
      1.0,
    );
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
              _buildHeroCard(
                context,
                data,
                gradient,
                accent,
                fertilityLabel,
                nextPeriodIn,
              ),
              const SizedBox(height: 32),
              _sectionHeader(
                "How You Might Feel",
                Icons.favorite_rounded,
                const Color(0xFFCB6FA9),
                "Insights based on your current phase",
              ),
              const SizedBox(height: 16),
              _buildFeelSection(data),
              const SizedBox(height: 32),
              _sectionHeader(
                "What's Happening Inside",
                Icons.biotech_rounded,
                const Color(0xFF7B5EA7),
                "A quick look at your body's inner world",
              ),
              const SizedBox(height: 16),
              _buildInsideSection(data, progressPercent, nextPeriodIn),
              _buildRecommendedYoga(data['title']),
              const SizedBox(height: 32),
              _sectionHeader(
                "Your Toolkit",
                Icons.auto_awesome_rounded,
                const Color(0xFFE07A3E),
                "Resources to support you every day",
              ),
              const SizedBox(height: 16),
              _buildToolkitGrid(context, data),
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
    required VoidCallback onTap,
  }) {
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
                          const Text(
                            "Understand Your\nBody Today",
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              height: 1.15,
                              color: BloomColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Everything changes throughout your cycle — here's what your body is experiencing today and how to support it.",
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
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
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
                    const SizedBox(width: 10),
                    Expanded(
                      child: _heroChip(
                        icon: Icons.favorite_rounded,
                        iconColor: const Color(0xFF7B5EA7),
                        label: "Fertility Chance",
                        value: fertilityLabel,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _heroChip(
                        icon: Icons.water_drop_rounded,
                        iconColor: const Color(0xFFE85D75),
                        label: "Next Period In",
                        value: "$nextPeriodIn days",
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
    required String value,
  }) {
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
  Widget _buildFeelSection(Map<String, dynamic> data) {
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _FeelCard(
                  label: "ENERGY",
                  title: "Energy Levels",
                  description: data['energy'],
                  chipLabel: data['energyChip'],
                  baseColor: const Color(0xFFF2895A),
                  visual: _GaugeVisual(
                    percent: data['energyPercent'],
                    color: const Color(0xFFF2895A),
                  ),
                  chipIcon: Icons.bolt_rounded,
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
                  visual: const _DotWaveVisual(),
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
          visual: const _WaveVisual(),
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
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _insideCard(
                  child: _CycleJourney(currentGroup: data['journeyGroup']),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _insideCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Cycle Progress",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: SizedBox(
                          height: 88,
                          width: 88,
                          child: _ProgressRing(
                            percent: progressPercent,
                            color: const Color(0xFFE85D75),
                            centerText: "${(progressPercent * 100).round()}%",
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 13),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Day ${widget.dayNumber}",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                  Text(
                                    "$nextPeriodIn days until next period",
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: Colors.grey.shade600,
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
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _insideCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Today's Hormonal Activity",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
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
              const SizedBox(
                height: 100,
                width: double.infinity,
                child: _HormoneChart(),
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
        description:
            "Choose workouts designed for your current hormone levels and energy.",
        icon: Icons.directions_run_rounded,
        color: const Color(0xFF6BAA5C),
        buttonLabel: "Explore Yoga",
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => YogaHomeScreen(state: widget.state),
            ),
          );
        },
      ),
      _ToolkitItem(
        title: "Fuel Your\nCycle",
        description:
            "Foods rich in iron, magnesium, and healthy fats can help reduce symptoms and improve recovery.",
        icon: Icons.restaurant_rounded,
        color: const Color(0xFFE07A3E),
        buttonLabel: "View Nutrition",
        onTap: () => _showNutritionSheet(context, data),
      ),
      _ToolkitItem(
        title: "Reflect\nToday",
        description:
            "Track your mood, symptoms, and thoughts to better understand your cycle over time.",
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF7B5EA7),
        buttonLabel: "Open Journal",
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MoodCheckinScreen(state: widget.state),
            ),
          );
        },
      ),
      _ToolkitItem(
        title: "Self-Care\nIdeas",
        description:
            "Simple activities designed to help you feel calmer, more rested, and emotionally balanced.",
        icon: Icons.favorite_rounded,
        color: const Color(0xFF4A76D4),
        buttonLabel: "View Tips",
        onTap: () => _showComingSoon(context, "Self-care tips"),
      ),
      _ToolkitItem(
        title: "Take a Deep\nBreath",
        description:
            "2-minute guided breathing exercises to reduce stress and improve relaxation.",
        icon: Icons.self_improvement_rounded,
        color: const Color(0xFF9B7FD4),
        buttonLabel: "Start Exercise",
        onTap: () => _showComingSoon(context, "Breathing exercises"),
      ),
      _ToolkitItem(
        title: "Stay\nHydrated",
        description: "Hydration supports hormone balance and reduces fatigue.",
        icon: Icons.water_drop_rounded,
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
      itemBuilder: (context, index) => _buildToolkitCard(items[index]),
    );
  }

  Widget _buildToolkitCard(_ToolkitItem item) {
    return GestureDetector(
      onTap: item.onTap,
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
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: item.color.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(item.icon, size: 16, color: item.color),
            ),
            const SizedBox(height: 10),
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
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
    final matchingSessions = widget.state.yogaSessions
        .where((s) => s.phases.contains(currentPhaseTitle))
        .toList();

    if (matchingSessions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          "Recommended Yoga for $currentPhaseTitle",
          style: const TextStyle(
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
              return GestureDetector(
                onTap: () {
                  final tempWorkout = YogaWorkout(
                    id: session.id,
                    title: session.name,
                    durationMinutes: session.timer,
                    difficulty: 'All Levels',
                    calories: 100,
                    equipment: 'Mat',
                    illustration: '🧘',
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
                              session.mediaUrl != null &&
                                  session.mediaUrl!.isNotEmpty
                              ? Image.network(
                                  session.mediaUrl!,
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
                              "${session.timer} min",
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
  final IconData icon;
  final Color color;
  final String buttonLabel;
  final VoidCallback onTap;

  _ToolkitItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.buttonLabel,
    required this.onTap,
  });
}

/// Creative, phase-specific hero illustration. Each cycle "season" gets its
/// own icon + hand-drawn decorative motif instead of one generic icon:
///  - Menstrual  → crescent moon + soft stars (Winter / rest)
///  - Follicular → blossom + drifting petals (Spring / growth)
///  - Ovulation   → sun + radiating rays (Summer / peak energy)
///  - Luteal      → tree + falling leaves (Autumn / wind-down)
class _HeroIllustration extends StatelessWidget {
  final Color accent;
  final _IllustrationStyle style;
  const _HeroIllustration({required this.accent, required this.style});

  IconData get _centerIcon {
    switch (style) {
      case _IllustrationStyle.moon:
        return Icons.nightlight_round;
      case _IllustrationStyle.bloom:
        return Icons.local_florist_rounded;
      case _IllustrationStyle.sun:
        return Icons.wb_sunny_rounded;
      case _IllustrationStyle.leaf:
        return Icons.park_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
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
          Icon(_centerIcon, size: 50, color: accent.withOpacity(0.9)),
        ],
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
/// layout) variant for the standalone third card in the 2-then-1 grid.
class _FeelCard extends StatelessWidget {
  final String label;
  final String title;
  final String description;
  final String chipLabel;
  final Color baseColor;
  final Widget visual;
  final IconData chipIcon;
  final bool wide;

  const _FeelCard({
    required this.label,
    required this.title,
    required this.description,
    required this.chipLabel,
    required this.baseColor,
    required this.visual,
    required this.chipIcon,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(width: 76, height: 76, child: visual),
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

/// Circular dial visual used for the Energy card.
class _GaugeVisual extends StatelessWidget {
  final double percent;
  final Color color;
  const _GaugeVisual({required this.percent, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GaugePainter(percent: percent, color: color),
      child: Center(
        child: Text(
          "${(percent * 100).round()}%",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double percent;
  final Color color;
  _GaugePainter({required this.percent, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    // dashed outer ring
    final dotPaint = Paint()..color = color.withOpacity(0.25);
    for (int i = 0; i < 20; i++) {
      final angle = (i / 20) * 2 * math.pi;
      final dx = center.dx + (radius - 2) * math.cos(angle);
      final dy = center.dy + (radius - 2) * math.sin(angle);
      canvas.drawCircle(Offset(dx, dy), 1.4, dotPaint);
    }

    // filled circle
    final circlePaint = Paint()..color = color;
    canvas.drawCircle(center, radius - 9, circlePaint);

    // needle: sweeps from -120deg to +120deg based on percent
    final needleAngleDeg = -120 + 240 * percent.clamp(0.0, 1.0);
    final needleAngle = needleAngleDeg * math.pi / 180;
    final needleLength = radius - 16;
    final needleEnd = Offset(
      center.dx + needleLength * math.cos(needleAngle),
      center.dy + needleLength * math.sin(needleAngle),
    );
    final needlePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleEnd, needlePaint);
    canvas.drawCircle(center, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) =>
      oldDelegate.percent != percent || oldDelegate.color != color;
}

/// Scattered dot-cloud visual used for the Mood card.
class _DotWaveVisual extends StatelessWidget {
  const _DotWaveVisual();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _DotWavePainter());
  }
}

class _DotWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final colorA = const Color(0xFFCB6FA9);
    final colorB = const Color(0xFF9B7FD4);
    const dotCount = 26;
    for (int i = 0; i < dotCount; i++) {
      final t = i / dotCount;
      final x = t * size.width;
      final wave = math.sin(t * math.pi * 3) * (size.height * 0.28);
      final jitter = math.sin(i * 12.9898) * 4;
      final y = size.height / 2 + wave + jitter;
      final isA = i % 2 == 0;
      final r = 2.0 + (i % 3);
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()..color = (isA ? colorA : colorB).withOpacity(0.75),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Simple sine-wave line visual used for the Physical card.
class _WaveVisual extends StatelessWidget {
  const _WaveVisual();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _WavePainter());
  }
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final color = const Color(0xFF3F9E96);
    final path = Path();
    final midY = size.height / 2;
    path.moveTo(0, midY);
    for (double x = 0; x <= size.width; x++) {
      final y =
          midY +
          math.sin((x / size.width) * math.pi * 2) * (size.height * 0.22);
      path.lineTo(x, y);
    }
    final linePaint = Paint()
      ..color = color.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, linePaint);

    // center marker
    final centerX = size.width / 2;
    final centerY = midY + math.sin(0.5 * math.pi * 2) * (size.height * 0.22);
    canvas.drawCircle(Offset(centerX, centerY), 5, Paint()..color = color);
    canvas.drawCircle(
      Offset(centerX, centerY),
      8,
      Paint()
        ..color = color.withOpacity(0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Decorative dual-curve "hormone activity" chart (Estrogen / Progesterone).
class _HormoneChart extends StatelessWidget {
  const _HormoneChart();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _HormoneChartPainter());
  }
}

class _HormoneChartPainter extends CustomPainter {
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

    canvas.drawPath(buildCurve(estrogenPoints), estrogenPaint);
    canvas.drawPath(buildCurve(progesteronePoints), progesteronePaint);

    // highlight "today" marker on estrogen curve
    canvas.drawCircle(estrogenPoints[2], 4.5, Paint()..color = estrogenColor);
    canvas.drawCircle(
      estrogenPoints[2],
      8,
      Paint()
        ..color = estrogenColor.withOpacity(0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
    required bool isLast,
  }) {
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
    required this.centerText,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ProgressRingPainter(percent: percent, color: color),
      child: Center(
        child: Column(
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
        ),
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
