import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../shared/graphics/hex_path.dart';
import '../../domain/tile_model.dart';
import 'nature_symbol_renderer.dart';

/// Pre-rendered candy-glass tiles.
///
/// A full board can show over two hundred layers, so each colour is painted
/// once with all of its bevels and reused as a texture. Until the texture is
/// ready the recorded picture is drawn directly, which looks identical.
class TileArt {
  TileArt({required this.pixelRatio, this.highContrast = false});

  final double pixelRatio;
  final bool highContrast;
  final Map<(TileColorType, bool, int), _Sprite> _sprites = {};
  final Map<int, _Sprite> _shadows = {};
  ui.Image? petal;
  bool _disposed = false;

  /// Height of one layer relative to the tile radius.
  static const layerHeight = .19;

  void prepare(Iterable<TileColorType> colors, double radius) {
    for (final color in colors) {
      _sprite(color, radius, symbol: false);
      _sprite(color, radius, symbol: true);
    }
    _shadow(radius);
    _preparePetal();
  }

  /// Draws a tile whose top face is centred on [center].
  void draw(
    Canvas canvas,
    TileColorType color,
    Offset center,
    double radius, {
    bool symbol = false,
    double opacity = 1,
  }) => _sprite(color, radius, symbol: symbol).draw(canvas, center, opacity);

  void drawShadow(Canvas canvas, Offset center, double radius) =>
      _shadow(radius).draw(canvas, center, 1);

  _Sprite _sprite(TileColorType color, double radius, {required bool symbol}) =>
      _sprites.putIfAbsent((color, symbol, (radius * 10).round()), () {
        final bounds = Rect.fromLTRB(
          -radius,
          -radius,
          radius,
          radius * (1 + layerHeight * 1.6),
        ).inflate(2);
        return _record(bounds, (canvas) {
          _paintTile(canvas, Color(color.argb), radius);
          if (symbol) {
            canvas.save();
            canvas.scale(1, .92);
            drawNatureSymbol(
              canvas,
              center: Offset(0, -radius * .02),
              size: radius * (highContrast ? 1.0 : .88),
              type: color,
              highContrast: highContrast,
            );
            canvas.restore();
          }
        });
      });

  _Sprite _shadow(double radius) =>
      _shadows.putIfAbsent((radius * 10).round(), () {
        final bounds = Rect.fromCenter(
          center: Offset.zero,
          width: radius * 3,
          height: radius * 2.6,
        );
        return _record(bounds, (canvas) {
          canvas.drawPath(
            roundedHex(radius * 1.02).shift(Offset(radius * .06, radius * .1)),
            Paint()
              ..color = const Color(0x7A1B2348)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * .14),
          );
        });
      });

  _Sprite _record(Rect bounds, void Function(Canvas canvas) paint) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    paint(canvas);
    final sprite = _Sprite(recorder.endRecording(), bounds);
    _rasterize(sprite);
    return sprite;
  }

  Future<void> _rasterize(_Sprite sprite) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..scale(pixelRatio)
      ..translate(-sprite.bounds.left, -sprite.bounds.top)
      ..drawPicture(sprite.picture);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (sprite.bounds.width * pixelRatio).ceil(),
      (sprite.bounds.height * pixelRatio).ceil(),
    );
    picture.dispose();
    if (_disposed) {
      image.dispose();
    } else {
      sprite.image = image;
    }
  }

  Future<void> _preparePetal() async {
    if (petal != null) return;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..translate(16, 16);
    final path = Path()
      ..moveTo(0, -14)
      ..cubicTo(12, -9, 10, 9, 0, 14)
      ..cubicTo(-10, 9, -12, -9, 0, -14)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFD8D8D8)],
        ).createShader(const Rect.fromLTWH(-12, -14, 24, 28)),
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(32, 32);
    picture.dispose();
    if (_disposed || petal != null) {
      image.dispose();
    } else {
      petal = image;
    }
  }

  void _paintTile(Canvas canvas, Color base, double radius) {
    // The exposed side is a complete rounded bevel on every layer. Highlights
    // follow the edge of the hex even when the rest of its face is covered.
    final face = roundedHex(radius, corner: .28);
    final depth = radius * layerHeight;
    final width = radius * .87;
    final hsl = HSLColor.fromColor(base);
    Color light(double delta) =>
        hsl.withLightness((hsl.lightness + delta).clamp(0, 1)).toColor();
    final dark = Color.lerp(light(-.16), const Color(0xff180055), .29)!;
    final edge = Rect.fromLTRB(-width, 0, width, 1);
    final faceRect = Rect.fromCircle(center: Offset.zero, radius: radius);
    final paint = Paint();
    void layer(double dy, List<Color> colors) {
      paint.shader = LinearGradient(
        colors: colors,
        stops: const [0, .055, .18, .44, .51, .63, .93, 1],
      ).createShader(edge);
      canvas.drawPath(face.shift(Offset(0, dy * depth)), paint);
    }

    layer(1.08, [dark, dark, dark, dark, dark, dark, dark, dark]);
    layer(.91, [
      dark,
      light(-.08),
      base,
      light(-.04),
      light(-.11),
      dark,
      light(-.1),
      dark,
    ]);
    layer(.71, [
      light(-.07),
      light(.09),
      base,
      base,
      light(-.05),
      light(-.10),
      light(-.04),
      dark,
    ]);
    layer(.28, [
      base,
      light(.17),
      light(.07),
      light(.05),
      base,
      light(-.05),
      base,
      light(-.09),
    ]);
    paint.shader = RadialGradient(
      center: const Alignment(-.48, -.84),
      radius: 1.1,
      colors: [light(.18), light(.03), base, light(-.075)],
      stops: const [0, .4, .78, 1],
    ).createShader(faceRect);
    canvas.drawPath(face, paint);
    final bevel = roundedHex(radius * .958, corner: .29);
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * .061
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xffffffff),
          Color(0xafffffff),
          Color(0x38ffffff),
          Color(0xcfffffff),
        ],
        stops: [0, .28, .65, 1],
      ).createShader(faceRect);
    canvas.drawPath(bevel, paint);
    paint
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [light(.09), base, light(.03)],
      ).createShader(faceRect);
    canvas.drawPath(roundedHex(radius * .868, corner: .28), paint);
    canvas.save();
    canvas.clipPath(roundedHex(radius * .9, corner: .26));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-radius * .36, -radius * .65),
        width: radius * 1.6,
        height: radius * .86,
      ),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x80ffffff), Color(0x09ffffff)],
        ).createShader(Rect.fromLTRB(-radius, -radius, radius, -radius * .15)),
    );
    canvas.restore();
    canvas.drawCircle(
      Offset(-radius * .68, -radius * .425),
      radius * .055,
      Paint()..color = const Color(0xe6ffffff),
    );

    if (highContrast) {
      canvas.drawPath(
        face,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.5, radius * .06)
          ..color = const Color(0xFF1B2146),
      );
    }
  }

  void dispose() {
    _disposed = true;
    for (final sprite in [..._sprites.values, ..._shadows.values]) {
      sprite.dispose();
    }
    _sprites.clear();
    _shadows.clear();
    petal?.dispose();
    petal = null;
  }
}

class _Sprite {
  _Sprite(this.picture, this.bounds);

  final ui.Picture picture;
  final Rect bounds;
  ui.Image? image;

  void draw(Canvas canvas, Offset center, double opacity) {
    final texture = image;
    if (texture == null) {
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..drawPicture(picture)
        ..restore();
      return;
    }
    canvas.drawImageRect(
      texture,
      Offset.zero & Size(texture.width.toDouble(), texture.height.toDouble()),
      bounds.shift(center),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(255, 255, 255, opacity.clamp(0, 1)),
    );
  }

  void dispose() {
    picture.dispose();
    image?.dispose();
  }
}
