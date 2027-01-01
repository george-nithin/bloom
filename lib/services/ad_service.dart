import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_consent_gate.dart';

class AdService {
  static final instance = AdService._();
  AdService._();

  static const _testDevice = String.fromEnvironment('ADMOB_TEST_DEVICE_ID');
  static const inspectorEnabled = kDebugMode && _testDevice != '';

  void inspectAds() {
    if (inspectorEnabled && gate.ready.value) {
      MobileAds.instance.openAdInspector((_) {});
    }
  }

  final privacyRequired = ValueNotifier(false);
  late final gate = AdConsentGate(
    collect: _collect,
    canRequest: () => ConsentInformation.instance.canRequestAds(),
    initialize: () async {
      if (inspectorEnabled) {
        await MobileAds.instance.updateRequestConfiguration(
          RequestConfiguration(testDeviceIds: [_testDevice]),
        );
      }
      await MobileAds.instance.initialize();
    },
  );

  Future<void> init() => gate.init();

  Future<void> _collect(bool options) async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      throw UnsupportedError('Mobile only');
    }
    final info = ConsentInformation.instance;
    try {
      if (!options) {
        final update = Completer<bool>();
        info.requestConsentInfoUpdate(
          ConsentRequestParameters(),
          () => update.complete(true),
          (_) => update.complete(false),
        );
        if (!await update.future.timeout(const Duration(seconds: 30))) {
          throw StateError('Consent update failed');
        }
      }
      bool failed = false;
      void dismissed(FormError? error) {
        failed = error != null;
      }

      if (options) {
        await ConsentForm.showPrivacyOptionsForm(dismissed);
      } else {
        await ConsentForm.loadAndShowConsentFormIfRequired(dismissed);
      }
      if (failed) throw StateError('Consent form unavailable');
    } finally {
      privacyRequired.value =
          await info.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    }
  }

  // Never include screen names, health data, keywords, or user identifiers.
  static const request = AdRequest(nonPersonalizedAds: true);

  static String get bannerAdUnitId {
    if (kIsWeb) return '';
    if (!kReleaseMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/9214589741' // Google Banner Test ID
          : 'ca-app-pub-3940256099942544/2435281174';
    }
    return 'ca-app-pub-9687138626220280/9481127820';
  }

  static String get rewardedAdUnitId {
    if (kIsWeb) return '';
    if (!kReleaseMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/5224354917' // Google Rewarded Video Test ID
          : 'ca-app-pub-3940256099942544/1712485313';
    }
    return 'ca-app-pub-9687138626220280/9700143343';
  }

  bool _rewardBusy = false;
  DateTime? _retryAfter;

  Future<void> showRewardedAd({
    required BuildContext context,
    required void Function(RewardItem reward) onUserEarnedReward,
    VoidCallback? onAdClosed,
    void Function(String msg)? onAdNotReady,
  }) async {
    const unavailable = 'Video unavailable. Please try again later.';
    if (_rewardBusy || (_retryAfter?.isAfter(DateTime.now()) ?? false)) {
      onAdNotReady?.call(unavailable);
      return;
    }
    _rewardBusy = true;
    final route = ModalRoute.of(context);
    bool active() =>
        context.mounted &&
        (route?.isCurrent ?? true) &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    RewardedAd? loaded;
    bool finished = false;
    void finish({bool failed = false}) {
      if (finished) return;
      finished = true;
      _rewardBusy = false;
      loaded?.dispose();
      if (failed) _retryAfter = DateTime.now().add(const Duration(seconds: 30));
      if (!context.mounted) return;
      if (failed && active()) {
        onAdNotReady?.call(unavailable);
      } else {
        onAdClosed?.call();
      }
    }

    try {
      await init();
      final revision = gate.revision;
      bool eligible() =>
          gate.ready.value && revision == gate.revision && active();
      if (!eligible()) {
        finish(failed: true);
        return;
      }
      final result = Completer<RewardedAd?>();
      unawaited(
        RewardedAd.load(
          adUnitId: rewardedAdUnitId,
          request: request,
          rewardedAdLoadCallback: RewardedAdLoadCallback(
            onAdLoaded: (ad) {
              if (result.isCompleted) {
                ad.dispose();
              } else {
                result.complete(ad);
              }
            },
            onAdFailedToLoad: (_) {
              if (!result.isCompleted) result.complete(null);
            },
          ),
        ).catchError((Object _) {
          if (!result.isCompleted) result.complete(null);
        }),
      );
      final ad = await result.future.timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          result.complete(null);
          return null;
        },
      );
      loaded = ad;
      if (ad == null || !eligible()) {
        finish(failed: ad == null);
        return;
      }
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (_) => finish(),
        onAdFailedToShowFullScreenContent: (_, _) => finish(failed: true),
      );
      await ad.show(
        onUserEarnedReward: (_, reward) {
          if (context.mounted) onUserEarnedReward(reward);
        },
      );
    } catch (_) {
      finish(failed: true);
    }
  }
}
