import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/ad_service.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../subscription/act_subscription_plans.dart';

/// Gates access to Insights:
/// - Premium users: unlimited ad-free access.
/// - Free users: start with 5 free insight views (2500 internal credits at
///   500 per insight). When depleted, watching a rewarded video ad grants
///   1000 credits (2 insights at 500 each). Credit amounts are never shown.
class InsightAccessGate {
  static const String _creditsKey = 'bloom_insight_reward_credits';
  static const int _costPerInsight = 500;
  static const int _defaultRewardAmount = 1000;
  static const int _initialFreeCredits = 2500; // 5 free insights

  /// Checks access before opening an insight. Calls [onAllowed] immediately
  /// for Premium users or when sufficient credits remain; otherwise presents
  /// the Watch Ad / Go Premium sheet.
  static Future<void> openInsight(
    BuildContext context, {
    required VoidCallback onAllowed,
  }) async {
    final isPremium = context.read<BloomState>().isPremium;
    if (isPremium) {
      onAllowed();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final credits = prefs.getInt(_creditsKey) ?? _initialFreeCredits;

    if (credits >= _costPerInsight) {
      await prefs.setInt(_creditsKey, credits - _costPerInsight);
      onAllowed();
      return;
    }

    if (!context.mounted) return;
    AdService.instance.loadRewardedAd();

    final rewardedAmount = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (_) => const _InsightUnlockSheet(),
    );

    if (rewardedAmount != null && rewardedAmount > 0 && context.mounted) {
      final newCredits =
          (credits + rewardedAmount - _costPerInsight).clamp(0, 1000000);
      await prefs.setInt(_creditsKey, newCredits);
      onAllowed();
    }
  }
}

class _InsightUnlockSheet extends StatefulWidget {
  const _InsightUnlockSheet();

  @override
  State<_InsightUnlockSheet> createState() => _InsightUnlockSheetState();
}

class _InsightUnlockSheetState extends State<_InsightUnlockSheet> {
  bool _isShowingAd = false;
  String? _statusMessage;

  void _onWatchAd() {
    if (_isShowingAd) return;
    setState(() {
      _isShowingAd = true;
      _statusMessage = null;
    });

    int earnedAmount = 0;

    AdService.instance.showRewardedAd(
      onUserEarnedReward: (reward) {
        final raw = reward.amount.toInt();
        earnedAmount = raw > 0 ? raw : InsightAccessGate._defaultRewardAmount;
      },
      onAdClosed: () {
        if (!mounted) return;
        if (earnedAmount > 0) {
          Navigator.of(context).pop(earnedAmount);
        } else {
          setState(() {
            _isShowingAd = false;
            _statusMessage =
                'Please watch the full video ad to continue reading.';
          });
        }
      },
      onAdNotReady: (msg) {
        if (!mounted) return;
        setState(() {
          _isShowingAd = false;
          _statusMessage = msg;
        });
      },
    );
  }

  void _onGoPremium() {
    final nav = Navigator.of(context);
    nav.pop(null);
    nav.push(
      MaterialPageRoute(builder: (_) => const SubscriptionPlansScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 12, 24, bottomPadding + 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 20),

          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF0F5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              size: 32,
              color: BloomColors.primary,
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Unlock More Insights',
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            'Watch a short video ad to continue reading for free, or upgrade to Bloom Premium for unlimited ad-free insights.',
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 13.5,
              height: 1.5,
              color: BloomColors.textMuted,
            ),
          ),

          if (_statusMessage != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFE082)),
              ),
              child: Text(
                _statusMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 12.5,
                  color: const Color(0xFF8D6E00),
                ),
              ),
            ),
          ],

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isShowingAd ? null : _onWatchAd,
              icon: _isShowingAd
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.play_circle_fill_rounded, size: 22),
              label: Text(
                _isShowingAd ? 'Loading video ad...' : 'Watch Video Ad',
                style: GoogleFonts.roboto(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: _isShowingAd ? null : _onGoPremium,
              icon: const Icon(Icons.workspace_premium_rounded, size: 20),
              label: Text(
                'Go Premium • Unlimited Ad-Free',
                style: GoogleFonts.roboto(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: BloomColors.primary,
                side: const BorderSide(color: BloomColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),

          TextButton(
            onPressed: _isShowingAd
                ? null
                : () => Navigator.of(context).pop(null),
            child: Text(
              'Not now',
              style: GoogleFonts.roboto(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: BloomColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
