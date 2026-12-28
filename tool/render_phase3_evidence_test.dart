// Production-renderer evidence harness for the Phase 3 core gameplay slice.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hexa_bloom/app/app.dart';
import 'package:hexa_bloom/app/theme/bloom_theme.dart';
import 'package:hexa_bloom/core/audio/audio_manager.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/gameplay/domain/hex_coordinate.dart';
import 'package:hexa_bloom/features/gameplay/domain/merge_operation.dart';
import 'package:hexa_bloom/features/gameplay/game/hexa_bloom_game.dart';
import 'package:hexa_bloom/features/gameplay/presentation/game_screen.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';

class _SilentAudioManager implements AudioManager {
  @override
  Future<void> configure({required bool music, required bool sfx}) async {}

  @override
  Future<void> dispose() async {}

  @override
  Future<void> playMusic(String track) async {}

  @override
  Future<void> sfx(String name, {double volume = .7}) async {}

  @override
  Future<void> pauseAll() async {}

  @override
  Future<void> resumeAll() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LevelCatalog catalog;
  late SaveGameRepository repository;

  setUpAll(() async {
    final notoSans = FontLoader('NotoSans')
      ..addFont(rootBundle.load('assets/fonts/NotoSans-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
    await notoSans.load();
    SharedPreferences.setMockInitialValues({});
    repository = SaveGameRepository(await SharedPreferences.getInstance());
    catalog = await LevelCatalog.load();
  });

  Future<HexaBloomGame> pumpLevel(WidgetTester tester, int level) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          saveGameRepositoryProvider.overrideWithValue(repository),
          audioManagerProvider.overrideWithValue(_SilentAudioManager()),
        ],
        child: RepaintBoundary(
          key: const Key('phase3-evidence'),
          child: MaterialApp(
            theme: BloomTheme.theme,
            locale: const Locale('en'),
            supportedLocales: BloomLocales.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: GameScreen(level: catalog.byNumber(level), catalog: catalog),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    final gameWidget = tester.widget<GameWidget>(
      find.byWidgetPredicate((widget) => widget is GameWidget),
    );
    return gameWidget.game as HexaBloomGame;
  }

  Future<void> capture(WidgetTester tester, String name) => expectLater(
    find.byKey(const Key('phase3-evidence')),
    matchesGoldenFile('../artifacts/evidence/$name.png'),
  );

  Future<void> pumpUntil(
    WidgetTester tester,
    bool Function() condition, {
    int maximumFrames = 120,
  }) async {
    for (var frame = 0; frame < maximumFrames && !condition(); frame++) {
      await tester.pump(const Duration(milliseconds: 24));
    }
    expect(
      condition(),
      isTrue,
      reason: 'Timed out waiting for animation gate.',
    );
  }

  testWidgets('captures real mixed-stack chain resolution', (tester) async {
    final game = await pumpLevel(tester, 2);
    final session = game.session;
    await capture(tester, '01_mixed_color_tray');

    const first = HexCoordinate(0, 0);
    const second = HexCoordinate(1, 0);
    const third = HexCoordinate(0, 1);

    var outcome = session.place(session.tray.first.id, first);
    session.completeResolution(outcome);
    game.debugRefreshFromSession();
    await tester.pump();

    outcome = session.place(session.tray.first.id, second);
    session.completeResolution(outcome);
    game.debugRefreshFromSession();
    await tester.pump();

    outcome = session.place(session.tray.first.id, third);
    expect(outcome.resolution!.clearCount, 2);
    expect(outcome.resolution!.chainDepth, 2);
    game.board.setSnapshot(outcome.placedSnapshot!);
    game.debugRefreshTray();
    await tester.pump();
    await capture(tester, '02_full_mixed_stack_placed');

    final operations = outcome.resolution!.operations;
    final reached = List.generate(operations.length, (_) => Completer<void>());
    final release = List.generate(operations.length, (_) => Completer<void>());
    var operationIndex = 0;
    var animationFinished = false;
    unawaited(
      game.board
          .animateResolution(
            outcome.resolution!,
            beforeOperation: (operation) async {
              final index = operationIndex++;
              reached[index].complete();
              await release[index].future;
            },
            onOperation: (operation, _) async {},
          )
          .then((_) => animationFinished = true),
    );
    await pumpUntil(tester, () => reached[0].isCompleted);

    release[0].complete();
    await tester.pump(const Duration(milliseconds: 72));
    await capture(tester, '03_top_segment_in_motion');
    await pumpUntil(tester, () => reached[1].isCompleted);
    await capture(tester, '04_lower_color_revealed');

    release[1].complete();
    await pumpUntil(tester, () => reached[2].isCompleted);
    release[2].complete();
    await tester.pump(const Duration(milliseconds: 72));
    await capture(tester, '05_second_chain_merge');

    for (var index = 3; index < operations.length - 1; index++) {
      await pumpUntil(tester, () => reached[index].isCompleted);
      release[index].complete();
    }
    final last = operations.length - 1;
    await pumpUntil(tester, () => reached[last].isCompleted);
    expect(operations[last], isA<ClearOperation>());
    release[last].complete();
    await tester.pump(const Duration(milliseconds: 190));
    await capture(tester, '06_ten_layer_bloom_clear');
    await pumpUntil(tester, () => animationFinished);
    session.completeResolution(outcome);
    game.debugRefreshFromSession();
  });

  testWidgets('captures Level 5 after more than ten real placements', (
    tester,
  ) async {
    final game = await pumpLevel(tester, 5);
    final session = game.session;
    final replay = catalog.validationFor(5).simulation.replaySignature;
    final moves = replay.split('|').take(11);
    for (final move in moves) {
      final at = move.indexOf('@');
      final colon = move.indexOf(':', at);
      final signature = move.substring(0, at);
      final coordinateValues = move
          .substring(at + 1, colon)
          .split(',')
          .map(int.parse)
          .toList();
      final piece = session.tray.firstWhere(
        (value) =>
            value.stack.colorsBottomToTop.map((color) => color.key).join('.') ==
            signature,
      );
      final outcome = session.place(
        piece.id,
        HexCoordinate(coordinateValues[0], coordinateValues[1]),
      );
      expect(outcome.accepted, isTrue);
      session.completeResolution(outcome);
    }
    expect(session.placements, 11);
    expect(session.status.name, 'playing');
    game.debugRefreshFromSession();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byIcon(Icons.bug_report_rounded));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.textContaining('actual=11'), findsOneWidget);
    await expectLater(
      find.byKey(const Key('gameplay-debug-panel')),
      matchesGoldenFile(
        '../artifacts/evidence/07_level5_after_11_placements.png',
      ),
    );
  });
}
