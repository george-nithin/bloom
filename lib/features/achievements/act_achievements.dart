import 'package:flutter/material.dart';
import 'dart:ui';
import '../../state/bloom_state.dart';
import '../../data/achievement_data.dart';
import '../../models/achievement.dart';
import 'widgets/achievement_card.dart';
import 'widgets/achievement_popup.dart';
import 'package:provider/provider.dart';

class AchievementsScreen extends StatefulWidget {

  const AchievementsScreen({Key? key}) : super(key: key);

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> with SingleTickerProviderStateMixin {
  AchievementCategory? _selectedCategory; // null means 'All'

  void _showAchievementPopup(Achievement achievement, bool isUnlocked, int progress) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AchievementPopup(
        achievement: achievement,
        isUnlocked: isUnlocked,
        currentProgress: progress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    
    // Filter achievements
    final displayedAchievements = _selectedCategory == null 
        ? bloomAchievements 
        : bloomAchievements.where((a) => a.category == _selectedCategory).toList();

    final unlockedList = displayedAchievements.where((a) => state.unlockedAchievements.contains(a.id)).toList();
    final lockedList = displayedAchievements.where((a) => !state.unlockedAchievements.contains(a.id)).toList();

    final totalUnlocked = state.unlockedAchievements.length;
    final totalOverall = bloomAchievements.length;
    final double completionPercent = (totalUnlocked / totalOverall);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF0F0C1B), // Deep elegant dark background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Achievements', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Text('$totalUnlocked / $totalOverall', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        value: completionPercent,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        color: const Color(0xFFF9A8D4),
                        strokeWidth: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
      body: Stack(
        children: [
          // Background Gradient Orbs
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x66B07FD4),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x66F9A8D4),
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(color: Colors.transparent),
            ),
          ),
          // Content
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Celebrate every small step towards a healthier you ✨',
                          style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
                        ),
                        const SizedBox(height: 24),
                        // Stats Card
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, spreadRadius: 5)
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Total Points', style: TextStyle(color: Colors.white54, fontSize: 14)),
                                      const SizedBox(height: 4),
                                      Text('${state.totalXp} XP', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text('Streak', style: TextStyle(color: Colors.white54, fontSize: 14)),
                                      const SizedBox(height: 4),
                                      const Text('42 Days', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              const Text('Next Achievement', style: TextStyle(color: Colors.white54, fontSize: 12)),
                              const SizedBox(height: 8),
                              const Text('Read 3 more articles', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: 0.7,
                                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                                  color: const Color(0xFFB07FD4),
                                  minHeight: 8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Category Chips
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 50,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _buildChip(null, 'All'),
                        ...AchievementCategory.values.map((c) {
                          // Simple capitalize
                          String name = c.name;
                          name = name[0].toUpperCase() + name.substring(1);
                          return _buildChip(c, name);
                        }).toList(),
                      ],
                    ),
                  ),
                ),
                // Unlocked Section
                if (unlockedList.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(24, 32, 24, 16),
                      child: Text('Unlocked Achievements', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.85,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final ach = unlockedList[index];
                          return AchievementCard(
                            achievement: ach,
                            isUnlocked: true,
                            currentProgress: ach.targetProgress,
                            onTap: () => _showAchievementPopup(ach, true, ach.targetProgress),
                          );
                        },
                        childCount: unlockedList.length,
                      ),
                    ),
                  ),
                ],
                // Locked Section
                if (lockedList.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(24, 40, 24, 16),
                      child: Text('Still Waiting For You', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.85,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final ach = lockedList[index];
                          final progress = state.achievementProgress[ach.id] ?? 0;
                          return AchievementCard(
                            achievement: ach,
                            isUnlocked: false,
                            currentProgress: progress,
                            onTap: () => _showAchievementPopup(ach, false, progress),
                          );
                        },
                        childCount: lockedList.length,
                      ),
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(AchievementCategory? category, String label) {
    final isSelected = _selectedCategory == category;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = category),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.2)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF1E1E2C) : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
