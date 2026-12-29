import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/app/app.dart';
import 'package:hexa_bloom/core/ads/ad_mob_privacy_service.dart';
import 'package:hexa_bloom/core/analytics/analytics_service.dart';
import 'package:hexa_bloom/core/audio/audio_manager.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/adventure/adventure_screen.dart';
import 'package:hexa_bloom/features/color_tower/color_tower_screen.dart';
import 'package:hexa_bloom/features/color_tower/color_tower_view.dart';
import 'package:hexa_bloom/features/garden/garden_screen.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/gameplay/game/hexa_bloom_game.dart';
import 'package:hexa_bloom/features/gameplay/presentation/game_hud.dart';
import 'package:hexa_bloom/features/gameplay/presentation/game_overlays.dart';
import 'package:hexa_bloom/features/gameplay/presentation/game_screen.dart';
import 'package:hexa_bloom/features/gameplay/services/game_session_controller.dart';
import 'package:hexa_bloom/features/level_map/presentation/level_map_screen.dart';
import 'package:hexa_bloom/features/progression/application/progress_controller.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:hexa_bloom/features/shop/shop_sheet.dart';
import 'package:hexa_bloom/features/story/story_overlay.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';
import 'package:hexa_bloom/shared/graphics3d/material_atlas.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAudio implements AudioManager {
  bool paused = false;
  final effects = <String>[];

  @override
  Future<void> sfx(String name, {double volume = .7}) async =>
      effects.add(name);

  @override
  Future<void> pauseAll() async => paused = true;

  @override
  Future<void> resumeAll() async => paused = false;

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _RecordingAnalytics implements AnalyticsService {
  final events = <(String, Map<String, Object>)>[];

  List<Object?> results(String name) => [
    for (final (event, parameters) in events)
      if (event == name) parameters['result'],
  ];

  @override
  void event(String name, [Map<String, Object> parameters = const {}]) =>
      events.add((name, parameters));
}

class _NoAds implements AdMobPrivacyService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<bool>.value(false);
}

void main() {
  for (final level in [1, 2, 3, 17]) {
    testWidgets('booster taps and guidance on level $level', (tester) async {
      tester.view.devicePixelRatio = level == 3 ? 3 : 1;
      tester.view.physicalSize = switch (level) {
        1 => const Size(320, 568),
        3 => const Size(1080, 2412),
        _ => const Size(390, 844),
      };
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      late SaveGameRepository repository;
      late LevelCatalog catalog;
      await tester.runAsync(() async {
        repository = SaveGameRepository(await SharedPreferences.getInstance());
        await repository.saveProgress(
          PlayerProgress(
            currentLevel: level,
            seenStories: {'wake', 'stone', 'gloom'},
          ).toJson(),
        );
        catalog = await LevelCatalog.load(
          ensureThrough: 17,
          useBundledJourney: true,
        );
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            saveGameRepositoryProvider.overrideWithValue(repository),
            audioManagerProvider.overrideWithValue(_RecordingAudio()),
            analyticsProvider.overrideWithValue(_RecordingAnalytics()),
            adMobPrivacyServiceProvider.overrideWithValue(_NoAds()),
          ],
          child: MaterialApp(
            supportedLocales: BloomLocales.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            locale: const Locale('tr'),
            home: GameScreen(level: catalog.byNumber(level), catalog: catalog),
          ),
        ),
      );
      Future<void> advance() async {
        for (var i = 0; i < 14; i++) {
          await tester.pump(const Duration(milliseconds: 32));
        }
      }

      await advance();
      final game = tester
          .widget<GameWidget<HexaBloomGame>>(
            find.byType(GameWidget<HexaBloomGame>),
          )
          .game!;
      final l10n = tester.element(find.byType(GameScreen)).l10n;
      final board = game.session.board;
      final hammer = find.byIcon(Icons.gavel_rounded);
      final brush = find.byIcon(Icons.brush_rounded);
      final hand = find.byType(TapHand);
      Offset fingertip() => tester.getTopLeft(hand) + const Offset(18, 8);
      if (level == 2) {
        expect(find.text(l10n.placeMixedStack), findsOneWidget);
        await tester.tap(brush);
        await advance();
        expect(game.canDrag, isTrue);
        final move = game.suggestedMove()!;
        await tester.timedDragFrom(
          move.$1,
          move.$2 - move.$1,
          const Duration(milliseconds: 300),
        );
        await advance();
        final target = board.stacks.keys.single;
        final stack = board.stackAt(target)!;
        expect(stack.distinctColorCount, greaterThan(1));
        expect(find.text(l10n.teachBrush), findsOneWidget);
        expect(tester.getRect(brush).contains(fingertip()), isTrue);
        await tester.tapAt(fingertip());
        await advance();
        expect(game.targeting.value, BoosterType.brush);
        expect(fingertip(), game.board.targetPoint(target));
        await tester.tapAt(
          game.board.centerOf(board.stoneHealth.keys.first).toOffset(),
        );
        await advance();
        expect(game.session.boostersUsed, 0);
        await tester.tapAt(fingertip());
        await advance();
        expect(
          board.stackAt(target)?.colorsBottomToTop,
          List.filled(stack.height, stack.topColor),
        );
        expect(
          repository.loadProgress()['boosters'],
          containsPair('colorBrush', 1),
        );
      } else {
        if (level == 1) {
          expect(find.text(l10n.teachHammer), findsOneWidget);
          expect(tester.getRect(hammer).contains(fingertip()), isTrue);
          await tester.tapAt(fingertip());
        } else {
          expect(hand, findsNothing);
          await tester.tap(hammer);
        }
        await advance();
        expect(game.targeting.value, BoosterType.hammer);
        final target = board.stoneHealth.keys.first;
        final center = game.board.centerOf(target).toOffset();
        if (level == 1) expect(fingertip(), center);
        if (level == 3) {
          final other = board.stoneHealth.keys.last;
          final cancelled = await tester.startGesture(center);
          await cancelled.cancel();
          final slide = await tester.startGesture(center);
          await slide.moveTo(game.board.targetPoint(other));
          await slide.up();
          await advance();
          expect(game.session.boostersUsed, 0);
          expect(game.targeting.value, BoosterType.hammer);
          expect(board.stoneHealth, hasLength(2));

          // The finger can move while remaining on the highlighted rock.
          final finger = await tester.startGesture(
            center - const Offset(10, 0),
          );
          await tester.pump(const Duration(milliseconds: 50));
          await finger.moveTo(center + const Offset(10, 0));
          await finger.up();
          expect(board.stoneHealth.keys, [other]);
        } else {
          await tester.tapAt(
            level == 1
                ? fingertip()
                : center + Offset(.83 * game.board.cellRadius, 0),
          );
        }
        await advance();
        expect(board.isValidPlacement(target), isTrue);
        expect(
          repository.loadProgress()['boosters'],
          containsPair('hammer', 2),
        );
      }
      await advance();
      expect(game.session.boostersUsed, 1);
      expect(game.targeting.value, isNull);
      expect(hand, findsNothing);
      if (level == 3) {
        final remaining = board.stones.single;
        final point = game.board.targetPoint(remaining);
        await tester.tapAt(point);
        await advance();
        expect(board.stones.single, remaining);
        expect(game.session.boostersUsed, 1);

        await tester.tap(hammer);
        await advance();
        await tester.tapAt(point);
        await advance();
        expect(board.stones, isEmpty);
        expect(board.isValidPlacement(remaining), isTrue);
        expect(game.session.boostersUsed, 2);
        expect(game.targeting.value, isNull);
        expect(
          repository.loadProgress()['boosters'],
          containsPair('hammer', 1),
        );
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  for (final width in const [320.0, 390.0]) {
    testWidgets('one tap on the home screen starts each game at $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, width == 320 ? 568 : 844);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final analytics = _RecordingAnalytics();
      final audio = _RecordingAudio();
      late SaveGameRepository repository;
      late LevelCatalog catalog;
      await tester.runAsync(() async {
        await MaterialAtlas.shared();
        repository = SaveGameRepository(await SharedPreferences.getInstance());
        catalog = await LevelCatalog.load(
          repository: repository,
          ensureThrough: 5,
          useBundledJourney: true,
        );
      });
      Future<void> settle([int frames = 10]) async {
        for (var i = 0; i < frames; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 1)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            saveGameRepositoryProvider.overrideWithValue(repository),
            audioManagerProvider.overrideWithValue(audio),
            analyticsProvider.overrideWithValue(analytics),
            adMobPrivacyServiceProvider.overrideWithValue(_NoAds()),
          ],
          child: HexaBloomApp(catalog: catalog),
        ),
      );
      await settle();
      final games = find.byIcon(Icons.play_arrow_rounded);
      expect(games, findsNWidgets(3));
      for (final asset in ['garden', 'pip', 'tower', 'shop']) {
        final shortcut = find.byKey(ValueKey('home-$asset'));
        expect(shortcut.hitTestable(), findsOneWidget);
        expect(tester.getSize(shortcut).shortestSide, greaterThanOrEqualTo(48));
      }
      for (final (index, screen) in const [
        (0, GameScreen),
        (1, AdventurePlayScreen),
        (2, ColorTowerScreen),
      ]) {
        await tester.tap(games.at(index));
        await settle(15);
        expect(find.byType(screen), findsOneWidget);
        final context = tester.element(find.byType(screen));
        if (screen == ColorTowerScreen) {
          final labels = context.l10n;
          final tower = tester
              .widget<ColorTowerView>(find.byType(ColorTowerView))
              .tower;
          expect(find.text(labels.towerHow), findsOneWidget);
          expect(find.text('45'), findsOneWidget);
          await tester.tapAt(Offset(width / 2, width == 320 ? 255 : 365));
          await tester.pump(const Duration(milliseconds: 50));
          expect(tower.height, tower.rows - 1);
          expect(find.text(labels.towerTurn), findsOneWidget);
          await tester.dragFrom(
            Offset(width * .75, 400),
            const Offset(-100, 0),
          );
          await tester.pump();
          expect(find.text(labels.towerTurn), findsNothing);
          if (width == 390) {
            audio.effects.clear();
            // 41 seconds of play, including two half-second beats.
            for (var i = 0; i < 820; i++) {
              await tester.pump(const Duration(milliseconds: 50));
            }
            expect(find.text(labels.towerHurry), findsOneWidget);
            expect(find.text('4'), findsOneWidget);
            expect(audio.effects, [...List.filled(6, 'tap'), 'hover', 'tap']);
          }
        }
        Navigator.of(context).popUntil((route) => route.isFirst);
        await settle(8);
        expect(games, findsNWidgets(3));
      }
      // Leaving in the middle is reported, once for each game.
      expect(analytics.results(AnalyticsEvent.levelEnd), ['quit']);
      expect(analytics.results(AnalyticsEvent.adventureEnd), ['quit']);
      expect(analytics.results(AnalyticsEvent.towerStart), hasLength(1));

      await tester.tap(find.byKey(const ValueKey('home-shop')));
      await settle(6);
      expect(find.byType(ShopSheet), findsOneWidget);
      Navigator.pop(tester.element(find.byType(ShopSheet)));
      await settle(6);
      final mapIcon = find.byIcon(Icons.map_rounded);
      final labels = tester.element(mapIcon).l10n;
      for (final target in [
        mapIcon,
        find.text(labels.map).last,
        find.text(labels.locked).last,
      ]) {
        await tester.tap(target);
        await settle(8);
        expect(find.byType(LevelMapScreen), findsOneWidget);
        Navigator.pop(tester.element(find.byType(LevelMapScreen)));
        await settle(8);
      }

      // The quests lead to a game, and the garden is one tap away.
      await tester.tap(find.byIcon(Icons.checklist_rounded));
      await settle(5);
      await tester.tap(find.byIcon(Icons.play_circle_rounded).first);
      await settle(15);
      expect(find.byType(GameScreen), findsOneWidget);
      Navigator.of(
        tester.element(find.byType(GameScreen)),
      ).popUntil((route) => route.isFirst);
      await settle(8);
      if (width > 320) {
        await tester.tap(find.byKey(const ValueKey('home-garden')));
        await settle(10);
        expect(find.byType(GardenScreen), findsOneWidget);
        // The first decoration is affordable from the start.
        await tester.tap(find.text('60'));
        await settle(5);
        expect(repository.loadProgress()['ownedDecor'], ['mushrooms']);
        expect(analytics.events.last.$1, AnalyticsEvent.decorBought);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('a new player reads the story, wins Level 1 and moves on', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    late SaveGameRepository repository;
    late LevelCatalog catalog;
    await tester.runAsync(() async {
      repository = SaveGameRepository(await SharedPreferences.getInstance());
      catalog = await LevelCatalog.load(
        repository: repository,
        ensureThrough: 5,
        useBundledJourney: true,
      );
    });
    final audio = _RecordingAudio();
    final analytics = _RecordingAnalytics();

    // The scenery never stops moving, so pumpAndSettle cannot be used.
    Future<void> settle([int frames = 10]) async {
      for (var i = 0; i < frames; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 1)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> readStory() async {
      expect(find.byType(StoryOverlay), findsOneWidget);
      for (var i = 0; i < 12; i++) {
        if (find.byType(StoryOverlay).evaluate().isEmpty) return;
        await tester.tap(find.byType(StoryOverlay));
        await settle(5);
      }
      fail('The story never ended.');
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          saveGameRepositoryProvider.overrideWithValue(repository),
          audioManagerProvider.overrideWithValue(audio),
          analyticsProvider.overrideWithValue(analytics),
          adMobPrivacyServiceProvider.overrideWithValue(_NoAds()),
        ],
        child: HexaBloomApp(catalog: catalog),
      ),
    );
    await settle();
    await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
    await settle(15);
    await readStory();

    // Leaving through the pause menu must not leave the app silent.
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await settle(5);
    expect(audio.paused, isTrue);
    await tester.tap(find.byIcon(Icons.home_rounded));
    await settle();
    expect(audio.paused, isFalse);
    await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
    await settle(15);
    expect(find.byType(StoryOverlay), findsNothing);

    final widget = tester.widget<GameWidget<HexaBloomGame>>(
      find.byType(GameWidget<HexaBloomGame>),
    );
    final game = widget.game!;
    for (var move = 0; move < 60; move++) {
      if (find.byType(WinOverlay).evaluate().isNotEmpty) break;
      final step = game.suggestedMove();
      if (step == null) {
        await settle(3);
        continue;
      }
      await tester.timedDragFrom(
        step.$1,
        step.$2 - step.$1,
        const Duration(milliseconds: 300),
      );
      await settle(15);
    }
    expect(find.byType(WinOverlay), findsOneWidget);
    final saved = repository.loadProgress();
    expect(saved['currentLevel'], 2);
    expect((saved['quests'] as Map)['counts'], containsPair('gardenLevels', 1));
    expect(analytics.results(AnalyticsEvent.levelEnd), ['quit', 'won']);
    expect(saved['currency'], greaterThan(120));
    expect((saved['stars'] as Map)['1'], inInclusiveRange(1, 3));

    await settle(15);
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await settle(20);
    expect(tester.widget<GameScreen>(find.byType(GameScreen)).level.number, 2);
    await tester.pumpWidget(const SizedBox.shrink());
    await settle(3);
  });
}
