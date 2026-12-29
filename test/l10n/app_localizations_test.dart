import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/services/game_session_controller.dart';
import 'package:hexa_bloom/features/garden/garden_decor.dart';
import 'package:hexa_bloom/features/quests/daily_quests.dart';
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
        localizations.privacyPolicy,
        localizations.runHint,
        localizations.teachHammer,
        localizations.teachBrush,
        localizations.placeMixedStack,
        localizations.moonMission('18'),
        localizations.moonName,
        localizations.dailyRewardMessage('50'),
        localizations.level('2'),
        localizations.levelComplete('2'),
        localizations.scoreValue('120'),
        localizations.combo(localizations.comboGreat, '3'),
        localizations.levelName(1),
        localizations.chapter('2'),
        localizations.dayNumber('3'),
        localizations.nextStage('6'),
        localizations.unlocksAt('4'),
        for (var stage = 0; stage < 5; stage++)
          localizations.gardenStage(stage),
        for (final world in [
          'seed_garden',
          'butterfly_meadow',
          'crystal_lake',
          'bloom_forest',
        ])
          localizations.worldName(world),
        for (final kind in QuestKind.values) localizations.questName(kind.name),
        for (final decor in GardenDecor.values)
          localizations.decorName(decor.name),
        for (final type in BoosterType.values) ...[
          localizations.boosterName(type.saveKey),
          localizations.boosterHint(type.saveKey),
        ],
      ];
      expect(rendered.every((value) => value.trim().isNotEmpty), isTrue);
      // A missing text shows its key.
      expect(rendered.any((value) => value.contains('_')), isFalse);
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
