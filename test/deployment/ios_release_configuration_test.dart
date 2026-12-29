import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'iOS release is a regular upload with no automatic review submission',
    () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final codemagic = File('codemagic.yaml').readAsStringSync();

      const version = '1.0.2+12';
      expect(
        pubspec.split('\n').map((line) => line.trim()),
        contains('version: $version'),
      );
      expect(codemagic, contains('EXPECTED_VERSION="$version"'));
      expect(codemagic, contains('BUNDLE_ID: com.taslaktech.hexabloom'));
      expect(codemagic, contains('APP_STORE_APP_ID: "6797339772"'));
      expect(codemagic, contains('app-store-connect publish --path'));
      expect(codemagic, isNot(contains('testFlightInternalTestingOnly')));
      expect(codemagic, isNot(contains('submit_to_testflight')));
      expect(codemagic, isNot(contains('submit_beta_review')));
      expect(codemagic, isNot(contains('submit_to_review')));
    },
  );

  test('iOS privacy and AdMob identifiers are configured for release', () {
    final infoPlist = File('ios/Runner/Info.plist').readAsStringSync();
    final interstitialService = File(
      'lib/core/ads/ad_mob_interstitial_service.dart',
    ).readAsStringSync();

    expect(infoPlist, contains('ca-app-pub-4359580057098135~5296386210'));
    expect(infoPlist, contains('<key>NSUserTrackingUsageDescription</key>'));
    expect(infoPlist, contains('<key>ITSAppUsesNonExemptEncryption</key>'));
    expect(
      interstitialService,
      contains('ca-app-pub-4359580057098135/1320648031'),
    );
    expect(
      interstitialService,
      contains('ca-app-pub-3940256099942544/4411468910'),
    );
  });
}
