import 'package:flutter/material.dart';
import '../services/ad_service.dart';

class AdVideoButtonWidget extends StatelessWidget {
  final String title;
  final VoidCallback onRewardUnlocked;

  const AdVideoButtonWidget({
    Key? key,
    this.title = "Watch Ad to Unlock Premium Insight 🎬",
    required this.onRewardUnlocked,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C5CE7),
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: const Icon(Icons.play_circle_fill_rounded, size: 22),
        label: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        onPressed: () {
          AdService.instance.showRewardedAd(
            onUserEarnedReward: (reward) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("🎉 Premium Insight Unlocked! Thanks for supporting Bloom."),
                  backgroundColor: Colors.teal,
                ),
              );
              onRewardUnlocked();
            },
            onAdClosed: () {
              // Preload next ad
            },
            onAdNotReady: (msg) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(msg),
                  backgroundColor: const Color(0xFF6C5CE7),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
