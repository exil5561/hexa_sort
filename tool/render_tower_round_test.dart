// Plays a whole Colour Tower round and saves its screens:
//   flutter test tool/render_tower_round_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/color_tower/color_tower.dart';
import 'package:hexa_bloom/features/color_tower/color_tower_view.dart';
import 'package:hexa_bloom/features/gameplay/domain/tile_model.dart';
import 'package:hexa_bloom/shared/graphics3d/material_atlas.dart';

void main() {
  testWidgets('a round has a start, a goal and an end', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(780, 1688);
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await MaterialAtlas.shared();
      for (final (family, file) in [
        ('NotoSans', 'assets/fonts/NotoSans-Bold.ttf'),
      ]) {
        await (FontLoader(family)..addFont(rootBundle.load(file))).load();
      }
    });
    final key = GlobalKey();
    Future<void> shoot(String name) => tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('artifacts/previews/3d/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
    Future<void> play(double seconds) async {
      for (var i = 0; i < seconds * 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    final tower = ColorTower(
      colors: TileColorType.values.take(5).toList(),
      seed: 3,
    );
    int? earned;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: ColorTowerView(
            tower: tower,
            labels: const ColorTowerLabels(
              title: 'Renk Kulesi',
              goal: 'Solgun’u yere indir!',
              howTo:
                  'Yan yana duran aynı renklere dokun, patlasınlar. '
                  'Kuleyi çevirmek için parmağını kaydır.',
              start: 'Başla',
              won: 'Solgun yere indi!',
              timeUp: 'Süre bitti',
              again: 'Tekrar oyna',
              next: 'Sonraki kule',
              leave: 'Geri',
            ),
            onDone: (petals) => earned = petals,
          ),
        ),
      ),
    );
    await play(1);
    await shoot('round_1_intro');
    await tester.tap(find.text('Başla'));
    await play(1);

    // Poke the Gloom: it winds up, hits the screen and goes home.
    await tester.tapAt(const Offset(195, 190));
    await play(.45);
    await shoot('butt_1_angry');
    await play(.2);
    await shoot('butt_2_dash');
    await play(.25);
    await shoot('butt_3_impact');
    await play(.5);
    await shoot('butt_4_home');
    await play(1.5);

    // Real touches on the screen, turning the tower now and then.
    var middle = false;
    for (var i = 0; i < 400 && !tower.landed; i++) {
      await tester.tapAt(Offset(120.0 + i * 37 % 150, 250.0 + i * 53 % 420));
      await play(.05);
      if (i % 12 == 11) {
        await tester.dragFrom(const Offset(300, 500), const Offset(-110, 0));
      }
      if (!middle && tower.progress >= .4) {
        middle = true;
        await play(.2);
        await shoot('round_2_playing');
      }
    }
    expect(tower.landed, isTrue);
    await play(1.7);
    await shoot('round_3_landing');
    await play(2);
    await shoot('round_4_result');
    await tester.tap(find.text('Sonraki kule'));
    expect(earned, greaterThan(20));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
