import 'dart:ui';

import 'package:flutter/material.dart';

import '../state/bloom_state.dart';
import '../features/analysis/act_mood_analytics.dart';
import 'package:provider/provider.dart';

class MoodCheckInDialog extends StatefulWidget {

  const MoodCheckInDialog({super.key});

  @override
  State<MoodCheckInDialog> createState() => _MoodCheckInDialogState();
}

class MoodItem {
  final String mood;
  final String label;
  final IconData icon;
  final List<Color> colors;

  MoodItem({
    required this.mood,
    required this.label,
    required this.icon,
    required this.colors});
}

class _MoodCheckInDialogState extends State<MoodCheckInDialog> {
  late final PageController _pageController;

  int selectedIndex = 3;

  final TextEditingController searchController = TextEditingController();

  final List<MoodItem> moods = [
    MoodItem(
      mood: "happy",
      label: "Happy",
      icon: Icons.sentiment_very_satisfied_rounded,
      colors: [const Color(0xffffd54f), const Color(0xfffff176)],
    ),
    MoodItem(
      mood: "calm",
      label: "Calm",
      icon: Icons.spa_rounded,
      colors: [const Color(0xff5ed4b3), const Color(0xffa8f1df)],
    ),
    MoodItem(
      mood: "warm",
      label: "Warm",
      icon: Icons.local_fire_department_rounded,
      colors: [const Color(0xffff785a), const Color(0xffffb27a)],
    ),
    MoodItem(
      mood: "loving",
      label: "Loving",
      icon: Icons.favorite_rounded,
      colors: [const Color(0xffff52b2), const Color(0xffff8ed6)],
    ),
    MoodItem(
      mood: "energetic",
      label: "Energetic",
      icon: Icons.bolt_rounded,
      colors: [const Color(0xff9b5cff), const Color(0xffc3a4ff)],
    ),
    MoodItem(
      mood: "focused",
      label: "Focused",
      icon: Icons.psychology_alt_rounded,
      colors: [const Color(0xff5b8cff), const Color(0xff9dbdff)],
    ),
    MoodItem(
      mood: "sad",
      label: "Sad",
      icon: Icons.cloud_rounded,
      colors: [const Color(0xff7cb5ff), const Color(0xffbddbff)],
    ),
    MoodItem(
      mood: "sleepy",
      label: "Sleepy",
      icon: Icons.bedtime_rounded,
      colors: [const Color(0xff8e8eff), const Color(0xffcbc8ff)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: .34,
      initialPage: selectedIndex,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    searchController.dispose();
    super.dispose();
  }

  void _selectMood(int index) {
    setState(() {
      selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
    // Persist the quick check-in immediately, matching the reference flow
    // where picking a mood is the primary action on this screen.
    context.read<BloomState>().logMood(
      mood: moods[index].mood,
      energy: 0,
      stress: 0,
      sleep: 0,
      notes: null,
    );
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Scaffold(
      backgroundColor: const Color(0xffFFF8F7),
      body: Stack(
        children: [
          /// Background gradient glow
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -.15),
                  radius: 1.1,
                  colors: [
                    Color(0xffffdecf),
                    Color(0xffffd0e7),
                    Color(0xfff5e9ff),
                    Colors.white,
                  ],
                ),
              ),
            ),
          ),

          /// Soft blur
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(color: Colors.white.withOpacity(.05)),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                children: [
                  const SizedBox(height: 8),

                  /// TOP BAR
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: const Color(0xFFEADFF5),
                        child: const Icon(Icons.person_rounded, size: 24, color: Color(0xFFB89FD8)),
                      ),
                      const Spacer(),
                      const Text(
                        "Tuesday, 29 Oct",
                        style: TextStyle(
                          fontFamily: "Outfit",
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        height: 44,
                        width: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.65),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  const Text(
                    "How are you\nfeeling today?",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: "Outfit",
                      fontWeight: FontWeight.w700,
                      fontSize: 34,
                      height: 1.1,
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// HORIZONTAL SCROLLING MOOD CAROUSEL
                  SizedBox(
                    height: 190,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: moods.length,
                      physics: const BouncingScrollPhysics(),
                      onPageChanged: (index) {
                        setState(() {
                          selectedIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        final selected = index == selectedIndex;
                        final item = moods[index];

                        return GestureDetector(
                          onTap: () => _selectMood(index),
                          child: AnimatedScale(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOutCubic,
                            scale: selected ? 1 : .8,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 350),
                              opacity: selected ? 1 : .4,
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(36),
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              .08,
                                            ),
                                            blurRadius: 28,
                                            offset: const Offset(0, 18),
                                          ),
                                        ]
                                      : [],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      height: selected ? 76 : 60,
                                      width: selected ? 76 : 60,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: item.colors,
                                        ),
                                      ),
                                      child: Icon(
                                        item.icon,
                                        color: Colors.white,
                                        size: selected ? 36 : 28,
                                      ),
                                    ),
                                    if (selected) ...[
                                      const SizedBox(height: 14),
                                      Text(
                                        item.label,
                                        style: const TextStyle(
                                          fontFamily: "Outfit",
                                          fontWeight: FontWeight.w600,
                                          fontSize: 20,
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

                  const SizedBox(height: 6),

                  const Text(
                    "scroll to choose another emotion",
                    style: TextStyle(
                      fontFamily: "Outfit",
                      fontSize: 13,
                      color: Colors.black38,
                    ),
                  ),

                  const SizedBox(height: 28),

                  /// SEARCH FIELD
                  Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.04),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: searchController,
                      style: const TextStyle(fontFamily: "Outfit"),
                      decoration: const InputDecoration(
                        hintText: "Find your mood",
                        hintStyle: TextStyle(
                          fontFamily: "Outfit",
                          color: Colors.black38,
                        ),
                        prefixIcon: Icon(Icons.search, color: Colors.black38),
                        border: InputBorder.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// QUICK ACTION CARDS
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
                            // Close dialog first
                            Navigator.pop(context);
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

                  const SizedBox(height: 24),
                ],
              ),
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
      final state = context.watch<BloomState>();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.black.withOpacity(.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: "Outfit",
                fontWeight: FontWeight.w600,
                fontSize: 18,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 28),
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: const Color(0xffffe1f0),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.north_east_rounded,
                  size: 18,
                  color: Color(0xffff5cb3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
