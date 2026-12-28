import 'dart:math' as math;

import 'material_atlas.dart';
import 'math3.dart';
import 'mesh3.dart';
import 'renderer3.dart';
import 'toy_meshes.dart';

enum PipFace { happy, worried, sleeping }

/// How Pip stands at one moment. All angles are in radians.
class PipPose {
  const PipPose({
    this.time = 0,
    this.yaw = 0,
    this.pitch = 0,
    this.roll = 0,
    this.stretch = 1,
    this.face = PipFace.happy,
    this.step = 0,
    this.stride = 0,
    this.sitting = false,
    this.armLift = .25,
    this.wave = 0,
    this.earLift = 0,
    this.gaze = 0,
  });

  /// Drives blinking, ear twitches and the glow of the tail.
  final double time;

  /// Zero looks at the viewer, a quarter turn looks to the right.
  final double yaw;
  final double pitch;
  final double roll;

  /// Above one is tall and thin, below one squashed. The volume stays.
  final double stretch;
  final PipFace face;

  /// Position in the running cycle, and how far the feet swing.
  final double step;
  final double stride;

  /// Feet forward and tail down, as Pip floats in the pictures.
  final bool sitting;
  final double armLift;

  /// Extra lift of the left hand for greeting.
  final double wave;

  /// Raises (positive) or drops the leaf ears.
  final double earLift;
  final double gaze;
}

/// Pip, the little seed, as a toy made of soft parts.
///
/// The body is a ball of radius one around the given position. Standing feet
/// reach [footDepth] below it.
abstract final class PipModel {
  static const footDepth = 1.2;

  static final _body = _shell(44, 26).withCoarse(34, _shell(28, 17));
  static Mesh3 _shell(int segments, int rows) => Mesh3.ball(
    segments: segments,
    rows: rows,
    bottomOcclusion: .93,
    shape: (d) {
      final around = math.atan2(d.x, d.z);
      final low = ((-d.y - .1) / .8).clamp(0.0, 1.0);
      final high = ((d.y - .55) / .4).clamp(0.0, 1.0);
      double crease(double at, double width) {
        final off = (around - at) / width;
        return math.exp(-off * off);
      }

      // A plump seed with a soft point below and a few folds in its shell.
      return 1 +
          .1 * low * low * low -
          .03 * low * (crease(0, .1) + crease(.62, .1) + crease(-.62, .1)) -
          .035 * high * crease(.1, .22);
    },
  );

  static double _leafWidth(double t) =>
      .025 + .33 * math.pow(math.sin(math.pi * math.pow(t, 1.35)), .9);

  /// A point on the cupped leaf; [across] runs from -1 to 1.
  static V3 _leafPoint(double side, double t, double across) {
    final x = _leafWidth(t) * across;
    return V3(
      side * (.16 * t * t - .05 * math.sin(t * math.pi)) + x,
      t,
      -.2 * t * t + .75 * x * x,
    );
  }

  static Mesh3 _leaf(double side, int rows, int segments) => Mesh3.loft(
    (t, around) {
      final edge = _leafPoint(side, t, math.cos(around));
      final thick = .018 + .04 * math.sin(math.pi * t);
      return edge + V3(0, 0, math.sin(around) * thick);
    },
    rows: rows,
    segments: segments,
    occlusion: (t, around) => .72 + .28 * math.min(1, t * 3),
  );

  static Mesh3 _veins(double side) => Mesh3.merge([
    for (final (from, reach) in const [(.24, .74), (.42, .78), (.6, .7)])
      for (final across in const [-1.0, 1.0])
        Mesh3.tube(
          (t) =>
              _leafPoint(side, from + .2 * t, across * reach * t) +
              const V3(0, 0, .03),
          (t) => .026 * (1 - .7 * t),
          rows: 6,
          segments: 6,
        ),
    Mesh3.tube(
      (t) => _leafPoint(side, .93 * t, 0),
      (t) => .066 - .042 * t,
      rows: 14,
      segments: 8,
    ),
  ]);

  static final _leaves = {
    for (final side in const [-1.0, 1.0])
      side: (
        _leaf(side, 17, 18).withCoarse(50, _leaf(side, 11, 10)),
        _veins(side),
      ),
  };

  /// An open smile: a dome whose upper lip hangs between raised corners.
  static final _mouth = Mesh3.loft(
    (t, around) {
      final r = math.sin(t * math.pi);
      final x = r * math.cos(around);
      final y = r * math.sin(around);
      return V3(
        x,
        (y > 0 ? y * .12 : y) + .32 * x * x,
        math.cos(t * math.pi) * .25,
      );
    },
    rows: 11,
    segments: 24,
  );

  static final _curve = Mesh3.arc(
    radius: 1,
    thickness: .16,
    from: math.pi * 1.12,
    to: math.pi * 1.88,
    steps: 10,
  );

  static final _tail = Mesh3.tube(
    (t) => V3(math.sin(t * 2.6) * .09, -t * .62, 0),
    (t) => .2 * math.pow(1 - t, 1.4) + .055,
    rows: 12,
    segments: 12,
  );

  static void add(
    Renderer3 renderer,
    V3 position, {
    required double size,
    PipPose pose = const PipPose(),
    int alpha = 255,
  }) {
    final time = pose.time;
    final wide = size / math.sqrt(pose.stretch);
    final tall = size * pose.stretch;
    final basis = Basis3.yaw(pose.yaw)
        .multiply(Basis3.axisAngle(const V3(1, 0, 0), pose.pitch))
        .multiply(Basis3.axisAngle(const V3(0, 0, 1), pose.roll));
    V3 at(V3 p) =>
        position + basis.apply(V3(p.x * wide, p.y * tall, p.z * wide));
    int tint(int rgb) => alpha << 24 | rgb;
    final plain = tint(0xFFFFFF);

    void part(
      Mesh3 mesh,
      Material3 material,
      V3 place,
      V3 scale, {
      Basis3 turn = Basis3.identity,
      int? color,
      double bias = 0,
    }) => renderer.mesh(
      mesh,
      material,
      at(place),
      basis: basis.multiply(turn),
      scale: scale * size,
      tint: color ?? plain,
      bias: bias * size,
    );

    renderer.mesh(
      _body,
      Material3.seed,
      position,
      basis: basis,
      scale: V3(wide, tall, wide),
      tint: plain,
    );

    _addEars(part, pose);
    _addFace(part, pose, tint);

    // Hands: a round arm, a palm and three chubby fingers.
    for (final side in const [-1.0, 1.0]) {
      final swing = math.sin(pose.step) * pose.stride * side;
      final lift =
          pose.armLift +
          (side < 0 ? pose.wave : 0) +
          math.sin(time * 2.2 + side) * .05;
      final arm = Basis3.axisAngle(
        V3.up,
        -side * swing * .9,
      ).multiply(Basis3.axisAngle(const V3(0, 0, 1), side * lift));
      final shoulder = V3(side * .84, -.16, .16);
      V3 along(double out, [double up = 0, double front = 0]) =>
          shoulder + arm.apply(V3(side * out, up, front));
      part(
        ToyMeshes.sphere,
        Material3.teal,
        along(.2),
        const V3(.28, .16, .16),
        turn: arm,
      );
      part(
        ToyMeshes.sphere,
        Material3.teal,
        along(.47),
        const V3(.2, .19, .16),
        turn: arm,
        bias: -.02,
      );
      for (final (out, up, front) in const [
        (.47, .19, .04),
        (.63, .1, .06),
        (.62, -.07, .06),
      ]) {
        part(
          ToyMeshes.sphere,
          Material3.teal,
          along(out, up, front),
          const V3(.115, .11, .11),
          bias: -.05,
        );
      }
    }

    // Feet run in circles; the front one lifts.
    for (final side in const [-1.0, 1.0]) {
      final phase = pose.step + (side < 0 ? 0 : math.pi);
      final forward = math.sin(phase) * pose.stride;
      final lift = math.max(0, math.cos(phase)) * pose.stride;
      part(
        ToyMeshes.sphere,
        Material3.teal,
        pose.sitting
            ? V3(side * .42, -.8, .56 + math.sin(time * 1.7 + side) * .03)
            : V3(side * .38, -1.02 + lift * .3, .12 + forward * .55),
        pose.sitting ? const V3(.2, .29, .19) : const V3(.23, .18, .32),
        turn: pose.sitting
            ? Basis3.axisAngle(const V3(0, 0, 1), side * .42)
            : Basis3.axisAngle(const V3(1, 0, 0), -forward * .5 + lift * .5),
        bias: pose.sitting ? -.1 : 0,
      );
    }

    // The tail carries a small light; it trails behind while standing.
    final sway = math.sin(time * 3.1) * .12;
    final tail = pose.sitting
        ? Basis3.axisAngle(const V3(0, 0, 1), sway)
        : Basis3.axisAngle(const V3(1, 0, 0), 1.95 + sway);
    final root = pose.sitting ? const V3(0, -1, 0) : const V3(0, -.52, -.82);
    final tip = root + tail.apply(const V3(.06, -.7, 0));
    part(
      _tail,
      Material3.sprout,
      root,
      const V3(1, 1, 1),
      turn: tail,
      bias: .25,
    );
    final pulse = 1 + math.sin(time * 4.3) * .12;
    renderer.sprite(
      MaterialAtlas.flash,
      at(tip),
      size * .95 * pulse,
      size * .95 * pulse,
      basis: renderer.camera.facing,
      tint: (alpha * .75).round() << 24 | 0xFFC94A,
      bias: size * .05,
    );
    part(
      ToyMeshes.sphere,
      Material3.glow,
      tip,
      V3(.14 * pulse, .14 * pulse, .14 * pulse),
    );
  }

  static void _addEars(_Part part, PipPose pose) {
    part(
      ToyMeshes.sphere,
      Material3.seed,
      const V3(0, .97, 0),
      const V3(.24, .1, .2),
    );
    for (final side in const [-1.0, 1.0]) {
      final twitch = math.sin(pose.time * 1.9 + side * .8) * .05;
      final spread = side < 0 ? .95 : .52;
      final turn = Basis3.axisAngle(
        const V3(0, 0, 1),
        -side * (spread - pose.earLift * .5 + twitch),
      ).multiply(Basis3.axisAngle(const V3(1, 0, 0), -pose.earLift * .15));
      final (leaf, veins) = _leaves[side]!;
      final root = V3(side * .1, .95, 0);
      const scale = V3(1.5, 1.5, 1.5);
      part(leaf, Material3.ear, root, scale, turn: turn, bias: .02);
      part(veins, Material3.sprout, root, scale, turn: turn, bias: .01);
    }
  }

  static void _addFace(_Part part, PipPose pose, int Function(int rgb) tint) {
    /// Puts a part on the shell, [east] and [north] of the nose.
    void onShell(
      Mesh3 mesh,
      Material3 material,
      double east,
      double north,
      double height,
      V3 scale, {
      double turn = 0,
      int? color,
      double dx = 0,
      double dy = 0,
    }) {
      final out = V3(
        math.sin(east) * math.cos(north),
        math.sin(north),
        math.cos(east) * math.cos(north),
      );
      final right = V3.up.cross(out).normalized;
      final up = out.cross(right);
      part(
        mesh,
        material,
        out * height + right * dx + up * dy,
        scale,
        turn: Basis3(
          right,
          up,
          out,
        ).multiply(Basis3.axisAngle(const V3(0, 0, 1), turn)),
        color: color,
        bias: -(height - .9) * .5,
      );
    }

    const brown = 0x6B3A22;
    final sphere = ToyMeshes.sphere;
    final worried = pose.face == PipFace.worried;
    // A quick double blink every few seconds.
    final beat = pose.time % 3.7;
    final blink = beat < .13 || (beat > .28 && beat < .38);
    final shut = pose.face == PipFace.sleeping || blink;
    for (final side in const [-1.0, 1.0]) {
      final east = side * .41;
      const north = .16;
      if (shut) {
        onShell(
          _curve,
          Material3.ink,
          east,
          north,
          1.0,
          const V3(.17, .12, .17),
          dy: .02,
        );
      } else {
        final look = pose.gaze * .05 - side * .025;
        onShell(
          sphere,
          Material3.cloud,
          east,
          north,
          .98,
          const V3(.285, .345, .09),
          color: tint(brown),
          dy: .022,
        );
        onShell(
          sphere,
          Material3.white,
          east,
          north,
          1.0,
          const V3(.262, .316, .1),
        );
        onShell(
          sphere,
          Material3.teal,
          east,
          north,
          1.04,
          const V3(.21, .256, .08),
          color: tint(0xB8D8D0),
          dx: look,
        );
        onShell(
          sphere,
          Material3.cloud,
          east,
          north,
          1.065,
          const V3(.165, .205, .065),
          color: tint(0x10201F),
          dx: look,
        );
        onShell(
          sphere,
          Material3.cloud,
          east,
          north,
          1.1,
          const V3(.062, .07, .03),
          dx: look + .065,
          dy: .1,
        );
        onShell(
          ToyMeshes.bead,
          Material3.cloud,
          east,
          north,
          1.1,
          const V3(.03, .032, .02),
          dx: look - .07,
          dy: -.095,
        );
      }
      onShell(
        sphere,
        Material3.cloud,
        side * .4,
        .66,
        .99,
        const V3(.1, .03, .04),
        color: tint(brown),
        turn: side * (worried ? -.5 : -.16),
      );
      onShell(
        sphere,
        Material3.cloud,
        side * .7,
        -.21,
        .975,
        const V3(.145, .1, .05),
        color: tint(0xFF7E5C),
      );
    }
    switch (pose.face) {
      case PipFace.happy:
        onShell(
          _mouth,
          Material3.cloud,
          0,
          -.13,
          .99,
          const V3(.165, .175, .16),
          color: tint(0x7A2630),
        );
        onShell(
          sphere,
          Material3.cloud,
          0,
          -.13,
          1.02,
          const V3(.085, .055, .03),
          color: tint(0xFF7C66),
          dy: -.095,
        );
      case PipFace.worried:
        onShell(
          _curve,
          Material3.cloud,
          0,
          -.22,
          .99,
          const V3(.13, .1, .13),
          color: tint(brown),
          turn: math.pi,
          dy: -.05,
        );
      case PipFace.sleeping:
        onShell(
          sphere,
          Material3.cloud,
          0,
          -.17,
          .99,
          const V3(.06, .07, .05),
          color: tint(0x7A2630),
        );
    }
  }
}

typedef _Part =
    void Function(
      Mesh3 mesh,
      Material3 material,
      V3 place,
      V3 scale, {
      Basis3 turn,
      int? color,
      double bias,
    });
