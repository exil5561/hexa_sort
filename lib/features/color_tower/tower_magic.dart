import 'dart:math' as math;
import 'dart:ui';

import 'color_tower.dart';

final _star = Path()
  ..moveTo(0, -1)
  ..quadraticBezierTo(.08, -.1, .8, 0)
  ..quadraticBezierTo(.08, .1, 0, 1)
  ..quadraticBezierTo(-.08, .1, -.8, 0)
  ..quadraticBezierTo(-.08, -.1, 0, -1);

void _spark(Canvas canvas, Offset position, double radius, Paint paint) {
  canvas
    ..save()
    ..translate(position.dx, position.dy)
    ..scale(radius)
    ..drawPath(_star, paint)
    ..restore();
}

void paintStarlight(Canvas canvas, Size size, double time) {
  final paint = Paint()..color = const Color(0xCCFFFAD4);
  for (var i = 0; i < 65; i++) {
    final at = Offset(
      size.width * ((i * .618) % 1),
      size.height * ((i * i * .0371) % .8),
    );
    final pulse = 1 + .45 * math.sin(i + time * 2);
    if (i % 4 == 0) {
      _spark(canvas, at, pulse * 5, paint);
    } else {
      canvas.drawCircle(at, pulse, paint);
    }
  }
}

/// A moving circle of light tied to the Gloom's actual height.
void paintEnchantment(
  Canvas canvas,
  Offset center,
  double radius,
  double time,
  double jolt,
  TowerCountdown countdown,
) {
  final r = radius * (1 + .11 * jolt + .12 * countdown.pulse);
  canvas
    ..save()
    ..translate(center.dx, center.dy)
    ..drawCircle(
      Offset.zero,
      r * 1.55,
      Paint()
        ..shader = Gradient.radial(
          Offset.zero,
          r * 1.55,
          countdown.urgent
              ? const [Color(0xFFFFDC66), Color(0xFFFF4D48), Color(0x00FF5C44)]
              : const [Color(0xFFFFEEAF), Color(0xEEFFACFF), Color(0x0089CBFF)],
          const [.34, .49, 1],
        ),
    );
  final line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.3
    ..color = const Color(0xCAFFF6BA);
  canvas
    ..drawCircle(Offset.zero, r, line)
    ..drawCircle(Offset.zero, r * .94, line..color = const Color(0x80FFFFFF))
    ..rotate(time * .18 + (countdown.urgent ? (10 - countdown.left) * .6 : 0));
  final dot = Paint()..color = const Color(0xFFFFF1A1);
  for (var i = 0; i < 24; i++) {
    final p = Offset(r, 0);
    if (i % 4 == 0) {
      _spark(canvas, p, r * .13, dot);
    } else {
      canvas.drawCircle(p, 1.9, dot);
    }
    canvas.rotate(math.pi / 12);
  }
  canvas.restore();
}

/// Project the rounded rim onto the tilted face, including on side columns.
void paintTileGlow(
  Canvas canvas,
  double time,
  Offset Function(double, double) project,
) {
  final path = Path();
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3;
    for (var j = -2; j <= 2; j++) {
      final b = a + j * math.pi / 12;
      final p = project(
        .68 * math.cos(a) + .26 * math.cos(b),
        .68 * math.sin(a) + .26 * math.sin(b),
      );
      if (i == 0 && j == -2) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
  }
  path.close();
  final pulse = math.sin(time * 5);
  final rim = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;
  canvas
    ..drawPath(
      path,
      rim
        ..strokeWidth = 10 + 3 * pulse
        ..color = const Color(0x65FFAC1A),
    )
    ..drawPath(
      path,
      rim
        ..strokeWidth = 6 + pulse
        ..color = const Color(0xFFFFBE28),
    )
    ..drawPath(
      path,
      rim
        ..strokeWidth = 3
        ..color = const Color(0xFFFFFBDD),
    );
  _spark(
    canvas,
    project(-.53, .73),
    8 + pulse * 3,
    Paint()..color = const Color(0xFFFFFFFF),
  );
}

final _glove = Path()
  ..moveTo(-5, 26)
  ..lineTo(-5, 5)
  ..cubicTo(-5, -2, 5, -2, 5, 5)
  ..lineTo(5, 18)
  ..cubicTo(6, 13, 14, 14, 14, 19)
  ..cubicTo(16, 15, 23, 17, 23, 22)
  ..cubicTo(25, 19, 32, 21, 32, 27)
  ..quadraticBezierTo(33, 39, 27, 47)
  ..lineTo(3, 47)
  ..cubicTo(-2, 44, -13, 31, -15, 27)
  ..cubicTo(-17, 21, -10, 19, -5, 26)
  ..close();

void paintTap(Canvas canvas, Offset target, double unit, double time) {
  final t = (time * .85) % 1;
  final lift = math.pow(math.sin(t * math.pi), 2).toDouble();
  final edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 3
    ..color = const Color(0xFFFFFFFF).withValues(alpha: 1 - t);
  canvas
    ..save()
    ..translate(target.dx, target.dy + unit * .18)
    ..scale((unit / 37).clamp(.85, 1.55))
    ..drawCircle(Offset.zero, 5 + 23 * t, edge)
    ..translate(lift * 5, lift * 8)
    ..rotate(-.42)
    ..drawPath(
      _glove.shift(const Offset(0, 3)),
      Paint()..color = const Color(0x66311268),
    )
    ..drawPath(_glove, Paint()..color = const Color(0xFFFFFFFF))
    ..drawPath(_glove, edge..color = const Color(0xFF391D78));
  final cuff = RRect.fromLTRBR(0, 43, 30, 54, const Radius.circular(5));
  canvas
    ..drawRRect(cuff, Paint()..color = const Color(0xFFFFCE37))
    ..drawRRect(cuff, edge)
    ..restore();
}
