import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/core/audio/audio_manager.dart';
import 'package:hexa_bloom/core/haptics/haptic_manager.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/gameplay/game/components/bloom_board_component.dart';
import 'package:hexa_bloom/features/gameplay/game/hexa_bloom_game.dart';
import 'package:hexa_bloom/features/gameplay/services/game_session_controller.dart';
import 'package:hexa_bloom/shared/graphics/shader_library.dart';

class _SilentAudio implements AudioManager {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  for (final level in [2, 51, 3]) {
    testWidgets('pond and game input at level $level', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = level == 51
          ? const Size(320, 568)
          : const Size(390, 844);
      addTearDown(tester.view.reset);
      late LevelCatalog catalog;
      await tester.runAsync(() async {
        catalog = await LevelCatalog.load(
          ensureThrough: level,
          useBundledJourney: true,
        );
        await ShaderLibrary.load();
      });
      final session = GameSessionController(catalog.byNumber(level));
      final game = HexaBloomGame(
        session: session,
        audio: _SilentAudio(),
        haptics: const HapticManager(enabled: false),
        reducedMotion: level == 51,
        worldId: catalog.worldForLevel(level).id,
        insets: const BoardInsets(),
        onSessionSettled: () {},
        onBoosterUsed: (_) {},
      );
      await tester.pumpWidget(MaterialApp(home: GameWidget(game: game)));
      Future<void> advance(int frames) async {
        for (int i = 0; i < frames; i++) {
          await tester.pump(const Duration(milliseconds: 32));
        }
      }

      await advance(24);
      expect(game.isLoaded, isTrue);
      if (level == 3) {
        expect(game.pond, isNull);
      } else {
        final pond = game.pond!;
        final start = pond.positions;
        expect(start, hasLength(level == 51 ? 3 : 2));
        await advance(4);
        if (level == 51) {
          expect(pond.positions, start);
          pond.celebrate();
          expect(pond.jumping, isFalse);
          expect(pond.rippleCount, 0);
        } else {
          expect(pond.positions, isNot(start));
          final first = pond.positions.first;
          final touch = first - const Offset(16, 0);
          final count = pond.rippleCount;
          await tester.tapAt(touch);
          await advance(4);
          expect(pond.rippleCount, greaterThan(count));
          expect(pond.positions.first.dx, greaterThan(first.dx + 10));
          expect(session.placements, 0);
          final cell = game.board.centerOf(session.board.activeCells.first);
          expect(pond.containsLocalPoint(cell), isFalse);
          pond.celebrate();
          expect(pond.jumping, isTrue);
          game.pauseEngine();
          final paused = pond.positions;
          await advance(6);
          expect(pond.positions, paused);
          game.resumeEngine();
          await advance(24);
          expect(pond.jumping, isFalse);
          final move = game.suggestedMove()!;
          await tester.timedDragFrom(
            move.$1,
            move.$2 - move.$1,
            const Duration(milliseconds: 300),
          );
          await advance(50);
          expect(session.placements, 1);
          pond.reducedMotion = true;
          final frozen = pond.positions;
          await advance(6);
          expect(pond.positions, frozen);
          expect(pond.rippleCount, 0);
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      session.dispose();
    });
  }
}
