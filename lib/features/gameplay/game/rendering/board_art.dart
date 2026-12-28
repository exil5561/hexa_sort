import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import '../../../../shared/graphics/hex_path.dart';
import 'board_skin.dart';

/// The bed is recorded once per layout. Its silhouette follows the active cells,
/// including holes, so every level can use the same lighting and edge treatment.
void paintBed(Canvas canvas, List<Offset> centers, double r, BoardSkin skin) {
  final crystal = skin.crystal;
  final shape = roundedHex(r * 1.12, corner: .255);
  final outline = Path();
  for (final p in centers) {
    outline.addPath(shape, p);
  }
  final bounds = outline.getBounds();
  final deep = outline.shift(Offset(0, r * .5));
  final paint = Paint();
  canvas.drawPath(
    deep.shift(Offset(0, r * .34)),
    Paint()
      ..color = const Color(0x85061446)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .27),
  );
  canvas.drawPath(
    deep,
    paint
      ..shader = LinearGradient(
        colors: [skin.soil, skin.soilDark, skin.soil, skin.soilDark, skin.soil],
      ).createShader(bounds),
  );
  // Triangular facets catch different light on the submerged edge.
  canvas.save();
  canvas.clipPath(deep);
  final random = math.Random(21);
  for (final p in centers) {
    final a = p.translate(-r * .97, r * .93);
    final b = p.translate(0, r * 1.48);
    final c = p.translate(r * .97, r * .93);
    final apex = p.translate(r * (random.nextDouble() - .5), r * .61);
    for (final (i, j) in [
      (a, b),
      (b, c),
      (c, c.translate(0, -r)),
      (a, a.translate(0, -r)),
    ]) {
      final color = Color.lerp(skin.soil, skin.soilDark, random.nextDouble())!;
      canvas.drawPath(
        Path()..addPolygon([apex, i, j], true),
        Paint()
          ..shader = ui.Gradient.linear(apex, i, [
            Color.lerp(color, Colors.white, crystal ? .38 : .17)!,
            color,
          ]),
      );
    }
  }
  canvas.restore();
  canvas.drawPath(
    outline.shift(Offset(0, r * .14)),
    Paint()..color = skin.soil,
  );
  canvas.drawPath(
    outline.shift(Offset(0, r * .07)),
    Paint()..color = skin.topEdge,
  );
  canvas.drawPath(
    outline,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [skin.topEdge, skin.top, Color.lerp(skin.top, skin.soil, .28)!],
        stops: const [0, .16, 1],
      ).createShader(bounds),
  );

  final socket = roundedHex(r * .962, corner: .215);
  final cell = Rect.fromCircle(center: Offset.zero, radius: r);
  for (final p in centers) {
    canvas
      ..save()
      ..translate(p.dx, p.dy);
    canvas.drawPath(
      roundedHex(r * 1.028, corner: .235),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xffffffff), Color(0x60ffffff), Color(0xfff5f6ff)],
        ).createShader(cell),
    );
    canvas.drawPath(
      socket,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(skin.cellDeep, skin.soil, .28)!,
            skin.cellDeep,
            skin.cell,
          ],
          stops: const [0, .22, 1],
        ).createShader(cell),
    );
    canvas.drawPath(
      roundedHex(r * .88, corner: .205).shift(Offset(0, r * .035)),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(.14, .45),
          radius: .77,
          colors: [
            Color.lerp(skin.cell, Colors.white, .58)!,
            skin.cell,
            skin.cellDeep,
          ],
          stops: const [0, .63, 1],
        ).createShader(cell),
    );
    canvas.drawPath(
      roundedHex(r * .94, corner: .235),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .028
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x4d200f60), Color(0x00ffffff), Color(0xdbffffff)],
        ).createShader(cell),
    );
    canvas.restore();
  }
  // Leave the playable faces clear. Only exposed corners carry decorations.
  final spots = <Offset>[];
  for (final p in centers) {
    for (final side in [-1, 1]) {
      final at = p.translate(r * .81 * side, -r * .49);
      if (centers.any((q) => q != p && (at - q).distance < 1.23 * r) ||
          spots.any((q) => (q - at).distance < r * 2.35)) {
        continue;
      }
      spots.add(at);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..scale(side * r, r);
      if (crystal) {
        _crystals(canvas);
      } else {
        _flowers(canvas);
      }
      canvas.restore();
    }
  }
}

void _crystals(Canvas canvas) {
  for (final (x, angle, s) in [
    (-.11, -.22, .64),
    (.03, .24, 1.0),
    (.16, .82, .61),
  ]) {
    canvas
      ..save()
      ..translate(x, 0)
      ..rotate(angle)
      ..scale(s);
    const tip = Offset(0, -.64),
        left = Offset(-.135, -.44),
        right = Offset(.135, -.44);
    const base = Offset(0, .06), mid = Offset(-.025, -.35);
    final shell = Path()
      ..addPolygon([
        tip,
        right,
        const Offset(.12, -.04),
        base,
        const Offset(-.12, -.04),
        left,
      ], true);
    canvas.drawPath(
      shell,
      Paint()
        ..shader = ui.Gradient.linear(
          tip,
          base,
          const [Color(0xffafffff), Color(0xff00dcff), Color(0xff2841e6)],
          const [0, .5, 1],
        ),
    );
    canvas.drawPath(
      Path()..addPolygon([tip, left, mid], true),
      Paint()..color = Colors.white,
    );
    canvas.drawPath(
      Path()..addPolygon([mid, right, const Offset(.12, -.04), base], true),
      Paint()..color = const Color(0x641633b9),
    );
    canvas.drawPath(
      shell,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .021
        ..color = const Color(0xffaaffff),
    );
    canvas.restore();
  }
}

void _flowers(Canvas canvas) {
  for (var i = 0; i < 6; i++) {
    canvas.rotate(math.pi / 3);
    canvas.drawOval(
      const Rect.fromLTWH(-.085, -.42, .17, .4),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(0, -.42),
          const [Color(0xff23970b), Color(0xffddff23)],
        ),
    );
    canvas.drawOval(
      const Rect.fromLTWH(-.069, -.235, .138, .24),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(0, -.22),
          const [Color(0xffffa8df), Colors.white],
        ),
    );
  }
  canvas.drawCircle(
    Offset.zero,
    .083,
    Paint()..color = const Color(0xffffbd00),
  );
}

void paintTray(Canvas canvas, Rect rect, BoardSkin skin) {
  final glass = skin.crystal;
  final outer = RRect.fromRectAndRadius(rect, const Radius.circular(32));
  final glow = glass ? const Color(0xff6ffaff) : const Color(0xffffdd68);
  canvas.drawRRect(
    outer.shift(const Offset(0, 8)),
    Paint()
      ..color = const Color(0x7007093b)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
  );
  void layer(
    double inset,
    double dy,
    List<Color> colors, {
    bool vertical = true,
  }) {
    canvas.drawRRect(
      outer.deflate(inset).shift(Offset(0, dy)),
      Paint()
        ..shader = LinearGradient(
          begin: vertical ? Alignment.topCenter : Alignment.centerLeft,
          end: vertical ? Alignment.bottomCenter : Alignment.centerRight,
          colors: colors,
        ).createShader(rect),
    );
  }

  layer(
    0,
    7,
    glass
        ? const [
            Color(0xff763cfa),
            Color(0xffd6c9ff),
            Color(0xff7062ff),
            Color(0xffa879ff),
          ]
        : const [Color(0xffbf600d), Color(0xffffad38), Color(0xffc87025)],
    vertical: false,
  );
  layer(0, 2, [Colors.white, glow, Colors.white, glow], vertical: false);
  layer(1.6, 0, [
    Colors.white,
    glow,
    skin.trayDeep,
    glow,
    Colors.white,
  ], vertical: false);
  layer(
    4,
    0,
    glass
        ? [
            const Color(0xff4270e4),
            skin.tray,
            skin.trayDeep,
            const Color(0xff475be3),
          ]
        : const [
            Color(0xffffbb42),
            Color(0xffffe397),
            Color(0xffffce65),
            Color(0xffefa032),
          ],
  );
  canvas.drawRRect(
    outer.deflate(4),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = Colors.white70,
  );
  for (var slot = 0; slot < 3; slot++) {
    final center = Offset(
      rect.left + rect.width * (slot + .5) / 3,
      rect.bottom - 38,
    );
    final hole = Rect.fromCenter(
      center: center,
      width: math.min(93, rect.width * .297),
      height: 56,
    );
    canvas.drawOval(
      hole.inflate(1),
      Paint()
        ..color = glow.withValues(alpha: .78)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawOval(
      hole,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [skin.soilDark, glow, Colors.white],
        ).createShader(hole),
    );
    canvas.drawOval(
      hole.deflate(2),
      Paint()
        ..shader = RadialGradient(
          colors: glass
              ? const [Color(0xff0e195d), Color(0xff0e2c92), Color(0xff5276ff)]
              : const [Color(0xff995116), Color(0xffc46e1e), Color(0xffffb033)],
          stops: const [0, .65, 1],
        ).createShader(hole),
    );
  }
}
