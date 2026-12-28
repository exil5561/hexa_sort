import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../features/gameplay/domain/tile_model.dart';
import '../../features/gameplay/game/rendering/nature_symbol_renderer.dart';

/// Surfaces of the 3D scenes. The first seven follow [TileColorType].
enum Material3 {
  coral(0xFFFF384D, gloss: 1),
  aqua(0xFF00BFFF, gloss: 1),
  lemon(0xFFFFCA0A, gloss: 1),
  lavender(0xFF9046FF, gloss: 1),
  mint(0xFF33CC42, gloss: 1),
  orange(0xFFFF7914, gloss: 1),
  pink(0xFFFF38AF, gloss: 1),
  grass(0xFF86E03F, gloss: .16),
  soil(0xFFB0703F, gloss: .08),
  wood(0xFFD08C4E, gloss: .22),
  stone(0xFF9AA6C4, gloss: .3),
  gloom(0xFF5B34B0, gloss: .75),
  cloud(0xFFFFFFFF, gloss: 0),
  glow(0xFFFFC53A, gloss: 1),
  ink(0xFF2A2150, gloss: 1),
  leaf(0xFF3FBF4A, gloss: .5),
  cream(0xFFF6DDB0, gloss: .2),
  white(0xFFFFFFFF, gloss: .8),
  seed(0xFFFFE3A6, gloss: .1),
  teal(0xFF1DB391, gloss: .6),
  ear(0xFF35C98A, gloss: .4),
  sprout(0xFFC3E04C, gloss: .4);

  const Material3(this.argb, {required this.gloss});
  final int argb;
  final double gloss;

  static Material3 of(TileColorType color) => values[color.index];
}

/// One texture holding a lit sphere per material ("matcaps"), the tile symbols
/// and a few soft sprites. Looking a surface normal up in its sphere gives
/// smooth toy-like lighting without a GPU shader, and a single texture lets a
/// whole scene be drawn in one call.
class MaterialAtlas {
  MaterialAtlas._(this.image);

  final ui.Image image;

  static Future<MaterialAtlas>? _shared;

  /// The atlas every small scene draws from, or null before [shared] is done.
  static MaterialAtlas? ready;

  /// Builds the common atlas once. It lives as long as the app.
  static Future<MaterialAtlas> shared() =>
      _shared ??= create().then((atlas) => ready = atlas);

  static const size = 1024;
  static const cell = 128;
  static const _symbolCell = 256.0;

  /// Radius of a lit sphere inside its cell, leaving room for filtering.
  static const sphereRadius = 60.0;

  static ({double x, double y}) center(Material3 material) => (
    x: (material.index % 8 + .5) * cell,
    y: (material.index ~/ 8 + .5) * cell,
  );

  static ui.Rect symbol(TileColorType color) => ui.Rect.fromLTWH(
    color.index % 4 * _symbolCell,
    512 + color.index ~/ 4 * _symbolCell,
    _symbolCell,
    _symbolCell,
  ).deflate(2);

  /// A soft dark blob for contact shadows.
  static const shadow = ui.Rect.fromLTWH(770, 770, 252, 252);

  /// A soft white blob for flashes.
  static const flash = ui.Rect.fromLTWH(898, 386, 124, 124);

  static Future<MaterialAtlas> create() async {
    final spheres = await _spheres();
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..drawImage(spheres, ui.Offset.zero, ui.Paint());
    for (final color in TileColorType.values) {
      drawNatureSymbol(
        canvas,
        center: symbol(color).center,
        size: 205,
        type: color,
      );
    }
    void blob(ui.Rect rect, ui.Color color) => canvas.drawCircle(
      rect.center,
      rect.width / 2,
      ui.Paint()
        ..shader = ui.Gradient.radial(
          rect.center,
          rect.width / 2,
          [
            color,
            color.withValues(alpha: color.a * .55),
            color.withValues(alpha: 0),
          ],
          [0, .5, 1],
        ),
    );
    blob(shadow, const ui.Color(0xFF2B1F5C));
    blob(flash, const ui.Color(0xFFFFFFFF));
    final picture = recorder.endRecording();
    final image = await picture.toImage(size, size);
    picture.dispose();
    spheres.dispose();
    return MaterialAtlas._(image);
  }

  static Future<ui.Image> _spheres() {
    const height = 384;
    final pixels = Uint8List(size * height * 4);
    for (final material in Material3.values) {
      final middle = center(material);
      final left = (middle.x - cell / 2).round();
      final top = (middle.y - cell / 2).round();
      for (var py = 0; py < cell; py++) {
        for (var px = 0; px < cell; px++) {
          var x = (px + .5 - cell / 2) / sphereRadius;
          var y = -(py + .5 - cell / 2) / sphereRadius;
          final length = math.sqrt(x * x + y * y);
          if (length > .999) {
            x *= .999 / length;
            y *= .999 / length;
          }
          final z = math.sqrt(math.max(0, 1 - x * x - y * y));
          _shade(
            material,
            x,
            y,
            z,
            pixels,
            ((top + py) * size + left + px) * 4,
          );
        }
      }
    }
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      pixels,
      size,
      height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }

  static double _smooth(double from, double to, double value) {
    final t = ((value - from) / (to - from)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  static void _shade(
    Material3 material,
    double x,
    double y,
    double z,
    Uint8List out,
    int offset,
  ) {
    final base = [
      (material.argb >> 16 & 255) / 255,
      (material.argb >> 8 & 255) / 255,
      (material.argb & 255) / 255,
    ];
    // Sun from the upper left, sky from above, warm bounce from below.
    final sun = x * -.46 + y * .70 + z * .55;
    final lit = _smooth(-.45, .85, sun);
    final sky = _smooth(-.2, 1, y);
    final bounce = _smooth(.1, 1, -y);
    final rim = math.pow(1 - z, 2.6) * (.35 + .65 * _smooth(-.6, .6, y));
    // Half vector between the sun and the viewer.
    final glint = math.max(0.0, x * -.26 + y * .398 + z * .88);
    final sharp = _smooth(.955, .985, glint) * .85 * material.gloss;
    final broad = math.pow(glint, 14) * .30 * material.gloss;
    // Pip stays warm in the shade; everything else turns violet.
    final shadeTint = material == Material3.seed
        ? const [.94, .68, .46]
        : const [.50, .42, .74];
    const skyTint = [.62, .86, 1.0];
    const bounceTint = [1.0, .84, .52];
    for (var i = 0; i < 3; i++) {
      final shadow = base[i] * (shadeTint[i] * .72 + .22);
      final light = base[i] * 1.06 + .02;
      var value = shadow + (light - shadow) * lit;
      value += base[i] * skyTint[i] * sky * .07;
      value += base[i] * bounceTint[i] * bounce * .20;
      value += skyTint[i] * rim * .34;
      value += broad;
      value = value + (1 - value) * sharp;
      out[offset + i] = (value.clamp(0.0, 1.0) * 255).round();
    }
    out[offset + 3] = 255;
  }

  void dispose() => image.dispose();
}
