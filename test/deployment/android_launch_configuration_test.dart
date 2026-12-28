import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android starts with the Hexa Bloom AdMob app and SDK provider', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(manifest, contains('com.google.android.gms.ads.APPLICATION_ID'));
    expect(manifest, contains('ca-app-pub-4359580057098135~5887679395'));
    expect(manifest, isNot(contains('tools:node="remove"')));
  });
}
