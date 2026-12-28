import 'dart:math' as math;

import '../../shared/graphics3d/material_atlas.dart';
import '../../shared/graphics3d/math3.dart';
import '../../shared/graphics3d/mesh3.dart';
import '../../shared/graphics3d/renderer3.dart';
import '../../shared/graphics3d/toy_meshes.dart';

/// The river cast, assembled in local coordinates around each character.
class MoonModels {
  MoonModels(this.r);
  final Renderer3 r;
  static const _sides = [-1.0, 1.0];
  static const _z = V3(0, 0, 1);
  static final _leaf = Mesh3.lathe(
    const [
      (0, .01),
      (.55, 0),
      (.9, .045),
      (.98, .12),
      (1, .07),
      (.98, -.04),
      (.85, -.13),
      (.5, -.18),
      (0, -.2),
    ],
    segments: 56,
    wobble: (a, row) =>
        1 +
        .025 * math.sin(7 * a) -
        .21 * math.pow(math.max(0, math.cos(a - .85)), 80),
  );
  static final _petal = Mesh3.ball(
    segments: 12,
    rows: 8,
    shape: (v) => 1 - v.y * .24,
  );

  void _oval(
    Material3 m,
    V3 p,
    double w,
    double h,
    double d, {
    double angle = 0,
    double bias = 0,
    int tint = 0xffffffff,
    Mesh3? mesh,
  }) {
    r.mesh(
      mesh ?? ToyMeshes.sphere,
      m,
      p,
      basis: angle == 0 ? Basis3.identity : Basis3.axisAngle(_z, angle),
      scale: V3(w, h, d),
      bias: bias,
      tint: tint,
    );
  }

  void leaf(V3 p, double size, {bool hero = false}) {
    r.mesh(
      _leaf,
      hero ? Material3.ear : Material3.teal,
      p,
      scale: V3(size, size * .9, size * .79),
      tint: hero ? 0xffbaffaf : 0xff71c6ff,
    );
    if (!hero) return;
    for (final a in [.2, 1.38, 2.2, 2.92, 3.8, 4.6, 5.5]) {
      final dir = V3(math.cos(a), 0, math.sin(a));
      r.mesh(
        ToyMeshes.sphere,
        Material3.sprout,
        p + dir * (.52 * size) + const V3(0, .035, 0),
        basis: Basis3.yaw(-a),
        scale: V3(.39 * size, .022, .024),
        bias: -1,
      );
    }
    for (final (x, z, s) in const [
      (-.78, .32, .09),
      (-.62, .48, .045),
      (.63, .4, .065),
    ]) {
      _oval(Material3.aqua, p + V3(x, .085, z) * size, s, s * .76, s, bias: -1);
    }
  }

  void lotus(V3 p, double size, double open) {
    for (var ring = 0; ring < 2; ring++) {
      for (var i = 0; i < 7; i++) {
        final a = (i + ring * .5) * math.pi * 2 / 7;
        final tilt = (.18 + open * (1.03 - ring * .53));
        final rot = Basis3.yaw(
          a,
        ).multiply(Basis3.axisAngle(const V3(1, 0, 0), tilt));
        final len = size * (.54 - ring * .08);
        r.mesh(
          _petal,
          ring == 0 ? Material3.pink : Material3.white,
          p + rot.y * (len * .89) + V3(0, 0, .03 * size),
          basis: rot,
          scale: V3(.28 * size, len, .134 * size),
          tint: ring == 0 ? 0xffffbfe7 : 0xffffa2dc,
        );
      }
    }
    _oval(
      Material3.glow,
      p + V3(0, .47 * size, 0),
      size * .32,
      size * .24,
      size * .32,
      bias: -.12,
    );
  }

  void firefly(V3 p, double t, bool boost) {
    for (final s in _sides) {
      final flap = .87 + .42 * math.sin(28 * t);
      _oval(
        Material3.white,
        p + V3(s * .255, .17, -.06),
        .13,
        boost ? .47 : .32,
        .06,
        angle: -s * flap,
        tint: 0xffa0fffa,
        bias: .45,
      );
      _oval(
        Material3.aqua,
        p + V3(s * .23, -.04, -.08),
        .1,
        .21,
        .07,
        angle: -s * 1.75,
        bias: .46,
      );
      _oval(
        Material3.ink,
        p + V3(s * .088, .207, .01),
        .018,
        .12,
        .018,
        angle: -s * .46,
      );
      _oval(Material3.lemon, p + V3(s * .14, .31, 0), .044, .044, .044);
    }
    _oval(
      Material3.glow,
      p + const V3(-.065, -.18, -.03),
      .17,
      .2,
      .16,
      bias: .1,
    );
    _oval(Material3.teal, p, .237, .22, .22);
    for (final s in _sides) {
      _oval(
        Material3.ink,
        p + V3(s * .083 + .034, .039, .209),
        .047,
        .073,
        .033,
      );
      _oval(
        Material3.white,
        p + V3(s * .083 + .027, .069, .24),
        .017,
        .02,
        .011,
      );
      _oval(
        Material3.coral,
        p + V3(s * .145 + .023, -.032, .179),
        .041,
        .022,
        .018,
      );
    }
  }

  void crab(V3 p, double t) {
    _oval(Material3.coral, p, .59, .42, .43);
    _oval(Material3.orange, p + const V3(0, -.1, .23), .45, .29, .24);
    for (final s in _sides) {
      for (var i = 0; i < 3; i++) {
        _oval(
          Material3.coral,
          p +
              V3(
                s * (.26 + i * .13),
                -.32 + .045 * math.sin(14 * t + i),
                .17 - i * .18,
              ),
          .1,
          .23,
          .1,
          angle: s * (.48 + .25 * i),
          bias: .6,
        );
      }
      final lift = .13 * math.sin(6 * t + s);
      final claw = p + V3(s * .77, .22 + lift, 0);
      _oval(
        Material3.coral,
        p + V3(s * .56, 0, 0),
        .12,
        .26,
        .1,
        angle: -s * 1.16,
      );
      _oval(Material3.coral, claw, .255, .225, .22);
      for (final k in _sides) {
        _oval(
          Material3.coral,
          claw + V3(.149 * k, .148, 0),
          .095,
          .184,
          .125,
          angle: -k * (.25 + lift),
          mesh: _petal,
        );
      }
      _oval(
        Material3.white,
        p + V3(s * .209, .27, .26),
        .181,
        .235,
        .165,
        bias: -.4,
      );
      _oval(
        Material3.ink,
        p + V3(s * .18 - .04, .28, .4),
        .093,
        .144,
        .075,
        bias: -.45,
      );
      _oval(
        Material3.white,
        p + V3(s * .18 - .063, .34, .475),
        .034,
        .046,
        .02,
        bias: -.5,
      );
      _oval(
        Material3.ink,
        p + V3(s * .214, .468, .39),
        .211,
        .053,
        .057,
        angle: s * .43,
        bias: -.5,
      );
      _oval(
        Material3.cream,
        p + V3(s * .123, -.105, .464),
        .056,
        .086,
        .035,
        angle: math.pi,
        mesh: _petal,
      );
    }
    _oval(Material3.ink, p + const V3(0, -.114, .451), .216, .094, .041);
  }

  void owl(V3 p, double t, double cast, bool happy) {
    final plum = happy ? Material3.teal : Material3.gloom;
    _oval(plum, p, .917, 1.02, .72);
    _oval(
      Material3.lavender,
      p + const V3(0, -.35, .32),
      .65,
      .58,
      .44,
      tint: happy ? 0xffaaffff : 0xffffbbff,
    );
    for (final s in _sides) {
      final flap = .34 * math.sin(5 * t) + .38 * cast;
      for (var j = 0; j < 4; j++) {
        final a = 1.49 + flap - .26 * j;
        final length = .69 - .049 * j;
        _oval(
          j == 0 ? plum : Material3.ink,
          p +
              V3(
                s * (.7 + math.sin(a) * length),
                .15 + math.cos(a) * length - j * .10,
                -.11,
              ),
          .239,
          length * 1.14,
          .211,
          angle: -s * a,
          mesh: _petal,
          bias: 1 + j * .08,
        );
      }
      _oval(Material3.orange, p + V3(s * .32, -.87, .32), .205, .146, .2);
      _oval(
        plum,
        p + V3(s * .59, .69, .019),
        .286,
        .597,
        .266,
        angle: -s * .576,
        mesh: _petal,
        bias: .8,
      );
      _oval(
        Material3.ink,
        p + V3(s * .36, .209, .516),
        .513,
        .548,
        .242,
        bias: -.35,
      );
      _oval(
        Material3.cream,
        p + V3(s * .355, .198, .686),
        .381,
        .393,
        .153,
        bias: -.4,
      );
      _oval(
        happy ? Material3.aqua : Material3.orange,
        p + V3(s * .319, .178, .789),
        .256,
        .285,
        .09,
        bias: -.46,
      );
      _oval(
        Material3.ink,
        p + V3(s * .31 - .033, .167, .85),
        .167,
        .219,
        .06,
        bias: -.5,
      );
      _oval(
        Material3.white,
        p + V3(s * .31 - .087, .25, .916),
        .063,
        .076,
        .035,
        bias: -.5,
      );
      _oval(
        plum,
        p + V3(s * .405, happy ? .65 : .53, .81),
        .538,
        .124,
        .13,
        angle: s * (happy ? -.13 : .43),
        bias: -.68,
      );
      _oval(
        Material3.pink,
        p + V3(s * .65, -.112, .75),
        .109,
        .046,
        .044,
        bias: -.55,
      );
    }
    _oval(
      Material3.glow,
      p + const V3(0, -.104, .86),
      .151,
      .187,
      .135,
      angle: math.pi,
      mesh: _petal,
      bias: -.81,
    );
    _oval(
      Material3.glow,
      p + const V3(0, .768, .62),
      .121,
      .187,
      .09,
      bias: -.71,
    );
  }

  void shadowOrb(V3 p, double t) {
    for (var j = 0; j < 8; j++) {
      final a = j * math.pi / 4 + 3 * t;
      _oval(
        Material3.pink,
        p + V3(.42 * math.cos(a), .42 * math.sin(a), 0),
        .085,
        .148,
        .09,
        angle: a - math.pi / 2,
        mesh: _petal,
        bias: .5,
      );
    }
    _oval(Material3.ink, p, .453, .453, .453);
    for (final s in _sides) {
      _oval(
        Material3.pink,
        p + V3(s * .176, .062, .42),
        .126,
        .067,
        .047,
        angle: s * .46,
      );
    }
  }
}
