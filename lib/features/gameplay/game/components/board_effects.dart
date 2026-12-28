import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../shared/graphics/shader_library.dart';

/// Short-lived petals, light bursts and score labels drawn over the board.
class BoardEffects {
  BoardEffects({required this.reducedMotion});

  final bool reducedMotion;
  final List<_Petal> _petals = [];
  final List<_Burst> _bursts = [];
  final List<_Label> _labels = [];
  final math.Random _random = math.Random(11);

  static const _maximumPetals = 180;

  void puff(Offset center, Color color, double radius, {int count = 4}) {
    if (reducedMotion) return;
    for (var i = 0; i < count && _petals.length < _maximumPetals; i++) {
      final angle = _random.nextDouble() * math.pi * 2;
      final speed = radius * (2.2 + _random.nextDouble() * 3.4);
      _petals.add(
        _Petal(
          position: center,
          velocity: Offset(math.cos(angle), math.sin(angle) - .7) * speed,
          color: _random.nextInt(4) == 0 ? const Color(0xFFFFF3B0) : color,
          size: radius * (.2 + _random.nextDouble() * .2),
          spin: (_random.nextDouble() - .5) * 11,
          life: .7 + _random.nextDouble() * .5,
        ),
      );
    }
  }

  /// Petals that arc towards [target], e.g. the goal bar or the Gloom.
  void stream(
    Offset center,
    Offset target,
    Color color,
    double radius, {
    int count = 12,
  }) {
    if (reducedMotion) return;
    for (var i = 0; i < count && _petals.length < _maximumPetals; i++) {
      final angle = _random.nextDouble() * math.pi * 2;
      _petals.add(
        _Petal(
          position: center,
          velocity:
              Offset(math.cos(angle), math.sin(angle)) *
              radius *
              (2 + _random.nextDouble() * 2),
          color: color,
          size: radius * (.24 + _random.nextDouble() * .16),
          spin: (_random.nextDouble() - .5) * 9,
          life: .62 + i * .025,
          target: target,
        ),
      );
    }
  }

  void burst(Offset center, Color color, double radius) => _bursts.add(
    _Burst(
      center: center,
      color: color,
      radius: radius,
      seed: _random.nextDouble() * 6,
      life: reducedMotion ? .2 : .75,
      shader: reducedMotion ? null : ShaderLibrary.burst(),
    ),
  );

  void label(Offset center, String text, Color color, double size) =>
      _labels.add(_Label(center: center, text: text, color: color, size: size));

  void update(double dt) {
    for (final petal in _petals) {
      petal.update(dt);
    }
    _petals.removeWhere((petal) => petal.age >= petal.life);
    for (final burst in _bursts) {
      burst.age += dt;
    }
    _bursts.removeWhere((burst) {
      if (burst.age < burst.life) return false;
      burst.shader?.dispose();
      return true;
    });
    for (final label in _labels) {
      label.age += dt;
    }
    _labels.removeWhere((label) {
      if (label.age < _Label.life) return false;
      label.dispose();
      return true;
    });
  }

  void render(Canvas canvas, ui.Image? petalSprite) {
    for (final burst in _bursts) {
      burst.render(canvas);
    }
    if (petalSprite != null && _petals.isNotEmpty) {
      final half = petalSprite.width / 2;
      canvas.drawAtlas(
        petalSprite,
        [
          for (final petal in _petals)
            RSTransform.fromComponents(
              rotation: petal.rotation,
              scale: petal.size / half * petal.scale,
              anchorX: half,
              anchorY: half,
              translateX: petal.position.dx,
              translateY: petal.position.dy,
            ),
        ],
        List.filled(
          _petals.length,
          Rect.fromLTWH(
            0,
            0,
            petalSprite.width.toDouble(),
            petalSprite.height.toDouble(),
          ),
        ),
        [
          for (final petal in _petals)
            petal.color.withValues(alpha: petal.opacity),
        ],
        BlendMode.modulate,
        null,
        Paint()..filterQuality = FilterQuality.low,
      );
    }
    for (final label in _labels) {
      label.render(canvas);
    }
  }

  void dispose() {
    for (final burst in _bursts) {
      burst.shader?.dispose();
    }
    for (final label in _labels) {
      label.dispose();
    }
    _bursts.clear();
    _labels.clear();
    _petals.clear();
  }
}

class _Petal {
  _Petal({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.spin,
    required this.life,
    this.target,
  });

  Offset position;
  Offset velocity;
  final Color color;
  final double size;
  final double spin;
  final double life;
  final Offset? target;
  double age = 0;
  double rotation = 0;

  double get progress => (age / life).clamp(0, 1);
  double get opacity =>
      target == null ? 1 - progress * progress : 1 - math.pow(progress, 8) * .8;
  double get scale =>
      target == null ? 1 - progress * .35 : 1.1 - progress * .55;

  void update(double dt) {
    age += dt;
    rotation += spin * dt;
    position += velocity * dt;
    final goal = target;
    if (goal == null) {
      velocity = velocity * math.pow(.16, dt).toDouble() + Offset(0, 170 * dt);
      return;
    }
    velocity *= math.pow(.05, dt).toDouble();
    final remaining = math.max(.016, life - age);
    final pull = progress * progress * dt / remaining * 1.6;
    position = Offset.lerp(position, goal, pull.clamp(0, 1).toDouble())!;
  }
}

class _Burst {
  _Burst({
    required this.center,
    required this.color,
    required this.radius,
    required this.seed,
    required this.life,
    required this.shader,
  });

  final Offset center;
  final Color color;
  final double radius;
  final double seed;
  final double life;
  final ui.FragmentShader? shader;
  double age = 0;

  void render(Canvas canvas) {
    final progress = (age / life).clamp(0.0, 1.0);
    final program = shader;
    if (program == null) {
      canvas.drawCircle(
        center,
        radius * (.3 + progress * .6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * .1 * (1 - progress)
          ..color = color.withValues(alpha: 1 - progress),
      );
      return;
    }
    program
      ..setFloat(0, radius * 2)
      ..setFloat(1, radius * 2)
      ..setFloat(2, progress)
      ..setFloat(3, color.r)
      ..setFloat(4, color.g)
      ..setFloat(5, color.b)
      ..setFloat(6, seed);
    canvas
      ..save()
      ..translate(center.dx - radius, center.dy - radius)
      ..drawRect(
        Rect.fromLTWH(0, 0, radius * 2, radius * 2),
        Paint()..shader = program,
      )
      ..restore();
  }
}

class _Label {
  _Label({
    required this.center,
    required String text,
    required Color color,
    required double size,
  }) : _outline = _painter(
         text,
         size,
         Paint()
           ..style = PaintingStyle.stroke
           ..strokeWidth = size * .24
           ..strokeJoin = StrokeJoin.round
           ..color = Color.lerp(color, const Color(0xFF1C1440), .62)!,
       ),
       _fill = _painter(text, size, Paint()..color = Colors.white);

  static const life = .95;
  final Offset center;
  final TextPainter _outline;
  final TextPainter _fill;
  double age = 0;

  static TextPainter _painter(String text, double size, Paint paint) =>
      TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'NotoSans',
            fontSize: size,
            fontWeight: FontWeight.w900,
            foreground: paint,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  void render(Canvas canvas) {
    final t = age / life;
    final pop = t < .18 ? Curves.easeOutBack.transform(t / .18) : 1.0;
    final fade = t < .7 ? 1.0 : 1 - (t - .7) / .3;
    canvas
      ..save()
      ..translate(center.dx, center.dy - 46 * Curves.easeOut.transform(t))
      ..scale(pop * (.7 + .3 * fade));
    final offset = Offset(-_fill.width / 2, -_fill.height / 2);
    _outline.paint(canvas, offset);
    _fill.paint(canvas, offset);
    canvas.restore();
  }

  void dispose() {
    _outline.dispose();
    _fill.dispose();
  }
}
