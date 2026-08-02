import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';

void main() {
  test('supported locales include English and Turkish', () {
    expect(BloomLocales.supportedLocales, contains(const Locale('en')));
    expect(BloomLocales.supportedLocales, contains(const Locale('tr')));
  });
}
