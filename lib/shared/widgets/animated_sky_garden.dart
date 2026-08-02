import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/bloom_theme.dart';

class AnimatedSkyGarden extends StatefulWidget {
  const AnimatedSkyGarden({super.key, this.reducedMotion = false, this.child});

  final bool reducedMotion;
  final Widget? child;

  @override
  State<AnimatedSkyGarden> createState() => _AnimatedSkyGardenState();
}

class _AnimatedSkyGardenState extends State<AnimatedSkyGarden>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) => CustomPaint(
      painter: _SkyGardenPainter(widget.reducedMotion ? 0 : _controller.value),
      child: SizedBox.expand(child: child),
    ),
  );
}

class _SkyGardenPainter extends CustomPainter {
  const _SkyGardenPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            BloomColors.skyTop,
            Color(0xFFB8E6F4),
            BloomColors.skyBottom,
          ],
          stops: [0, .56, 1],
        ).createShader(rect),
    );
    final sun = Offset(size.width * .83, size.height * .13);
    canvas.drawCircle(
      sun,
      size.width * .25,
      Paint()..color = const Color(0x26FFF7C0),
    );
    canvas.drawCircle(
      sun,
      size.width * .11,
      Paint()..color = const Color(0x4DFFF9D6),
    );

    for (var index = 0; index < 6; index++) {
      final speed = .18 + index * .035;
      final x = ((index * .23 + progress * speed) % 1.35 - .18) * size.width;
      final y = size.height * (.12 + (index % 3) * .16);
      _cloud(
        canvas,
        Offset(x, y),
        24 + (index % 2) * 11,
        .34 + (index % 3) * .09,
      );
    }
    _island(
      canvas,
      Offset(size.width * .05, size.height * .73),
      size.width * .23,
      -0.08,
    );
    _island(
      canvas,
      Offset(size.width * .78, size.height * .62),
      size.width * .30,
      0.07,
    );
    _island(
      canvas,
      Offset(size.width * .23, size.height * .94),
      size.width * .34,
      0.02,
    );

    final seed = math.Random(42);
    for (var i = 0; i < 24; i++) {
      final baseX = seed.nextDouble();
      final drift = math.sin(progress * math.pi * 2 + i) * .015;
      final x = (baseX + drift) * size.width;
      final y =
          ((seed.nextDouble() - progress * (.04 + i % 4 * .008)) % 1) *
          size.height;
      final radius = 1.2 + seed.nextDouble() * 2.2;
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()
          ..color = i.isEven
              ? const Color(0xA6FFF5A8)
              : const Color(0x80FFFFFF),
      );
    }
    _balloon(
      canvas,
      Offset(
        size.width * (.13 + math.sin(progress * math.pi * 2) * .012),
        size.height * .29,
      ),
    );
    _butterfly(
      canvas,
      Offset(
        size.width * .79,
        size.height * (.34 + math.sin(progress * math.pi * 2) * .012),
      ),
    );
  }

  void _cloud(Canvas canvas, Offset center, double radius, double opacity) {
    final paint = Paint()..color = Colors.white.withValues(alpha: opacity);
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: radius * 3.2,
        height: radius * 1.15,
      ),
      paint,
    );
    canvas.drawCircle(
      center.translate(-radius * .65, -radius * .3),
      radius * .65,
      paint,
    );
    canvas.drawCircle(
      center.translate(radius * .2, -radius * .5),
      radius * .9,
      paint,
    );
    canvas.drawCircle(
      center.translate(radius * .9, -radius * .2),
      radius * .55,
      paint,
    );
  }

  void _island(Canvas canvas, Offset center, double width, double bob) {
    final y = center.dy + math.sin(progress * math.pi * 2 + bob * 10) * 5;
    final top = Rect.fromCenter(
      center: Offset(center.dx, y),
      width: width,
      height: width * .24,
    );
    canvas.drawOval(
      top.translate(0, width * .12),
      Paint()..color = const Color(0x330F5C79),
    );
    final stone = Path()
      ..moveTo(center.dx - width / 2, y)
      ..quadraticBezierTo(center.dx, y + width * .72, center.dx + width / 2, y)
      ..close();
    canvas.drawPath(stone, Paint()..color = const Color(0xFFB7A7C5));
    canvas.drawOval(top, Paint()..color = const Color(0xFF74D89D));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, y - width * .035),
        width: width * .88,
        height: width * .16,
      ),
      Paint()..color = const Color(0xFFAAF0B9),
    );
  }

  void _balloon(Canvas canvas, Offset center) {
    canvas.drawLine(
      center.translate(0, 10),
      center.translate(0, 37),
      Paint()..color = const Color(0x66FFFFFF),
    );
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 14, height: 20),
      Paint()..color = BloomColors.coral.withValues(alpha: .62),
    );
  }

  void _butterfly(Canvas canvas, Offset center) {
    final paint = Paint()..color = BloomColors.lemon.withValues(alpha: .75);
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(-4, 0), width: 8, height: 5),
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(4, 0), width: 8, height: 5),
      paint,
    );
    canvas.drawCircle(
      center,
      1.5,
      Paint()..color = BloomColors.ink.withValues(alpha: .55),
    );
  }

  @override
  bool shouldRepaint(_SkyGardenPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
