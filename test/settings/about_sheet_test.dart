import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/app/theme/bloom_theme.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:hexa_bloom/features/settings/presentation/about_sheet.dart';
import 'package:hexa_bloom/features/settings/presentation/settings_sheet.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('only home settings open the offline portfolio', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repository = SaveGameRepository(
      await SharedPreferences.getInstance(),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [saveGameRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          locale: const Locale('tr'),
          supportedLocales: BloomLocales.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(),
        ),
      ),
    );
    final context = tester.element(find.byType(Scaffold));
    showSettingsSheet(context);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsSheet), findsOneWidget);
    expect(find.text('Hakkımızda'), findsNothing);
    Navigator.pop(context);
    await tester.pumpAndSettle();

    showSettingsSheet(context, showAbout: true);
    await tester.pumpAndSettle();
    final entry = find.text('Hakkımızda');
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.text('TaslakTech'), findsOneWidget);
    for (final product in [
      'Liquid Sort Puzzle',
      'eSIMstep',
      'Vonuq',
      'ICBC Practice Test',
      'SendFastMail',
    ]) {
      final card = find.text(product);
      expect(card, findsOneWidget);
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      expect(
        tester
            .getSemantics(card)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isFalse,
      );
    }
    final close = find.descendant(
      of: find.byType(AboutSheet),
      matching: find.byType(IconButton),
    );
    await tester.ensureVisible(close);
    await tester.pumpAndSettle();
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.byType(AboutSheet), findsNothing);
    expect(entry, findsOneWidget);
  });

  testWidgets('all locales fit and scroll on a narrow phone', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    for (final option in BloomLocales.options) {
      await tester.pumpWidget(
        MaterialApp(
          theme: BloomTheme.theme,
          locale: option.locale,
          supportedLocales: BloomLocales.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(body: AboutSheet()),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations(option.locale);
      expect(find.text(l10n.aboutUs), findsOneWidget);
      expect(find.text(l10n.aboutStudio), findsOneWidget);
      final last = find.text(l10n.sendFastMailDescription);
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      expect(last.hitTestable(), findsOneWidget, reason: option.tag);
      expect(tester.takeException(), isNull, reason: option.tag);
    }
  });
}
