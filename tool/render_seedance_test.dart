// Renders the reference pictures for the intro and boss videos into
// artifacts/seedance/, one numbered folder per boss video:
//   flutter test tool/render_seedance_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';
import 'package:hexa_bloom/shared/graphics/gloom_painter.dart';
import 'package:hexa_bloom/shared/graphics/shader_library.dart';
import 'package:hexa_bloom/shared/widgets/dynamic_world_background.dart';

const _frame = Size(432, 768);
const _square = Size(432, 432);

ColorFilter _saturation(double s) {
  const r = .2126, g = .7152, b = .0722;
  return ColorFilter.matrix([
    r + (1 - r) * s, g - g * s, b - b * s, 0, 0, //
    r - r * s, g + (1 - g) * s, b - b * s, 0, 0, //
    r - r * s, g - g * s, b + (1 - b) * s, 0, 0, //
    0, 0, 0, 1, 0,
  ]);
}

Widget _prop(String name, double size) => Image.asset(
  'assets/images/props/$name.webp',
  height: size,
  filterQuality: FilterQuality.high,
);

void main() {
  testWidgets('intro references', (tester) async {
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    late LevelCatalog catalog;
    await tester.runAsync(() async {
      catalog = await LevelCatalog.load(
        ensureThrough: 1,
        useBundledJourney: true,
      );
      await ShaderLibrary.load();
    });
    final key = GlobalKey();

    Future<void> shoot(String name, Size size, Widget child) async {
      tester.view.physicalSize = size * 2.5;
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            key: ValueKey(name),
            debugShowCheckedModeBanner: false,
            supportedLocales: BloomLocales.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: child,
          ),
        ),
      );
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2.5);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File('artifacts/seedance/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(data!.buffer.asUint8List());
      });
    }

    Widget garden(int level, {required bool stolen}) => DynamicWorldBackground(
      world: catalog.worldForLevel(level),
      seed: 0xB100,
      progressionStage: stolen ? 0 : 4,
      child: Stack(
        children: [
          Positioned(
            left: 26,
            right: 26,
            top: 232,
            height: 448,
            child: ColorFiltered(
              colorFilter: _saturation(stolen ? .3 : 1),
              child: Image.asset(
                catalog.worldForLevel(level).nearIslandSet.first,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
          if (!stolen) ...[
            Positioned(left: 78, top: 262, child: _prop('butterfly_coral', 46)),
            Positioned(
              right: 84,
              top: 300,
              child: _prop('butterfly_violet', 38),
            ),
          ],
        ],
      ),
    );

    const plain = ColoredBox(color: Color(0xFFE9EEF2));
    await shoot(
      '1_pip',
      _square,
      Stack(
        fit: StackFit.expand,
        children: [
          plain,
          Image.asset(
            'assets/images/home/pip.webp',
            filterQuality: FilterQuality.high,
          ),
        ],
      ),
    );
    await shoot(
      '2_solgun',
      _square,
      const Stack(
        fit: StackFit.expand,
        children: [
          plain,
          CustomPaint(
            painter: GloomPainter(AlwaysStoppedAnimation(1), scale: .33),
          ),
        ],
      ),
    );
    await shoot('3_bahce_renkli', _frame, garden(1, stolen: false));
    await shoot('4_bahce_solgun', _frame, garden(1, stolen: true));
    for (final (folder, place, level) in const [
      ('boss_25', 'bahce', 25),
      ('boss_50', 'cayir', 50),
      ('boss_75', 'gol', 75),
      ('boss_100', 'orman', 100),
    ]) {
      for (final (name, stolen) in [
        ('3_${place}_renkli', false),
        ('4_${place}_solgun', true),
      ]) {
        await shoot('$folder/$name', _frame, garden(level, stolen: stolen));
      }
    }
    await shoot(
      'boss_25/5_kapi',
      _square,
      Stack(
        fit: StackFit.expand,
        children: [
          plain,
          Padding(
            padding: const EdgeInsets.all(30),
            child: Image.asset(
              'assets/images/worlds/common/world_gate.png',
              filterQuality: FilterQuality.high,
            ),
          ),
        ],
      ),
    );
    await tester.runAsync(() async {
      const root = 'artifacts/seedance';
      for (final folder in const [
        'boss_25',
        'boss_50',
        'boss_75',
        'boss_100',
        'yenilgi',
      ]) {
        Directory('$root/$folder').createSync(recursive: true);
        for (final name in const ['1_pip', '2_solgun']) {
          File('$root/$name.png').copySync('$root/$folder/$name.png');
        }
      }
    });
  });
}
