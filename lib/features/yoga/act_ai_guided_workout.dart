import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import '../../models/yoga_models.dart';
import '../../data/mock_yoga_data.dart';
import 'act_workout_session_player.dart';
import 'package:provider/provider.dart';
import '../subscription/premium_gate.dart';

class AiGuidedWorkoutScreen extends StatefulWidget {

  const AiGuidedWorkoutScreen({Key? key}) : super(key: key);

  @override
  State<AiGuidedWorkoutScreen> createState() => _AiGuidedWorkoutScreenState();
}

class _AiGuidedWorkoutScreenState extends State<AiGuidedWorkoutScreen>
    with SingleTickerProviderStateMixin {
  bool _explanationExpanded = false;
  bool _isSaved = false;
  late AnimationController _shimmerCtrl;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  YogaWorkout get _recommended {
    if (context.read<BloomState>().isPregnant) {
      return MockYogaData.workouts.firstWhere(
        (w) => w.pregnancyWeek != null,
        orElse: () => MockYogaData.workouts.first,
      );
    }
    return MockYogaData.workouts.firstWhere(
      (w) => w.isDailyChallenge,
      orElse: () => MockYogaData.workouts.first,
    );
  }

  String get _phaseLabel {
    if (context.read<BloomState>().isPregnant) return '🤰 Pregnancy Mode';
    if (context.read<BloomState>().isPostpartum) return '👶 Postpartum Recovery';
    return '🌸 Cycle Synced';
  }

  String get _aiReason {
    if (context.read<BloomState>().isPregnant) {
      return 'Based on your pregnancy week, I\'ve selected a safe, low-impact routine that supports your second trimester. It avoids supine positions and deep core work.';
    }
    if (context.read<BloomState>().isPostpartum) {
      return 'Focused on gentle pelvic floor reactivation and core healing. This is specifically curated for your postpartum recovery stage.';
    }
    return 'Your energy reads medium-high today and you\'re in your follicular phase — a great time for strength-building flows. This session maximises your natural energy peak.';
  }

  List<Map<String, dynamic>> get _insightCards {
    return [
      {
        'icon': '🌸',
        'label': 'Phase',
        'value': context.read<BloomState>().isPregnant
            ? 'Week ~${_pregnancyWeek()}'
            : context.read<BloomState>().isPostpartum
                ? 'Postpartum'
                : 'Follicular',
        'color': const Color(0xFFFFD1D9)},
      {
        'icon': '😊',
        'label': 'Mood',
        'value': 'Good',
        'color': const Color(0xFFDCEFD3)},
      {
        'icon': '😴',
        'label': 'Sleep',
        'value': '7.5 hrs',
        'color': const Color(0xFFD9C7F0)},
      {
        'icon': '⚡',
        'label': 'Energy',
        'value': 'Medium',
        'color': const Color(0xFFFBE4D6)},
    ];
  }

  int _pregnancyWeek() {
    return context.read<BloomState>().currentGestationalAge?.displayWeek ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final bloomState = context.watch<BloomState>();
    if (!bloomState.isPremium) {
      return const PremiumLockedScaffold(
        featureName: 'AI Guided Yoga & Workouts',
        description:
            'Access phase-synced AI guided yoga flows tailored to your cycle day, energy, and recovery needs.',
        icon: Icons.self_improvement_rounded,
        highlights: [
          'Cycle-phase personalized workout recommendations',
          'Interactive guided session player & timers',
          'Pregnancy & recovery-safe movement flows',
        ],
      );
    }
    final state = context.watch<YogaState>();
    final workout = _recommended;
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('AI Workout Guide',
            style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            _buildAiHeader(),
            const SizedBox(height: 20),
            _buildInsightGrid(),
            const SizedBox(height: 20),
            _buildRecommendedCard(workout),
            const SizedBox(height: 20),
            _buildWhySection(),
            const SizedBox(height: 24),
            _buildActionButtons(workout),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildAiHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFB07FD4), Color(0xFF9059C3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9059C3).withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Center(
                child: Text('🤖', style: TextStyle(fontSize: 28))),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Bloom AI',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
                const SizedBox(height: 4),
                Text(
                  _phaseLabel,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.8), fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  'I\'ve personalised today\'s workout just for you.',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.9), fontSize: 14, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightGrid() {
    final cards = _insightCards;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Your insights today',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: List.generate(4, (i) {
            final card = cards[i];
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: i < 3 ? 10 : 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: card['color'] as Color,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(card['icon'] as String,
                        style: const TextStyle(fontSize: 22)),
                    const SizedBox(height: 6),
                    Text(card['value'] as String,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                    Text(card['label'] as String,
                        style: const TextStyle(
                            fontSize: 10, color: Colors.black54)),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildRecommendedCard(YogaWorkout workout) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recommended Workout',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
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
          child: Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                    child: Text(workout.illustration,
                        style: const TextStyle(fontSize: 40))),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(workout.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 17)),
                    const SizedBox(height: 4),
                    Text('${workout.durationMinutes} min • ${workout.difficulty}',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey[600])),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _miniChip(Icons.local_fire_department_outlined,
                            '${workout.calories} kcal'),
                        const SizedBox(width: 8),
                        _miniChip(Icons.fitness_center, workout.equipment),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F0FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: const Color(0xFFB07FD4)),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: Color(0xFFB07FD4))),
        ],
      ),
    );
  }

  Widget _buildWhySection() {
    return GestureDetector(
      onTap: () =>
          setState(() => _explanationExpanded = !_explanationExpanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F0FF),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.psychology_outlined,
                    color: Color(0xFFB07FD4)),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Why this workout?',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                Icon(
                  _explanationExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: const Color(0xFFB07FD4),
                ),
              ],
            ),
            if (_explanationExpanded) ...[
              const SizedBox(height: 12),
              Text(
                _aiReason,
                style: const TextStyle(
                    fontSize: 14, color: Colors.black87, height: 1.6),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(YogaWorkout workout) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB07FD4),
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      WorkoutSessionPlayerScreen(workout: workout),
                ),
              );
            },
            child: const Text('Start Recommended Workout',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side:
                      const BorderSide(color: Color(0xFFB07FD4), width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Replace',
                    style: TextStyle(color: Color(0xFFB07FD4))),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _isSaved = !_isSaved),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(
                    color: _isSaved
                        ? const Color(0xFF9059C3)
                        : const Color(0xFFB07FD4),
                    width: 1.5,
                  ),
                  backgroundColor: _isSaved
                      ? const Color(0xFFF5F0FF)
                      : Colors.transparent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isSaved
                          ? Icons.bookmark
                          : Icons.bookmark_border_outlined,
                      size: 16,
                      color: const Color(0xFFB07FD4),
                    ),
                    const SizedBox(width: 4),
                    Text(_isSaved ? 'Saved' : 'Save',
                        style: const TextStyle(
                            color: Color(0xFFB07FD4))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
