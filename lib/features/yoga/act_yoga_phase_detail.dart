import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/exercise_model.dart';
import '../../state/yoga_state.dart';
import 'act_exercise_detail.dart';

class YogaPhaseDetailScreen extends StatelessWidget {
  final String phaseTitle;
  final Color color;
  final List<Exercise> allSessions;

  const YogaPhaseDetailScreen({
    Key? key,
    required this.phaseTitle,
    required this.color,
    required this.allSessions,
  }) : super(key: key);

  String _getPhaseKey() {
    final lower = phaseTitle.toLowerCase();
    if (lower.contains('menstrual') || lower.contains('period')) return 'menstruation';
    if (lower.contains('follicular')) return 'follicular';
    if (lower.contains('ovulation')) return 'ovulation';
    if (lower.contains('luteal')) return 'luteal';
    return 'menstruation';
  }

  (String emoji, String tag, String desc, List<Color> gradient, List<String> tips) _getPhaseMeta() {
    final key = _getPhaseKey();
    switch (key) {
      case 'menstruation':
        return (
          '🩸',
          'Rest & Restorative',
          'Your energy is naturally low. Prioritize gentle, grounding movements that release pelvic tension and relieve cramps without exertion.',
          [const Color(0xFFFF7E98), const Color(0xFFFF5277)],
          [
            'Avoid deep inversions like headstands.',
            'Focus on belly breathing and hip opening.',
            'Use pillows or bolsters for extra comfort.',
          ]
        );
      case 'follicular':
        return (
          '🌱',
          'Build Energy & Strength',
          'Estrogen is rising! Your body is ready for dynamic flows, new challenges, and building muscle strength.',
          [const Color(0xFF4CAF50), const Color(0xFF2E7D32)],
          [
            'Great time for Vinyasa or Sun Salutations.',
            'Try learning new poses or sequences.',
            'Build core and upper body strength.',
          ]
        );
      case 'ovulation':
        return (
          '✨',
          'Peak Energy & Power',
          'Your energy and stamina are at their peak. Challenge yourself with high-intensity strength, power yoga, or cardio intervals.',
          [const Color(0xFFFFB300), const Color(0xFFF57C00)],
          [
            'Push your limits safely with high intensity.',
            'Incorporate standing balances and backbends.',
            'Stay well-hydrated during workout.',
          ]
        );
      case 'luteal':
      default:
        return (
          '🍂',
          'Calming & Stability',
          'Progesterone rises. Transition to calming, stabilizing movements, Pilates, and deep stretches to combat PMS and fatigue.',
          [const Color(0xFF9D88E3), const Color(0xFF6C5CE7)],
          [
            'Scale back intensity by 15-20%.',
            'Focus on slow flows and hamstring stretches.',
            'Incorporate restorative savasana at the end.',
          ]
        );
    }
  }

  List<Exercise> _resolveSessions(YogaState state) {
    final pool = state.exercises.isNotEmpty ? state.exercises : allSessions;
    final phaseKey = _getPhaseKey();

    // 1. Direct phase match from menstrualCycle
    final directMatches = pool.where((s) {
      if (s.menstrualCycle.containsKey(phaseKey)) {
        return s.menstrualCycle[phaseKey]!.status != 'avoid';
      }
      if (phaseKey == 'menstruation' && s.menstrualCycle.containsKey('period')) {
        return s.menstrualCycle['period']!.status != 'avoid';
      }
      return false;
    }).toList();

    if (directMatches.length >= 3) return directMatches;

    // 2. Intelligent category/intensity fallback
    final fallback = pool.where((s) {
      final lowerName = s.name.toLowerCase();
      final lowerCat = s.category.toLowerCase();
      final intensity = s.intensity.toLowerCase();

      if (phaseKey == 'menstruation') {
        return lowerName.contains('yin') ||
            lowerName.contains('restorative') ||
            lowerName.contains('stretch') ||
            lowerName.contains('gentle') ||
            lowerName.contains('relax') ||
            intensity == 'low';
      } else if (phaseKey == 'follicular') {
        return lowerName.contains('flow') ||
            lowerName.contains('vinyasa') ||
            lowerCat.contains('strength') ||
            intensity == 'medium';
      } else if (phaseKey == 'ovulation') {
        return lowerName.contains('power') ||
            lowerName.contains('core') ||
            lowerName.contains('hiit') ||
            intensity == 'high' ||
            intensity == 'medium';
      } else {
        return lowerName.contains('pilates') ||
            lowerName.contains('balance') ||
            lowerName.contains('stretch') ||
            lowerName.contains('hatha') ||
            intensity == 'low' ||
            intensity == 'medium';
      }
    }).toList();

    if (fallback.isNotEmpty) {
      final combined = {...directMatches, ...fallback}.toList();
      return combined;
    }

    return pool.take(8).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<YogaState>();
    final meta = _getPhaseMeta();
    final sessions = _resolveSessions(state);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Gradient Header ──────────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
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
                phaseTitle,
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
                      child: Text(meta.$1,
                          style: TextStyle(
                              fontSize: 140,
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
                              child: Text(
                                meta.$2,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${sessions.length} Recommended Workouts',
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

          // ── Phase Focus & Tips ───────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Focus Card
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
                        Row(
                          children: [
                            Text(meta.$1, style: const TextStyle(fontSize: 22)),
                            const SizedBox(width: 8),
                            const Text(
                              'Phase Focus & Energy',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          meta.$3,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            height: 1.45,
                            fontSize: 13,
                          ),
                        ),
                        const Divider(height: 24, color: Color(0xFFF1F5F9)),
                        const Text(
                          'Phase Tips:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF334155),
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...meta.$5.map(
                          (tip) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle_outline,
                                    size: 14, color: meta.$4[0]),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    tip,
                                    style: const TextStyle(
                                        fontSize: 12, color: Color(0xFF475569)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recommended Sessions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      Text(
                        '${sessions.length} sessions',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Session List
                  ...sessions.map((s) => _buildSessionCard(context, s, meta.$4[0])).toList(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(BuildContext context, Exercise session, Color themeColor) {
    final img = _resolveImage(session);
    final durationMin = session.durationOptionsSeconds.isNotEmpty
        ? session.durationOptionsSeconds.first ~/ 60
        : 15;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExerciseDetailScreen(exercise: session),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                img,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 80,
                  height: 80,
                  color: themeColor.withOpacity(0.15),
                  child: Center(
                    child: Icon(Icons.fitness_center, color: themeColor),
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
                    session.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 12, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Text(
                        '$durationMin min',
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: themeColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          session.difficulty.isNotEmpty ? session.difficulty : 'Beginner',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: themeColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    session.benefits.isNotEmpty
                        ? session.benefits
                        : 'Perfect for your current cycle phase',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: themeColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.play_arrow_rounded, color: themeColor, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  String _resolveImage(Exercise session) {
    if (session.imageUrl.isNotEmpty) return session.imageUrl;
    if (session.thumbnailUrl.isNotEmpty) return session.thumbnailUrl;
    final name = session.name.toLowerCase();
    if (name.contains('relax') || name.contains('sleep') || name.contains('rest')) {
      return 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop';
    }
    if (name.contains('flow') || name.contains('morning') || name.contains('yoga')) {
      return 'https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=600&auto=format&fit=crop';
    }
    if (name.contains('strength') || name.contains('core') || name.contains('hiit')) {
      return 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=600&auto=format&fit=crop';
    }
    return 'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?q=80&w=600&auto=format&fit=crop';
  }
}
