import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart' show CustomPainter;

/// Paints the Gloom, the colour-stealing shadow that Pip is up against.
///
/// [health] runs from 1 to 0 and shrinks the body. [hit] flashes it white.
void paintGloom(
  Canvas canvas, {
  required Offset center,
  required double radius,
  required double time,
  double health = 1,
  double hit = 0,
  bool face = true,
}) {
  final body = radius * (.62 + .38 * health);
  canvas.save();
  canvas.translate(
    center.dx + math.sin(time * 47) * hit * radius * .09,
    center.dy + math.sin(time * 1.7) * radius * .05,
  );

  canvas.drawCircle(
    Offset.zero,
    body * 1.7,
    Paint()
      ..shader = Gradient.radial(
        Offset.zero,
        body * 1.7,
        const [Color(0x9A3B1C73), Color(0x003B1C73)],
        const [.35, 1],
      ),
  );

  // Wisps of smoke that curl up from the crown.
  for (final (side, reach) in const [(-1.0, .62), (1.0, .62), (.15, .8)]) {
    final sway = math.sin(time * 1.9 + side * 2) * body * .12;
    final root = Offset(side * body * .42, -body * .55);
    final tip = root + Offset(side * body * .34 + sway, -body * reach);
    canvas.drawPath(
      Path()
        ..moveTo(root.dx - body * .2, root.dy + body * .12)
        ..quadraticBezierTo(
          root.dx - body * .12 + sway,
          root.dy - body * .34,
          tip.dx,
          tip.dy,
        )
        ..quadraticBezierTo(
          root.dx + body * .28,
          root.dy - body * .22,
          root.dx + body * .22,
          root.dy + body * .12,
        )
        ..close(),
      Paint()..color = const Color(0xFF4A2A86),
    );
  }

  final silhouette = Path();
  const lobes = 84;
  for (var index = 0; index <= lobes; index++) {
    final angle = index / lobes * math.pi * 2;
    final wobble =
        1 +
        math.sin(angle * 3.5 + time * .5).abs() * .16 -
        .06 +
        math.sin(angle * 3 - time * 1.3) * .035;
    final point = Offset(
      math.cos(angle) * body * wobble,
      math.sin(angle) * body * .88 * wobble,
    );
    if (index == 0) {
      silhouette.moveTo(point.dx, point.dy);
    } else {
      silhouette.lineTo(point.dx, point.dy);
    }
  }
  silhouette.close();
  canvas.drawPath(
    silhouette,
    Paint()
      ..shader = Gradient.radial(
        Offset(-body * .3, -body * .45),
        body * 1.7,
        [
          Color.lerp(const Color(0xFF8E66D8), const Color(0xFFFFFFFF), hit)!,
          Color.lerp(const Color(0xFF4A2A86), const Color(0xFFE9D8FF), hit)!,
          Color.lerp(const Color(0xFF1E0F40), const Color(0xFFB79AE8), hit)!,
        ],
        const [0, .45, 1],
      ),
  );
  canvas.drawPath(
    silhouette,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, body * .045)
      ..color = const Color(0x66C9A6FF),
  );

  if (face) _paintFace(canvas, body, time, health, hit);
  canvas.restore();
}

void _paintFace(
  Canvas canvas,
  double body,
  double time,
  double health,
  double hit,
) {
  final blink = math.sin(time * .9) > .985 ? .12 : 1.0;
  final look = Offset(
    math.sin(time * .7) * body * .05,
    math.cos(time * .5) * body * .03,
  );
  for (final side in const [-1.0, 1.0]) {
    canvas.save();
    canvas.translate(side * body * .34, -body * .06);
    canvas.rotate(side * .18);
    final eye = Rect.fromCenter(
      center: Offset.zero,
      width: body * .36,
      height: body * .44 * (hit > .3 ? .3 : blink),
    );
    canvas.drawOval(
      eye.inflate(body * .07),
      Paint()
        ..color = const Color(0x66FFD86B)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, body * .08),
    );
    canvas.drawOval(
      eye,
      Paint()
        ..shader = Gradient.linear(eye.topCenter, eye.bottomCenter, const [
          Color(0xFFFFF6C4),
          Color(0xFFFFB24D),
        ]),
    );
    if (hit <= .3 && blink > .5) {
      canvas.drawOval(
        Rect.fromCenter(center: look, width: body * .11, height: body * .25),
        Paint()..color = const Color(0xFF241042),
      );
    }
    // Angry brow; it relaxes as the Gloom weakens.
    canvas.drawLine(
      Offset(-side * body * .2, -body * (.2 + .06 * (1 - health))),
      Offset(side * body * .2, -body * (.36 - .12 * (1 - health))),
      Paint()
        ..strokeWidth = body * .1
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF1C0D3A),
    );
    canvas.restore();
  }
  final mouth = Path()
    ..moveTo(-body * .3, body * .4)
    ..quadraticBezierTo(
      0,
      body * (.4 + (health > .5 ? .2 : -.12)),
      body * .3,
      body * .4,
    );
  canvas.drawPath(
    mouth,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = body * .075
      ..color = const Color(0xFFFFC766),
  );
}

/// Paints the Gloom in the centre of a widget; [time] counts seconds.
class GloomPainter extends CustomPainter {
  const GloomPainter(this.time, {this.health = 1, this.scale = .3})
    : super(repaint: time);

  final Animation<double> time;
  final double health;

  /// Body radius as a share of the shortest side.
  final double scale;

  @override
  void paint(Canvas canvas, Size size) => paintGloom(
    canvas,
    center: size.center(Offset.zero),
    radius: math.min(size.shortestSide * scale, 110),
    time: time.value,
    health: health,
  );

  @override
  bool shouldRepaint(GloomPainter oldDelegate) => oldDelegate.health != health;
}
