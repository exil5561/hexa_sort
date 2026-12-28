// Renders scenes of Pip's Adventure into artifacts/previews/3d/adventure.png:
//   flutter test tool/render_adventure_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/app/app.dart';
import 'package:hexa_bloom/app/theme/bloom_theme.dart';
import 'package:hexa_bloom/core/audio/audio_manager.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/adventure/adventure.dart';
import 'package:hexa_bloom/features/adventure/adventure_levels.dart';
import 'package:hexa_bloom/features/adventure/adventure_scene.dart';
import 'package:hexa_bloom/features/adventure/adventure_screen.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';
import 'package:hexa_bloom/shared/graphics3d/material_atlas.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _size = ui.Size(390, 844);

// Level, place to start from, seconds to run, direction and jump.
const _shots = [
  (1, 17.0, 2.0, .3, 1.0, true),
  (1, 0.0, 0.0, .4, 1.0, false),
  (5, 32.0, 2.0, .35, 1.0, true),
  (9, 32.0, 2.0, .5, 1.0, false),
  (13, 17.0, 4.0, .35, 1.0, true),
  (1, 104.0, 2.0, 1.6, 1.0, false),
  (4, 54.0, 2.0, 1.0, 0.0, false),
  (8, 56.0, 2.0, 2.25, 0.0, false),
  (16, 70.0, 2.0, 1.55, 0.0, false),
];

class _SilentAudio implements AudioManager {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  testWidgets('plays level 1 through the real screens', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.padding = const FakeViewPadding(top: 94, bottom: 40);
    addTearDown(tester.view.reset);
    late SharedPreferences preferences;
    await tester.runAsync(() async {
      for (final (family, file) in const [
        ('NotoSans', 'assets/fonts/NotoSans-Bold.ttf'),
        ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ]) {
        await (FontLoader(family)..addFont(rootBundle.load(file))).load();
      }
      SharedPreferences.setMockInitialValues({});
      preferences = await SharedPreferences.getInstance();
      await MaterialAtlas.shared();
    });
    final key = GlobalKey();
    Future<void> shoot(String name) => tester.runAsync(() async {
      final image =
          await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('artifacts/previews/3d/adventure_$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
    Future<void> settle(double seconds) async {
      for (var t = 0.0; t < seconds; t += .04) {
        await tester.pump(const Duration(milliseconds: 40));
      }
    }

    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            saveGameRepositoryProvider.overrideWithValue(
              SaveGameRepository(preferences),
            ),
            audioManagerProvider.overrideWithValue(_SilentAudio()),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: BloomTheme.theme,
            locale: const Locale('tr'),
            supportedLocales: BloomLocales.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const AdventureScreen(),
          ),
        ),
      ),
    );
    await settle(1);
    await shoot('select');
    // Level 2 is still closed.
    await tester.tap(find.byIcon(Icons.lock_rounded).first);
    await settle(.6);
    expect(find.byType(AdventurePlayScreen), findsNothing);
    await tester.tap(find.text('1'));
    await settle(1);
    expect(find.byType(AdventurePlayScreen), findsOneWidget);

    await tester.tapAt(const Offset(56, 620));
    await settle(1);
    final jump = await tester.startGesture(const Offset(160, 640));
    await settle(.3);
    await shoot('play');
    await jump.up();
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await settle(.4);
    await shoot('pause');
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await settle(.4);

    // Run into the first pit until all hearts are gone.
    for (var i = 0; i < 60; i++) {
      if (find.byIcon(Icons.refresh_rounded).evaluate().isNotEmpty) break;
      final hop = await tester.startGesture(
        const Offset(300, 760),
        pointer: 20 + i,
      );
      await settle(.4);
      await hop.up();
      await settle(.5);
    }
    await settle(.5);
    await shoot('end');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('renders the adventure', (tester) async {
    await tester.runAsync(() async {
      final atlas = await MaterialAtlas.create();
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder)..scale(1.6);
      for (var i = 0; i < _shots.length; i++) {
        final (number, x, y, seconds, move, jump) = _shots[i];
        final level = AdventureLevels.all[number - 1];
        final run = Adventure(level.build());
        if (x > 0) {
          run
            ..x = x
            ..y = y;
        }
        final scene = AdventureScene(run, world: level.world, atlas: atlas);
        for (var t = 0.0; t < seconds; t += 1 / 60) {
          scene.update(1 / 60, move: move, jump: jump);
        }
        canvas
          ..save()
          ..translate(i % 3 * _size.width, i ~/ 3 * _size.height)
          ..clipRect(ui.Offset.zero & _size);
        scene.paint(canvas, _size);
        canvas.restore();
        final watch = Stopwatch()..start();
        for (var n = 0; n < 60; n++) {
          final scratch = ui.PictureRecorder();
          scene.paint(ui.Canvas(scratch), _size);
          scratch.endRecording().dispose();
        }
        debugPrint(
          'level $number: ${scene.renderer.triangles} triangles, '
          '${watch.elapsedMicroseconds / 60000} ms per frame',
        );
      }
      final image = await recorder.endRecording().toImage(
        (_size.width * 3 * 1.6).round(),
        (_size.height * 3 * 1.6).round(),
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('artifacts/previews/3d/adventure.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}
