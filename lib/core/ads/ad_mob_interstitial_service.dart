import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

abstract final class AdMobInterstitialConfig {
  static const testIosAdUnitId = 'ca-app-pub-3940256099942544/4411468910';
  static const releaseIosAdUnitId = 'ca-app-pub-4359580057098135/1320648031';

  static String adUnitId({required bool isDebug}) =>
      isDebug ? testIosAdUnitId : releaseIosAdUnitId;
}

abstract final class InterstitialAdSchedule {
  /// Shows after Levels 5, 9, 13, ... as the player advances.
  static bool shouldShowAfterLevel(int completedLevel) =>
      completedLevel >= 5 && (completedLevel - 5) % 4 == 0;
}

final adMobInterstitialServiceProvider = Provider<AdMobInterstitialService>((
  ref,
) {
  final service = AdMobInterstitialService();
  ref.onDispose(service.dispose);
  return service;
});

class AdMobInterstitialService {
  InterstitialAd? _interstitialAd;
  bool _isLoading = false;
  bool _isDisposed = false;

  bool get _isSupported => !kIsWeb && Platform.isIOS;

  void loadInterstitial() {
    if (!_isSupported || _isDisposed || _isLoading || _interstitialAd != null) {
      return;
    }

    _isLoading = true;
    final adUnitId = AdMobInterstitialConfig.adUnitId(isDebug: kDebugMode);
    debugPrint('AdMob: loading iOS interstitial.');
    InterstitialAd.load(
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
          debugPrint('AdMob: iOS interstitial loaded.');
        },
        onAdFailedToLoad: (error) {
          _isLoading = false;
          debugPrint('AdMob: iOS interstitial failed to load: $error');
        },
      ),
    );
  }

  /// Shows a ready ad without ever waiting for an ad request.
  ///
  /// [onComplete] runs immediately when no ad is ready, or after the full-screen
  /// ad is dismissed/fails to present. This keeps level navigation non-blocking.
  bool showInterstitial({VoidCallback? onComplete}) {
    if (!_isSupported || _isDisposed) {
      onComplete?.call();
      return false;
    }

    final ad = _interstitialAd;
    if (ad == null) {
      debugPrint('AdMob: interstitial not ready; continuing without an ad.');
      loadInterstitial();
      onComplete?.call();
      return false;
    }

    _interstitialAd = null;
    var didComplete = false;
    void complete() {
      if (didComplete) return;
      didComplete = true;
      onComplete?.call();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdShowedFullScreenContent: (_) {
        debugPrint('AdMob: iOS interstitial shown.');
      },
      onAdDismissedFullScreenContent: (dismissedAd) {
        debugPrint('AdMob: iOS interstitial dismissed.');
        dismissedAd.dispose();
        loadInterstitial();
        complete();
      },
      onAdFailedToShowFullScreenContent: (failedAd, error) {
        debugPrint('AdMob: iOS interstitial failed to show: $error');
        failedAd.dispose();
        loadInterstitial();
        complete();
      },
    );

    try {
      ad.show();
      return true;
    } catch (error, stackTrace) {
      debugPrint('AdMob: exception while showing interstitial: $error');
      debugPrintStack(stackTrace: stackTrace);
      ad.dispose();
      loadInterstitial();
      complete();
      return false;
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }
}
