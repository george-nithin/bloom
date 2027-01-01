import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../services/ad_service.dart';

class AdBannerWidget extends StatefulWidget {
  final EdgeInsetsGeometry margin;

  const AdBannerWidget({
    super.key,
    this.margin = const EdgeInsets.symmetric(vertical: 12),
  });

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget>
    with WidgetsBindingObserver {
  final _key = UniqueKey();
  final _gate = AdService.instance.gate;
  BannerAd? _banner;
  bool _visible = false;
  bool _current = false;
  bool _loaded = false;
  bool _attempted = false;
  int _width = 0;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _gate.ready.addListener(_consentChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _current = ModalRoute.isCurrentOf(context) ?? true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoad());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _maybeLoad();
  }

  void _clear() {
    _generation++;
    _banner?.dispose();
    _banner = null;
    _loaded = _attempted = false;
  }

  void _consentChanged() {
    setState(() {
      if (!_gate.ready.value) {
        VisibilityDetectorController.instance.forget(_key);
        _visible = false;
        _clear();
      }
    });
  }

  bool get _eligible =>
      mounted &&
      _visible &&
      _current &&
      _width > 0 &&
      _gate.ready.value &&
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  Future<void> _maybeLoad() async {
    if (!_eligible || _attempted) return;
    _attempted = true;
    final generation = _generation;
    try {
      final size =
          await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
            _width,
          );
      if (!mounted || generation != _generation) return;
      if (!_eligible) {
        _attempted = false;
        return;
      }
      if (size == null) return;
      final banner = BannerAd(
        adUnitId: AdService.bannerAdUnitId,
        size: size,
        request: AdService.request,
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (mounted && ad == _banner && !_loaded) {
              setState(() => _loaded = true);
            }
          },
          onAdFailedToLoad: (ad, _) {
            if (mounted && ad == _banner && !_loaded) {
              ad.dispose();
              _banner = null;
            }
          },
        ),
      );
      _banner = banner;
      // AdMob owns refresh. Scrolling back to this placement never reloads it.
      await banner.load();
    } catch (_) {
      if (mounted && generation == _generation) {
        _banner?.dispose();
        _banner = null;
        if (_loaded) setState(() => _loaded = false);
      }
    }
  }

  @override
  void dispose() {
    VisibilityDetectorController.instance.forget(_key);
    _gate.ready.removeListener(_consentChanged);
    WidgetsBinding.instance.removeObserver(this);
    _clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_gate.ready.value) return const SizedBox.shrink();
    return Padding(
      padding: widget.margin,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.floor();
          if (width != _width) {
            _clear();
            _width = width;
            WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoad());
          }
          final ad = _banner;
          return VisibilityDetector(
            key: _key,
            onVisibilityChanged: (info) {
              _visible = info.visibleFraction > 0;
              _maybeLoad();
            },
            child: Center(
              child: _loaded && ad != null
                  ? SizedBox(
                      width: ad.size.width.toDouble(),
                      height: ad.size.height.toDouble(),
                      child: AdWidget(ad: ad),
                    )
                  : const SizedBox(height: 1, width: double.infinity),
            ),
          );
        },
      ),
    );
  }
}
