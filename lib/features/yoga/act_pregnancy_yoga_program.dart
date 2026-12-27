import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/exercise_model.dart';
import '../../models/yoga_models.dart';
import '../../state/yoga_state.dart';
import 'act_exercise_detail.dart';
import 'act_pregnancy_yoga_week.dart';

class PregnancyYogaProgramScreen extends StatelessWidget {
  final String trimester;

  const PregnancyYogaProgramScreen({Key? key, required this.trimester})
      : super(key: key);

  (int startWeek, int endWeek, String desc, List<Color> colors, String emoji, List<String> tips)
      _getTrimesterMeta() {
    if (trimester.contains('First') || trimester.contains('1st')) {
      return (
        1,
        13,
        'Weeks 1–13: Focus on breathwork, easing morning sickness, and gentle grounding movements.',
        [const Color(0xFF81C784), Color(0xFF4CAF50)],
        '🌱',
        [
          'Listen closely to your body & take frequent breaks.',
          'Avoid overheating and stay well hydrated.',
          'Focus on gentle hip openers and spine mobility.',
        ]
      );
    } else if (trimester.contains('Second') || trimester.contains('2nd')) {
      return (
        14,
        27,
        'Weeks 14–27: Energy returns! Strengthen your pelvic floor, relieve lower back pressure, and maintain stability.',
        [const Color(0xFFFFB74D), Color(0xFFF57C00)],
        '🤰',
        [
          'Avoid lying flat on your back after 16 weeks.',
          'Use yoga blocks or chair support for balance.',
          'Practice pelvic floor contraction and release.',
        ]
      );
    } else {
      return (
        28,
        40,
        'Weeks 28–40: Prepare for birth with restorative poses, hip opening stretches, and calming breath routines.',
        [const Color(0xFFBA68C8), Color(0xFF8E24AA)],
        '🌸',
        [
          'Use wide stance poses to make room for your baby.',
          'Focus on deep exhale breathing for labor prep.',
          'Stop immediately if you feel dizzy or short of breath.',
        ]
      );
    }
  }

  List<Exercise> _resolvePrenatalSessions(YogaState state) {
    final tKey = trimester.toLowerCase().contains('first')
        ? 'first'
        : (trimester.toLowerCase().contains('second') ? 'second' : 'third');

    final direct = state.exercises.where((s) {
      if (s.pregnancy.containsKey(tKey)) {
        return s.pregnancy[tKey]!.status != 'avoid';
      }
      return false;
    }).toList();

    if (direct.length >= 3) return direct;

    // Fallback to safe prenatal & gentle exercises
    return state.exercises.where((s) {
      final name = s.name.toLowerCase();
      final tags = s.womenWellnessTags.map((t) => t.toLowerCase()).toList();
      return name.contains('prenatal') ||
          name.contains('gentle') ||
          name.contains('relax') ||
          name.contains('stretch') ||
          name.contains('yin') ||
          tags.contains('prenatal') ||
          tags.contains('pregnancy_safe') ||
          s.intensity.toLowerCase() == 'low';
    }).take(6).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<YogaState>();
    final meta = _getTrimesterMeta();
    final prenatalSessions = _resolvePrenatalSessions(state);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── App Bar ───────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: meta.$4[0],
            elevation: 0,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                trimester,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: meta.$4,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -10,
                      bottom: -10,
                      child: Text(meta.$5,
                          style: TextStyle(
                              fontSize: 130,
                              color: Colors.white.withOpacity(0.18))),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                '🤰 Safe Prenatal Routine',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Weeks ${meta.$1}–${meta.$2} Care Guide',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Trimester Guide Box
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(meta.$3,
                            style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF475569),
                                height: 1.45)),
                        const Divider(height: 20, color: Color(0xFFF1F5F9)),
                        const Text(
                          'Safety Guidelines:',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B)),
                        ),
                        const SizedBox(height: 6),
                        ...meta.$6.map(
                          (tip) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle,
                                    size: 14, color: meta.$4[0]),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(tip,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF64748B))),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'Recommended Prenatal Sessions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Horizontal list of prenatal sessions
                  SizedBox(
                    height: 190,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: prenatalSessions.length,
                      itemBuilder: (ctx, i) {
                        final ex = prenatalSessions[i];
                        final img = ex.imageUrl.isNotEmpty
                            ? ex.imageUrl
                            : ex.thumbnailUrl;
                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ExerciseDetailScreen(exercise: ex),
                            ),
                          ),
                          child: Container(
                            width: 150,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(20)),
                                  child: img.isEmpty
                                      ? Container(
                                          height: 100,
                                          color: meta.$4[0].withOpacity(0.2),
                                          child: Center(
                                            child: Icon(Icons.favorite,
                                                color: meta.$4[0]),
                                          ),
                                        )
                                      : Image.network(
                                          img,
                                          key: ValueKey(img),
                                          height: 100,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                            height: 100,
                                            color: meta.$4[0].withOpacity(0.2),
                                            child: Center(
                                              child: Icon(Icons.favorite,
                                                  color: meta.$4[0]),
                                            ),
                                          ),
                                        ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ex.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Color(0xFF1E293B),
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(Icons.timer_outlined,
                                              size: 11,
                                              color: Colors.grey[400]),
                                          const SizedBox(width: 3),
                                          Text(
                                            '${ex.durationOptionsSeconds.isNotEmpty ? ex.durationOptionsSeconds.first ~/ 60 : 15} min',
                                            style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey[500]),
                                          ),
                                          const Spacer(),
                                          const Text(
                                            'Safe',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF4CAF50),
                                            ),
                                          ),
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

                  const SizedBox(height: 24),
                  const Text(
                    'Weekly Journey & Guide',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Weeks list
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: (meta.$2 - meta.$1) + 1,
                    itemBuilder: (context, index) {
                      int weekNum = meta.$1 + index;
                      PregnancyYogaWeek? weekData;
                      try {
                        weekData = state.pregnancyYogaWeeks
                            .whereType<PregnancyYogaWeek>()
                            .firstWhere((w) => w.weekNumber == weekNum);
                      } catch (_) {
                        weekData = PregnancyYogaWeek(
                          weekNumber: weekNum,
                          title: 'Week $weekNum Yoga',
                          babyDevelopment:
                              'Your baby is growing and reaching key milestones at Week $weekNum.',
                          motherTips:
                              'Stay hydrated, practice gentle hip stretches, and rest when needed.',
                          safetyNotice:
                              'Stop immediately if you feel pain, cramping, or breathlessness.',
                          illustration: '🤰',
                        );
                      }

                      return GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PregnancyYogaWeekScreen(
                              weekData: weekData!,
                            ),
                          ),
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: meta.$4[0].withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    '$weekNum',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: meta.$4[1],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Week $weekNum of Pregnancy',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Gentle workouts & mom wellness tips',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: Colors.grey),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
