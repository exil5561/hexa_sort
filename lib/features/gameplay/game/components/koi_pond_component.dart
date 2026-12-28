import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart' hide Matrix4;
import 'package:flame/events.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../shared/graphics/shader_library.dart';
import '../rendering/koi_art.dart';
import 'bloom_board_component.dart';

/// Water and its inhabitants share the game clock, including pause and resume.
class KoiPondComponent extends PositionComponent with TapCallbacks {
  KoiPondComponent({
    required this.board,
    required this.level,
    required bool reducedMotion,
    required this.gloom,
  }) : _reducedMotion = reducedMotion,
       super(priority: -1);

  final BloomBoardComponent board;
  final int level;
  final ValueListenable<double> gloom;
  bool _reducedMotion;
  bool get reducedMotion => _reducedMotion;
  set reducedMotion(bool value) {
    if (value && !_reducedMotion) {
      _rings.clear();
      for (final fish in _fish) {
        fish.airTime = 0;
      }
    }
    _reducedMotion = value;
  }

  final _water = ShaderLibrary.pond();
  ui.Image? _surface;
  double _lastFrame = -1;
  double _time = 0;
  final _rings = <_Ripple>[];
  final _fish = <_Koi>[];
  Rect _area = Rect.zero;
  ui.Picture? _leaves;

  @visibleForTesting
  List<Offset> get positions => [for (final fish in _fish) fish.position];
  @visibleForTesting
  int get rippleCount => _rings.length;
  @visibleForTesting
  bool get jumping => _fish.any((fish) => fish.airTime > 0);

  void layoutFor(Vector2 gameSize) {
    size = gameSize;
    final insets = board.insets();
    final area = Rect.fromLTRB(
      0,
      insets.top + insets.boss,
      size.x,
      board.trayRect(size).top,
    );
    if (area == _area && _surface?.height == (size.y / 2).ceil()) return;
    _area = area;
    _lastFrame = -1;
    _fish.clear();
    _rings.clear();
    _leaves?.dispose();
    _leaves = null;
    if (area.height < 50) return;

    // The small koi stays near the surface while the others cross under the board.
    final w = area.width;
    final top = area.top + ((board.bedTop - area.top) / 2).clamp(13, 55);
    final bottom =
        area.bottom - ((area.bottom - board.bedBottom) / 2).clamp(12, 48);
    final h = bottom - top;
    ui.PathMetric loop(double y, double bend, {bool reverse = false}) =>
        (Path()
              ..moveTo(.06 * w, y)
              ..cubicTo(.18 * w, y + 13, .7 * w, y - 14, .93 * w, y)
              ..cubicTo(1.10 * w, y + 10, .91 * w, y + bend, .62 * w, y + bend)
              ..cubicTo(.35 * w, y + bend, -.09 * w, y - 16, .06 * w, y)
              ..close())
            .transform(
              (Matrix4.identity()
                    ..translateByDouble(reverse ? w : 0, 0, 0, 1)
                    ..scaleByDouble(reverse ? -1 : 1, 1, 1, 1))
                  .storage,
            )
            .computeMetrics()
            .first;
    _fish.addAll([
      _Koi(loop(bottom, -.28 * h), .10, 25, 1, KoiPattern.kohaku),
      _Koi(
        loop(top, (board.bedTop - top).clamp(10, 32) * .72, reverse: true),
        .18,
        19,
        .82,
        level >= 56 ? KoiPattern.showa : KoiPattern.gold,
      ),
      if (level >= 51)
        _Koi(
          loop(bottom, -.96 * h, reverse: true),
          .03,
          32,
          .72,
          level >= 56 && level < 66 ? KoiPattern.gold : KoiPattern.pearl,
        ),
    ]);
    final recorder = ui.PictureRecorder();
    drawWaterLilies(Canvas(recorder), area);
    _leaves = recorder.endRecording();
  }

  @override
  bool containsLocalPoint(Vector2 point) =>
      !reducedMotion &&
      _area.contains(point.toOffset()) &&
      board.targetFilter == null &&
      !board.coversWater(point);

  @override
  void onTapDown(TapDownEvent event) {
    final point = event.localPosition.toOffset();
    _ripple(point);
    for (final fish in _fish) {
      final away = fish.position - point;
      if (away.distance < size.x * .45) {
        fish.flee(away);
      }
    }
  }

  void _ripple(Offset point, {bool splash = false}) {
    if (_rings.length >= 14) _rings.removeAt(0);
    _rings.add(_Ripple(point, splash));
  }

  void celebrate() {
    if (reducedMotion || _fish.isEmpty) return;
    for (final fish in _fish) {
      fish.boost = 1;
    }
    final jumper = _fish.firstWhere(
      (fish) => !board.coversWater(Vector2(fish.position.dx, fish.position.dy)),
      orElse: () => _fish.first,
    );
    jumper.airTime = _Koi.jumpDuration;
    _ripple(jumper.position, splash: true);
  }

  @override
  void update(double dt) {
    if (reducedMotion) return;
    dt = math.min(dt, .08);
    _time += dt;
    _rings.removeWhere((ring) => (ring.age += dt) > 1.3);
    for (final fish in _fish) {
      final airborne = fish.airTime > 0;
      fish.swim(dt);
      if (airborne && fish.airTime == 0) {
        _ripple(fish.position, splash: true);
      } else if (fish.airTime == 0 && fish.depth < .28 && fish.wake <= 0) {
        _ripple(fish.position);
        fish.wake = 1.15;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (size.x <= 0 || size.y <= 0) return;
    final rect = Offset.zero & size.toSize();
    final shader = _water;
    if (shader != null) {
      // Only the slow-moving refraction needs an offscreen texture.
      if (_time - _lastFrame >= .05) {
        final w = (size.x / 2).ceil();
        final h = (size.y / 2).ceil();
        shader
          ..setFloat(0, w.toDouble())
          ..setFloat(1, h.toDouble())
          ..setFloat(2, _time);
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawRect(
          Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
          Paint()..shader = shader,
        );
        final frame = recorder.endRecording();
        _surface?.dispose();
        _surface = frame.toImageSync(w, h);
        frame.dispose();
        _lastFrame = _time;
      }
      final image = _surface!;
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        rect,
        Paint()..filterQuality = FilterQuality.low,
      );
    }
    for (final fish in _fish) {
      final progress = fish.airTime / _Koi.jumpDuration;
      drawKoi(
        canvas,
        fish.position,
        fish.heading,
        fish.scale,
        fish.pattern,
        fish.phase,
        fish.depth,
        4 * progress * (1 - progress),
      );
    }
    for (final ring in _rings) {
      drawRipple(canvas, ring.center, ring.age, ring.splash);
    }
    if (_leaves != null) canvas.drawPicture(_leaves!);
    if (gloom.value > 0) {
      canvas.drawRect(
        rect,
        Paint()
          ..color = const Color(
            0xFF322554,
          ).withValues(alpha: gloom.value * .53),
      );
    }
  }

  @override
  void onRemove() {
    _leaves?.dispose();
    _surface?.dispose();
    _water?.dispose();
    super.onRemove();
  }
}

class _Ripple {
  _Ripple(this.center, this.splash);
  final Offset center;
  final bool splash;
  double age = 0;
}

class _Koi {
  _Koi(this.route, double start, this.speed, this.scale, this.pattern)
    : distance = start * route.length,
      phase = start * 32 {
    final tangent = route.getTangentForOffset(distance)!;
    position = tangent.position;
    heading = tangent.vector.direction;
  }
  static const jumpDuration = .64;
  final ui.PathMetric route;
  final double speed, scale;
  final KoiPattern pattern;
  double distance, phase;
  late Offset position;
  late double heading;
  double airTime = 0, boost = 0, wake = 0;
  double _dive = 0;
  Offset _offset = Offset.zero, _impulse = Offset.zero;

  double get depth => .42 + .4 * math.sin(_dive + scale * 6);

  void flee(Offset away) {
    _impulse = Offset.fromDirection(away.direction, 255);
    boost = .7;
  }

  void swim(double dt) {
    airTime = math.max(0, airTime - dt);
    wake -= dt;
    _dive += dt * .92;
    boost *= math.exp(-2.6 * dt);
    phase += dt * (5.5 / scale + boost * 13);
    distance =
        (distance + speed * dt * (1 + boost * 4 + .15 * math.sin(_dive * 2))) %
        route.length;
    final tangent = route.getTangentForOffset(distance)!;
    // A damped return keeps a startled fish from snapping back to its loop.
    _impulse *= math.exp(-4 * dt);
    _offset = (_offset + _impulse * dt) * math.exp(-1.5 * dt);
    final next = tangent.position + _offset;
    final turn = (next - position).direction - heading;
    heading +=
        math.atan2(math.sin(turn), math.cos(turn)) * (1 - math.exp(-13 * dt));
    position = next;
  }
}
