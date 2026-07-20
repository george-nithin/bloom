import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../models/achievement.dart';
import 'package:share_plus/share_plus.dart';

class AchievementPopup extends StatelessWidget {
  final Achievement achievement;
  final bool isUnlocked;
  final int currentProgress;

  const AchievementPopup({
    Key? key,
    required this.achievement,
    required this.isUnlocked,
    required this.currentProgress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double progressPercent = (currentProgress / achievement.targetProgress).clamp(0.0, 1.0);

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2C).withValues(alpha: 0.7),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.2), width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: achievement.levelColor.withValues(alpha: 0.2),
              blurRadius: 40,
              spreadRadius: 10,
            )
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Floating glowing icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isUnlocked ? achievement.levelColor.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.3),
                boxShadow: isUnlocked ? [
                  BoxShadow(color: achievement.levelColor.withValues(alpha: 0.5), blurRadius: 40)
                ] : [],
                border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
              ),
              child: Center(
                child: Image.asset(
                  achievement.iconPath,
                  width: 80,
                  height: 80,
                  color: isUnlocked ? null : Colors.white.withValues(alpha: 0.3),
                  colorBlendMode: isUnlocked ? null : BlendMode.modulate,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              achievement.name,
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: achievement.levelColor.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${achievement.categoryName} • ${achievement.xpReward} XP',
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              achievement.description,
              style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            // Progress Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('How to Unlock', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(achievement.unlockCondition, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Progress', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                      Text('$currentProgress / ${achievement.targetProgress}', style: TextStyle(color: achievement.levelColor, fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progressPercent,
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(achievement.levelColor),
                      minHeight: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                    label: const Text('Close', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
                if (isUnlocked) ...[
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: achievement.levelColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        Share.share(
                          'I just unlocked the "${achievement.name}" achievement in Bloom! 🌸✨\n\nCelebrate every step towards a healthier you. Download Bloom today!',
                        );
                      },
                      icon: const Icon(Icons.ios_share, color: Colors.white),
                      label: const Text('Share', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
