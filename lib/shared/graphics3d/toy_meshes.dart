import 'dart:math' as math;
import 'dart:ui' as ui;

import '../../features/gameplay/domain/tile_model.dart';
import 'material_atlas.dart';
import 'math3.dart';
import 'mesh3.dart';
import 'renderer3.dart';

/// Shared models of the 3D toy world. Each is built once, on first use.
abstract final class ToyMeshes {
  static final tile = Mesh3.hexTile(radius: .985, thickness: .74, bevel: .17);

  /// Lighter versions of [tile] for a wall with many of them: one for tiles
  /// facing the viewer and one for the far side.
  static final wallFront = Mesh3.hexTile(
    radius: .985,
    thickness: .74,
    bevel: .17,
    cornerSteps: 2,
    bevelSteps: 2,
    back: false,
  );
  static final wallBack = Mesh3.hexTile(
    radius: .985,
    thickness: .74,
    bevel: .17,
    cornerSteps: 2,
    bevelSteps: 2,
  );
  static final layer = Mesh3.hexTile(
    radius: .86,
    thickness: .26,
    bevel: .09,
    dome: .035,
  );
  static final bed = Mesh3.hexTile(
    radius: 1.0,
    corner: .2,
    thickness: .7,
    bevel: .14,
    dome: .02,
  );
  static final socket = Mesh3.hexTile(
    radius: .84,
    corner: .22,
    thickness: .12,
    bevel: .05,
    dome: -.02,
  );
  static final bead = Mesh3.ball(segments: 8, rows: 6);
  static final sphere = Mesh3.ball(segments: 24, rows: 13).withCoarse(
    34,
    Mesh3.ball().withCoarse(
      11,
      Mesh3.ball(segments: 10, rows: 7).withCoarse(5, bead),
    ),
  );
  static final boulder = Mesh3.boulder(seed: 4);
  static final puff = Mesh3.puffy(
    lobes: 16,
    depth: .2,
    segments: 30,
    rows: 18,
  ).withCoarse(24, Mesh3.puffy(lobes: 16, depth: .2, segments: 20, rows: 12));

  /// Finer versions for when the Gloom fills the screen.
  static final _finePuff = Mesh3.puffy(
    lobes: 16,
    depth: .2,
    segments: 48,
    rows: 28,
  );
  static final _fineSphere = Mesh3.ball(segments: 28, rows: 15);
  static final cone = Mesh3.lathe(const [
    (0, 1),
    (.07, .985),
    (.13, .92),
    (.3, .5),
    (.46, 0),
  ], segments: 12);
  static final _smile = Mesh3.arc(
    radius: .3,
    thickness: .035,
    from: math.pi * 1.18,
    to: math.pi * 1.82,
  );

  /// Unit radius and height, with a rounded top edge and bark ridges.
  static final trunk = Mesh3.lathe(
    const [
      (0, 1),
      (.93, 1),
      (.98, .994),
      (1, .98),
      (1, .7),
      (1, .35),
      (1.02, .1),
      (1.1, 0),
    ],
    segments: 36,
    wobble: (angle, row) => row == 0 ? 1 : 1 + math.sin(angle * 9) * .02,
  );

  /// The pale cut face on top of [trunk].
  static final cut = Mesh3.lathe(const [
    (0, .02),
    (.8, .02),
    (.86, .01),
    (.87, 0),
  ], segments: 36);

  static final island = Mesh3.lathe(
    const [
      (0, 0),
      (.5, 0),
      (.84, -.01),
      (.94, -.04),
      (.99, -.1),
      (1, -.17),
      (.97, -.24),
      (.9, -.28),
    ],
    segments: 80,
    wobble: (angle, row) => row < 2
        ? 1
        : 1 + math.sin(angle * 7) * .014 + math.sin(angle * 3) * .016,
  );
  static final islandSoil = Mesh3.lathe(
    const [
      (.92, -.18),
      (.93, -.3),
      (.86, -.42),
      (.7, -.6),
      (.5, -.78),
      (.26, -.95),
      (0, -1.02),
    ],
    segments: 36,
    wobble: (angle, row) =>
        1 + math.sin(angle * 6 + row) * .04 + math.sin(angle * 11) * .02,
    bottomOcclusion: .45,
  );

  /// The Gloom as a puffy toy. [jolt] runs from 1 to 0 after a hit, [anger]
  /// turns it red and grim, [pressed] flattens it against the screen and [nod]
  /// tips its head forwards. Set [close] when it is drawn very large.
  static void addGloom(
    Renderer3 renderer,
    V3 position, {
    required double size,
    required double time,
    double jolt = 0,
    double anger = 0,
    double pressed = 0,
    double nod = 0,
    double stretch = 0,
    bool close = false,
  }) {
    final ball = close ? _fineSphere : sphere;
    final skin = anger > .25 ? Material3.coral : Material3.gloom;
    final heat = ((anger - .25) / .75).clamp(0.0, 1.0);
    final skinTint = anger > .25
        ? 0xFF000000 |
              (178 + 77 * heat).round() << 16 |
              (92 + 60 * heat).round() << 8 |
              (228 - 118 * heat).round()
        : 0xFFFFFFFF;
    final squash =
        1 +
        stretch +
        math.sin(time * 2.6) * .03 -
        math.sin(jolt * math.pi * 3) * jolt * .16;
    final wide = size / math.sqrt(squash) * (1 + pressed * .16);
    final tall = size * squash;
    final lean =
        math.sin(time * 1.7) * .07 +
        math.sin(jolt * 22) * jolt * .12 +
        math.sin(time * 16) * stretch * .22;
    // Look slightly upwards, straight at the player.
    final basis = Basis3.axisAngle(
      const V3(0, 0, 1),
      lean,
    ).multiply(Basis3.axisAngle(const V3(1, 0, 0), nod - .2));
    V3 at(double x, double y, double z) =>
        position +
        basis.apply(V3(x * wide, y * tall, z * wide * (1 - pressed * .4)));

    renderer.mesh(
      close ? _finePuff : puff,
      skin,
      position,
      basis: basis,
      scale: V3(wide, tall * .92, wide * (1 - pressed * .4)),
      tint: skinTint,
    );
    for (final (x, y, z, tilt, length) in const [
      (0.0, .74, .1, 0.0, .62),
      (-.42, .62, .1, .5, .5),
      (.42, .62, .1, -.5, .5),
      (-.72, .3, -.1, 1.0, .4),
      (.72, .3, -.1, -1.0, .4),
    ]) {
      renderer.mesh(
        cone,
        skin,
        at(x, y, z),
        basis: basis.multiply(Basis3.axisAngle(const V3(0, 0, 1), tilt)),
        scale: V3(size * .42, size * length, size * .42),
        tint: skinTint,
        bias: .4,
      );
    }
    final shut = jolt > .55 ? .25 : 1.0;
    for (final side in const [-1.0, 1.0]) {
      renderer
        ..mesh(
          ball,
          Material3.white,
          at(side * .3, .1, .8),
          basis: basis,
          scale: V3(size * .23, size * .3 * shut, size * .16),
          bias: -1.6,
        )
        ..mesh(
          ball,
          Material3.glow,
          at(side * .27, .07, .9),
          basis: basis,
          scale: V3(size * .15, size * .2 * shut, size * .1),
          bias: -1.7,
        )
        ..mesh(
          ball,
          Material3.ink,
          at(side * .25, .07, .97),
          basis: basis,
          scale: V3(size * .075, size * .12 * shut, size * .06),
          bias: -1.8,
        )
        ..mesh(
          sphere,
          Material3.ink,
          at(side * (.32 - anger * .03), .47 - anger * .13, .82 + anger * .1),
          basis: basis.multiply(
            Basis3.axisAngle(const V3(0, 0, 1), side * (.38 + anger * .22)),
          ),
          scale: V3(size * .24, size * (.065 + anger * .035), size * .08),
          bias: -1.8,
        );
    }
    if (stretch > .04 && anger <= .25) {
      renderer.mesh(
        sphere,
        Material3.ink,
        at(0, -.29, .91),
        basis: basis,
        scale: V3(size * .105, size * (.1 + stretch * .26), size * .065),
        bias: -1.8,
      );
      return;
    }
    renderer.mesh(
      _smile,
      Material3.ink,
      at(0, anger > .25 ? -.62 : -.14, anger > .25 ? .82 : .9),
      // Turned upside down the smile is a scowl.
      basis: anger > .25
          ? basis.multiply(Basis3.axisAngle(const V3(0, 0, 1), math.pi))
          : basis,
      scale: V3(size, size, size),
      bias: -1.8,
    );
  }

  /// A glossy seed with a sprout, ready to burst.
  static void addSeedBomb(
    Renderer3 renderer,
    V3 position, {
    required Basis3 basis,
    required double size,
    required TileColorType color,
    int tint = 0xFFFFFFFF,
  }) {
    if (size <= .01) return;
    final out = basis.z;
    renderer
      ..mesh(
        sphere,
        Material3.ink,
        position,
        basis: basis,
        scale: V3(size, size, size),
        tint: tint,
      )
      ..mesh(
        sphere,
        Material3.of(color),
        position + V3.up * (size * .8),
        basis: basis,
        scale: V3(size * .42, size * .26, size * .42),
        tint: tint,
        bias: -.05,
      );
    for (final side in const [-1.0, 1.0]) {
      renderer.mesh(
        bead,
        Material3.leaf,
        position + V3.up * (size * 1.16) + basis.x * (side * size * .24),
        basis: basis.multiply(Basis3.axisAngle(const V3(0, 0, 1), side * .6)),
        scale: V3(size * .32, size * .13, size * .2),
        tint: tint,
        bias: -.1,
      );
    }
    renderer.sprite(
      MaterialAtlas.symbol(color),
      position + out * (size * 1.01),
      size * 1.05,
      size * 1.05,
      basis: basis,
      tint: tint,
      sortWith: position,
      bias: -.12,
    );
  }

  static final _band = Mesh3.arc(
    radius: 1,
    thickness: .15,
    from: 0,
    to: math.pi * 2,
    steps: 22,
  );
  static final _bow = Mesh3.arc(
    radius: 1,
    thickness: .13,
    from: 0,
    to: math.pi,
    steps: 12,
  );

  /// A ball with a golden ring that will sweep around the tower.
  static void addRingSeed(
    Renderer3 renderer,
    V3 position, {
    required Basis3 basis,
    required double size,
    required double time,
    required TileColorType color,
    int tint = 0xFFFFFFFF,
  }) {
    if (size <= .01) return;
    final tilt = basis.multiply(
      Basis3.axisAngle(const V3(1, 0, 0), 1.25 + math.sin(time * 3) * .12),
    );
    renderer
      ..mesh(
        sphere,
        Material3.of(color),
        position,
        basis: basis,
        scale: V3(size * .82, size * .82, size * .82),
        tint: tint,
      )
      ..mesh(
        _band,
        Material3.glow,
        position,
        basis: tilt,
        scale: V3(size * 1.12, size * 1.12, size * 1.12),
        tint: tint,
        bias: -.1,
      )
      ..sprite(
        MaterialAtlas.symbol(color),
        position + basis.z * (size * .84) + V3.up * (size * .1),
        size * .8,
        size * .8,
        basis: basis,
        tint: tint,
        sortWith: position,
        bias: -.12,
      );
  }

  /// A pearl with a rainbow on it, for taking all tiles of one colour.
  static void addRainbowSeed(
    Renderer3 renderer,
    V3 position, {
    required Basis3 basis,
    required double size,
    required TileColorType color,
    int tint = 0xFFFFFFFF,
  }) {
    if (size <= .01) return;
    renderer.mesh(
      sphere,
      Material3.white,
      position,
      basis: basis,
      scale: V3(size, size, size * .8),
      tint: tint,
    );
    final front = position + basis.z * (size * .62) - V3.up * (size * .12);
    for (final (radius, material) in const [
      (.74, Material3.coral),
      (.56, Material3.lemon),
      (.38, Material3.aqua),
    ]) {
      renderer.mesh(
        _bow,
        material,
        front,
        basis: basis,
        scale: V3(size * radius, size * radius, size * .9),
        tint: tint,
        bias: -.1,
      );
    }
    renderer.sprite(
      MaterialAtlas.symbol(color),
      position + basis.z * (size * .86) - V3.up * (size * .3),
      size * .8,
      size * .8,
      basis: basis,
      tint: tint,
      sortWith: position,
      bias: -.14,
    );
    for (final side in const [-1.0, 1.0]) {
      renderer.mesh(
        sphere,
        Material3.cloud,
        front + basis.x * (side * size * .56) - V3.up * (size * .1),
        basis: basis,
        scale: V3(size * .26, size * .18, size * .16),
        tint: tint,
        bias: -.16,
      );
    }
  }

  /// A round clock standing on the front of a tile.
  static void addClock(
    Renderer3 renderer,
    V3 position, {
    required Basis3 basis,
    required double size,
    required double time,
    int tint = 0xFFFFFFFF,
  }) {
    V3 at(double x, double y, double z) =>
        position + (basis.x * x + V3.up * y + basis.z * z) * size;
    renderer
      ..mesh(
        sphere,
        Material3.glow,
        position,
        basis: basis,
        scale: V3(size, size, size * .3),
        tint: tint,
        bias: -.05,
      )
      ..mesh(
        sphere,
        Material3.white,
        at(0, 0, .16),
        basis: basis,
        scale: V3(size * .78, size * .78, size * .2),
        tint: tint,
        bias: -.1,
      );
    for (final (turn, length) in [(-time * 2.4, .52), (-time * .2, .36)]) {
      renderer.mesh(
        bead,
        Material3.ink,
        at(-math.sin(turn) * length * .45, math.cos(turn) * length * .45, .37),
        basis: basis.multiply(Basis3.axisAngle(const V3(0, 0, 1), turn)),
        scale: V3(size * .08, size * length * .6, size * .06),
        tint: tint,
        bias: -.15,
      );
    }
    for (final side in const [-1.0, 1.0]) {
      renderer.mesh(
        bead,
        Material3.coral,
        at(side * .6, .82, 0),
        basis: basis,
        scale: V3(size * .3, size * .26, size * .22),
        tint: tint,
        bias: -.02,
      );
    }
  }

  /// A splash of the Gloom with sleepy eyes that covers a tile.
  static void addMurk(
    Renderer3 renderer,
    V3 position, {
    required Basis3 basis,
    required double size,
    required double time,
    int tint = 0xFFFFFFFF,
  }) {
    if (size <= .01) return;
    final breath = 1 + math.sin(time * 3) * .035;
    renderer.mesh(
      puff,
      Material3.gloom,
      position,
      basis: basis,
      scale: V3(size * breath, size / breath, size * .5),
      tint: tint,
      bias: -.05,
    );
    for (final side in const [-1.0, 1.0]) {
      for (final (material, wide, tall, out, bias) in const [
        (Material3.white, .2, .24, .44, -.1),
        (Material3.ink, .1, .14, .56, -.15),
      ]) {
        renderer.mesh(
          sphere,
          material,
          position +
              basis.x * (side * size * .3) +
              V3.up * (size * .1) +
              basis.z * (size * out),
          basis: basis,
          scale: V3(size * wide, size * tall, size * .1),
          tint: tint,
          bias: bias,
        );
      }
    }
  }

  static void addCloud(Renderer3 renderer, V3 position, double size) {
    for (final (x, y, z, s) in const [
      (-1.05, -.12, -.1, .62),
      (1.1, -.16, -.1, .58),
      (0.1, .22, 0.0, .95),
      (-.5, -.2, .3, .6),
      (.6, -.22, .3, .62),
    ]) {
      renderer.mesh(
        sphere,
        Material3.cloud,
        position + V3(x, y, z) * size,
        scale: V3(s * size, s * size * .82, s * size),
      );
    }
  }

  static void addFlower(
    Renderer3 renderer,
    V3 position,
    Material3 material,
    double size, {
    double sway = 0,
  }) {
    final head = position + V3(sway * size, size * 1.1, 0);
    renderer.mesh(
      sphere,
      Material3.leaf,
      position + V3(sway * size * .5, size * .5, 0),
      scale: V3(size * .1, size * .6, size * .1),
      bias: .1,
    );
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * 2 / 5 + .3;
      renderer.mesh(
        sphere,
        material,
        head + V3(math.cos(a), math.sin(a), 0) * (size * .4),
        scale: V3(size * .32, size * .32, size * .18),
      );
    }
    renderer.mesh(
      bead,
      Material3.glow,
      head + V3(0, 0, size * .14),
      scale: V3(size * .24, size * .24, size * .18),
      bias: -.1,
    );
  }

  static void addBush(Renderer3 renderer, V3 position, double size) =>
      renderer.mesh(
        puff,
        Material3.leaf,
        position + V3(0, size * .5, 0),
        scale: V3(size, size * .85, size),
      );
}

/// A bright cartoon sky with a soft sun.
void paintToySky(
  ui.Canvas canvas,
  ui.Size size, {
  List<ui.Color> colors = const [
    ui.Color(0xFF2E9BFF),
    ui.Color(0xFF6CC8FF),
    ui.Color(0xFFBDEBFF),
    ui.Color(0xFFFFF1D6),
  ],
}) {
  final rect = ui.Offset.zero & size;
  canvas.drawRect(
    rect,
    ui.Paint()
      ..shader = ui.Gradient.linear(
        rect.topCenter,
        rect.bottomCenter,
        colors,
        const [0, .4, .76, 1],
      ),
  );
  final sun = ui.Offset(size.width * .14, size.height * .1);
  canvas.drawCircle(
    sun,
    size.width * .75,
    ui.Paint()
      ..shader = ui.Gradient.radial(
        sun,
        size.width * .75,
        const [
          ui.Color(0xFFFFFFFF),
          ui.Color(0x66FFF6C8),
          ui.Color(0x00FFF6C8),
        ],
        const [.1, .3, 1],
      ),
  );
}

/// A floating meadow at height zero, with clouds and neighbouring islands.
void paintToyIsland(Renderer3 renderer, double time, {required double radius}) {
  paintToyBackdrop(renderer, time);
  paintToyGround(renderer, time, radius: radius);
}

/// The clouds and small islands in the distance.
void paintToyBackdrop(
  Renderer3 renderer,
  double time, {
  int grass = 0xFFFFFFFF,
  int soil = 0xFFFFFFFF,
}) {
  final drift = math.sin(time * .25) * .6;
  ToyMeshes.addCloud(renderer, V3(-6.4 + drift, 15.5, -16), 2.2);
  ToyMeshes.addCloud(renderer, V3(6.8 - drift, 11, -14), 1.9);
  ToyMeshes.addCloud(renderer, V3(-6.6 - drift, 4.5, -12), 1.7);

  void floating(V3 at, double size) {
    final bob = V3(0, math.sin(time * .8 + at.x) * .2, 0);
    renderer
      ..mesh(
        ToyMeshes.islandSoil,
        Material3.soil,
        at + bob,
        scale: V3(size, size, size),
        tint: soil,
        bias: .2,
      )
      ..mesh(
        ToyMeshes.island,
        Material3.grass,
        at + bob,
        scale: V3(size, size, size),
        tint: grass,
        bias: .1,
      );
    ToyMeshes.addBush(renderer, at + bob + V3(size * .2, 0, 0), size * .4);
  }

  floating(const V3(6.6, 5.2, -11), 1.7);
  floating(const V3(-6.2, 10.4, -13), 1.4);
}

/// The meadow at height zero, drawn before everything that stands on it.
void paintToyGround(
  Renderer3 renderer,
  double time, {
  required double radius,
  int grass = 0xFFFFFFFF,
  int soil = 0xFFFFFFFF,
}) {
  renderer
    ..mesh(
      ToyMeshes.islandSoil,
      Material3.soil,
      V3.zero,
      scale: V3(radius, radius * .8, radius),
      tint: soil,
      bias: 9,
    )
    ..mesh(
      ToyMeshes.island,
      Material3.grass,
      V3.zero,
      scale: V3(radius, radius * .8, radius),
      tint: grass,
      bias: 8,
    )
    ..sprite(
      MaterialAtlas.shadow,
      const V3(.35, .02, .2),
      radius * 2,
      radius * 2,
      basis: Basis3.flat,
      tint: 0x9AFFFFFF,
      bias: 7,
    );
  final sway = math.sin(time * 1.6) * .1;
  for (final (angle, distance, kind, size) in const [
    (.35, .9, 0, .5),
    (.62, .84, 1, .55),
    (1.15, .9, 2, .42),
    (1.9, .9, 3, .46),
    (2.35, .86, 1, .6),
    (2.75, .9, 0, .44),
    (3.6, .8, 1, .8),
    (5.6, .8, 1, .8),
  ]) {
    final at = V3(
      math.cos(angle) * distance * radius,
      0,
      math.sin(angle) * distance * radius,
    );
    switch (kind) {
      case 1:
        ToyMeshes.addBush(renderer, at, size);
      default:
        ToyMeshes.addFlower(
          renderer,
          at,
          const [
            Material3.coral,
            Material3.pink,
            Material3.lemon,
            Material3.white,
          ][kind],
          size,
          sway: sway,
        );
    }
  }
}
