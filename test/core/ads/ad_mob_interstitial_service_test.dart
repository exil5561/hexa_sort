import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/core/ads/ad_mob_interstitial_service.dart';

void main() {
  group('AdMobInterstitialConfig', () {
    test('uses the official Google test ID in debug mode', () {
      expect(
        AdMobInterstitialConfig.adUnitId(isDebug: true),
        'ca-app-pub-3940256099942544/4411468910',
      );
    });

    test('uses the real Hexa Bloom ID outside debug mode', () {
      expect(
        AdMobInterstitialConfig.adUnitId(isDebug: false),
        'ca-app-pub-4359580057098135/1320648031',
      );
    });
  });

  test('interstitial cadence is after Levels 5, 9, 13, and so on', () {
    final adLevels = [
      for (var level = 1; level <= 20; level++)
        if (InterstitialAdSchedule.shouldShowAfterLevel(level)) level,
    ];

    expect(adLevels, [5, 9, 13, 17]);
  });
}
