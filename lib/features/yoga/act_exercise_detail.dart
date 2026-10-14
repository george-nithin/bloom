
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/exercise_model.dart';
import '../../models/yoga_models.dart';
import '../../state/yoga_state.dart';
import 'act_workout_session_player.dart';
import 'act_workout_music.dart';
import 'exercise_to_workout.dart';

class ExerciseDetailScreen extends StatefulWidget {
  final Exercise exercise;

  const ExerciseDetailScreen({Key? key, required this.exercise})
      : super(key: key);

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen>
    with SingleTickerProviderStateMixin {
  bool _isBookmarked = false;
  late AnimationController _playPulseCtrl;
  late Animation<double> _playPulseAnim;

  static const _phaseOrder = ['period', 'follicular', 'ovulation', 'luteal'];
  static const _phaseEmoji = {
    'period': '🩸',
    'follicular': '🌱',
    'ovulation': '✨',
    'luteal': '🍂',
  };
  static const _phaseLabel = {
    'period': 'Menstrual',
    'follicular': 'Follicular',
    'ovulation': 'Ovulation',
    'luteal': 'Luteal',
  };
  static const _phaseColor = {
    'period': Color(0xFFFF6B8A),
    'follicular': Color(0xFF4CAF50),
    'ovulation': Color(0xFFFFCA57),
    'luteal': Color(0xFF9D88E3),
  };
  static const _statusColor = {
    'recommended': Color(0xFF26de81),
    'modify': Color(0xFFFFCA57),
    'avoid': Color(0xFFFF6B8A),
  };

  @override
  void initState() {
    super.initState();
    _playPulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _playPulseAnim = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _playPulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _playPulseCtrl.dispose();
    super.dispose();
  }

  String _resolveImage() {
    final ex = widget.exercise;
    if (ex.imageUrl.isNotEmpty) return ex.imageUrl;
    if (ex.thumbnailUrl.isNotEmpty) return ex.thumbnailUrl;
    final name = ex.name.toLowerCase();
    if (name.contains('relax') || name.contains('sleep') || name.contains('rest')) {
      return 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=900&auto=format&fit=crop';
    }
    if (name.contains('morning') || name.contains('flow') || name.contains('yoga')) {
      return 'https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=900&auto=format&fit=crop';
    }
    if (name.contains('strength') || name.contains('core') || name.contains('hiit')) {
      return 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=900&auto=format&fit=crop';
    }
    if (name.contains('stretch') || name.contains('flex')) {
      return 'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?q=80&w=900&auto=format&fit=crop';
    }
    if (name.contains('breath') || name.contains('meditat')) {
      return 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=900&auto=format&fit=crop';
    }
    return 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=900&auto=format&fit=crop';
  }

  Color _difficultyColor() {
    switch (widget.exercise.difficulty.toLowerCase()) {
      case 'beginner':
        return const Color(0xFF26de81);
      case 'intermediate':
        return const Color(0xFFFFCA57);
      case 'advanced':
        return const Color(0xFFFF6B8A);
      default:
        return const Color(0xFF9D88E3);
    }
  }

  void _startWorkout() {
    HapticFeedback.mediumImpact();
    final workout = exerciseToYogaWorkout(widget.exercise);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WorkoutSessionPlayerScreen(workout: workout)),
    );
  }

  void _openMusic() {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WorkoutMusicScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    final imageUrl = _resolveImage();
    final durationMinutes =
        ex.durationOptionsSeconds.isNotEmpty ? ex.durationOptionsSeconds.first ~/ 60 : 15;
    final calories = durationMinutes * ex.estimatedCaloriesPerMinute;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Hero App Bar ─────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _isBookmarked = !_isBookmarked);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: _isBookmarked ? const Color(0xFFFF4D79) : Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF9D88E3), Color(0xFFFF6B8A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Center(
                        child: Text('🧘', style: TextStyle(fontSize: 80)),
                      ),
                    ),
                  ),
                  // Bottom gradient overlay
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      height: 200,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Colors.black, Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                  // Difficulty + category chips bottom-left
                  Positioned(
                    left: 20,
                    bottom: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _heroChip(ex.category.isNotEmpty ? ex.category : 'Workout',
                                Colors.white24, Colors.white),
                            const SizedBox(width: 8),
                            _heroChip(
                              ex.difficulty.isNotEmpty ? ex.difficulty : 'Beginner',
                              _difficultyColor().withOpacity(0.25),
                              _difficultyColor(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: MediaQuery.of(context).size.width - 100,
                          child: Text(
                            ex.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                              shadows: [
                                Shadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 2)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Body Content ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Stats Bar ─────────────────────────────────────
                _buildStatsBar(durationMinutes, calories, ex),
                const SizedBox(height: 8),

                // ── Play & Music Buttons ──────────────────────────
                _buildActionButtons(),
                const SizedBox(height: 28),

                // ── Benefits ─────────────────────────────────────
                if (ex.benefits.isNotEmpty) ...[
                  _buildSection('✨ Benefits', _buildBenefitsContent(ex.benefits)),
                  const SizedBox(height: 20),
                ],

                // ── Instructions ─────────────────────────────────
                if (ex.instructions.isNotEmpty) ...[
                  _buildSection('📋 How to Do It', _buildInstructionsContent(ex.instructions)),
                  const SizedBox(height: 20),
                ],

                // ── Cycle Phase Guide ─────────────────────────────
                if (ex.menstrualCycle.isNotEmpty) ...[
                  _buildSection('🌙 Cycle Phase Guide', _buildCyclePhaseCards(ex)),
                  const SizedBox(height: 20),
                ],

                // ── Pregnancy & Postpartum ─────────────────────────
                _buildPregnancyAndPostpartumSection(ex),

                // ── Precautions ───────────────────────────────────
                if (ex.precautions.isNotEmpty) ...[
                  _buildSection('⚠️ Precautions', _buildPrecautionsContent(ex.precautions)),
                  const SizedBox(height: 20),
                ],

                // ── Body Areas ────────────────────────────────────
                if (ex.bodyArea.isNotEmpty) ...[
                  _buildSection('💪 Targets', _buildBodyAreaChips(ex)),
                  const SizedBox(height: 20),
                ],

                // ── Related Exercises ─────────────────────────────
                _buildRelatedExercises(ex),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroChip(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(label,
          style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildStatsBar(int durationMinutes, int calories, Exercise ex) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem('⏱', '$durationMinutes min', 'Duration'),
          _divider(),
          _statItem('🔥', '~$calories kcal', 'Calories'),
          _divider(),
          _statItem('📍', ex.impact.isNotEmpty ? ex.impact : 'Low', 'Impact'),
          _divider(),
          _statItem(
            ex.equipmentRequired ? '🏋️' : '🆓',
            ex.equipmentRequired ? 'Equipment' : 'No Equipment',
            ex.equipmentRequired ? ex.equipment.take(1).join('') : 'Needed',
          ),
        ],
      ),
    );
  }

  Widget _statItem(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B))),
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
      ],
    );
  }

  Widget _divider() => Container(width: 1, height: 40, color: const Color(0xFFF1F5F9));

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Play button — main CTA
          Expanded(
            flex: 3,
            child: ScaleTransition(
              scale: _playPulseAnim,
              child: GestureDetector(
                onTap: _startWorkout,
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF4D79), Color(0xFFFF8EC7)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF4D79).withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_circle_fill, color: Colors.white, size: 28),
                      SizedBox(width: 10),
                      Text('Start Workout',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Music button
          GestureDetector(
            onTap: _openMusic,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF1F5F9)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
              ),
              child: const Center(
                child: Icon(Icons.music_note_rounded, color: Color(0xFF9D88E3), size: 26),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  Widget _buildBenefitsContent(String benefits) {
    final items = benefits
        .split(RegExp(r'[•\n\-]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .take(6)
        .toList();
    if (items.isEmpty) {
      return Text(benefits, style: const TextStyle(fontSize: 14, color: Color(0xFF475569), height: 1.5));
    }
    return Column(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFFF0FFF4),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                    child: Icon(Icons.check, size: 14, color: Color(0xFF26de81))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(item,
                    style: const TextStyle(
                        fontSize: 14, color: Color(0xFF475569), height: 1.5)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInstructionsContent(String instructions) {
    final paragraphs = instructions
        .split(RegExp(r'\n+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .take(8)
        .toList();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: paragraphs.asMap().entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF9D88E3), Color(0xFFFF4D79)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${entry.key + 1}',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(entry.value,
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xFF475569), height: 1.5)),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCyclePhaseCards(Exercise ex) {
    final phases = _phaseOrder
        .where((p) => ex.menstrualCycle.containsKey(p))
        .toList();

    return SizedBox(
      height: 130,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: phases.length,
        itemBuilder: (ctx, i) {
          final phase = phases[i];
          final mod = ex.menstrualCycle[phase]!;
          final statusColor = _statusColor[mod.status] ?? const Color(0xFF9D88E3);
          final phaseColor = _phaseColor[phase] ?? const Color(0xFF9D88E3);

          return Container(
            width: 160,
            margin: EdgeInsets.only(right: i < phases.length - 1 ? 12 : 0),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: phaseColor.withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                    color: phaseColor.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(_phaseEmoji[phase] ?? '🌙',
                        style: const TextStyle(fontSize: 20)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        mod.status.toUpperCase(),
                        style: TextStyle(
                            color: statusColor,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(_phaseLabel[phase] ?? phase,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B))),
                const SizedBox(height: 4),
                Expanded(
                  child: Text(
                    mod.modification.isNotEmpty ? mod.modification : 'Safe to practice',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), height: 1.3),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPregnancyAndPostpartumSection(Exercise ex) {
    final hasPregNote = ex.pregnancySafetyNote.isNotEmpty;
    final hasPostNote = ex.postpartumSafetyNote.isNotEmpty;
    final hasPreg = ex.pregnancy.isNotEmpty;

    if (!hasPregNote && !hasPostNote && !hasPreg) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🤰 Pregnancy & Postpartum',
              style:
                  TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 12),
          if (hasPregNote)
            _buildInfoCard('🌸 Pregnancy', ex.pregnancySafetyNote, const Color(0xFF81C784)),
          if (hasPostNote)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _buildInfoCard(
                  '👶 Postpartum', ex.postpartumSafetyNote, const Color(0xFFFFB74D)),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String text, Color accent) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 40,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
                color: accent, borderRadius: BorderRadius.circular(2)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13, color: accent)),
                const SizedBox(height: 4),
                Text(text,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF475569), height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrecautionsContent(String precautions) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFF6B8A).withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: Color(0xFFFF6B8A), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(precautions,
                style: const TextStyle(
                    fontSize: 13, color: Color(0xFF475569), height: 1.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyAreaChips(Exercise ex) {
    final areas = [...ex.bodyArea, ...ex.muscleGroups.take(3)].toSet().take(8).toList();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: areas.map((a) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF9D88E3).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF9D88E3).withOpacity(0.2)),
          ),
          child: Text(a,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF9D88E3))),
        );
      }).toList(),
    );
  }

  Widget _buildRelatedExercises(Exercise ex) {
    final allExercises = context.read<YogaState>().exercises;
    final related = allExercises
        .where((e) =>
            e.id != ex.id &&
            (e.category == ex.category ||
                e.bodyArea.any((a) => ex.bodyArea.contains(a))))
        .take(5)
        .toList();

    if (related.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Text('You Might Also Like',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
            itemCount: related.length,
            itemBuilder: (ctx, i) {
              final rel = related[i];
              final relImg = rel.imageUrl.isNotEmpty
                  ? rel.imageUrl
                  : rel.thumbnailUrl.isNotEmpty
                      ? rel.thumbnailUrl
                      : 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=400&auto=format&fit=crop';
              final relDur = rel.durationOptionsSeconds.isNotEmpty
                  ? rel.durationOptionsSeconds.first ~/ 60
                  : 15;
              return GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    ctx,
                    MaterialPageRoute(
                        builder: (_) => ExerciseDetailScreen(exercise: rel)),
                  );
                },
                child: Container(
                  width: 140,
                  margin: EdgeInsets.only(right: i < related.length - 1 ? 12 : 0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4))
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius:
                            const BorderRadius.vertical(top: Radius.circular(18)),
                        child: Image.network(
                          relImg,
                          height: 100,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 100,
                            color: const Color(0xFFF1F5F9),
                            child: const Center(
                                child: Icon(Icons.fitness_center,
                                    color: Colors.grey, size: 32)),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(rel.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Color(0xFF1E293B)),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.timer_outlined,
                                    size: 11, color: Color(0xFF94A3B8)),
                                const SizedBox(width: 3),
                                Text('$relDur min',
                                    style: const TextStyle(
                                        fontSize: 11, color: Color(0xFF94A3B8))),
                              ],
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
