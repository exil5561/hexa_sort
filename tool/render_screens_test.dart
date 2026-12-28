// Renders the real screens into artifacts/previews/screen_*.png:
//   flutter test tool/render_screens_test.dart --dart-define=LOCALE=tr
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/app/app.dart';
import 'package:hexa_bloom/app/theme/bloom_theme.dart';
import 'package:hexa_bloom/core/ads/ad_mob_privacy_service.dart';
import 'package:hexa_bloom/core/audio/audio_manager.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/gameplay/presentation/game_overlays.dart';
import 'package:hexa_bloom/features/gameplay/services/game_session_controller.dart';
import 'package:hexa_bloom/features/progression/application/progress_controller.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:hexa_bloom/features/story/story_overlay.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';
import 'package:hexa_bloom/shared/graphics/shader_library.dart';
import 'package:hexa_bloom/shared/widgets/dynamic_world_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _locale = String.fromEnvironment('LOCALE', defaultValue: 'tr');
const _width = int.fromEnvironment('WIDTH', defaultValue: 390);
const _height = int.fromEnvironment('HEIGHT', defaultValue: 844);
const _level = int.fromEnvironment('LEVEL', defaultValue: 17);

class _SilentAudio implements AudioManager {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _NoAds implements AdMobPrivacyService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<bool>.value(false);
}

void main() {
  testWidgets('screens', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = Size(_width * 2, _height * 2);
    tester.view.padding = const FakeViewPadding(top: 94, bottom: 40);
    addTearDown(tester.view.reset);
    late LevelCatalog catalog;
    late SharedPreferences preferences;
    await tester.runAsync(() async {
      for (final (family, file) in [
        ('NotoSans', 'NotoSans-Bold.ttf'),
        ('NotoSansArabic', 'NotoSansArabic-Bold.ttf'),
        ('NotoSansDevanagari', 'NotoSansDevanagari-Variable.ttf'),
      ]) {
        await (FontLoader(
          family,
        )..addFont(rootBundle.load('assets/fonts/$file'))).load();
      }
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
      SharedPreferences.setMockInitialValues({
        'hexa_bloom.settings.v1': jsonEncode({
          'version': 1,
          'localeTag': _locale,
        }),
        'hexa_bloom.progress.v1': jsonEncode({
          'version': 1,
          'currentLevel': _level,
          'currency': 460,
          'completedLevels': [for (var i = 1; i < _level; i++) i],
          'stars': {for (var i = 1; i < _level; i++) '$i': 1 + i * 7 % 3},
          'seenStories': ['wake', 'stone'],
        }),
      });
      preferences = await SharedPreferences.getInstance();
      final watch = Stopwatch()..start();
      catalog = await LevelCatalog.load(
        ensureThrough: _level + 4,
        useBundledJourney: true,
      );
      debugPrint('catalog: ${watch.elapsedMilliseconds} ms');
      await ShaderLibrary.load();
    });

    final key = GlobalKey();
    Future<void> settle(int frames) async {
      for (var i = 0; i < frames; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 40));
      }
    }

    Future<void> shoot(String name) => tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('artifacts/previews/screen_${_locale}_l${_level}_$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });

    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            saveGameRepositoryProvider.overrideWithValue(
              SaveGameRepository(preferences),
            ),
            audioManagerProvider.overrideWithValue(_SilentAudio()),
            adMobPrivacyServiceProvider.overrideWithValue(_NoAds()),
          ],
          child: HexaBloomApp(catalog: catalog),
        ),
      ),
    );
    await settle(30);
    await shoot('1_home');
    await tester.tap(find.byIcon(Icons.card_giftcard_rounded));
    await settle(12);
    await shoot('2_gift');
    await tester.tapAt(const Offset(4, 4));
    await settle(12);
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await settle(12);
    await shoot('2_settings');
    await tester.tapAt(const Offset(4, 4));
    await settle(12);
    await tester.tap(find.byKey(const ValueKey('home-shop')));
    await settle(12);
    await shoot('3_shop');
    await tester.tapAt(const Offset(4, 4));
    await settle(12);
    await tester.tap(find.byIcon(Icons.map_rounded));
    await settle(25);
    await shoot('4_map');
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await settle(16);
    await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
    await settle(60);
    await shoot('5_game');
    for (var i = 0; i < 8; i++) {
      if (find.byType(StoryOverlay).evaluate().isEmpty) break;
      await tester.tap(find.byType(StoryOverlay));
      await settle(12);
    }
    await shoot('5_play');
    await tester.tap(find.byIcon(Icons.pause_rounded), warnIfMissed: false);
    await settle(14);
    await shoot('6_pause');

    final session = GameSessionController(catalog.byNumber(_level));
    for (final (name, overlay) in [
      (
        '7_win',
        WinOverlay(
          level: _level,
          score: 1840,
          stars: 2,
          reward: const Reward(petals: 135, booster: BoosterType.hammer),
          finalLevel: false,
          reducedMotion: false,
          onNext: () {},
          onReplay: () {},
        ),
      ),
      (
        '8_fail',
        FailOverlay(
          session: session,
          petals: 460,
          reducedMotion: false,
          onContinue: () {},
          onRetry: () {},
          onHome: () {},
        ),
      ),
    ]) {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: BloomTheme.theme,
            locale: BloomLocales.fromTag(_locale),
            supportedLocales: BloomLocales.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: DynamicWorldBackground(
                world: catalog.worldForLevel(_level),
                seed: 5,
                child: overlay,
              ),
            ),
          ),
        ),
      );
      await settle(45);
      await shoot(name);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await settle(3);
  });
}
