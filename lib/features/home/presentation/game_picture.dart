import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../shared/graphics3d/material_atlas.dart';
import '../../../shared/graphics3d/math3.dart';
import '../../../shared/graphics3d/renderer3.dart';
import '../../../shared/graphics3d/toy_meshes.dart';
import '../../adventure/adventure.dart';
import '../../adventure/adventure_levels.dart';
import '../../adventure/adventure_scene.dart';
import '../../color_tower/color_tower_scene.dart';
import '../../color_tower/tower_levels.dart';
import '../../gameplay/domain/tile_model.dart';

/// The games a player can choose from.
enum GameKind {
  garden(Size(118, 136)),
  adventure(Size(118, 78)),
  tower(Size(118, 78));

  const GameKind(this.picture);

  /// Size of its picture on the home screen.
  final Size picture;
}

/// A still of a game, taken from the game itself, so that everybody sees what
/// it is before opening it. Each is drawn once and kept as an image.
class GamePicture extends StatefulWidget {
  const GamePicture(this.kind, {super.key});

  final GameKind kind;

  static final Map<GameKind, ui.Image> _ready = {};
  static Future<void>? _drawing;

  static const _scale = 3.0;

  static Future<void> _drawAll() async {
    final atlas = await MaterialAtlas.shared();
    for (final kind in GameKind.values) {
      // One per turn keeps the first frames of the home screen short.
      await Future<void>.delayed(Duration.zero);
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder)
        ..scale(_scale)
        ..clipRect(Offset.zero & kind.picture);
      switch (kind) {
        case GameKind.garden:
          _drawGarden(canvas, atlas);
        case GameKind.adventure:
          _drawAdventure(canvas, atlas);
        case GameKind.tower:
          _drawTower(canvas, atlas);
      }
      final picture = recorder.endRecording();
      _ready[kind] = picture.toImageSync(
        (kind.picture.width * _scale).round(),
        (kind.picture.height * _scale).round(),
      );
      picture.dispose();
    }
  }

  /// Paints the part of a phone-sized scene around [middle].
  static void _crop(
    ui.Canvas canvas,
    ui.Offset middle,
    double width,
    void Function(ui.Canvas canvas, ui.Size size) paint,
  ) {
    final size = GameKind.adventure.picture;
    canvas
      ..scale(size.width / width)
      ..translate(
        width / 2 - middle.dx,
        width * size.height / size.width / 2 - middle.dy,
      );
    paint(canvas, const ui.Size(390, 844));
  }

  static void _drawAdventure(ui.Canvas canvas, MaterialAtlas atlas) {
    final run = Adventure(AdventureLevels.all.first.build())
      ..x = 24.6
      ..y = 2;
    final scene = AdventureScene(run, world: 0, atlas: atlas);
    for (var i = 0; i < 9; i++) {
      scene.update(1 / 60, move: 1, jump: true);
    }
    _crop(canvas, const ui.Offset(182, 434), 250, scene.paint);
    scene.dispose();
  }

  static void _drawTower(ui.Canvas canvas, MaterialAtlas atlas) {
    final scene = ColorTowerScene(const TowerLevel(1).build(), atlas)
      ..update(1 / 60);
    _crop(canvas, const ui.Offset(195, 262), 280, scene.paint);
    scene.dispose();
  }

  static void _drawGarden(ui.Canvas canvas, MaterialAtlas atlas) {
    final size = GameKind.garden.picture;
    paintToySky(canvas, size);
    const target = V3(0, .75, 0);
    final renderer = Renderer3(atlas)
      ..begin(
        Camera3(
          eye: target + const V3(0, 9, 12),
          target: target,
          focal: size.width / 5.1 * 15,
          center: ui.Offset(size.width / 2, size.height * .52),
        ),
      );
    paintToyGround(renderer, 0, radius: 3.3);
    const colors = TileColorType.values;
    final flat = Basis3.flat.multiply(
      Basis3.axisAngle(const V3(0, 0, 1), math.pi / 6),
    );
    for (final (x, z, stack) in const [
      (0.0, -1.35, [2, 2, 1, 1]),
      (-1.1, .45, [0, 0, 0, 3, 3]),
      (1.1, .45, [1, 4, 4]),
    ]) {
      renderer
        ..layer = -z * 10
        ..mesh(
          ToyMeshes.bed,
          Material3.cream,
          V3(x, .1, z),
          basis: flat,
          scale: const V3(1, 1, .5),
          bias: 5,
        );
      for (var i = 0; i < stack.length; i++) {
        final color = colors[stack[i]];
        final at = V3(x, .42 + i * .32, z);
        renderer.mesh(
          ToyMeshes.layer,
          Material3.of(color),
          at,
          basis: flat,
          scale: const V3(1.05, 1.05, 1.15),
          bias: -i * .5,
        );
        if (i + 1 < stack.length) continue;
        renderer.sprite(
          MaterialAtlas.symbol(color),
          at + const V3(0, .19, 0),
          1.05,
          1.05,
          basis: Basis3.flat,
          bias: -i * .5 - .3,
        );
      }
    }
    renderer.render(canvas);
  }

  @override
  State<GamePicture> createState() => _GamePictureState();
}

class _GamePictureState extends State<GamePicture> {
  @override
  void initState() {
    super.initState();
    if (GamePicture._ready.length < GameKind.values.length) {
      unawaited(
        (GamePicture._drawing ??= GamePicture._drawAll()).then((_) {
          if (mounted) setState(() {});
        }),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFF8FD6FF),
    child: AnimatedOpacity(
      opacity: GamePicture._ready.containsKey(widget.kind) ? 1 : 0,
      duration: const Duration(milliseconds: 250),
      child: RawImage(
        image: GamePicture._ready[widget.kind],
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    ),
  );
}
