import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';

void main() {
  test('all 21 launch locales have complete translation tables', () {
    expect(BloomLocales.options, hasLength(21));
    expect(
      BloomLocales.options.map((option) => option.tag).toSet(),
      hasLength(21),
    );

    for (final option in BloomLocales.options) {
      expect(
        AppLocalizations.debugMissingKeys(option.locale),
        isEmpty,
        reason: 'Missing keys for ${option.tag}',
      );
      final localizations = AppLocalizations(option.locale);
      final rendered = <String>[
        localizations.play,
        localizations.dailyRewardMessage('50'),
        localizations.level('2'),
        localizations.levelComplete('2'),
        localizations.scoreValue('120'),
        localizations.combo(localizations.comboGreat, '3'),
        localizations.levelName(1),
      ];
      expect(rendered.every((value) => value.trim().isNotEmpty), isTrue);
      expect(
        rendered.any((value) => value.contains(RegExp(r'\{.+\}'))),
        isFalse,
      );
    }
  });

  test('Chinese script tags remain distinct and unknown locales fall back', () {
    expect(
      BloomLocales.tagOf(
        BloomLocales.resolve(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
      ),
      'zh-Hant',
    );
    expect(
      BloomLocales.tagOf(
        BloomLocales.resolve(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
        ),
      ),
      'zh-Hans',
    );
    expect(BloomLocales.resolve(const Locale('xx')), const Locale('en'));
  });

  testWidgets('Arabic locale installs RTL direction and Arabic live copy', (
    tester,
  ) async {
    late TextDirection direction;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: BloomLocales.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) {
            direction = Directionality.of(context);
            return Text(context.l10n.play);
          },
        ),
      ),
    );

    expect(direction, TextDirection.rtl);
    expect(find.text('العب'), findsOneWidget);
  });
}
