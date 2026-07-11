import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/bloom_theme.dart';
import '../../state/bloom_state.dart';
import '../yoga/act_yoga_home.dart';
import '../../models/yoga_session.dart';
import '../../models/yoga_models.dart';
import '../yoga/act_workout_player.dart';
import 'act_mood_checkin.dart';
import '../../widgets/phase_hero_header.dart'; // We may not use this if we build a custom hero, but we'll import it just in case.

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

class _CycleInsightsScreenState extends State<CycleInsightsScreen> {
  // Phase Data mapped from the educational guide
  final Map<String, Map<String, dynamic>> _phaseData = {
    'menstruation': {
      'title': 'The Menstrual Phase',
      'subtitle': 'The "Winter" of your cycle',
      'gradient': const [Color(0xFFFFD7D2), Color(0xFFFFF1EE)],
      'accent': const Color(0xFFE85D75),
      'description': "All your hormone levels drop to their lowest point. This sudden drop signals the uterus to shed its lining.",
      'energy': "Low. You might feel tired, withdrawn, or crave extra sleep.",
      'mood': "Reflective, quiet, intuitive. Some people feel relief as PMS symptoms fade.",
      'physical': "Cramping, lower back ache, pelvic heaviness, breast tenderness.",
      'support': "Rest. This is not the time to push through exhaustion. Go to bed early.",
      'nutrition': "Warm, comforting, nutrient-dense foods. Think soups, stews, root vegetables. Replenish iron with dark leafy greens, beans, or red meat.",
      'movement': "Keep it gentle. Stretching, walking, restorative yoga. Avoid high-intensity workouts on heavy flow days.",
    },
    'follicular phase': {
      'title': 'The Follicular Phase',
      'subtitle': 'The "Spring" of your cycle',
      'gradient': const [Color(0xFFDCEFD3), Color(0xFFF1F8EC)],
      'accent': const Color(0xFF6BAA5C),
      'description': "Your pituitary gland releases FSH to stimulate the ovaries. Estrogen rises, which starts thickening the uterine lining again.",
      'energy': "Rising. You feel lighter, more refreshed, and ready to take on new things.",
      'mood': "Optimistic, creative, outgoing, focused. Brain fog lifts.",
      'physical': "Skin might clear up and look glowing. You feel stronger and more resilient.",
      'support': "Great time for brainstorming, starting new projects, and socializing.",
      'nutrition': "Lighter, vibrant, fresh foods. Salads, fermented foods, lean proteins, and complex carbs to fuel your activity.",
      'movement': "Capitalize on rising energy. Running, hiking, strength training, dancing.",
    },
    'ovulation': {
      'title': 'The Ovulation Phase',
      'subtitle': 'The "Summer" of your cycle',
      'gradient': const [Color(0xFFD9C7F0), Color(0xFFF1E9FA)],
      'accent': const Color(0xFF7B5EA7),
      'description': "Estrogen peaks, triggering a surge in LH, which causes the dominant follicle to burst and release a mature egg. This is your fertile window.",
      'energy': "Peak! You might feel electric, confident, and highly social.",
      'mood': "Magnetic, communicative, outwardly focused.",
      'physical': "Heightened libido. Cervical fluid becomes wet, slippery, and clear to help sperm travel.",
      'support': "Schedule important meetings, dates, presentations, or difficult conversations. Your communication skills are sharpest here.",
      'nutrition': "Raw veggies, fiber-rich foods (to help clear excess estrogen), seeds, and lighter meals.",
      'movement': "High-intensity workouts, group fitness classes, anything that lets you burn off extra energy.",
    },
    'luteal phase': {
      'title': 'The Luteal Phase',
      'subtitle': 'The "Autumn" of your cycle',
      'gradient': const [Color(0xFFFFEDD2), Color(0xFFFFF9EE)],
      'accent': const Color(0xFFF2A65A),
      'description': "The ruptured follicle transforms into the corpus luteum, pumping out Progesterone. Progesterone stabilizes the uterine lining and acts as a natural sedative.",
      'energy': "Declining. You may feel sluggish or unmotivated as your period approaches.",
      'mood': "Sensitive, irritable, anxious, or critical. The inner critic can get loud.",
      'physical': "Bloating, breast swelling/tenderness, headaches, changes in digestion, acne breakouts, food cravings.",
      'support': "Focus on deep, solo work. Edit, organize, declutter, finish up existing tasks. Decline unnecessary social invitations.",
      'nutrition': "Complex carbohydrates to support serotonin levels. Magnesium-rich foods to help with cramping and anxiety. Reduce caffeine and salt.",
      'movement': "Transition from intense cardio to Pilates, strength training, and eventually yoga or walking.",
    },
    'early luteal phase': {
      'title': 'The Early Luteal Phase',
      'subtitle': 'The "Early Autumn" of your cycle',
      'gradient': const [Color(0xFFFFEDD2), Color(0xFFFFF9EE)],
      'accent': const Color(0xFFF2A65A),
      'description': "The ruptured follicle transforms into the corpus luteum, pumping out Progesterone. Progesterone stabilizes the uterine lining and acts as a natural sedative.",
      'energy': "Still feeling okay, but energy starts to level out and shift inward.",
      'mood': "More inclined to wrap things up rather than start new things.",
      'physical': "Slight changes in digestion or breast tenderness might begin.",
      'support': "Focus on deep, solo work. Edit, organize, declutter, finish up existing tasks. Decline unnecessary social invitations.",
      'nutrition': "Complex carbohydrates to support serotonin levels. Magnesium-rich foods to help with cramping and anxiety. Reduce caffeine and salt.",
      'movement': "Transition from intense cardio to Pilates, strength training, and eventually yoga or walking.",
    },
    'late luteal phase': {
      'title': 'The Late Luteal Phase',
      'subtitle': 'The "Late Autumn" of your cycle (PMS)',
      'gradient': const [Color(0xFFFFEDD2), Color(0xFFFFF9EE)],
      'accent': const Color(0xFFF2A65A),
      'description': "If you don't get pregnant, the corpus luteum breaks down, progesterone drops sharply, and PMS begins.",
      'energy': "Declining. You may feel sluggish or unmotivated.",
      'mood': "Sensitive, irritable, anxious, or critical.",
      'physical': "Bloating, breast swelling/tenderness, headaches, changes in digestion, acne breakouts, food cravings.",
      'support': "Focus on deep, solo work. Edit, organize, declutter, finish up existing tasks. Decline unnecessary social invitations.",
      'nutrition': "Complex carbohydrates to support serotonin levels. Magnesium-rich foods to help with cramping and anxiety. Reduce caffeine and salt.",
      'movement': "Transition from intense cardio to Pilates, strength training, and eventually yoga or walking.",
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
                    child: Text(
                      "🥗",
                      style: TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "Nutrition for ${data['title']}",
                      style: GoogleFonts.outfit(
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
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: data['accent'],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                data['nutrition'],
                style: GoogleFonts.outfit(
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

  @override
  Widget build(BuildContext context) {
    final data = _getPhaseData();
    final List<Color> gradient = data['gradient'];
    final Color accent = data['accent'];

    return Scaffold(
      backgroundColor: gradient.last, // Use the lighter end of the gradient as scaffold background
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            expandedHeight: 280,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: BloomColors.textDark),
              onPressed: () => Navigator.of(context).pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [gradient.first, gradient.last],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40, left: 12, right: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "Day ${widget.dayNumber}",
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: accent,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          data['title'],
                          style: GoogleFonts.outfit(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: BloomColors.textDark,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          data['subtitle'],
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            color: BloomColors.textDark.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: BloomColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Explanation Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: accent.withOpacity(0.2), width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, color: accent),
                            const SizedBox(width: 8),
                            Text(
                              "What's happening",
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          data['description'],
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            color: BloomColors.textDark,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // How you might feel section
                  Text(
                    "How you might feel",
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildFeelingRow("⚡", "Energy", data['energy']),
                  const SizedBox(height: 16),
                  _buildFeelingRow("🎭", "Mood", data['mood']),
                  const SizedBox(height: 16),
                  _buildFeelingRow("💪", "Physical", data['physical']),
                  
                  _buildRecommendedYoga(data['title']),
                  
                  const SizedBox(height: 32),
                  
                  // Actions / Subdivisions Grid
                  Text(
                    "Your Toolkit",
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionCard(
                          context,
                          title: "Movement",
                          icon: "🧘‍♀️",
                          color: const Color(0xFF6BAA5C), // Greenish
                          onTap: () {
                            // Navigate to Yoga
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => YogaHomeScreen(state: widget.state),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildActionCard(
                          context,
                          title: "Nutrition",
                          icon: "🥗",
                          color: const Color(0xFFE85D75), // Pinkish
                          onTap: () {
                            _showNutritionSheet(context, data);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionCard(
                          context,
                          title: "Log Mood",
                          icon: "📝",
                          color: const Color(0xFF7B5EA7), // Purplish
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MoodCheckinScreen(state: widget.state),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(), // Empty placeholder to keep grid balanced
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeelingRow(String emoji, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(emoji, style: const TextStyle(fontSize: 20)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: BloomColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.15), width: 1),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Text(icon, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color.withOpacity(0.9),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.arrow_forward_ios, size: 12, color: color.withOpacity(0.6)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendedYoga(String currentPhaseTitle) {
    final matchingSessions = widget.state.yogaSessions.where((s) => s.phases.contains(currentPhaseTitle)).toList();
    
    if (matchingSessions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        Text(
          "Recommended Yoga for $currentPhaseTitle",
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: BloomColors.textDark,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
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
                  Navigator.push(context, MaterialPageRoute(builder: (context) => WorkoutPlayerScreen(workout: tempWorkout)));
                },
                child: Container(
                  width: 240,
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.withOpacity(0.2))
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E6),
                          borderRadius: BorderRadius.circular(16)
                        ),
                        child: Center(
                          child: session.mediaUrl != null && session.mediaUrl!.isNotEmpty
                            ? Image.network(session.mediaUrl!, width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Text("🧘", style: TextStyle(fontSize: 30)))
                            : const Text("🧘", style: TextStyle(fontSize: 30))
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(session.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text("${session.timer} min", style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              );
            }
          ),
        ),
      ],
    );
  }
}
