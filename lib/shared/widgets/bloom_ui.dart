import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../app/theme/bloom_theme.dart';
import '../../l10n/app_localizations.dart';
import '../graphics/hex_path.dart';

/// Display text with a soft outline, a vertical gradient and a drop shadow.
class BloomTitle extends StatelessWidget {
  const BloomTitle(
    this.text, {
    super.key,
    this.size = 34,
    this.colors = const [Colors.white, Color(0xFFFFE9A8)],
    this.outline = BloomColors.ink,
    this.maxLines = 1,
  });

  final String text;
  final double size;
  final List<Color> colors;
  final Color outline;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineMedium!.copyWith(
      fontSize: size,
      height: 1.15,
      fontWeight: FontWeight.w900,
    );
    Text layer(TextStyle style) => Text(
      text,
      textAlign: TextAlign.center,
      maxLines: maxLines,
      style: style,
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Stack(
        children: [
          ExcludeSemantics(
            child: layer(
              // `color` is dropped because a foreground paint replaces it.
              TextStyle(
                fontFamily: style.fontFamily,
                fontFamilyFallback: style.fontFamilyFallback,
                fontSize: size,
                height: style.height,
                fontWeight: style.fontWeight,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = size * .2
                  ..strokeJoin = StrokeJoin.round
                  ..color = outline,
                shadows: [
                  Shadow(
                    color: outline.withValues(alpha: .45),
                    offset: Offset(0, size * .09),
                    blurRadius: size * .12,
                  ),
                ],
              ),
            ),
          ),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [.35, .8],
              colors: colors,
            ).createShader(bounds),
            child: layer(style.copyWith(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

/// Frosted glass panel used by every floating piece of interface.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(12),
    this.radius = 24,
    this.tint = const Color(0xC7FFFFFF),
    this.blur = 14,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color tint;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final panel = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(tint, Colors.white, .4)!, tint],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: .85),
          width: 1.6,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: const [
          BoxShadow(
            color: Color(0x2B1B2A5C),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: blur == 0
            ? panel
            : BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: panel,
              ),
      ),
    );
  }
}

/// Opaque card for sheets and dialogs.
class BloomCard extends StatelessWidget {
  const BloomCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 22),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFEF7), Color(0xFFFFF0D2)],
      ),
      borderRadius: BorderRadius.circular(34),
      border: Border.all(color: Colors.white, width: 4),
      boxShadow: const [
        BoxShadow(
          color: Color(0x4A14224F),
          blurRadius: 34,
          offset: Offset(0, 16),
        ),
        BoxShadow(color: Color(0xFFE2C48E), offset: Offset(0, 6)),
      ],
    ),
    child: child,
  );
}

/// Petal balance. Tapping it opens the shop where that makes sense.
class PetalPill extends StatelessWidget {
  const PetalPill({required this.value, super.key, this.onTap});

  final int value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: onTap == null ? null : context.l10n.shop,
    child: GestureDetector(
      onTap: onTap,
      child: GlassPanel(
        radius: 24,
        blur: 0,
        tint: const Color(0xE6FFFFFF),
        padding: const EdgeInsetsDirectional.fromSTEB(10, 7, 14, 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PetalIcon(size: 26),
            const SizedBox(width: 7),
            TweenAnimationBuilder<double>(
              tween: Tween(end: value.toDouble()),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, shown, _) => Text(
                context.formatGameNumber(shown.round()),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.add_circle_rounded,
                color: BloomColors.mint,
                size: 22,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class PetalIcon extends StatelessWidget {
  const PetalIcon({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _PetalPainter());
}

class _PetalPainter extends CustomPainter {
  const _PetalPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    canvas.translate(r, r);
    for (var i = 0; i < 5; i++) {
      canvas.save();
      canvas.rotate(i * math.pi * 2 / 5);
      final petal = Rect.fromCenter(
        center: Offset(0, -r * .52),
        width: r * .84,
        height: r * .98,
      );
      canvas.drawOval(
        petal,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFF9FB4), Color(0xFFFF5D7C)],
          ).createShader(petal),
      );
      canvas.restore();
    }
    canvas.drawCircle(
      Offset.zero,
      r * .3,
      Paint()..color = const Color(0xFFFFD65B),
    );
  }

  @override
  bool shouldRepaint(_PetalPainter oldDelegate) => false;
}

/// Three stars with the earned ones filled in.
class StarRow extends StatelessWidget {
  const StarRow({required this.earned, super.key, this.size = 18});

  final int earned;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$earned/3',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++) StarIcon(size: size, filled: i < earned),
      ],
    ),
  );
}

class StarIcon extends StatelessWidget {
  const StarIcon({super.key, this.size = 24, this.filled = true});
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _StarPainter(filled));
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.filled);
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset(0, size.height * .03));
    final outer = size.width * .46;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? outer : outer * .52;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    path.close();
    final rect = Offset.zero & size;
    Paint stroke(Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.width * .13
      ..color = color;
    canvas.drawPath(
      path,
      stroke(filled ? const Color(0xFFE8912B) : const Color(0xFFA9AFC6)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: filled
              ? const [Color(0xFFFFF3A6), Color(0xFFFFC02E)]
              : const [Color(0xFFDDE1EC), Color(0xFFC6CBDB)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) => oldDelegate.filled != filled;
}

/// Small coloured label such as HARD or BOSS.
class LevelTag extends StatelessWidget {
  const LevelTag({required this.label, required this.color, super.key});

  static LevelTag? forLevel(
    BuildContext context, {
    required bool boss,
    required bool hard,
  }) => boss
      ? LevelTag(label: context.l10n.boss, color: const Color(0xFF7A4BD0))
      : hard
      ? LevelTag(label: context.l10n.hard, color: const Color(0xFFF0543F))
      : null;

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.lerp(color, Colors.white, .22)!, color],
      ),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.white, width: 1.5),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}

/// Paints a glossy hexagonal button face with depth.
class HexButtonPainter extends CustomPainter {
  const HexButtonPainter({required this.color, this.pressed = false});

  final Color color;
  final bool pressed;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width / math.sqrt(3), size.height / 2.05);
    final depth = radius * .16;
    final center = Offset(
      size.width / 2,
      size.height / 2 - depth / 2 + (pressed ? depth * .6 : 0),
    );
    final face = roundedHex(radius * .92, corner: .3).shift(center);
    final rect = Rect.fromCircle(center: center, radius: radius);
    // Three flat steps look like a soft shadow and cost far less than a blur,
    // which would be computed again for every frame.
    for (final (grow, drop) in const [(.9, 1.7), (.95, 1.9), (1.0, 2.1)]) {
      canvas.drawPath(
        roundedHex(
          radius * grow,
          corner: .3,
        ).shift(center + Offset(0, depth * drop)),
        Paint()..color = const Color(0x17182450),
      );
    }
    canvas.drawPath(
      face.shift(Offset(0, pressed ? depth * .4 : depth)),
      Paint()..color = Color.lerp(color, const Color(0xFF3A236E), .42)!,
    );
    canvas.drawPath(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(color, Colors.white, .34)!, color],
        ).createShader(rect),
    );
    canvas.drawPath(
      roundedHex(radius * .84, corner: .3).shift(center),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * .07
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: .95),
            Colors.white.withValues(alpha: .25),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(HexButtonPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.pressed != pressed;
}

/// Falling petals behind celebrations.
class PetalShower extends StatefulWidget {
  const PetalShower({super.key, this.reducedMotion = false});
  final bool reducedMotion;

  @override
  State<PetalShower> createState() => _PetalShowerState();
}

class _PetalShowerState extends State<PetalShower>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reducedMotion) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _ShowerPainter(_controller),
        size: Size.infinite,
      ),
    ),
  );
}

class _ShowerPainter extends CustomPainter {
  _ShowerPainter(this.animation) : super(repaint: animation);
  final Animation<double> animation;

  static const _colors = [
    BloomColors.coral,
    BloomColors.lemon,
    BloomColors.mint,
    BloomColors.aqua,
    BloomColors.lavender,
    Color(0xFFFF9FC4),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(7);
    for (var i = 0; i < 54; i++) {
      final start = random.nextDouble();
      // Whole laps per loop keep the repeat seamless.
      final laps = 1 + random.nextInt(2);
      final column = random.nextDouble();
      final width = 7 + random.nextDouble() * 8;
      final t = (start + animation.value * laps) % 1;
      final phase = i + animation.value * math.pi * 2 * (2 + i % 3);
      canvas
        ..save()
        ..translate(
          column * size.width + math.sin(phase) * 22,
          t * (size.height + 60) - 30,
        )
        ..rotate(phase)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: width * (.45 + .55 * math.cos(phase * 1.3).abs()),
            height: width * 1.5,
          ),
          Paint()..color = _colors[i % _colors.length].withValues(alpha: .9),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ShowerPainter oldDelegate) => false;
}

/// Slowly turning light rays behind a reward.
class SunRays extends StatefulWidget {
  const SunRays({super.key, this.size = 360, this.reducedMotion = false});
  final double size;
  final bool reducedMotion;

  @override
  State<SunRays> createState() => _SunRaysState();
}

class _SunRaysState extends State<SunRays> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reducedMotion) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RotationTransition(
      turns: _controller,
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: const _RaysPainter(),
      ),
    ),
  );
}

class _RaysPainter extends CustomPainter {
  const _RaysPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final paint = Paint()
      ..shader = ui.Gradient.radial(center, radius, const [
        Color(0xB3FFF3B8),
        Color(0x00FFF3B8),
      ]);
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(
            center.dx + math.cos(angle - .12) * radius,
            center.dy + math.sin(angle - .12) * radius,
          )
          ..lineTo(
            center.dx + math.cos(angle + .12) * radius,
            center.dy + math.sin(angle + .12) * radius,
          )
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RaysPainter oldDelegate) => false;
}
