// Renders the 3D Pip in several poses into artifacts/previews/3d/pip.png:
//   flutter test tool/render_pip_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/shared/graphics3d/material_atlas.dart';
import 'package:hexa_bloom/shared/graphics3d/math3.dart';
import 'package:hexa_bloom/shared/graphics3d/pip_model.dart';
import 'package:hexa_bloom/shared/graphics3d/renderer3.dart';
import 'package:hexa_bloom/shared/graphics3d/toy_meshes.dart';

const _poses = [
  PipPose(sitting: true, time: 1, roll: .1),
  PipPose(sitting: true, time: 1, yaw: .7, wave: .9),
  PipPose(time: 1, yaw: .95, step: 1.2, stride: 1, pitch: .1),
  PipPose(time: 1, yaw: 1, stretch: 1.15, armLift: 1.1, earLift: -.7),
  PipPose(sitting: true, time: 1, face: PipFace.worried, earLift: -.8),
  PipPose(time: 1, yaw: 2.6),
];

void main() {
  testWidgets('renders Pip', (tester) async {
    await tester.runAsync(() async {
      const cell = 560.0;
      final renderer = Renderer3(await MaterialAtlas.create());
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      paintToySky(canvas, const ui.Size(cell * 3, cell * 2));
      for (var i = 0; i < _poses.length; i++) {
        renderer.begin(
          Camera3(
            eye: const V3(0, 1.4, 11),
            target: const V3(0, .3, 0),
            focal: cell / 4.1 * 11,
            center: ui.Offset((i % 3 + .5) * cell, (i ~/ 3 + .5) * cell),
          ),
        );
        PipModel.add(renderer, V3.zero, size: 1, pose: _poses[i]);
        renderer.render(canvas);
      }
      debugPrint('pip: ${renderer.triangles} triangles');
      final image = await recorder.endRecording().toImage(
        (cell * 3).round(),
        (cell * 2).round(),
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('artifacts/previews/3d/pip.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}
