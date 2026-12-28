// Renders the live game board into artifacts/previews/board_*.png:
//   flutter test tool/render_board_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/core/audio/audio_manager.dart';
import 'package:hexa_bloom/core/haptics/haptic_manager.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/gameplay/game/components/bloom_board_component.dart';
import 'package:hexa_bloom/features/gameplay/game/hexa_bloom_game.dart';
import 'package:hexa_bloom/features/gameplay/services/balance_simulator.dart';
import 'package:hexa_bloom/features/gameplay/services/game_session_controller.dart';
import 'package:hexa_bloom/shared/graphics/shader_library.dart';
import 'package:hexa_bloom/shared/widgets/dynamic_world_background.dart';

class _SilentAudio implements AudioManager {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  testWidgets('renders boards', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(780, 1688);
    addTearDown(tester.view.reset);
    late LevelCatalog catalog;
    await tester.runAsync(() async {
      catalog = await LevelCatalog.load(ensureThrough: 30);
      await ShaderLibrary.load();
      final font = FontLoader('NotoSans')
        ..addFont(rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
      await font.load();
    });
    debugPrint('sky shader: ${ShaderLibrary.sky() != null}');

    Future<void> settle(int frames) async {
      for (var i = 0; i < frames; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 4)),
        );
        await tester.pump(const Duration(milliseconds: 33));
      }
    }

    for (final number in [8, 25, 28]) {
      final level = catalog.byNumber(number);
      final session = GameSessionController(level);
      final game = HexaBloomGame(
        session: session,
        audio: _SilentAudio(),
        haptics: const HapticManager(enabled: false),
        reducedMotion: false,
        onSessionSettled: () {},
        onBoosterUsed: (_) {},
        worldId: catalog.worldForLevel(number).id,
        insets: BoardInsets(
          top: 150,
          bottom: 100,
          boss: level.isBoss ? 100 : 0,
        ),
      );
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(number),
          debugShowCheckedModeBanner: false,
          theme: ThemeData(fontFamily: 'NotoSans'),
          home: RepaintBoundary(
            key: key,
            child: DynamicWorldBackground(
              world: catalog.worldForLevel(number),
              seed: level.seed,
              progressionStage: 3,
              gloom: game.gloom,
              child: GameWidget(game: game),
            ),
          ),
        ),
      );
      Future<void> shoot(String name) async {
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File('artifacts/previews/board_${number}_$name.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(data!.buffer.asUint8List());
        });
      }

      await settle(40);
      await shoot('start');
      game.debugAutoplay(BalancePlayStyle.casual);
      var flips = false;
      for (var i = 0; i < 900 && session.blooms == 0; i++) {
        await settle(1);
        if (!flips && session.placements >= 4 && session.inputLocked) {
          await settle(8);
          await shoot('merge');
          flips = true;
        }
      }
      await shoot('bloom');
      debugPrint(
        'level $number: ${session.placements} placements, ${session.blooms} blooms',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await settle(3);
    }
    expect(tester.takeException(), isNull);
  });
}
