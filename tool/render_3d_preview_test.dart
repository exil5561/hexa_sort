// Renders the 3D toy style into artifacts/previews/3d/:
//   flutter test tool/render_3d_preview_test.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/color_tower/color_tower.dart';
import 'package:hexa_bloom/features/color_tower/color_tower_scene.dart';
import 'package:hexa_bloom/features/gameplay/domain/hex_coordinate.dart';
import 'package:hexa_bloom/features/gameplay/domain/tile_model.dart';
import 'package:hexa_bloom/shared/graphics3d/material_atlas.dart';
import 'package:hexa_bloom/shared/graphics3d/math3.dart';
import 'package:hexa_bloom/shared/graphics3d/renderer3.dart';
import 'package:hexa_bloom/shared/graphics3d/toy_meshes.dart';

const _size = ui.Size(390, 844);
const _frames = bool.fromEnvironment('FRAMES');

Future<void> _save(
  String name,
  void Function(ui.Canvas canvas) paint, {
  double ratio = 4,
}) async {
  final recorder = ui.PictureRecorder();
  paint(ui.Canvas(recorder)..scale(ratio));
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (_size.width * ratio).round(),
    (_size.height * ratio).round(),
  );
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  File('artifacts/previews/3d/$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(data!.buffer.asUint8List());
  picture.dispose();
  image.dispose();
}

/// The largest group that faces the viewer, or a bomb when [bomb] is set.
TowerCell? _target(ColorTowerScene scene, {bool bomb = false}) {
  TowerCell? best;
  var bestSize = 0;
  for (var y = 180.0; y < 720; y += 24) {
    for (var x = 110.0; x < 290; x += 24) {
      final cell = scene.cellAt(ui.Offset(x, y), _size);
      if (cell == null) continue;
      if (scene.tower.pieceAt(cell)!.power == TowerPower.bomb) {
        if (bomb && x > 165 && x < 225) return cell;
        continue;
      }
      final size = scene.tower.groupAt(cell).length;
      if (!bomb && size > bestSize) {
        best = cell;
        bestSize = size;
      }
    }
  }
  return best;
}

void _paintBoard(ui.Canvas canvas, Renderer3 renderer) {
  paintToySky(canvas, _size);
  const target = V3(0, 0, .3);
  const pitch = .92;
  const distance = 26.0;
  renderer.begin(
    Camera3(
      eye:
          target +
          V3(0, math.sin(pitch) * distance, math.cos(pitch) * distance),
      target: target,
      focal: _size.width / 9.3 * distance,
      center: ui.Offset(_size.width / 2, _size.height * .5),
    ),
  );
  ToyMeshes.addCloud(renderer, const V3(-5.4, -9, -14), 2);
  ToyMeshes.addCloud(renderer, const V3(6, -14, -13), 2);
  ToyMeshes.addCloud(renderer, const V3(-5, -16, 2), 2.2);
  ToyMeshes.addCloud(renderer, const V3(5.5, -16, 5), 2);
  ToyMeshes.addGloom(renderer, const V3(0, 1.2, -7.2), size: 1.25, time: .3);
  final turn = Basis3.yaw(math.pi / 6).multiply(Basis3.flat);
  const c = TileColorType.values;
  final stacks = <HexCoordinate, List<int>>{
    const HexCoordinate(0, -2): [2, 2, 2, 3, 3, 3, 3],
    const HexCoordinate(-1, 0): [1, 2, 2, 0, 0, 0, 0, 0, 0],
    const HexCoordinate(-2, 1): [2, 2, 1, 1, 1, 1],
    const HexCoordinate(1, 0): [3, 3, 0, 0, 4, 4, 4],
    const HexCoordinate(0, 1): [4, 4, 1, 1, 1],
    const HexCoordinate(2, -1): [0, 0, 0, 2, 2],
    const HexCoordinate(-1, 2): [3, 3, 2, 2, 2, 2],
  };
  final stones = {
    const HexCoordinate(1, -2),
    const HexCoordinate(1, 1),
    const HexCoordinate(-2, 0),
  };
  final bombs = {const HexCoordinate(0, 0)};
  for (var q = -2; q <= 2; q++) {
    for (var r = -2; r <= 2; r++) {
      final cell = HexCoordinate(q, r);
      if (cell.distanceTo(const HexCoordinate(0, 0)) > 2) continue;
      final point = cell.toPoint(1);
      final at = V3(point.x, 0, point.y);
      renderer
        ..mesh(
          ToyMeshes.bed,
          Material3.soil,
          at - const V3(0, .82, 0),
          basis: turn,
          bias: 30,
        )
        ..mesh(
          ToyMeshes.bed,
          Material3.grass,
          at - const V3(0, .36, 0),
          basis: turn,
          bias: 20,
        )
        ..mesh(ToyMeshes.socket, Material3.cream, at, basis: turn, bias: 10);
      final stack = stacks[cell];
      if (stack != null || stones.contains(cell) || bombs.contains(cell)) {
        renderer.sprite(
          MaterialAtlas.shadow,
          at + const V3(.12, .07, .12),
          2.3,
          2.3,
          basis: Basis3.flat,
          tint: 0x99FFFFFF,
          bias: 5,
        );
      }
      if (stones.contains(cell)) {
        renderer.mesh(
          ToyMeshes.boulder,
          Material3.stone,
          at + const V3(0, .5, 0),
          basis: Basis3.yaw(q * 1.7 + r),
          scale: const V3(.78, .72, .78),
        );
      }
      if (bombs.contains(cell)) {
        ToyMeshes.addSeedBomb(
          renderer,
          at + const V3(0, .72, 0),
          basis: Basis3.axisAngle(const V3(1, 0, 0), -.6),
          size: .68,
          color: TileColorType.coral,
        );
      }
      if (stack != null) {
        for (var i = 0; i < stack.length; i++) {
          final place = at + V3(0, .2 + i * .25, 0);
          renderer.mesh(
            ToyMeshes.layer,
            Material3.of(c[stack[i]]),
            place,
            basis: turn,
            bias: -i * .001,
          );
          if (i == stack.length - 1) {
            renderer.sprite(
              MaterialAtlas.symbol(c[stack[i]]),
              place + const V3(0, .17, 0),
              1,
              1,
              basis: Basis3.flat,
              sortWith: place,
              bias: -.01,
            );
          }
        }
      }
    }
  }
  renderer.render(canvas);
}

void main() {
  testWidgets('renders the 3D style', (tester) async {
    await tester.runAsync(() async {
      final font = FontLoader('NotoSans')
        ..addFont(rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
      await font.load();
      final watch = Stopwatch()..start();
      final atlas = await MaterialAtlas.create();
      debugPrint('atlas: ${watch.elapsedMilliseconds} ms');

      final board = Renderer3(atlas);
      await _save('board', (canvas) => _paintBoard(canvas, board));
      debugPrint('board: ${board.triangles} triangles');

      final scene = ColorTowerScene(
        ColorTower(colors: TileColorType.values.take(5).toList(), seed: 3),
        atlas,
      );
      var frame = 0;
      Future<void> play(double seconds, [String? name]) async {
        for (var i = 0; i < (seconds * 30).round(); i++) {
          scene
            ..update(1 / 60)
            ..update(1 / 60);
          if (_frames) {
            await _save(
              'frames/${(frame++).toString().padLeft(4, '0')}',
              (canvas) => scene.paint(canvas, _size),
              ratio: 3,
            );
          }
        }
        if (name != null) {
          await _save(name, (canvas) => scene.paint(canvas, _size));
        }
      }

      await play(.6, 'tower_start');
      for (var i = 0; i < 3; i++) {
        final cell = _target(scene);
        if (cell != null) scene.tap(cell);
        await play(.3, i == 0 ? 'tower_pop' : null);
        await play(.9);
        scene.spin = 2.2;
        await play(.8);
      }
      scene.spin = 0;
      for (var i = 0; i < 70 && _target(scene, bomb: true) == null; i++) {
        scene.angle += .1;
        await play(1 / 30);
      }
      await play(.2, 'tower_bomb');
      final bomb = _target(scene, bomb: true);
      expect(bomb, isNotNull);
      scene.tap(bomb!);
      await play(.17, 'tower_blast');
      await play(1.6, 'tower_after');

      watch
        ..reset()
        ..start();
      for (var i = 0; i < 120; i++) {
        scene.update(1 / 60);
        final recorder = ui.PictureRecorder();
        scene.paint(ui.Canvas(recorder), _size);
        recorder.endRecording().dispose();
      }
      debugPrint(
        'tower: ${scene.renderer.triangles} triangles, '
        '${watch.elapsedMicroseconds / 120000} ms per frame to prepare',
      );
    });
  });
}
