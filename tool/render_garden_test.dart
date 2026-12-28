// Renders the garden and the daily quests into
// artifacts/previews/screen_*_garden_*.png:
//   flutter test tool/render_garden_test.dart --dart-define=LOCALE=tr
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/app/app.dart';
import 'package:hexa_bloom/core/ads/ad_mob_privacy_service.dart';
import 'package:hexa_bloom/core/audio/audio_manager.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/garden/garden_decor.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:hexa_bloom/shared/graphics/shader_library.dart';
import 'package:hexa_bloom/shared/widgets/bloom_ui.dart';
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
          'ownedDecor': [for (final decor in GardenDecor.values) decor.name]
            ..remove('gate'),
          'placedDecor': {
            for (final decor in GardenDecor.values)
              if (decor != GardenDecor.birdViolet)
                decor.name: decor.home.toJson(),
          },
          'quests': {
            'day': DateTime.now().toIso8601String().substring(0, 10),
            'counts': {'gardenLevels': 2, 'gardenStars': 5, 'towers': 1},
          },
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
    await shoot('garden_1_home');
    await tester.tap(find.byIcon(Icons.checklist_rounded));
    await settle(12);
    await shoot('garden_2_quests');
    await tester.tapAt(const Offset(4, 4));
    await settle(12);
    await tester.tap(find.byType(PetalPill));
    await settle(12);
    await shoot('garden_3_shop');
    await tester.ensureVisible(find.byIcon(Icons.yard_rounded).last);
    await settle(3);
    await tester.tap(find.byIcon(Icons.yard_rounded).last);
    await settle(30);
    await shoot('garden_4_decorate');
    await tester.pumpWidget(const SizedBox.shrink());
    await settle(3);
  });
}
