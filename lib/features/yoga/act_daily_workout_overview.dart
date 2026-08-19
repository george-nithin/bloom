import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import '../../models/yoga_models.dart';
import '../../data/mock_yoga_data.dart';
import 'act_workout_session_player.dart';
import 'package:provider/provider.dart';

class DailyWorkoutOverviewScreen extends StatefulWidget {
  final YogaWorkout? suggestedWorkout;

  const DailyWorkoutOverviewScreen({
    Key? key,
    this.suggestedWorkout}) : super(key: key);

  @override
  State<DailyWorkoutOverviewScreen> createState() =>
      _DailyWorkoutOverviewScreenState();
}

class _DailyWorkoutOverviewScreenState
    extends State<DailyWorkoutOverviewScreen>
    with SingleTickerProviderStateMixin {
  int _selectedMood = -1;
  int _selectedEnergy = -1;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  String get _contextLabel {
    if (context.read<BloomState>().isPregnant) {
      final start = context.read<BloomState>().pregnancyStartDate;
      if (start != null) {
        final weeks = DateTime.now().difference(start).inDays ~/ 7;
        return 'Week $weeks of Pregnancy';
      }
      return 'Pregnancy Mode';
    }
    if (context.read<BloomState>().isPostpartum) return 'Postpartum Recovery';
    return 'Cycle-Synced';
  }

  String get _contextEmoji {
    if (context.read<BloomState>().isPregnant) return '🤰';
    if (context.read<BloomState>().isPostpartum) return '👶';
    return '🌸';
  }

  Color get _contextColor {
    if (context.read<BloomState>().isPregnant) return const Color(0xFFE2F0CB);
    if (context.read<BloomState>().isPostpartum) return const Color(0xFFFFDAC1);
    return const Color(0xFFFFD1D9);
  }

  String get _contextAdvice {
    if (context.read<BloomState>().isPregnant) {
      return 'Safe, low-impact movements tailored for your trimester. Avoid deep twists and supine positions.';
    }
    if (context.read<BloomState>().isPostpartum) {
      return 'Gentle pelvic floor and core recovery exercises. Honour your healing body.';
    }
    return 'Synced to your current menstrual phase. Your body\'s energy is taken into account.';
  }

  YogaWorkout get _workout =>
      widget.suggestedWorkout ??
      MockYogaData.workouts.firstWhere(
        (w) => w.isDailyChallenge,
        orElse: () => MockYogaData.workouts.first,
      );

  @override
  Widget build(BuildContext context) {
      final state = context.watch<YogaState>();
    final workout = _workout;
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Today's Workout",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.black54),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            _buildContextBanner(),
            const SizedBox(height: 20),
            _buildWorkoutCard(workout),
            const SizedBox(height: 20),
            _buildMoodSelector(),
            const SizedBox(height: 20),
            _buildEnergySelector(),
            const SizedBox(height: 20),
            _buildWarmupPreview(),
            const SizedBox(height: 20),
            _buildMusicRecommendation(),
            const SizedBox(height: 32),
            _buildStartButton(workout),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildContextBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _contextColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(_contextEmoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _contextLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _contextAdvice,
                  style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutCard(YogaWorkout workout) {
    return Container(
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
      child: Stack(
        children: [
          // Background decoration circles
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            right: 30,
            bottom: -30,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '✨ Recommended for you',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    const Spacer(),
                    ScaleTransition(
                      scale: _pulseAnim,
                      child: Text(
                        workout.illustration,
                        style: const TextStyle(fontSize: 40),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  workout.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _statChip(Icons.timer_outlined, '${workout.durationMinutes} min'),
                    const SizedBox(width: 12),
                    _statChip(Icons.local_fire_department_outlined,
                        '${workout.calories} kcal'),
                    const SizedBox(width: 12),
                    _statChip(Icons.fitness_center, workout.difficulty),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.sports_gymnastics,
                        color: Colors.white70, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      workout.equipment,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.format_list_numbered,
                        color: Colors.white70, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${workout.exercises.length} exercises',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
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

  Widget _statChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildMoodSelector() {
    final moods = ['😴', '😔', '😐', '🙂', '😄'];
    final labels = ['Tired', 'Low', 'Okay', 'Good', 'Great'];
    return _buildSelectorSection(
      title: 'How are you feeling?',
      items: moods,
      labels: labels,
      selectedIndex: _selectedMood,
      onTap: (i) => setState(() => _selectedMood = i),
    );
  }

  Widget _buildEnergySelector() {
    final levels = ['🪫', '⚡', '🔋', '⚡⚡', '🚀'];
    final labels = ['Empty', 'Low', 'Mid', 'High', 'Max'];
    return _buildSelectorSection(
      title: 'Energy level?',
      items: levels,
      labels: labels,
      selectedIndex: _selectedEnergy,
      onTap: (i) => setState(() => _selectedEnergy = i),
    );
  }

  Widget _buildSelectorSection({
    required String title,
    required List<String> items,
    required List<String> labels,
    required int selectedIndex,
    required void Function(int) onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(items.length, (i) {
            final selected = selectedIndex == i;
            return GestureDetector(
              onTap: () => onTap(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 60,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFFB07FD4)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(items[i],
                        style: TextStyle(
                            fontSize: selected ? 26 : 22)),
                    const SizedBox(height: 4),
                    Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 10,
                        color: selected ? Colors.white : Colors.black54,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildWarmupPreview() {
    final warmups = [
      ('🔄', 'Neck Rolls', '1 min'),
      ('🙆', 'Shoulder Shrug', '1 min'),
      ('🧘', 'Child\'s Pose', '2 min'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Warm-up Preview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('3 exercises',
                style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: List.generate(warmups.length, (i) {
              final item = warmups[i];
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0E6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                              child: Text(item.$1,
                                  style:
                                      const TextStyle(fontSize: 22))),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(item.$2,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0E6FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(item.$3,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9059C3),
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  if (i < warmups.length - 1)
                    Divider(height: 1, color: Colors.grey.withOpacity(0.1)),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildMusicRecommendation() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFB07FD4), Color(0xFF9059C3)]),
              borderRadius: BorderRadius.circular(14),
            ),
            child:
                const Icon(Icons.music_note, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Recommended Music',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 2),
                Text('Chill-out Playlist • 23 tracks',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFB07FD4),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.play_arrow, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildStartButton(YogaWorkout workout) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFB07FD4),
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          elevation: 0,
          shadowColor: Colors.transparent,
        ),
        onPressed: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (c, a, b) =>
                  WorkoutSessionPlayerScreen(workout: workout),
              transitionsBuilder: (c, anim, _, child) => SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
                child: child,
              ),
            ),
          );
        },
        child: const Text(
          'Begin Workout  →',
          style: TextStyle(
              fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}
