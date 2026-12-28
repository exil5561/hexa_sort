import 'dart:math' as math;
import 'dart:ui';

import '../../domain/tile_model.dart';

void drawNatureSymbol(
  Canvas canvas, {
  required Offset center,
  required double size,
  required TileColorType type,
  bool highContrast = false,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  final shadow = Paint()
    ..color = highContrast ? const Color(0xB3FFFFFF) : const Color(0x4D0E3150);
  final face = Paint()
    ..color = highContrast ? const Color(0xFF1B2146) : const Color(0xF2FFFFFF);
  final highlight = Paint()
    ..color = const Color(0xB8FFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(1.1, size * .07)
    ..strokeCap = StrokeCap.round;

  void embossed(void Function(Paint paint, Offset offset) draw) {
    draw(shadow, Offset(0, size * .075));
    draw(face, Offset.zero);
  }

  switch (type) {
    case TileColorType.coral || TileColorType.pink:
      void flower(Paint paint, Offset offset) {
        for (var index = 0; index < 5; index++) {
          final angle = -math.pi / 2 + index * math.pi * 2 / 5;
          final petalCenter =
              offset + Offset(math.cos(angle), math.sin(angle)) * (size * .24);
          canvas.save();
          canvas.translate(petalCenter.dx, petalCenter.dy);
          canvas.rotate(angle + math.pi / 2);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: size * .31,
              height: size * .46,
            ),
            paint,
          );
          canvas.restore();
        }
        canvas.drawCircle(offset, size * .15, paint);
      }

      embossed(flower);
      canvas.drawCircle(Offset(0, -size * .035), size * .07, highlight);
    case TileColorType.aqua:
      Path drop(Offset offset) => Path()
        ..moveTo(offset.dx, offset.dy - size * .48)
        ..cubicTo(
          offset.dx - size * .1,
          offset.dy - size * .23,
          offset.dx - size * .34,
          offset.dy,
          offset.dx - size * .3,
          offset.dy + size * .2,
        )
        ..cubicTo(
          offset.dx - size * .24,
          offset.dy + size * .5,
          offset.dx + size * .24,
          offset.dy + size * .5,
          offset.dx + size * .3,
          offset.dy + size * .2,
        )
        ..cubicTo(
          offset.dx + size * .34,
          offset.dy,
          offset.dx + size * .1,
          offset.dy - size * .23,
          offset.dx,
          offset.dy - size * .48,
        )
        ..close();
      canvas.drawPath(drop(Offset(0, size * .075)), shadow);
      canvas.drawPath(drop(Offset.zero), face);
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(-2, 1), radius: size * .18),
        math.pi,
        math.pi * .52,
        false,
        highlight,
      );
    case TileColorType.lemon:
      void sunBloom(Paint paint, Offset offset) {
        for (var index = 0; index < 8; index++) {
          final angle = index * math.pi / 4;
          final petal =
              offset + Offset(math.cos(angle), math.sin(angle)) * (size * .33);
          canvas.drawCircle(petal, size * .105, paint);
        }
        canvas.drawCircle(offset, size * .27, paint);
      }

      embossed(sunBloom);
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: size * .18),
        math.pi * 1.05,
        math.pi * .7,
        false,
        highlight,
      );
    case TileColorType.lavender:
      void seed(Paint paint, Offset offset) {
        canvas.save();
        canvas.translate(offset.dx, offset.dy + size * .05);
        canvas.rotate(-.38);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: size * .45,
            height: size * .75,
          ),
          paint,
        );
        canvas.restore();
        canvas.drawCircle(
          offset + Offset(size * .28, -size * .29),
          size * .075,
          paint,
        );
      }

      embossed(seed);
      canvas.drawLine(
        Offset(-size * .07, -size * .12),
        Offset(size * .08, size * .2),
        highlight,
      );
    case TileColorType.mint:
      Path leaf(Offset offset) => Path()
        ..moveTo(offset.dx - size * .38, offset.dy + size * .3)
        ..cubicTo(
          offset.dx - size * .34,
          offset.dy - size * .34,
          offset.dx + size * .22,
          offset.dy - size * .46,
          offset.dx + size * .4,
          offset.dy - size * .36,
        )
        ..cubicTo(
          offset.dx + size * .32,
          offset.dy + size * .16,
          offset.dx,
          offset.dy + size * .42,
          offset.dx - size * .38,
          offset.dy + size * .3,
        )
        ..close();
      canvas.drawPath(leaf(Offset(0, size * .075)), shadow);
      canvas.drawPath(leaf(Offset.zero), face);
      canvas.drawLine(
        Offset(-size * .25, size * .23),
        Offset(size * .26, -size * .27),
        highlight,
      );
    case TileColorType.orange:
      void butterfly(Paint paint, Offset offset) {
        for (final x in [-1.0, 1.0]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: offset + Offset(x * size * .22, -size * .12),
              width: size * .34,
              height: size * .42,
            ),
            paint,
          );
          canvas.drawOval(
            Rect.fromCenter(
              center: offset + Offset(x * size * .18, size * .2),
              width: size * .27,
              height: size * .3,
            ),
            paint,
          );
        }
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: offset,
              width: size * .12,
              height: size * .62,
            ),
            Radius.circular(size * .08),
          ),
          paint,
        );
      }

      embossed(butterfly);
      canvas.drawLine(Offset(0, -size * .22), Offset(0, size * .18), highlight);
  }
  canvas.restore();
}
