import 'dart:math' as math;
import 'dart:typed_data';

import 'math3.dart';

/// A smooth-shaded triangle mesh with baked ambient occlusion.
class Mesh3 {
  Mesh3._(this.positions, this.normals, this.occlusion, this.indices);

  final Float32List positions;
  final Float32List normals;
  final Float32List occlusion;
  final Uint16List indices;

  int get vertexCount => occlusion.length;

  /// A coarser version, drawn while the mesh covers a radius of fewer than
  /// [_coarseBelow] logical pixels.
  Mesh3? _coarse;
  double _coarseBelow = 0;

  /// Sets the coarser version and returns this mesh.
  Mesh3 withCoarse(double below, Mesh3 mesh) {
    _coarse = mesh;
    _coarseBelow = below;
    return this;
  }

  /// The version that is good enough for a [radius] in logical pixels.
  Mesh3 forRadius(double radius) {
    var mesh = this;
    while (mesh._coarse != null && radius < mesh._coarseBelow) {
      mesh = mesh._coarse!;
    }
    return mesh;
  }

  /// Builds a grid of [rows] rings with [columns] points each. The columns
  /// wrap around, and every triangle is wound to face along its normals.
  factory Mesh3._rings(
    int rows,
    int columns,
    (V3 position, V3 normal, double occlusion) Function(int row, int column)
    vertex,
  ) {
    final count = rows * columns;
    final positions = Float32List(count * 3);
    final normals = Float32List(count * 3);
    final occlusion = Float32List(count);
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final i = row * columns + column;
        final (p, n, o) = vertex(row, column);
        positions
          ..[i * 3] = p.x
          ..[i * 3 + 1] = p.y
          ..[i * 3 + 2] = p.z;
        normals
          ..[i * 3] = n.x
          ..[i * 3 + 1] = n.y
          ..[i * 3 + 2] = n.z;
        occlusion[i] = o;
      }
    }
    V3 at(Float32List list, int i) =>
        V3(list[i * 3], list[i * 3 + 1], list[i * 3 + 2]);
    final indices = <int>[];
    void triangle(int a, int b, int c) {
      final pa = at(positions, a);
      final face = (at(positions, b) - pa).cross(at(positions, c) - pa);
      if (face.length < 1e-9) return;
      final normal = at(normals, a) + at(normals, b) + at(normals, c);
      indices.addAll(face.dot(normal) >= 0 ? [a, b, c] : [a, c, b]);
    }

    for (var row = 0; row + 1 < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final next = (column + 1) % columns;
        final a = row * columns + column;
        final b = row * columns + next;
        final c = a + columns;
        final d = b + columns;
        triangle(a, b, d);
        triangle(a, d, c);
      }
    }
    return Mesh3._(positions, normals, occlusion, Uint16List.fromList(indices));
  }

  /// A pillowy hexagon in the XY plane whose face looks along +Z. Leave out
  /// the [back] for tiles that are only ever seen from the front.
  factory Mesh3.hexTile({
    double radius = 1,
    double corner = .26,
    double thickness = .6,
    double bevel = .15,
    double dome = .07,
    int cornerSteps = 3,
    int bevelSteps = 3,
    bool back = true,
  }) {
    final half = thickness / 2;
    final reach = radius - corner / math.cos(math.pi / 6);
    final columns = 6 * (cornerSteps + 1);
    const tilt = .27;
    // inset from the rim, scale towards the centre, height, normal angle
    // (0 looks along Z, pi / 2 looks outwards) and ambient occlusion.
    final rings = <(double, double, double, double, double)>[
      (corner, 0, half + dome, 0, 1),
      (bevel, .42, half + dome * .8, tilt * .42, 1),
      (bevel, .78, half + dome * .4, tilt * .78, 1),
      for (var i = 0; i <= bevelSteps; i++)
        () {
          final angle = tilt + (math.pi / 2 - tilt) * i / bevelSteps;
          return (
            bevel * (1 - math.sin(angle)),
            1.0,
            half - bevel * (1 - math.cos(angle)) * .9,
            angle,
            1 - i / bevelSteps * .09,
          );
        }(),
      (0, 1, -half * .2, math.pi / 2, .74),
      if (back) ...[
        (0, 1, -half + bevel, math.pi / 2, .62),
        (bevel, 1, -half, math.pi * .85, .74),
        (corner, 0, -half, math.pi, .8),
      ] else
        (0, 1, -half, math.pi / 2, .6),
    ];
    return Mesh3._rings(rings.length, columns, (row, column) {
      final (inset, scale, z, tiltAngle, ao) = rings[row];
      final side = column ~/ (cornerSteps + 1);
      final step = column % (cornerSteps + 1);
      final center = side * math.pi / 3;
      final angle = center - math.pi / 6 + step / cornerSteps * math.pi / 3;
      final arc = corner - inset;
      final x = (math.cos(center) * reach + math.cos(angle) * arc) * scale;
      final y = (math.sin(center) * reach + math.sin(angle) * arc) * scale;
      final out = math.sin(tiltAngle);
      // The face is a round pillow; only the rim follows the six sides.
      final round = tiltAngle < tilt
          ? 1.0
          : tiltAngle == tilt
          ? .5
          : 0.0;
      var turn = math.atan2(y, x) - angle;
      turn -= (turn / (2 * math.pi)).round() * 2 * math.pi;
      final azimuth = angle + turn * round;
      return (
        V3(x, y, z),
        V3(
          math.cos(azimuth) * out,
          math.sin(azimuth) * out,
          math.cos(tiltAngle),
        ).normalized,
        ao,
      );
    });
  }

  /// Revolves a profile of (radius, height) points around the Y axis. List the
  /// points from top to bottom.
  factory Mesh3.lathe(
    List<(double, double)> profile, {
    int segments = 28,
    double Function(double angle, int row)? wobble,
    double bottomOcclusion = .7,
  }) {
    V3 slope(int row) {
      final (r0, y0) = profile[math.max(0, row - 1)];
      final (r1, y1) = profile[math.min(profile.length - 1, row + 1)];
      return V3(y0 - y1, r1 - r0, 0).normalized;
    }

    return Mesh3._rings(profile.length, segments, (row, column) {
      final angle = column / segments * math.pi * 2;
      final (r, y) = profile[row];
      final radius = r * (wobble?.call(angle, row) ?? 1);
      final n = r == 0 && row == 0 ? V3.up : slope(row);
      return (
        V3(math.cos(angle) * radius, y, math.sin(angle) * radius),
        V3(math.cos(angle) * n.x, n.y, math.sin(angle) * n.x).normalized,
        1 - (1 - bottomOcclusion) * row / (profile.length - 1),
      );
    });
  }

  /// A ball whose distance from the centre is [shape] of the direction.
  factory Mesh3.ball({
    int segments = 14,
    int rows = 9,
    double Function(V3 direction)? shape,
    double bottomOcclusion = .82,
  }) {
    V3 direction(double latitude, double longitude) => V3(
      math.sin(latitude) * math.cos(longitude),
      math.cos(latitude),
      math.sin(latitude) * math.sin(longitude),
    );
    V3 surface(V3 d) => shape == null ? d : d * shape(d);
    return Mesh3._rings(rows, segments, (row, column) {
      final d = direction(
        row / (rows - 1) * math.pi,
        column / segments * math.pi * 2,
      );
      final p = surface(d);
      var normal = d;
      if (shape != null) {
        const e = .02;
        final side = (d.y.abs() > .95 ? const V3(1, 0, 0) : V3.up)
            .cross(d)
            .normalized;
        final other = d.cross(side);
        final a = surface((d + side * e).normalized) - p;
        final b = surface((d + other * e).normalized) - p;
        normal = a.cross(b).normalized;
        if (normal.dot(d) < 0) normal = normal * -1;
      }
      return (p, normal, 1 - (1 - bottomOcclusion) * (1 - d.y) / 2);
    });
  }

  /// A puffy ball made of [lobes] soft bumps.
  factory Mesh3.puffy({
    int lobes = 14,
    double depth = .24,
    double softness = 7,
    int segments = 34,
    int rows = 22,
  }) {
    final centers = [
      for (var i = 0; i < lobes; i++)
        () {
          final y = 1 - 2 * (i + .5) / lobes;
          final r = math.sqrt(1 - y * y);
          final a = i * 2.399963;
          return V3(math.cos(a) * r, y, math.sin(a) * r);
        }(),
    ];
    return Mesh3.ball(
      segments: segments,
      rows: rows,
      shape: (d) {
        var best = 0.0;
        for (final center in centers) {
          best = math.max(best, d.dot(center));
        }
        return 1 - depth * math.pow(1 - best, .8) * softness / 3;
      },
    );
  }

  /// A chunky boulder: a ball cut by a few planes with worn edges.
  factory Mesh3.boulder({int seed = 1}) {
    final random = math.Random(seed);
    final planes = [
      (V3.up, .66),
      for (var i = 0; i < 9; i++)
        (
          V3(
            math.cos(i * 2.4) * (.75 + random.nextDouble() * .3),
            .75 - i * .17,
            math.sin(i * 2.4) * (.75 + random.nextDouble() * .3),
          ).normalized,
          .66 + random.nextDouble() * .16,
        ),
    ];
    return Mesh3.ball(
      segments: 36,
      rows: 24,
      bottomOcclusion: .5,
      shape: (d) {
        var sum = 1.0;
        for (final (normal, distance) in planes) {
          final facing = d.dot(normal);
          if (facing > .05) sum += math.pow(facing / distance, 34);
        }
        return math.pow(sum, -1 / 34).toDouble();
      },
    );
  }

  /// A round tube bent along part of a circle in the XY plane.
  factory Mesh3.arc({
    required double radius,
    required double thickness,
    required double from,
    required double to,
    int steps = 9,
    int segments = 7,
  }) => Mesh3._rings(steps + 3, segments, (row, column) {
    final t = ((row - 1) / steps).clamp(0.0, 1.0);
    final cap = row == 0 || row == steps + 2;
    final along = from + (to - from) * t;
    final around = column / segments * math.pi * 2;
    final out = V3(math.cos(along), math.sin(along), 0);
    final normal = out * math.cos(around) + V3(0, 0, math.sin(around));
    return (out * radius + normal * (cap ? 0 : thickness), normal, 1);
  });

  /// Any closed tube-like surface: [surface] maps the way along it (0 to 1)
  /// and the angle around it to a point. Normals follow from its slope.
  factory Mesh3.loft(
    V3 Function(double along, double around) surface, {
    int rows = 12,
    int segments = 14,
    double Function(double along, double around)? occlusion,
  }) {
    V3 slope(double along, double around) {
      const e = .01;
      // The ends are single points, so read their slope just inside.
      final a = along.clamp(.02, .98);
      return (surface(a + e, around) - surface(a - e, around))
          .cross(surface(a, around + e) - surface(a, around - e))
          .normalized;
    }

    var outward = 0.0;
    for (var i = 0; i < 24; i++) {
      final around = i / 24 * math.pi * 2;
      final across = surface(.5, around) - surface(.5, around + math.pi);
      outward += slope(.5, around).dot(across);
    }
    final sign = outward < 0 ? -1.0 : 1.0;
    return Mesh3._rings(rows, segments, (row, column) {
      final along = row / (rows - 1);
      final around = column / segments * math.pi * 2;
      return (
        surface(along, around),
        slope(along, around) * sign,
        occlusion?.call(along, around) ?? 1,
      );
    });
  }

  /// A round tube through [path], [radius] wide along its way.
  factory Mesh3.tube(
    V3 Function(double along) path,
    double Function(double along) radius, {
    int rows = 10,
    int segments = 7,
  }) => Mesh3.loft(
    (along, around) {
      final a = along.clamp(.01, .99);
      final ahead = (path(a + .01) - path(a - .01)).normalized;
      final side = ahead.cross(const V3(.03, .02, 1)).normalized;
      final other = side.cross(ahead);
      // Round off both ends.
      final end = math.min(along, 1 - along) * (rows - 1);
      final r = end < .5 ? 0.0 : radius(along);
      return path(along) +
          side * (math.cos(around) * r) +
          other * (math.sin(around) * r);
    },
    rows: rows,
    segments: segments,
  );

  /// A box with rounded edges, centred on the origin.
  factory Mesh3.block(
    double width,
    double height,
    double depth, {
    double bevel = .16,
    double bottomOcclusion = .7,
  }) {
    // Corner arcs of the outline seen from above, stacked with a rounded rim.
    const steps = 3;
    const columns = 4 * (steps + 1);
    final hw = width / 2 - bevel;
    final hh = height / 2;
    final hd = depth / 2 - bevel;
    final rings = <(double, double, double, double)>[
      // scale of the core, bevel share, height, tilt of the normal
      (0, 0, hh, 0),
      for (var i = 0; i <= steps; i++)
        () {
          final tilt = math.pi / 2 * i / steps;
          return (1.0, math.sin(tilt), hh - bevel * (1 - math.cos(tilt)), tilt);
        }(),
      (1, 1, -hh + bevel, math.pi / 2),
      (1, .3, -hh, math.pi * .8),
      (0, 0, -hh, math.pi),
    ];
    return Mesh3._rings(rings.length, columns, (row, column) {
      final (core, share, y, tilt) = rings[row];
      final corner = column ~/ (steps + 1);
      final step = column % (steps + 1);
      final angle = corner * math.pi / 2 + step / steps * math.pi / 2;
      final sx = corner == 0 || corner == 3 ? 1.0 : -1.0;
      final sz = corner < 2 ? 1.0 : -1.0;
      final out = V3(math.cos(angle), 0, math.sin(angle));
      return (
        V3(sx * hw * core, y, sz * hd * core) + out * (bevel * share),
        (out * math.sin(tilt) + V3.up * math.cos(tilt)).normalized,
        y > hh - bevel * 1.5 ? 1 : bottomOcclusion,
      );
    });
  }

  /// Joins meshes that share a material into one.
  factory Mesh3.merge(List<Mesh3> parts) {
    final indices = <int>[];
    var base = 0;
    for (final part in parts) {
      indices.addAll(part.indices.map((i) => i + base));
      base += part.vertexCount;
    }
    Float32List join(Float32List Function(Mesh3 mesh) list) =>
        Float32List.fromList([for (final part in parts) ...list(part)]);
    return Mesh3._(
      join((mesh) => mesh.positions),
      join((mesh) => mesh.normals),
      join((mesh) => mesh.occlusion),
      Uint16List.fromList(indices),
    );
  }
}
