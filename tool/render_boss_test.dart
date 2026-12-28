// Pictures of the Gloom fight on the real screen, artifacts/previews/3d/boss_*.png:
//   flutter test tool/render_boss_test.dart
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
import 'package:hexa_bloom/features/adventure/adventure_screen.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';
import 'package:hexa_bloom/shared/graphics3d/material_atlas.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SilentAudio implements AudioManager {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

Adventure _run(WidgetTester tester) {
  for (final paint in tester.widgetList<CustomPaint>(
    find.byType(CustomPaint),
  )) {
    if ('${paint.painter.runtimeType}' == '_ScenePainter') {
      return (paint.painter as dynamic).scene.run as Adventure;
    }
  }
  throw StateError('no scene');
}

void main() {
  for (final (name, level) in [
    ("1_wake", 4),
    ('2_leap', 4),
    ('3_stomp', 4),
    ('4_waves', 12),
    ('5_won', 4),
  ]) {
    testWidgets(name, (tester) async {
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
        File('artifacts/previews/3d/boss_$name.png')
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
              home: AdventurePlayScreen(level),
            ),
          ),
        ),
      );
      await settle(.6);
      final run = _run(tester);
      final boss = run.boss!;
      Future<void> until(bool Function() ready, [int most = 900]) async {
        for (var i = 0; i < most && !ready(); i++) {
          run.safe = 0;
          await tester.pump(const Duration(milliseconds: 16));
        }
      }

      run
        ..x = boss.left + 1.5
        ..y = boss.ground;
      run.vx = 0;
      final walk = await tester.startGesture(
        const Offset(146, 760),
        pointer: 5,
      );
      await until(() => boss.awake);
      await walk.up();
      if (name == '1_wake') {
        await settle(.7);
      } else if (name == '2_leap') {
        await until(() => boss.airborne && boss.vy < 3);
      } else if (name == '4_waves') {
        await until(() => boss.waves.isNotEmpty);
        await tester.pump(const Duration(milliseconds: 150));
      } else {
        final hits = name == '3_stomp' ? 1 : 3;
        for (var h = 0; h < hits; h++) {
          await until(
            () =>
                !boss.airborne &&
                boss.safe <= 0 &&
                boss.leaps > 1 + h &&
                boss.rest > .4,
          );
          run
            ..x = boss.x
            ..y = boss.y + 1.75
            ..vy = 0;
          final health = boss.health;
          await until(() => boss.health < health, 60);
        }
        await tester.pump(Duration(milliseconds: name == '3_stomp' ? 60 : 900));
      }
      debugPrint(
        '$name: boss ${boss.health} awake ${boss.awake} hearts ${run.hearts}',
      );
      await shoot(name);
      await settle(3);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
