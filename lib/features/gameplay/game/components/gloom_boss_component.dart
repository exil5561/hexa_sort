import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../../../shared/graphics/gloom_painter.dart';

/// The Gloom looming over a boss level. It shrinks as goals are met.
class GloomBossComponent extends PositionComponent {
  GloomBossComponent({required this.reducedMotion}) : super(priority: 4);

  final bool reducedMotion;
  double health = 1;
  double _shown = 1;
  double _hit = 0;
  double _time = 0;
  double _defeat = 0;

  double get radius => 46;

  void strike(double newHealth) {
    health = newHealth.clamp(0, 1);
    _hit = 1;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final step = math.min(dt, .05);
    if (!reducedMotion) _time += step;
    _hit = math.max(0, _hit - step * 2.4);
    _shown += (health - _shown) * math.min(1, step * 5);
    if (health <= 0) _defeat = math.min(1, _defeat + step * 1.4);
  }

  @override
  void render(Canvas canvas) {
    if (_defeat >= 1) return;
    canvas
      ..save()
      ..scale(1 + _defeat * .5);
    paintGloom(
      canvas,
      center: Offset.zero,
      radius: radius * (1 - _defeat),
      time: _time,
      health: _shown,
      hit: math.max(_hit, _defeat),
    );
    canvas.restore();
  }
}
