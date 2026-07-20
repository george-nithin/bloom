import 'package:flutter/material.dart';

enum AchievementLevel { common, rare, epic, legendary, secret }

enum AchievementCategory {
  daily, periods, pregnancy, yoga, workouts, nutrition, mood,
  meditation, reading, sleep, community, challenges, premium, seasonal, secret
}

class Achievement {
  final String id;
  final String name;
  final AchievementCategory category;
  final AchievementLevel level;
  final int xpReward;
  final String description;
  final String unlockCondition;
  final int targetProgress;
  final String iconPath;

  const Achievement({
    required this.id,
    required this.name,
    required this.category,
    required this.level,
    required this.xpReward,
    required this.description,
    required this.unlockCondition,
    required this.targetProgress,
    required this.iconPath,
  });

  Color get levelColor {
    switch (level) {
      case AchievementLevel.common: return const Color(0xFF81C3D7); // Soft Blue
      case AchievementLevel.rare: return const Color(0xFFB07FD4); // Lavender
      case AchievementLevel.epic: return const Color(0xFFF9A8D4); // Pink
      case AchievementLevel.legendary: return const Color(0xFFFFD700); // Gold Glow
      case AchievementLevel.secret: return const Color(0xFFC084FC); // Base for rainbow glow
    }
  }

  String get categoryName {
    switch (category) {
      case AchievementCategory.daily: return 'Daily';
      case AchievementCategory.periods: return 'Periods';
      case AchievementCategory.pregnancy: return 'Pregnancy';
      case AchievementCategory.yoga: return 'Yoga';
      case AchievementCategory.workouts: return 'Workouts';
      case AchievementCategory.nutrition: return 'Nutrition';
      case AchievementCategory.mood: return 'Mood';
      case AchievementCategory.meditation: return 'Meditation';
      case AchievementCategory.reading: return 'Reading';
      case AchievementCategory.sleep: return 'Sleep';
      case AchievementCategory.community: return 'Community';
      case AchievementCategory.challenges: return 'Challenges';
      case AchievementCategory.premium: return 'Premium';
      case AchievementCategory.seasonal: return 'Seasonal';
      case AchievementCategory.secret: return 'Secret';
    }
  }
}
