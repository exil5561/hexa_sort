import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hexa_bloom/core/ads/ad_mob_interstitial_service.dart';
import 'package:hexa_bloom/core/ads/ad_mob_privacy_service.dart';
import 'package:hexa_bloom/core/analytics/analytics_service.dart';

class _Privacy extends AdMobPrivacyService {
  bool allowed = true;
  @override
  Future<bool> initialize() async => allowed;
}

class _Analytics implements AnalyticsService {
  final shown = <Map<String, Object>>[];
  @override
  void event(String name, [Map<String, Object> parameters = const {}]) {
    if (name == AnalyticsEvent.adShown) shown.add(parameters);
  }
}

class _Ad extends Fake implements InterstitialAd {
  @override
  FullScreenContentCallback<InterstitialAd>? fullScreenContentCallback;
  int attempts = 0;
  bool fail = false;
  @override
  Future<void> show() async {
    attempts++;
    if (fail) throw StateError('presentation failed');
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  test('each platform uses its own test and release units', () {
    for (final (platform, testId, liveId) in [
      (TargetPlatform.iOS, '4411468910', '1320648031'),
      (TargetPlatform.android, '1033173712', '5311083998'),
    ]) {
      expect(
        AdMobInterstitialConfig.adUnitId(platform, isRelease: false),
        'ca-app-pub-3940256099942544/$testId',
      );
      expect(
        AdMobInterstitialConfig.adUnitId(platform, isRelease: true),
        'ca-app-pub-4359580057098135/$liveId',
      );
    }
    expect(
      AdMobInterstitialConfig.adUnitId(TargetPlatform.windows, isRelease: true),
      isNull,
    );
  });

  test('interstitial cadence is after Levels 5, 9, 13, and so on', () {
    final adLevels = [
      for (var level = 1; level <= 20; level++)
        if (InterstitialAdSchedule.shouldShowAfterLevel(level)) level,
    ];
    expect(adLevels, [5, 9, 13, 17]);
  });

  group('level transitions', () {
    late AdMobInterstitialService service;
    late _Privacy privacy;
    late _Analytics analytics;
    late _Ad ad;
    late int loads;
    late int advances;
    void advance(int level, String mode) => service.advanceAfterLevel(
      level: level,
      mode: mode,
      onComplete: () => advances++,
    );

    setUp(() {
      privacy = _Privacy();
      analytics = _Analytics();
      ad = _Ad();
      loads = advances = 0;
      service = AdMobInterstitialService(
        privacyService: privacy,
        analytics: analytics,
        loadAd:
            ({
              required adUnitId,
              required request,
              required adLoadCallback,
            }) async {
              loads++;
              adLoadCallback.onAdLoaded(ad);
            },
      );
    });
    tearDown(() => service.dispose());

    for (final mode in ['garden', 'adventure', 'tower']) {
      testWidgets('$mode waits for dismissal only on scheduled wins', (
        tester,
      ) async {
        service.preloadForLevel(4);
        await tester.pump();
        expect(loads, 0);
        service.preloadForLevel(5);
        await tester.pump();
        expect(loads, 1);
        advance(4, mode);
        expect(advances, 1);
        expect(ad.attempts, 0);
        advance(5, mode);
        advance(5, mode);
        expect(advances, 1);
        expect(ad.attempts, 1);
        expect(analytics.shown, isEmpty);
        final callbacks = ad.fullScreenContentCallback!;
        callbacks.onAdShowedFullScreenContent!(ad);
        expect(analytics.shown, [
          {'mode': mode, 'level': 5},
        ]);
        callbacks.onAdDismissedFullScreenContent!(ad);
        callbacks.onAdDismissedFullScreenContent!(ad);
        expect(advances, 2);
        await tester.pump();
        expect(loads, 2);
      });
    }

    testWidgets('no consent or no cached ad never blocks play', (tester) async {
      privacy.allowed = false;
      advance(5, 'tower');
      expect(advances, 1);
      await tester.pump();
      expect(loads, 0);
      expect(ad.attempts, 0);
    });

    testWidgets('async show failure advances once without a shown event', (
      tester,
    ) async {
      ad.fail = true;
      service.preloadForLevel(9);
      await tester.pump();
      advance(9, 'adventure');
      await tester.pump();
      expect(ad.attempts, 1);
      expect(advances, 1);
      expect(analytics.shown, isEmpty);
    });
  });
}
