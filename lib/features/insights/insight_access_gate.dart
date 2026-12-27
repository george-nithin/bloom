import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/ad_service.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../subscription/act_subscription_plans.dart';

/// Gates access to Insights for free users:
/// - Premium users: unlimited ad-free access.
/// - Free users: 2 insights free initially, then must watch a rewarded video ad
///   (or upgrade to Premium) to unlock each subsequent batch of 3 insights.
class InsightAccessGate {
  static const String _remainingKey = 'bloom_insight_remaining_free';
  static const String _hasWatchedAdKey = 'bloom_insight_has_watched_ad';

  static const int _initialFreeInsights = 2;
  static const int _insightsPerRewardedAd = 3;

  /// Checks access before opening an insight. Calls [onAllowed] immediately
  /// for Premium users or when free/unlocked views remain; otherwise presents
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
    final remaining = prefs.getInt(_remainingKey) ?? _initialFreeInsights;

    if (remaining > 0) {
      await prefs.setInt(_remainingKey, remaining - 1);
      onAllowed();
      return;
    }

    if (!context.mounted) return;
    AdService.instance.loadRewardedAd();

    final unlocked = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (_) => const _InsightUnlockSheet(),
    );

    if (unlocked == true && context.mounted) {
      // One of the newly unlocked 3 insights is opened immediately below.
      await prefs.setBool(_hasWatchedAdKey, true);
      await prefs.setInt(_remainingKey, _insightsPerRewardedAd - 1);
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

    bool earnedReward = false;

    AdService.instance.showRewardedAd(
      onUserEarnedReward: (_) {
        earnedReward = true;
      },
      onAdClosed: () {
        if (!mounted) return;
        if (earnedReward) {
          Navigator.of(context).pop(true);
        } else {
          setState(() {
            _isShowingAd = false;
            _statusMessage =
                'Please watch the full video ad to unlock 3 insights.';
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
    nav.pop(false);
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
          // Drag handle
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
            'Unlock 3 More Insights',
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            'Watch a short video ad to unlock your next 3 insights for free, or upgrade to Bloom Premium for unlimited ad-free reading.',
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

          // Watch Rewarded Ad Button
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
                _isShowingAd
                    ? 'Loading video ad...'
                    : 'Watch Video Ad • Unlock 3',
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

          // Upgrade to Premium Button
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
                : () => Navigator.of(context).pop(false),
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
