import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../models/achievement.dart';

class AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final bool isUnlocked;
  final int currentProgress;
  final VoidCallback onTap;

  const AchievementCard({
    Key? key,
    required this.achievement,
    required this.isUnlocked,
    required this.currentProgress,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double progressPercent = (currentProgress / achievement.targetProgress).clamp(0.0, 1.0);
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: isUnlocked ? Colors.white.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isUnlocked 
                ? achievement.levelColor.withValues(alpha: 0.5) 
                : Colors.white.withValues(alpha: 0.1),
            width: isUnlocked && achievement.level == AchievementLevel.legendary ? 2 : 1,
          ),
          boxShadow: isUnlocked ? [
            BoxShadow(
              color: achievement.levelColor.withValues(alpha: 0.2),
              blurRadius: 16,
              spreadRadius: -4,
            )
          ] : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: isUnlocked ? 10 : 20, sigmaY: isUnlocked ? 10 : 20),
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? achievement.levelColor.withValues(alpha: 0.15)
                          : Colors.white.withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isUnlocked
                            ? achievement.levelColor.withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.1),
                        width: 1,
                      ),
                      boxShadow: isUnlocked
                          ? [
                              BoxShadow(
                                color: achievement.levelColor.withValues(alpha: 0.2),
                                blurRadius: 10,
                                spreadRadius: 2,
                              )
                            ]
                          : null,
                    ),
                    child: Image.asset(
                      achievement.iconPath,
                      width: 52,
                      height: 52,
                      color: isUnlocked ? null : Colors.white.withValues(alpha: 0.3),
                      colorBlendMode: isUnlocked ? null : BlendMode.modulate,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Name
                  Text(
                    achievement.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isUnlocked ? Colors.white : Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // XP / Progress
                  if (isUnlocked)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: achievement.levelColor.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${achievement.xpReward} XP',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    )
                  else ...[
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progressPercent,
                        backgroundColor: Colors.black.withValues(alpha: 0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(achievement.levelColor),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$currentProgress / ${achievement.targetProgress}',
                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                    )
                  ]
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
