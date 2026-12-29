import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static final AdService instance = AdService._internal();
  AdService._internal();

  bool _isInitialized = false;
  Future<void>? _initFuture;
  RewardedAd? _rewardedAd;
  bool _isRewardedAdLoading = false;
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoading = false;

  /// Initialize Google Mobile Ads SDK (idempotent; safe to await anywhere).
  Future<void> init() {
    if (_isInitialized) return Future.value();
    return _initFuture ??= _performInit();
  }

  Future<void> _performInit() async {
    try {
      if (!kIsWeb) {
        final params = ConsentRequestParameters();
        ConsentInformation.instance.requestConsentInfoUpdate(
          params,
          () {
            ConsentForm.loadAndShowConsentFormIfRequired((_) {});
          },
          (error) {
            debugPrint('UMP consent update notice: ${error.message}');
          },
        );
      }
      await MobileAds.instance.initialize();
      if (kDebugMode) {
        await MobileAds.instance.updateRequestConfiguration(
          RequestConfiguration(
            testDeviceIds: <String>['3151368C5517C1461A0329679FE4C79E'],
          ),
        );
        debugPrint("Google Mobile Ads SDK Initialized Successfully!");
      }
      _isInitialized = true;
      // Pre-load rewarded and interstitial ads once SDK is ready
      await Future.wait([loadRewardedAd(), loadInterstitialAd()]);
    } catch (e) {
      _initFuture = null;
      debugPrint("Error initializing Mobile Ads: $e");
    }
  }

  DateTime? _lastRewardedAdFailTime;
  int _rewardedAdRetryAttempts = 0;
  DateTime? _lastInterstitialAdFailTime;
  int _interstitialAdRetryAttempts = 0;

  // ── Ad Unit IDs (Production & Test Google AdMob Unit IDs) ──

  static String get bannerAdUnitId {
    if (kIsWeb) return '';
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/6300978111' // Google Banner Test ID
          : 'ca-app-pub-3940256099942544/2934735716';
    }
    if (Platform.isAndroid) {
      return 'ca-app-pub-9687138626220280/9481127820';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-9687138626220280/9481127820';
    }
    return 'ca-app-pub-9687138626220280/9481127820';
  }

  static String get rewardedAdUnitId {
    if (kIsWeb) return '';
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/5224354917' // Google Rewarded Video Test ID
          : 'ca-app-pub-3940256099942544/1712485313';
    }
    if (Platform.isAndroid) {
      return 'ca-app-pub-9687138626220280/9700143343';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-9687138626220280/9700143343';
    }
    return 'ca-app-pub-9687138626220280/9700143343';
  }

  static String get interstitialAdUnitId {
    if (kIsWeb) return '';
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/1033173712' // Google Interstitial Test ID
          : 'ca-app-pub-3940256099942544/4411468910';
    }
    if (Platform.isAndroid) {
      return 'ca-app-pub-9687138626220280/9864271204';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-9687138626220280/9864271204';
    }
    return 'ca-app-pub-9687138626220280/9864271204';
  }

  // ── Rewarded Video Ad Handling ──

  Future<void> loadRewardedAd() async {
    if (kIsWeb || _isRewardedAdLoading || _rewardedAd != null) return;
    if (!_isInitialized) {
      await init();
      if (!_isInitialized || _rewardedAd != null) return;
    }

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
          debugPrint(
            "❌ Rewarded Video Ad Failed to load (code ${error.code}): ${error.message} (Attempt $_rewardedAdRetryAttempts)",
          );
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

  // ── Interstitial Ad Handling ──

  Future<void> loadInterstitialAd() async {
    if (kIsWeb || _isInterstitialAdLoading || _interstitialAd != null) return;
    if (!_isInitialized) {
      await init();
      if (!_isInitialized || _interstitialAd != null) return;
    }

    if (_lastInterstitialAdFailTime != null) {
      final cooldownDuration = Duration(
        seconds: (10 * (1 << _interstitialAdRetryAttempts)).clamp(10, 120),
      );
      final timeSinceFail = DateTime.now().difference(
        _lastInterstitialAdFailTime!,
      );
      if (timeSinceFail < cooldownDuration) return;
    }

    _isInterstitialAdLoading = true;

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoading = false;
          _interstitialAdRetryAttempts = 0;
          _lastInterstitialAdFailTime = null;
          if (kDebugMode) print("🎬 Interstitial Ad Loaded Successfully!");
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
          _isInterstitialAdLoading = false;
          _lastInterstitialAdFailTime = DateTime.now();
          _interstitialAdRetryAttempts++;
          debugPrint(
            "❌ Interstitial Ad Failed to load (code ${error.code}): ${error.message} (Attempt $_interstitialAdRetryAttempts)",
          );
        },
      ),
    );
  }

  /// Show an Interstitial Ad if loaded; otherwise triggers a preload and calls [onAdClosed].
  void showInterstitialAd({VoidCallback? onAdClosed}) {
    if (_interstitialAd == null) {
      loadInterstitialAd();
      onAdClosed?.call();
      return;
    }

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        onAdClosed?.call();
        loadInterstitialAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _interstitialAd = null;
        onAdClosed?.call();
        loadInterstitialAd();
      },
    );

    _interstitialAd!.show();
  }
}
