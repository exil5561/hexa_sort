import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

enum KoiPattern { kohaku, gold, showa, pearl }

/// Local coordinates follow the spine, with the nose pointing along +X.
void drawKoi(
  Canvas canvas,
  Offset center,
  double angle,
  double scale,
  KoiPattern pattern,
  double phase,
  double depth,
  double lift,
) {
  final dim = depth * (1 - lift);
  final alpha = .99 - dim * .32;
  final size = scale * (1.12 - .13 * dim + .2 * lift);
  Color tint(int rgb, [double opacity = 1]) =>
      Color(rgb).withValues(alpha: alpha * opacity);
  final tail = 6 * math.sin(phase);
  final tip = tail + 6 * math.sin(phase - 1.25);
  canvas
    ..save()
    ..translate(center.dx, center.dy)
    ..scale(size)
    ..save()
    ..translate(-3, 6 + 5 * dim)
    ..rotate(angle)
    ..drawOval(
      const Rect.fromLTWH(-19, -5, 38, 10),
      Paint()
        ..color = tint(0xff104945, .24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    )
    ..restore()
    ..translate(0, -32 * lift)
    ..rotate(angle + .045 * math.sin(phase + 1.4));

  final paint = Paint()..color = tint(0xfffff2d0, .67);
  final fin = Path()
    ..moveTo(-13, tail - 1.5)
    ..quadraticBezierTo(-19, tail - 2, -29, tip - 7)
    ..quadraticBezierTo(-28, tip - 3, -25, tip)
    ..quadraticBezierTo(-29, tip + 5, -29, tip + 7)
    ..quadraticBezierTo(-21, tail + 3, -13, tail + 1.5)
    ..close();
  canvas.drawPath(fin, paint);
  for (final side in [-1.0, 1.0]) {
    canvas.save();
    canvas.scale(1, side);
    final flap = 2 * math.sin(phase * .67 + side);
    canvas.drawPath(
      Path()
        ..moveTo(10, 3)
        ..quadraticBezierTo(8, 10 + flap, -1, 11 + flap)
        ..quadraticBezierTo(-4, 9, 2, 4)
        ..close(),
      paint,
    );
    canvas.restore();
  }

  final body = Path()
    ..moveTo(23, 0)
    ..cubicTo(22, -6, 12, -8, 4, -7)
    ..cubicTo(-5, -6, -11, tail - 2, -17, tail - 1.4)
    ..lineTo(-17, tail + 1.4)
    ..cubicTo(-11, tail + 2, -5, 6, 4, 7)
    ..cubicTo(12, 8, 22, 6, 23, 0)
    ..close();
  final gold = pattern == KoiPattern.gold;
  paint.color = Colors.white;
  paint.shader = ui.Gradient.linear(
    const Offset(0, -7),
    const Offset(0, 7),
    [
      tint(gold ? 0xffffad28 : 0xfff9d7a2),
      tint(gold ? 0xffffec92 : 0xfffffff5),
      tint(gold ? 0xffdf7015 : 0xffb4c1b3),
    ],
    const [0, .4, 1],
  );
  canvas.drawPath(body, paint);
  paint.shader = null;
  canvas.save();
  canvas.clipPath(body);
  paint.color = tint(switch (pattern) {
    KoiPattern.pearl => 0xff7999b1,
    KoiPattern.gold => 0xfff68408,
    _ => 0xffff4200,
  });
  canvas.drawOval(const Rect.fromLTWH(11, -5, 9, 9), paint);
  canvas.drawPath(
    Path()
      ..moveTo(-9, tail * .6)
      ..quadraticBezierTo(-1, -1, -3, -7)
      ..quadraticBezierTo(10, -8, 7, -3)
      ..cubicTo(4, 5, -4, 2, -6, 7)
      ..close(),
    paint,
  );
  if (pattern == KoiPattern.showa) {
    paint.color = tint(0xff293144);
    canvas.drawCircle(const Offset(9, 5), 4, paint);
    canvas.drawCircle(Offset(-8, tail * .5 - 2), 3.5, paint);
  }
  canvas.drawOval(
    const Rect.fromLTWH(1, -2.8, 13, 1.8),
    paint..color = tint(0xffffffff, .57),
  );
  for (final y in [-3.6, 3.6]) {
    canvas.drawCircle(Offset(18, y), 1, paint..color = tint(0xff3d2d2b));
  }
  canvas
    ..restore()
    ..restore();
}

void drawRipple(Canvas canvas, Offset center, double age, bool splash) {
  final paint = Paint()..style = PaintingStyle.stroke;
  for (var i = 0; i < 2; i++) {
    final t = (age - .21 * i) / 1.09;
    if (t < 0 || t > 1) continue;
    final radius = 5 + (splash ? 53 : 36) * (1 - (1 - t) * (1 - t));
    paint
      ..strokeWidth = 1.35 - t
      ..color = Colors.white.withValues(alpha: (1 - t) * (splash ? .8 : .53));
    canvas.drawOval(
      Rect.fromCenter(center: center, width: radius * 2, height: radius * 1.22),
      paint,
    );
  }
  if (!splash || age > .48) return;
  paint.style = PaintingStyle.fill;
  final t = age / .48;
  for (var i = 0; i < 9; i++) {
    final p = Offset.fromDirection(i * 2.4, (23 + 4 * (i % 4)) * t);
    canvas.drawCircle(
      center + Offset(p.dx, p.dy * .55 - 84 * t * (1 - t)),
      2 * (1 - t),
      paint,
    );
  }
}

void drawWaterLilies(Canvas canvas, Rect area) {
  void pad(double x, double y, double r, double angle) {
    canvas
      ..save()
      ..translate(x, y)
      ..scale(r, r * .83)
      ..rotate(angle);
    final leaf = Path()
      ..moveTo(.05, 0)
      ..arcTo(const Rect.fromLTWH(-1, -1, 2, 2), .16, 2 * math.pi - .32, false)
      ..close();
    final paint = Paint()
      ..color = const Color(0x55244b32)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, .11);
    canvas.drawPath(
      leaf.shift(Offset(.18 * math.sin(angle), .18 * math.cos(angle))),
      paint,
    );
    paint
      ..maskFilter = null
      ..color = Colors.white
      ..shader = ui.Gradient.radial(
        const Offset(.2, -.17),
        1.25,
        const [Color(0xff124798), Color(0xff00acb7), Color(0xff74faf1)],
        const [0, .86, 1],
      );
    canvas.drawPath(leaf, paint);
    paint
      ..shader = null
      ..color = const Color(0x5030fff5)
      ..strokeWidth = .014;
    for (var i = 1; i < 15; i++) {
      canvas.drawLine(
        Offset.zero,
        Offset.fromDirection(i * math.pi / 7.5, .94),
        paint,
      );
    }
    canvas.restore();
  }

  final w = area.width;
  final r = (w * .105).clamp(26.0, 52.0);
  pad(0, area.top + 26, r, -.42);
  pad(w - 5, area.bottom - 34, r * 1.14, 3.38);
  pad(2, area.top + 9, r * .85, .48);
  canvas
    ..save()
    ..translate(r * .47, area.top + 16)
    ..scale(r * .73, r * .61);
  final paint = Paint();
  final petal = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(-.4, -.52, 0, -1)
    ..quadraticBezierTo(.4, -.52, 0, 0);
  for (var layer = 0; layer < 2; layer++) {
    paint.shader = ui.Gradient.linear(
      Offset.zero,
      const Offset(0, -1),
      const [Color(0xfffe166d), Color(0xffff71a3), Color(0xfffff6db)],
      const [0, .58, 1],
    );
    for (var i = 0; i < 10; i++) {
      canvas
        ..rotate(math.pi / 5)
        ..drawPath(petal, paint);
    }
    canvas
      ..rotate(math.pi / 10)
      ..scale(.71);
  }
  paint
    ..shader = null
    ..color = const Color(0xffffce52);
  canvas.drawCircle(Offset.zero, .43, paint);
  canvas.restore();
}
