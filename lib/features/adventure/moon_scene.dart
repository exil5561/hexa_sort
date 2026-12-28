import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show CustomPainter;

import '../../shared/graphics3d/material_atlas.dart';
import '../../shared/graphics3d/math3.dart';
import '../../shared/graphics3d/pip_model.dart';
import '../../shared/graphics3d/renderer3.dart';
import '../../shared/graphics3d/toy_meshes.dart';
import 'moon_models.dart';
import 'moon_run.dart';

class MoonScene extends CustomPainter {
  MoonScene(this.run, this.clock, MaterialAtlas atlas, {required this.reduced})
    : r = Renderer3(atlas),
      super(repaint: clock);
  final MoonRun run;
  final ValueNotifier<double> clock;
  final bool reduced;
  final Renderer3 r;
  late final models = MoonModels(r);
  double get t => clock.value;
  double get scroll => run.time * MoonRun.speed;
  late Canvas canvas;
  late Camera3 camera;
  late double unit;
  static const _gold = Color(0xffffdf64);
  static const _aqua = Color(0xff8bffff);

  void glow(Offset p, double radius, Color c) {
    canvas.drawCircle(
      p,
      radius,
      Paint()
        ..shader = Gradient.radial(
          p,
          radius,
          [c, c.withValues(alpha: c.a * .46), c.withValues(alpha: 0)],
          [0, .42, 1],
        ),
    );
  }

  void spark(Offset p, double radius, Color color) {
    final path = Path()..moveTo(0, -radius);
    for (var i = 1; i <= 4; i++) {
      final a = math.pi / 2 * (i - 1);
      path.quadraticBezierTo(0, 0, math.cos(a) * radius, math.sin(a) * radius);
    }
    canvas
      ..save()
      ..translate(p.dx, p.dy)
      ..drawPath(path, Paint()..color = color)
      ..restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    this.canvas = canvas;
    unit = math.min(size.width / 8.35, size.height / 12.8);
    const target = V3(1.84, 0, 0);
    camera = Camera3(
      eye: target + const V3(0, 6.2, 24),
      target: target,
      focal: unit * 24.79,
      center: Offset(size.width * .5, size.height * .711),
    );
    r.begin(camera);
    final intro = run.phase == MoonPhase.ready;
    final won = run.phase == MoonPhase.won;
    final ground = .045 * math.sin(t * 4);
    final pip = V3(0, ground + run.height, 0);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (!reduced && run.sinceHit < .22) {
      canvas.translate(
        unit * .08 * math.sin(run.sinceHit * 92) * (1 - run.sinceHit / .22),
        0,
      );
    }
    final light = (run.collected.length / MoonRun.target).clamp(0.0, 1.0);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = const Color(
          0xff150943,
        ).withValues(alpha: won ? 0 : .23 * (1 - light)),
    );
    if (won) {
      glow(
        Offset(size.width * .52, size.height * .43),
        size.height * .7,
        const Color(0x88fff9a6),
      );
      if (!reduced) {
        for (var i = 0; i < 48; i++) {
          final p = Offset(
            (.5 + .44 * math.sin(i * 23)) * size.width,
            ((i * .653 - t * .28) % 1) * size.height,
          );
          spark(
            p,
            unit * (.05 + .11 * (i % 3)),
            i.isEven ? _gold : const Color(0xffffffff),
          );
        }
      }
    }
    _pond(size, ground);
    _rivals(won);
    _lights();
    final boost = run.jumps == 2;
    final fly = V3(
      -1.37 + .09 * math.sin(t * 4),
      ground + 1.61 + run.height * .87 + .15 * math.sin(t * 5),
      -.1,
    );
    r.layer = -8;
    glow(camera.project(fly), unit * .83, const Color(0x996dffed));
    models.firefly(fly, t, boost);
    r.layer = -12;
    final air = run.jumps > 0;
    final stretch =
        1 +
        .018 * math.sin(t * 5) +
        .09 * math.max(0, 1 - run.sinceJump * 4) -
        .16 * math.max(0, 1 - run.sinceLand * 5);
    final hurt = run.sinceHit < .45 || run.phase == MoonPhase.lost;
    PipModel.add(
      r,
      pip + V3(0, .66 * stretch, 0),
      size: .55,
      pose: PipPose(
        time: t,
        yaw: intro
            ? .30 + .16 * math.sin(t * 2)
            : won
            ? 0
            : .59,
        pitch: -.19 - run.velocity * .012,
        roll: hurt
            ? .28
            : air
            ? -.14
            : .04 * math.sin(t * 4),
        armLift: air || won ? .99 : .29,
        wave: intro ? .72 + .32 * math.sin(t * 6) : 0,
        stretch: stretch,
        earLift: (-run.velocity * .055).clamp(-.55, .6),
        face: hurt ? PipFace.worried : PipFace.happy,
        step: t * 13,
        stride: air ? .52 : 0,
      ),
    );
    if (won) {
      r.layer = -6;
      final p = V3(2.65, -.05, 0);
      glow(camera.project(p + V3.up), unit * 2.4, const Color(0xaaffab95));
      models.lotus(p, 1.62, 1);
    }
    r.render(canvas);
    _effects(size, pip);
    canvas.restore();
  }

  void _pond(Size size, double ground) {
    if (!reduced) {
      for (var j = 0; j < 60; j++) {
        final phase = (t * .32 + j * .773) % 1;
        final p = Offset(
          ((j * .693 - scroll * .011) % 1) * size.width,
          (j * .377 % 1) * size.height * .78 +
              .015 * size.height * math.sin(t + j),
        );
        final a = math.sin(phase * math.pi);
        if (j % 4 == 0) glow(p, unit * .14, _gold.withValues(alpha: a * .43));
        canvas.drawCircle(
          p,
          unit * (j % 4 == 0 ? .033 : .017),
          Paint()..color = _gold.withValues(alpha: a),
        );
      }
    }
    // Three depths of drifting flowers and water glints.
    for (final (z, rate, s) in const [
      (-15.0, .3, .64),
      (-7.4, .52, .73),
      (4.6, 1.25, 1.03),
    ]) {
      r.layer = z > 0 ? -20 : 20;
      for (var i = 0; i < 4; i++) {
        final x = ((i * 5.18 + z - scroll * rate) % 20.72) - 8.5;
        if ((x - 1.84).abs() > (z > 0 ? 4.9 : 8.4)) continue;
        final p = V3(
          x,
          -.27 + .044 * math.sin(t * 3 + i),
          z + math.sin(i * 3.5 + z) * 1.4,
        );
        final k = s * (.8 + .4 * math.sin(i * 4 + z));
        final water = camera.project(p);
        _ripple(water, k * 1.44, .13);
        models.leaf(p, k);
        if (i != 1 || z > 0) {
          glow(
            water - Offset(0, k * unit * .33),
            unit * k,
            const Color(0x55ff8eac),
          );
          r.layer -= 3;
          models.lotus(p, k * .73, .88 + .09 * math.sin(t + i));
          r.layer += 3;
        }
      }
    }
    for (var i = 0; i < 45; i++) {
      final d = (i * .7159) % 1;
      final x = ((i * .482 - scroll * (.018 + d * .088)) % 1) * size.width;
      final y = (.46 + .43 * d) * size.height;
      final len = unit * (.08 + .33 * d) * (1.2 + .74 * math.sin(i + t * 4));
      canvas.drawLine(
        Offset(x, y),
        Offset(x + len, y),
        Paint()
          ..color = _aqua.withValues(alpha: .12 + .085 * math.cos(i + t * 2))
          ..strokeWidth = 1 + d * 1.55
          ..strokeCap = StrokeCap.round,
      );
    }

    final p = V3(0, ground - .05, 0);
    final centre = camera.project(p);
    // Broken bands of reflected light under the moving leaf.
    for (var i = 0; i < 16; i++) {
      final f = i / 16;
      final q =
          centre + Offset(math.sin(t * 4 + i * 8) * .18, .27 + f * 1.55) * unit;
      final len = unit * (.46 + .2 * math.cos(5 * t + i * 3)) * (1.25 - f * .6);
      canvas.drawLine(
        q - Offset(len, 0),
        q + Offset(len, 0),
        Paint()
          ..color = (i < 4 ? _aqua : _gold).withValues(alpha: .23 * (1 - f))
          ..strokeWidth = .065 * unit
          ..strokeCap = StrokeCap.round,
      );
    }
    glow(centre, unit * 1.84, const Color(0x883affd7));
    _ripple(centre, 1.55, .5);
    for (var i = 0; i < 6; i++) {
      final a = (i / 6 + scroll * .42) % 1;
      _ripple(centre + Offset(-unit * a * 3, 0), .63 + a * .67, .36 * (1 - a));
    }
    if (run.sinceLand < .58) {
      _ripple(centre, 1.25 + run.sinceLand * 2.4, .7 - run.sinceLand);
    }
    r.layer = 6;
    models.leaf(p, 1.23, hero: true);
    r.layer = 3;
    r.sprite(
      MaterialAtlas.shadow,
      p + const V3(0, .125, 0),
      1.68,
      1.55,
      basis: Basis3.flat,
      tint: 0xc0ffffff,
    );
  }

  void _ripple(Offset p, double width, double opacity) {
    final rect = Rect.fromCenter(
      center: p,
      width: 2 * width * unit,
      height: width * .44 * unit,
    );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = _aqua.withValues(alpha: opacity)
      ..strokeWidth = unit * .038;
    canvas
      ..drawArc(rect, .24, 2.57, false, stroke)
      ..drawArc(rect, 3.22, 2.64, false, stroke);
  }

  void _rivals(bool won) {
    final time = run.time;
    final boss = time > MoonRun.bossArrival - 1;
    final away = boss
        ? (MoonRun.bossArrival - time).clamp(0.0, 1.0)
        : (time * 1.65).clamp(0.0, 1.0);
    if (away < 1) {
      final pos = V3(
        3.72 + away * 5 + .17 * math.sin(t * 2),
        (boss ? 5.61 : 3.84) + away * 2 + .18 * math.sin(t * 3),
        -1.4,
      );
      r.layer = 12;
      var cast = 0.0;
      for (final enemy in MoonRun.threats.skip(5)) {
        final until = enemy.at - time;
        if (until > 1.43 || until < .92) continue;
        cast = math.sin((1.43 - until) * math.pi / .51);
      }
      glow(
        camera.project(pos),
        unit * 2.1,
        Color.lerp(const Color(0x705838ff), const Color(0xc0ff3089), cast)!,
      );
      models.owl(pos, t, cast, won);
    }
    for (final enemy in MoonRun.threats) {
      final dt = enemy.at - time;
      if (dt < -1.06 || dt > 1.86 || run.hits.contains(enemy)) continue;
      final x = MoonRun.distance(enemy.at, time);
      final y = MoonRun.threatHeight(enemy.kind);
      final p = V3(x, y + .043 * math.sin(t * 7), 0);
      r.layer = -2;
      if (enemy.kind == Threat.crab) {
        _ripple(camera.project(V3(x, -.17, 0)), 1.02, .45);
        models.crab(p, t);
      } else if (dt < 1.43) {
        final f = ((dt - .92) / .51).clamp(0.0, 1.0);
        final orb = V3(f > 0 ? 3.96 : x, y + (5.1 - y) * f, -f * .64);
        final c = camera.project(orb);
        glow(c, unit * 1.04, const Color(0xc4ff3cbe));
        for (var j = 1; j <= 4; j++) {
          glow(
            c + Offset(unit * .24 * j, -unit * j * (f > 0 ? .34 : .05)),
            unit * (.63 - .08 * j),
            const Color(0x86bd4cff),
          );
        }
        models.shadowOrb(orb, t);
      }
    }
  }

  void _lights() {
    r.layer = -4;
    for (final light in MoonRun.lights) {
      final dx = MoonRun.distance(light.at, run.time);
      if (dx < -3 || dx > 6.8 || run.collected.contains(light)) continue;
      final p = V3(dx, light.height + .046 * math.sin(t * 6 + dx), 0);
      final c = camera.project(p);
      glow(c, unit * (.63 + .05 * math.sin(t * 7)), const Color(0xd4ffba22));
      final angle = t * 2 + light.at;
      for (var j = 0; j < 4; j++) {
        final a = angle + j * math.pi / 2;
        r.mesh(
          ToyMeshes.sphere,
          Material3.glow,
          p + V3(math.cos(a), math.sin(a), 0) * .116,
          scale: const V3(.107, .167, .092),
          basis: Basis3.axisAngle(const V3(0, 0, 1), a - math.pi / 2),
        );
      }
      r.mesh(
        ToyMeshes.sphere,
        Material3.white,
        p + const V3(0, 0, .103),
        scale: const V3(.127, .127, .097),
        tint: 0xffffffb4,
      );
    }
  }

  void _effects(Size size, V3 pip) {
    final center = camera.project(pip + const V3(0, .63, 0));
    if (!reduced) {
      for (final (age, c, base) in [
        (run.sinceLight, _gold, center),
        (run.sinceHit, const Color(0xffff759e), center),
        (run.sinceLand, _aqua, camera.project(V3.zero)),
        if (run.jumps == 2) (run.sinceJump, _aqua, center),
      ]) {
        if (age >= .48) continue;
        final f = age / .48;
        for (var i = 0; i < 14; i++) {
          final a = i * 2.4;
          final p =
              base +
              Offset(
                    math.cos(a) * (1 + f * 1.25) - f * .5,
                    math.sin(a) * (.6 + f) + f * f * .7,
                  ) *
                  unit;
          spark(p, unit * .145 * (1 - f), c.withValues(alpha: 1 - f));
        }
      }
    }
    if (run.sinceHit < .3) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = const Color(
            0xffff2957,
          ).withValues(alpha: .19 * (1 - run.sinceHit / .3)),
      );
    }
  }

  @override
  bool shouldRepaint(MoonScene oldDelegate) =>
      oldDelegate.run != run || oldDelegate.reduced != reduced;
}
