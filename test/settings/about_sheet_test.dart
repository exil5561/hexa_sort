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
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _NoBrowser extends UrlLauncherPlatform {
  String? requested;

  @override
  Null get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    requested = url;
    return false;
  }
}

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
    final privacy = find.text('Gizlilik Politikası');
    final original = UrlLauncherPlatform.instance;
    final browser = _NoBrowser();
    UrlLauncherPlatform.instance = browser;
    addTearDown(() => UrlLauncherPlatform.instance = original);
    await tester.ensureVisible(privacy);
    await tester.pumpAndSettle();
    await tester.tap(privacy);
    await tester.pumpAndSettle();
    expect(browser.requested, 'https://taslaktech.com/hexa_bloom/privacy/');
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      'https://taslaktech.com/hexa_bloom/privacy/',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hakkımızda'), findsNothing);
    Navigator.pop(context);
    await tester.pumpAndSettle();

    showSettingsSheet(context, showAbout: true);
    await tester.pumpAndSettle();
    final entry = find.text('Hakkımızda');
    expect(privacy, findsOneWidget);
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
