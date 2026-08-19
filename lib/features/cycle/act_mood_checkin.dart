import 'dart:ui';

import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../theme/bloom_theme.dart';
import '../../services/analytics_service.dart';
import '../analysis/act_mood_analytics.dart';
import 'package:provider/provider.dart';

class _InsightItem {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  _InsightItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap});
}

class MoodCheckinScreen extends StatefulWidget {
  /// Optional callback: called after the mood is saved, before pop.
  final VoidCallback? onSaved;

  const MoodCheckinScreen({
    Key? key,
    this.onSaved}) : super(key: key);

  @override
  State<MoodCheckinScreen> createState() => _MoodCheckinScreenState();
}

class _MoodCheckinState {
  final String mood;
  final String label;
  final IconData icon;
  final List<Color> colors;

  const _MoodCheckinState({
    required this.mood,
    required this.label,
    required this.icon,
    required this.colors});
}

class _MoodCheckinScreenState extends State<MoodCheckinScreen> {
  late final PageController _pageController;
  int _currentIndex = 2;
  bool _saving = false;

  final List<_MoodCheckinState> _moods = const [
    _MoodCheckinState(
      mood: 'happy',
      label: 'Happy',
      icon: Icons.sentiment_very_satisfied_rounded,
      colors: [Color(0xFFFFD54F), Color(0xFFFFF176)],
    ),
    _MoodCheckinState(
      mood: 'calm',
      label: 'Calm',
      icon: Icons.spa_rounded,
      colors: [Color(0xFF5ED4B3), Color(0xFFA8F1DF)],
    ),
    _MoodCheckinState(
      mood: 'loving',
      label: 'Loving',
      icon: Icons.favorite_rounded,
      colors: [Color(0xFFFF52B2), Color(0xFFFF8ED6)],
    ),
    _MoodCheckinState(
      mood: 'energetic',
      label: 'Energetic',
      icon: Icons.bolt_rounded,
      colors: [Color(0xFF9B5CFF), Color(0xFFC3A4FF)],
    ),
    _MoodCheckinState(
      mood: 'focused',
      label: 'Focused',
      icon: Icons.psychology_alt_rounded,
      colors: [Color(0xFF5B8CFF), Color(0xFF9DBDFF)],
    ),
    _MoodCheckinState(
      mood: 'sad',
      label: 'Sad',
      icon: Icons.cloud_rounded,
      colors: [Color(0xFF7CB5FF), Color(0xFFBDDBFF)],
    ),
    _MoodCheckinState(
      mood: 'anxious',
      label: 'Anxious',
      icon: Icons.waves_rounded,
      colors: [Color(0xFFFF785A), Color(0xFFFFB27A)],
    ),
    _MoodCheckinState(
      mood: 'sleepy',
      label: 'Sleepy',
      icon: Icons.bedtime_rounded,
      colors: [Color(0xFF8E8EFF), Color(0xFFCBC8FF)],
    ),
  ];

  String get _todayLabel {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final now = DateTime.now();
    final dayName = days[now.weekday - 1];
    return '$dayName, ${now.day} ${months[now.month - 1]}';
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.34,
      initialPage: _currentIndex,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _snapToMood(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _confirmMood() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await context.read<BloomState>().logMood(
        mood: _moods[_currentIndex].mood,
        energy: 0,
        stress: 0,
        sleep: 0,
        notes: null,
      );
      AnalyticsService.logEvent(
        eventType: 'log_mood',
        targetName: _moods[_currentIndex].mood,
      );
      widget.onSaved?.call();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save mood: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    final selected = _moods[_currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F7),
      body: Stack(
        children: [
          // Background radial gradient glow
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.15),
                  radius: 1.1,
                  colors: [
                    selected.colors[1].withOpacity(0.35),
                    selected.colors[0].withOpacity(0.15),
                    BloomColors.gradientTop.withOpacity(0.12),
                    Colors.white,
                  ],
                ),
              ),
            ),
          ),

          // Soft blur overlay
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
              child: Container(color: Colors.white.withOpacity(0.05)),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 8),

                // ── TOP BAR ──────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    children: [
                      // Close button
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          height: 44,
                          width: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.65),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close_rounded, size: 20, color: Colors.black54),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _todayLabel,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      const Spacer(),
                      // Placeholder spacer to balance close button
                      const SizedBox(width: 44),
                    ],
                  ),
                ),

                const SizedBox(height: 36),

                // ── HEADLINE ─────────────────────────────────────────────
                Text(
                  "How are you\nfeeling today?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 34,
                    height: 1.1,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 30),

                // ── MOOD CAROUSEL ─────────────────────────────────────────
                SizedBox(
                  height: 190,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _moods.length,
                    physics: const BouncingScrollPhysics(),
                    onPageChanged: (index) {
                      setState(() => _currentIndex = index);
                    },
                    itemBuilder: (context, index) {
                      final isSelected = index == _currentIndex;
                      final item = _moods[index];

                      return GestureDetector(
                        onTap: () => _snapToMood(index),
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          scale: isSelected ? 1.0 : 0.8,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 350),
                            opacity: isSelected ? 1.0 : 0.4,
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(36),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: item.colors[0].withOpacity(0.3),
                                          blurRadius: 28,
                                          offset: const Offset(0, 12),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 350),
                                    height: isSelected ? 76 : 60,
                                    width: isSelected ? 76 : 60,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(colors: item.colors),
                                    ),
                                    child: Icon(
                                      item.icon,
                                      color: Colors.white,
                                      size: isSelected ? 36 : 28,
                                    ),
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(height: 14),
                                    Text(
                                      item.label,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 20,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "scroll to choose another emotion",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black38,
                  ),
                ),

                const Spacer(),

                // ── BOTTOM SECTION ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    children: [
                      // Confirm CTA
                      GestureDetector(
                        onTap: _saving ? null : _confirmMood,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          height: 56,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: BloomColors.buttonGradient,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: BloomColors.buttonDark.withOpacity(0.3),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Center(
                            child: _saving
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        selected.icon,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        "I'm feeling ${selected.label}",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Quick Action Cards
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _QuickActionCard(
                              label: "Book a\ntherapist",
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Opening therapist booking app...'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _QuickActionCard(
                              label: "See mood\nstatistics",
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MoodAnalyticsScreen(
                                      allLogs: context.read<BloomState>().dailyLogs.values.toList(),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),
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

class _QuickActionCard extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickActionCard({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.black.withOpacity(0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                height: 1.2,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                height: 36,
                width: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFE1F0),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.north_east_rounded,
                  size: 16,
                  color: Color(0xFFFF5CB3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
