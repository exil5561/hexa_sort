// Pictures of the first towers of the journey, build/logs/tmp/tower_*.png:
//   flutter test tool/render_tower_levels_test.dart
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
import 'package:hexa_bloom/features/color_tower/color_tower.dart';
import 'package:hexa_bloom/features/color_tower/color_tower_scene.dart';
import 'package:hexa_bloom/features/color_tower/color_tower_screen.dart';
import 'package:hexa_bloom/features/progression/application/progress_controller.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';
import 'package:hexa_bloom/shared/graphics3d/material_atlas.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _locale = String.fromEnvironment('LOCALE', defaultValue: 'tr');
const _size = Size(390, 844);

class _SilentAudio implements AudioManager {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

ColorTowerScene _sceneOf(WidgetTester tester) {
  for (final paint in tester.widgetList<CustomPaint>(
    find.byType(CustomPaint),
  )) {
    if ('${paint.painter.runtimeType}' == '_TowerPainter') {
      return (paint.painter! as dynamic).scene as ColorTowerScene;
    }
  }
  throw StateError('no scene');
}

void main() {
  for (final number in const [1, 2, 3, 4, 5, 6, 7, 9, 10]) {
    testWidgets('tower $number', (tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = _size * 2;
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
        // This widget test runs from tool/ to save its screenshots.
        // ignore: invalid_use_of_visible_for_testing_member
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
        File('build/logs/tmp/tower_${number}_$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(data!.buffer.asUint8List());
      });
      Future<void> settle(double seconds) async {
        for (var t = 0.0; t < seconds; t += .03) {
          await tester.pump(const Duration(milliseconds: 30));
        }
      }

      final container = ProviderContainer(
        overrides: [
          saveGameRepositoryProvider.overrideWithValue(
            SaveGameRepository(preferences),
          ),
          audioManagerProvider.overrideWithValue(_SilentAudio()),
        ],
      );
      addTearDown(container.dispose);
      for (var i = 1; i < number; i++) {
        container
            .read(progressProvider.notifier)
            .completeTower(won: true, petals: 0);
      }
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: BloomTheme.theme,
              locale: const Locale(_locale),
              supportedLocales: BloomLocales.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: const ColorTowerScreen(),
            ),
          ),
        ),
      );
      await settle(.8);
      await shoot('intro');
      if (number == 1) {
        final scene = _sceneOf(tester);
        final tower = scene.tower;
        await settle(2);
        expect(find.text('45'), findsOneWidget);
        const flower = Offset(195, 345);
        expect(scene.hint, contains(scene.cellAt(flower, _size)));
        await tester.tapAt(flower);
        await settle(.18);
        await shoot('blast');
        await settle(1.1);
        expect(tower.height, tower.rows - 1);
        expect(find.text('44'), findsOneWidget);
        await shoot('turn');
        await tester.dragFrom(const Offset(300, 500), const Offset(-110, 0));
        await settle(.6);
        await shoot('play');
        await settle(3.6);
        await shoot('idle');
        expect(scene.hint, isNotEmpty);
        for (var i = 0; i < 800 && scene.countdown.left > 3.95; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(
          find.text(AppLocalizations(const Locale(_locale)).towerHurry),
          findsOneWidget,
        );
        await shoot('hurry');
        await settle(5);
        expect(find.byType(FilledButton), findsOneWidget);
        expect(scene.hint, isEmpty);
        await tester.tap(find.byType(FilledButton));
        await settle(.2);
        expect(find.text('45'), findsOneWidget);
        expect(_sceneOf(tester).hint, hasLength(3));
        await tester.pumpWidget(const SizedBox.shrink());
        return;
      }
      await tester.tap(find.byType(FilledButton));
      await settle(.1);
      final scene = _sceneOf(tester);
      final tower = scene.tower;
      if (tower.murky) {
        await settle(2.6);
        await shoot('warning');
        await settle(.7);
        await shoot('throw');
        await settle(6);
        expect(
          tower.wall.expand((c) => c).where((p) => p.cover == TowerCover.murk),
          hasLength(2),
        );
      } else {
        // The strongest power, without waiting for luck.
        final cell = scene.cellAt(const Offset(170, 440), _size)!;
        tower.pieceAt(cell)!
          ..cover = TowerCover.none
          ..power = tower.strongest;
        await settle(.3);
      }
      await shoot('play');
      scene.tap(scene.cellAt(const Offset(170, 440), _size)!);
      await settle(.18);
      await shoot('blast');
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
