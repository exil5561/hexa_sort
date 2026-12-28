import 'package:flutter/foundation.dart';
// flutter test --no-pub tool/store_test.dart --dart-define=DEVICE=iphone --dart-define=LANGUAGE=en
import 'package:hexa_bloom/features/gameplay/game/components/tray_piece_component.dart';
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
import 'package:hexa_bloom/features/gameplay/game/hexa_bloom_game.dart';
import 'package:hexa_bloom/features/gameplay/presentation/game_screen.dart';
import 'package:hexa_bloom/features/gameplay/services/balance_simulator.dart';
import 'package:hexa_bloom/features/level_map/presentation/level_map_screen.dart';
import 'package:hexa_bloom/features/garden/garden_screen.dart';
import 'package:hexa_bloom/features/color_tower/color_tower_screen.dart';
import 'package:hexa_bloom/features/adventure/adventure_screen.dart';
import 'package:hexa_bloom/shared/graphics3d/material_atlas.dart';
import 'package:flame/game.dart' show GameWidget;
import 'package:shared_preferences/shared_preferences.dart';

const _level = 60;
const _device = String.fromEnvironment('DEVICE', defaultValue: 'iphone');
const _locale = String.fromEnvironment('LANGUAGE', defaultValue: 'en');
const _ratio = _device == 'ipad' ? 2.0 : 3.0;
const _size = _device == 'ipad'
    ? Size(1032, 1376)
    : _device == 'play'
    ? Size(360, 640)
    : Size(440, 956);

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
    expect(_locale, 'en');
    tester.view.devicePixelRatio = _ratio;
    tester.view.physicalSize = _size * _ratio;
    tester.view.padding = const FakeViewPadding(
      top: _device == 'ipad'
          ? 48
          : _device == 'play'
          ? 81
          : 186,
      bottom: _device == 'ipad'
          ? 40
          : _device == 'play'
          ? 60
          : 102,
    );
    tester.view.viewPadding = tester.view.padding;
    debugDefaultTargetPlatformOverride = _device == 'play'
        ? TargetPlatform.android
        : TargetPlatform.iOS;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
    });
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
      // Store capture runs under flutter test with isolated progress.
      // ignore: invalid_use_of_visible_for_testing_member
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
          'seenStories': [
            'intro',
            'wake',
            'stone',
            'gloom',
            'boss',
            'lake',
            'meadow',
            'forest',
          ],
          'towerWins': 4,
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
      await MaterialAtlas.shared();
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
      final image = await boundary.toImage(pixelRatio: _ratio);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('build/store/$_device/$_locale/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
      image.dispose();
      debugPrint("captured $name");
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
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    Future<void> back() async {
      nav.pop();
      await settle(15);
    }

    if (!const bool.fromEnvironment('BOARDS')) {
      await shoot('home');
      nav.pushNamed(GardenScreen.routeName);
      await settle(40);
      await shoot('garden');
      await back();
      nav.pushNamed(LevelMapScreen.routeName);
      await settle(42);
      await shoot('map');
      await back();
      nav.pushNamed(ColorTowerScreen.routeName);
      await settle(28);
      if (find.byType(FilledButton).evaluate().isNotEmpty) {
        await tester.tap(find.byType(FilledButton).first);
      }
      await settle(34);
      await shoot('tower');
      await settle(47);
      await shoot('throw');
      await back();
      nav.push(
        MaterialPageRoute<void>(builder: (_) => const AdventurePlayScreen(1)),
      );
      await settle(30);
      await tester.tapAt(_size.center(Offset.zero));
      await settle(22);
      final jump = await tester.startGesture(_size.center(Offset.zero));
      await settle(8);
      await shoot('jump');
      await jump.up();
      await back();
    }
    for (final n in [17, 25, 66]) {
      nav.pushNamed(GameScreen.routeName, arguments: n);
      await settle(43);
      await shoot('level-$n');
      final game =
          tester
                  .widget<GameWidget>(
                    find.byWidgetPredicate((w) => w is GameWidget),
                  )
                  .game
              as HexaBloomGame;
      for (int i = 1; i <= (n == 17 ? 24 : 20); i++) {
        if (!game.canDrag) break;
        final move = const BalanceSimulator().chooseMove(
          game.session,
          BalancePlayStyle.casual,
          decisionSeed: game.session.generationSeed + i * 7919,
          playerSkill: 0,
        );
        if (move == null) break;
        final piece = game.children.whereType<TrayPieceComponent>().firstWhere(
          (p) => p.piece.id == move.pieceId,
        );
        game.beginDrag(piece);
        game.updateDrag(piece, game.board.centerOf(move.coordinate));
        bool done = false;
        game.dropPiece(piece).then((_) {
          done = true;
        });
        for (int f = 0; !done && f < 240; f++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        if (!game.canDrag) break;
        for (int f = 0; f < 8; f++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        if (n == 17 ? i == 24 : [8, 14, 20].contains(i)) {
          await shoot('board-$n-$i');
        }
      }
      await back();
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await settle(5);
    debugDefaultTargetPlatformOverride = null;
  });
}
