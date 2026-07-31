import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static final AdService instance = AdService._internal();
  AdService._internal();

  bool _isInitialized = false;
  RewardedAd? _rewardedAd;
  bool _isRewardedAdLoading = false;

  /// Initialize Google Mobile Ads SDK
  Future<void> init() async {
    if (_isInitialized) return;
    try {
      await MobileAds.instance.initialize();
      // Configure test device mode for connected device (Device Hash: 3151368C5517C1461A0329679FE4C79E)
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          testDeviceIds: <String>['3151368C5517C1461A0329679FE4C79E'],
        ),
      );
      _isInitialized = true;
      if (kDebugMode) {
        print("✅ Google Mobile Ads SDK Initialized Successfully!");
      }
      // Pre-load a rewarded video ad
      loadRewardedAd();
    } catch (e) {
      if (kDebugMode) {
        print("❌ Error initializing Mobile Ads: $e");
      }
    }
  }

  DateTime? _lastRewardedAdFailTime;
  int _rewardedAdRetryAttempts = 0;

  // ── Ad Unit IDs (Production & Test Google AdMob Unit IDs) ──

  static String get bannerAdUnitId {
    if (kIsWeb) return '';
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/6300978111' // Google Banner Test ID
          : 'ca-app-pub-3940256099942544/2934735716';
    }
    if (Platform.isAndroid) {
      return 'ca-app-pub-2513150872120788/5591480826';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-2513150872120788/7404090096';
    }
    return 'ca-app-pub-2513150872120788/5591480826';
  }

  static String get rewardedAdUnitId {
    if (kIsWeb) return '';
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/5224354917' // Google Rewarded Video Test ID
          : 'ca-app-pub-3940256099942544/1712485313';
    }
    if (Platform.isAndroid) {
      return 'ca-app-pub-2513150872120788/4338943057';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-2513150872120788/1999720171';
    }
    return 'ca-app-pub-2513150872120788/4338943057';
  }

  static String get interstitialAdUnitId {
    if (kIsWeb) return '';
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/1033173712' // Google Interstitial Test ID
          : 'ca-app-pub-3940256099942544/4411468910';
    }
    if (Platform.isAndroid) {
      return 'ca-app-pub-2513150872120788/1033173712';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/4411468910';
    }
    return 'ca-app-pub-3940256099942544/1033173712';
  }

  // ── Rewarded Video Ad Handling ──

  void loadRewardedAd() {
    if (kIsWeb || _isRewardedAdLoading || _rewardedAd != null) return;

    // Exponential Backoff / Cooldown Check to prevent spamming Google AdMob
    if (_lastRewardedAdFailTime != null) {
      final cooldownDuration = Duration(seconds: (10 * (1 << _rewardedAdRetryAttempts)).clamp(10, 120));
      final timeSinceFail = DateTime.now().difference(_lastRewardedAdFailTime!);
      if (timeSinceFail < cooldownDuration) {
        if (kDebugMode) {
          print("⏳ Waiting ${(cooldownDuration.inSeconds - timeSinceFail.inSeconds)}s before retrying Rewarded Ad request...");
        }
        return;
      }
    }

    _isRewardedAdLoading = true;

    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedAdLoading = false;
          _rewardedAdRetryAttempts = 0;
          _lastRewardedAdFailTime = null;
          if (kDebugMode) print("🎬 Rewarded Video Ad Loaded Successfully!");
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
          _isRewardedAdLoading = false;
          _lastRewardedAdFailTime = DateTime.now();
          _rewardedAdRetryAttempts++;
          if (kDebugMode) print("❌ Rewarded Video Ad Failed to load: ${error.message} (Attempt $_rewardedAdRetryAttempts)");
        },
      ),
    );
  }

  /// Show Rewarded Video Ad to the user
  void showRewardedAd({
    required Function(RewardItem reward) onUserEarnedReward,
    VoidCallback? onAdClosed,
    Function(String msg)? onAdNotReady,
  }) {
    if (_rewardedAd == null) {
      if (kDebugMode) print("⚠️ Rewarded Ad not ready yet, triggering load with backoff...");
      loadRewardedAd();
      if (onAdNotReady != null) {
        onAdNotReady("Ad is loading, please try again in a few seconds...");
      }
      return;
    }

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        if (onAdClosed != null) onAdClosed();
        loadRewardedAd(); // Preload next ad
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewardedAd = null;
        if (onAdClosed != null) onAdClosed();
        loadRewardedAd();
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        if (kDebugMode) print("🎉 User watched video ad and earned reward: ${reward.amount} ${reward.type}");
        onUserEarnedReward(reward);
      },
    );
  }
}
