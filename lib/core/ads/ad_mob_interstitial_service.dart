import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../analytics/analytics_service.dart';
import 'ad_mob_privacy_service.dart';

abstract final class AdMobInterstitialConfig {
  static const testIosAdUnitId = 'ca-app-pub-3940256099942544/4411468910';
  static const releaseIosAdUnitId = 'ca-app-pub-4359580057098135/1320648031';
  static const testAndroidAdUnitId = 'ca-app-pub-3940256099942544/1033173712';
  static const releaseAndroidAdUnitId =
      'ca-app-pub-4359580057098135/5311083998';

  static String? adUnitId(TargetPlatform platform, {required bool isRelease}) =>
      switch (platform) {
        TargetPlatform.iOS => isRelease ? releaseIosAdUnitId : testIosAdUnitId,
        TargetPlatform.android =>
          isRelease ? releaseAndroidAdUnitId : testAndroidAdUnitId,
        _ => null,
      };
}

abstract final class InterstitialAdSchedule {
  /// Each mode uses its own completed level number.
  static bool shouldShowAfterLevel(int completedLevel) =>
      completedLevel >= 5 && (completedLevel - 5) % 4 == 0;
}

final adMobInterstitialServiceProvider = Provider<AdMobInterstitialService>((
  ref,
) {
  final service = AdMobInterstitialService(
    privacyService: ref.read(adMobPrivacyServiceProvider),
    analytics: ref.read(analyticsProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

class AdMobInterstitialService {
  AdMobInterstitialService({
    required AdMobPrivacyService privacyService,
    required AnalyticsService analytics,
    this.loadAd = InterstitialAd.load,
  }) : _privacyService = privacyService,
       _analytics = analytics;

  final AdMobPrivacyService _privacyService;
  final AnalyticsService _analytics;
  final Future<void> Function({
    required String adUnitId,
    required AdRequest request,
    required InterstitialAdLoadCallback adLoadCallback,
  })
  loadAd;
  InterstitialAd? _interstitialAd;
  bool _isLoading = false;
  bool _isShowing = false;
  bool _isDisposed = false;

  void preloadForLevel(int level) {
    if (InterstitialAdSchedule.shouldShowAfterLevel(level)) loadInterstitial();
  }

  void loadInterstitial() => unawaited(_loadInterstitial());

  Future<void> _loadInterstitial() async {
    if (kIsWeb ||
        _isDisposed ||
        _isLoading ||
        _isShowing ||
        _interstitialAd != null) {
      return;
    }
    final adUnitId = AdMobInterstitialConfig.adUnitId(
      defaultTargetPlatform,
      isRelease: kReleaseMode,
    );
    if (adUnitId == null) return;
    _isLoading = true;
    try {
      if (!await _privacyService.initialize() || _isDisposed) {
        _isLoading = false;
        return;
      }
      await loadAd(
        adUnitId: adUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _isLoading = false;
            if (_isDisposed) {
              ad.dispose();
              return;
            }
            _interstitialAd = ad;
            debugPrint('AdMob: interstitial loaded.');
          },
          onAdFailedToLoad: (error) {
            _isLoading = false;
            debugPrint('AdMob: interstitial failed to load: $error');
          },
        ),
      );
    } catch (error) {
      _isLoading = false;
      debugPrint('AdMob: exception loading interstitial: $error');
    }
  }

  /// Called only on Next after a win. Never wait for an ad to load.
  void advanceAfterLevel({
    required int level,
    required String mode,
    required VoidCallback onComplete,
  }) {
    if (_isShowing) return;
    if (_isDisposed || !InterstitialAdSchedule.shouldShowAfterLevel(level)) {
      onComplete();
      return;
    }
    final ad = _interstitialAd;
    if (ad == null) {
      loadInterstitial();
      onComplete();
      return;
    }

    _isShowing = true;
    _interstitialAd = null;
    var didComplete = false;
    void complete() {
      if (didComplete) return;
      didComplete = true;
      _isShowing = false;
      ad.dispose();
      loadInterstitial();
      onComplete();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdShowedFullScreenContent: (_) {
        _analytics.event(AnalyticsEvent.adShown, {
          'mode': mode,
          'level': level,
        });
      },
      onAdDismissedFullScreenContent: (_) => complete(),
      onAdFailedToShowFullScreenContent: (_, error) {
        debugPrint('AdMob: interstitial failed to show: $error');
        complete();
      },
    );

    unawaited(_show(ad, complete));
  }

  Future<void> _show(InterstitialAd ad, VoidCallback complete) async {
    try {
      await ad.show();
    } catch (error) {
      debugPrint('AdMob: exception showing interstitial: $error');
      complete();
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }
}
