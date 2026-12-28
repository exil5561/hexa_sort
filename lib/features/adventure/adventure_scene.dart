import 'dart:math' as math;
import 'dart:ui' as ui;

import '../../shared/graphics3d/material_atlas.dart';
import '../../shared/graphics3d/math3.dart';
import '../../shared/graphics3d/mesh3.dart';
import '../../shared/graphics3d/pip_model.dart';
import '../../shared/graphics3d/renderer3.dart';
import '../../shared/graphics3d/toy_look.dart';
import '../../shared/graphics3d/toy_meshes.dart';
import '../gameplay/domain/tile_model.dart';
import 'adventure.dart';

enum _SparkKind { puff, petal, flash }

class _Spark {
  _Spark(
    this.kind,
    this.material,
    this.position,
    this.velocity, {
    required this.size,
    required this.life,
  });

  final _SparkKind kind;
  final Material3 material;
  V3 position;
  V3 velocity;
  final double size;
  final double life;
  double age = 0;
}

/// Something in the distance, drawn once around [origin] on the screen.
typedef _Still = ({ui.Picture picture, ui.Offset origin, double focal});

/// A stretch of ground of one height.
typedef _Ground = ({int from, int to, int height});

/// Draws an [Adventure] as a row of toy islands and animates Pip.
class AdventureScene {
  AdventureScene(
    this.run, {
    required int world,
    required MaterialAtlas atlas,
    this.autoRun = false,
    this.reducedMotion = false,
    bool gardenArt = false,
  }) : garden = world == 0 && gardenArt,
       _look = ToyLook.all[world % ToyLook.all.length],
       renderer = Renderer3(atlas) {
    _survey();
    _cameraX = _wantedX;
    _cameraY = _wantedY;
  }

  final Adventure run;
  final bool autoRun;
  final bool reducedMotion;
  final bool garden;
  final Renderer3 renderer;
  final ToyLook _look;
  final math.Random _random = math.Random(5);

  final List<_Ground> _grounds = [];
  final List<({int from, int to, int low})> _islands = [];
  final List<({int from, int to, int row})> _platforms = [];
  final List<_Spark> _sparks = [];
  final Map<(int, int), _Still> _stills = {};

  /// Seconds since a hex was hit or a spring was used, by cell or index.
  final Map<int, double> _bumps = {};
  final Map<int, double> _springs = {};

  double _time = 1;
  double _late = 0;
  double _cameraX = 0;
  double _cameraY = 0;
  double _yaw = .6;
  double _stepPhase = 0;
  double _squash = 0;
  double _squashSpeed = 0;

  /// Shows more of the den while the Gloom fights.
  double _zoom = 1;
  double _shake = 0;
  double _bossJolt = 0;
  double _beaten = 0;

  static const _dist = 24.0;
  double get _pipSize => garden ? .56 : .48;

  static final _dome = Mesh3.lathe(const [
    (0, .62),
    (.3, .59),
    (.62, .47),
    (.88, .26),
    (1, .06),
    (.94, -.04),
    (.4, -.02),
    (0, 0),
  ], segments: 24);
  static final _hill = Mesh3.ball(segments: 32, rows: 18, bottomOcclusion: 1);
  static Mesh3 _leaves(int segments, int rows) =>
      Mesh3.puffy(lobes: 12, depth: .22, segments: segments, rows: rows);
  static final _crown = _leaves(20, 12).withCoarse(16, _leaves(14, 9));
  static Mesh3 _blossom(int segments, int rows) => Mesh3.ball(
    segments: segments,
    rows: rows,
    shape: (d) => .84 + .16 * math.cos(math.atan2(d.x, d.y) * 5) * _flat(d),
  );
  static final _coin = _blossom(24, 13).withCoarse(20, _blossom(15, 8));
  static Mesh3 _starShape(int segments, int rows) => Mesh3.ball(
    segments: segments,
    rows: rows,
    bottomOcclusion: .95,
    shape: (d) {
      final tip = .5 + .5 * math.cos(math.atan2(d.x, d.y) * 5);
      return .58 + .42 * math.pow(tip, 1.5) * _flat(d);
    },
  );
  static final _star = _starShape(28, 21).withCoarse(32, _starShape(20, 13));
  static final Map<(int, int, int), Mesh3> _blocks = {};

  static double _flat(V3 d) => math.sqrt(d.x * d.x + d.y * d.y);

  static Mesh3 _block(
    double width,
    double height,
    double depth, {
    double bevel = .2,
  }) => _blocks.putIfAbsent(
    ((width * 20).round(), (height * 20).round(), (depth * 20).round()),
    () =>
        Mesh3.block(width, height, depth, bevel: math.min(bevel, height * .45)),
  );

  /// A repeatable random number from 0 to 1.
  static double _noise(int a, [int b = 0]) {
    final v = math.sin(a * 127.1 + b * 311.7) * 43758.5453;
    return v - v.floorToDouble();
  }

  /// Splits the map into stretches that are drawn as one piece each.
  void _survey() {
    final map = run.map;
    int heightOf(int column) {
      var height = 0;
      while (height < map.height &&
          map.tiles[height * map.width + column] == AdventureTile.ground) {
        height++;
      }
      return height;
    }

    var from = 0;
    for (var c = 1; c <= map.width; c++) {
      if (c < map.width && heightOf(c) == heightOf(from)) continue;
      final height = heightOf(from);
      // The first and last island run on past the edge of the level.
      final left = from == 0 ? -7 : from;
      final right = c == map.width ? c + 7 : c;
      if (height > 0) {
        _grounds.add((from: left, to: right, height: height));
        final last = _islands.isEmpty ? null : _islands.last;
        if (last != null && last.to == left) {
          _islands.last = (
            from: last.from,
            to: right,
            low: math.min(last.low, height),
          );
        } else {
          _islands.add((from: left, to: right, low: height));
        }
      }
      from = c;
    }
    for (var row = 0; row < map.height; row++) {
      for (var c = 0; c < map.width; c++) {
        if (map.tiles[row * map.width + c] != AdventureTile.platform) continue;
        final start = c;
        while (c < map.width &&
            map.tiles[row * map.width + c] == AdventureTile.platform) {
          c++;
        }
        _platforms.add((from: start, to: c, row: row));
      }
    }
  }

  bool get _fighting {
    final boss = run.boss;
    return boss != null && boss.awake && !boss.beaten;
  }

  double get _wantedX {
    if (autoRun && !_fighting) return run.x + 1.88;
    final boss = run.boss;
    if (boss == null || !_fighting) {
      return (run.x + run.facing * 1.2).clamp(3.6, run.map.width - 3.6);
    }
    // Both stay in view, and Pip never gets close to the edge.
    return ((run.x + boss.x) / 2)
        .clamp(run.x - 4.5, run.x + 4.5)
        .clamp(boss.left + 3.4, boss.gate - 3.4);
  }

  /// Fights are seen from further away, far enough to show the Gloom too.
  double get _wantedZoom => _fighting
      ? (((run.boss!.x - run.x).abs() + 3) / 8.4).clamp(1.28, 1.5)
      : 1;

  /// Seen from further away, the ground sits lower on the screen.
  double get _wantedY => math.max(4.7, run.y + 1.6) + (_wantedZoom - 1) * 6.5;

  /// Moves everything on and returns what happened.
  List<AdventureEvent> update(
    double dt, {
    bool running = true,
    double move = 0,
    bool jump = false,
  }) {
    _time += dt;
    // Animate idle poses while waiting for the first tap, without moving enemies.
    if (running) _late += dt;
    while (_late >= Adventure.stepTime) {
      _late -= Adventure.stepTime;
      if (autoRun) {
        run.stepRunner(jump: jump);
      } else {
        run.step(move: move, jump: jump);
      }
    }
    final events = [...run.events];
    run.events.clear();
    events.forEach(_show);

    double follow(double from, double to, double speed) =>
        from + (to - from) * (1 - math.exp(-speed * dt));
    _zoom = follow(_zoom, _wantedZoom, 2.5);
    _shake = math.max(0, _shake - dt * 2.2);
    _bossJolt = math.max(0, _bossJolt - dt * 1.4);
    if (run.boss?.beaten ?? false) _beaten += dt;
    _cameraX = autoRun && !_fighting
        ? _wantedX
        : follow(_cameraX, _wantedX, 4.5);
    _cameraY = follow(_cameraY, _wantedY, run.grounded ? 3.5 : 1.8);
    if (run.y > _cameraY + 4) _cameraY = run.y - 4;

    final speed = run.vx.abs() / 5.4;
    _yaw = follow(
      _yaw,
      run.status == AdventureStatus.won
          ? 0
          : run.facing * (speed > .1 || !run.grounded ? .82 : .45),
      12,
    );
    _stepPhase += speed * dt * 17;
    _squashSpeed += (-_squash * 260 - _squashSpeed * 15) * dt;
    _squash += _squashSpeed * dt;
    _age(_bumps, dt, .35);
    _age(_springs, dt, .6);

    for (final spark in _sparks) {
      spark.age += dt;
      if (spark.kind == _SparkKind.petal) {
        spark.velocity -= V3(0, 11 * dt, 0);
      } else {
        spark.velocity *= math.exp(-3 * dt);
      }
      spark.position += spark.velocity * dt;
    }
    _sparks.removeWhere((spark) => spark.age >= spark.life);
    return events;
  }

  static void _age(Map<int, double> ages, double dt, double end) {
    ages.updateAll((_, age) => age + dt);
    ages.removeWhere((_, age) => age > end);
  }

  void _show(AdventureEvent event) {
    final at = V3(event.x, event.y, .3);
    switch (event.kind) {
      case AdventureEventKind.jump:
        _squashSpeed = 3.4;
        _puffs(at, 4, Material3.cloud);
      case AdventureEventKind.land:
        _squashSpeed = -4;
        _puffs(at, 5, Material3.cloud);
      case AdventureEventKind.petal:
        _burst(at, 4, const [Material3.pink, Material3.glow], size: .1);
        _flash(at, 1.3);
      case AdventureEventKind.star:
        _burst(at, 14, const [Material3.glow, Material3.lemon]);
        _flash(at, 4);
      case AdventureEventKind.stomp:
        _squashSpeed = 4;
        _puffs(at + const V3(0, .4, 0), 9, Material3.gloom);
        _burst(at, 6, _look.flowers);
        _flash(at, 2);
      case AdventureEventKind.bump:
        _bumps[event.y.floor() * run.map.width + event.x.floor()] = 0;
      case AdventureEventKind.smash:
        _burst(at, 12, [_brick(event.x.floor())], size: .2);
        _flash(at, 2);
      case AdventureEventKind.spring:
        _squashSpeed = 6;
        for (var i = 0; i < run.map.springs.length; i++) {
          if (run.map.springs[i].x == event.x) _springs[i] = 0;
        }
      case AdventureEventKind.checkpoint:
        _burst(at + const V3(0, 1.2, 0), 14, _look.flowers);
        _flash(at + const V3(0, 1.2, 0), 3);
      case AdventureEventKind.hurt:
        _squashSpeed = -6;
        _flash(at + const V3(0, .5, 0), 2.4);
      case AdventureEventKind.won:
        _flash(at + const V3(0, 2, 0), 7);
        _burst(at + const V3(0, 2.6, 0), 30, _look.flowers, size: .22);
      case AdventureEventKind.bossWake:
        _shake = .6;
        _bossJolt = .5;
        _flash(at + const V3(0, .9, 0), 4);
      case AdventureEventKind.bossLeap:
        _puffs(at, 6, Material3.cloud);
      case AdventureEventKind.bossSlam:
        _shake = .7;
        _bossJolt = .45;
        for (final side in const [-.8, .8]) {
          _puffs(at + V3(side, 0, 0), 6, Material3.cloud);
        }
      case AdventureEventKind.bossHit:
        _squashSpeed = 5;
        _shake = .8;
        _bossJolt = 1;
        _flash(at, 4.5);
        _burst(at, 12, const [Material3.gloom, Material3.lavender], size: .2);
      case AdventureEventKind.bossDown:
        _squashSpeed = 6;
        _shake = 1;
        _flash(at, 9);
        _burst(at, 28, _look.flowers, size: .24);
        final gate = run.map.gate + .5;
        for (var y = event.y.floor(); y < event.y + 6; y++) {
          _burst(V3(gate, y + .5, .3), 5, const [
            Material3.gloom,
            Material3.pink,
          ], size: .2);
        }
      case AdventureEventKind.fall:
      case AdventureEventKind.lost:
        break;
    }
  }

  double _spread() => _random.nextDouble() * 2 - 1;

  void _puffs(V3 at, int count, Material3 material) {
    for (var i = 0; i < count; i++) {
      _sparks.add(
        _Spark(
          _SparkKind.puff,
          material,
          at + V3(_spread() * .2, .08, _spread() * .3),
          V3(_spread() * 2.6, .6 + _random.nextDouble(), _spread()),
          size: .13 + _random.nextDouble() * .12,
          life: .35 + _random.nextDouble() * .2,
        ),
      );
    }
  }

  void _burst(
    V3 at,
    int count,
    List<Material3> materials, {
    double size = .15,
  }) {
    for (var i = 0; i < count; i++) {
      _sparks.add(
        _Spark(
          _SparkKind.petal,
          materials[i % materials.length],
          at,
          V3(_spread() * 4.5, 1.5 + _random.nextDouble() * 5, _spread() * 2),
          size: size * (.7 + _random.nextDouble() * .6),
          life: .6 + _random.nextDouble() * .5,
        ),
      );
    }
  }

  void _flash(V3 at, double size) => _sparks.add(
    _Spark(_SparkKind.flash, Material3.glow, at, V3.zero, size: size, life: .3),
  );

  void paint(ui.Canvas canvas, ui.Size size) {
    if (!garden) paintToySky(canvas, size, colors: _look.sky);
    canvas.save();
    canvas.clipRect(ui.Offset.zero & size);
    final unit = math.min(size.width / 8.4, size.height / 15) / _zoom;
    final pitch = garden ? .205 : .16;
    final wobble = _shake * _shake * .22;
    final target = V3(
      _cameraX + math.sin(_time * 71) * wobble,
      _cameraY + math.sin(_time * 83) * wobble,
      0,
    );
    final camera = Camera3(
      eye: target + V3(0, math.sin(pitch) * _dist, math.cos(pitch) * _dist),
      target: target,
      focal: unit * _dist,
      center: ui.Offset(size.width / 2, size.height * (garden ? .51 : .46)),
    );
    final reach = size.width / 2 / unit + 1.5;
    bool near(double from, double to) =>
        to > _cameraX - reach && from < _cameraX + reach;

    if (!garden) _paintBackdrop(canvas, camera, size.width / 2 / unit);
    renderer.begin(camera);
    if (garden) _butterflies();
    _addGround(near);
    _addPlatforms(near);
    _addHexes(near);
    _addItems(near);
    _addPlants(near);
    _addGoal(near);
    _addGloomlings(near);
    _addBoss(near);
    _addPip();
    _addSparks(camera);
    renderer
      ..layer = 0
      ..render(canvas);
    if (garden && !reducedMotion) _pollen(canvas, size, unit);
    canvas.restore();
  }

  /// Hills, clouds and islands; perspective moves the far ones more slowly.
  void _paintBackdrop(ui.Canvas canvas, Camera3 camera, double half) {
    final shown = <(int, int)>{};
    void repeat(
      double spacing,
      double z,
      V3 Function(int index, double x) place,
      void Function(int index, V3 at) add, {
      V3 Function(int index)? drift,
    }) {
      final reach = half * (_dist - z) / _dist + spacing;
      final first = ((_cameraX - reach) / spacing).floor();
      final last = ((_cameraX + reach) / spacing).ceil();
      for (var i = first; i <= last; i++) {
        final key = (z.round(), i);
        final at = place(i, (i + _noise(i, z.round()) * .5) * spacing);
        shown.add(key);
        final still = _stills[key] ??= _record(camera, at, () => add(i, at));
        final now = camera.project(at + (drift?.call(i) ?? V3.zero));
        final scale = camera.focal / still.focal;
        canvas
          ..save()
          ..translate(now.dx, now.dy)
          ..scale(scale)
          ..translate(-still.origin.dx, -still.origin.dy)
          ..drawPicture(still.picture)
          ..restore();
      }
    }

    repeat(
      9,
      -30,
      (i, x) => V3(x, -16, -30),
      (i, at) => renderer.mesh(
        _hill,
        Material3.cloud,
        at,
        scale: V3(7.5 + _noise(i, 1) * 3, 16 + _noise(i, 2) * 5, 5),
        tint: _look.hills,
      ),
    );
    repeat(
      8.5,
      -18,
      (i, x) => V3(x, 8 + _noise(i, 3) * 11, -18 - _noise(i, 4) * 5),
      (i, at) => ToyMeshes.addCloud(renderer, at, 1.2 + _noise(i, 5) * 1.1),
      drift: (i) => V3(math.sin(_time * .2 + i) * .6, 0, 0),
    );
    repeat(
      12,
      -10,
      (i, x) => V3(x, 3.5 + _noise(i, 7) * 8, -10),
      (i, at) {
        final size = 1.3 + _noise(i, 6) * .9;
        renderer
          ..mesh(
            ToyMeshes.islandSoil,
            _look.soilMaterial,
            at,
            scale: V3(size, size, size),
            tint: _look.soil,
            bias: .2,
          )
          ..mesh(
            ToyMeshes.island,
            Material3.grass,
            at,
            scale: V3(size, size, size),
            tint: _look.grass,
            bias: .1,
          );
        _tree(at, size * .6);
      },
      drift: (i) => V3(0, math.sin(_time * .8 + i) * .2, 0),
    );
    _stills.removeWhere((key, still) {
      if (shown.contains(key)) return false;
      still.picture.dispose();
      return true;
    });
  }

  /// Draws something far away once, seen from straight ahead. The camera never
  /// turns, so from then on it only has to be moved over the screen.
  _Still _record(Camera3 camera, V3 at, void Function() add) {
    final shift = V3(at.x - camera.target.x, 0, 0);
    final view = Camera3(
      eye: camera.eye + shift,
      target: camera.target + shift,
      focal: camera.focal,
      center: camera.center,
    );
    final recorder = ui.PictureRecorder();
    renderer.begin(view);
    add();
    renderer.render(ui.Canvas(recorder));
    return (
      picture: recorder.endRecording(),
      origin: view.project(at),
      focal: view.focal,
    );
  }

  void dispose() {
    for (final still in _stills.values) {
      still.picture.dispose();
    }
    _stills.clear();
  }

  void _tree(V3 at, double size) {
    renderer.mesh(
      ToyMeshes.trunk,
      Material3.wood,
      at,
      scale: V3(size * .16, size * 1.5, size * .16),
      tint: _look.soil,
    );
    for (final (x, y, s) in const [
      (-.45, 1.45, .55),
      (.48, 1.55, .5),
      (.02, 2.0, .68),
    ]) {
      renderer.mesh(
        _crown,
        Material3.leaf,
        at + V3(x, y, .1) * size,
        scale: V3(size * s, size * s * .9, size * s),
        tint: _look.leaves,
        bias: -.1,
      );
    }
  }

  void _addGround(bool Function(double from, double to) near) {
    final shown = [
      for (final ground in _grounds)
        if (near(ground.from.toDouble(), ground.to.toDouble())) ground,
    ];
    double away(_Ground g) => _cameraX < g.from
        ? g.from - _cameraX
        : _cameraX > g.to
        ? _cameraX - g.to
        : 0;
    shown.sort((a, b) => away(a).compareTo(away(b)));

    renderer.layer = 5e5;
    for (final island in _islands) {
      if (!near(island.from.toDouble(), island.to.toDouble())) continue;
      final half = (island.to - island.from) / 2;
      renderer.mesh(
        ToyMeshes.islandSoil,
        _look.soilMaterial,
        V3(island.from + half, .2, 0),
        scale: V3(half * 1.04, 4.4, 1.5),
        tint: garden ? 0xffbf8495 : _look.soil,
      );
    }
    for (var i = 0; i < shown.length; i++) {
      final g = shown[i];
      final width = (g.to - g.from).toDouble();
      final middle = g.from + width / 2;
      final height = g.height.toDouble();
      // Stretches further from the middle are drawn first.
      renderer
        ..layer = 1e5 + i * 1000
        ..mesh(
          _block(width + .04, height + .7, 2.8, bevel: .06),
          _look.soilMaterial,
          V3(middle, (height - 1.3) / 2, 0),
          tint: garden ? 0xffefb9ad : _look.soil,
        )
        ..layer = 1e5 + i * 1000 - 300;
      for (var c = g.from; c < g.to; c++) {
        if (garden && near(c - 1, c + 2)) {
          _moss(c, height);
          continue;
        }
        if (_noise(c, 8) < .55 || !near(c - 1, c + 1)) continue;
        final size = .13 + _noise(c, 9) * .14;
        renderer.mesh(
          ToyMeshes.bead,
          Material3.stone,
          V3(
            (c + .5).clamp(g.from + .5, g.to - .5),
            -.4 + _noise(c, 10) * (height - .7),
            1.38,
          ),
          scale: V3(size * 1.3, size, .08),
          tint: _look.soil,
        );
      }
      renderer
        ..layer = 1e5 + i * 1000 - 600
        ..mesh(
          _block(width + .1, .56, 3.1),
          Material3.grass,
          V3(middle, height - .28, 0),
          tint: garden ? 0xffcaf6a5 : _look.grass,
        );
    }
  }

  void _pollen(ui.Canvas canvas, ui.Size size, double unit) {
    final brush = ui.Paint();
    for (var i = 0; i < 40; i++) {
      final a = _noise(i, 85);
      final x =
          (_noise(i, 86) - _cameraX * (.006 + .015 * a) + _time * .014) % 1;
      final y =
          (_noise(i, 87) - _time * .024 + .02 * math.sin(i + _time)) % .72;
      brush.color = const ui.Color(
        0xfffff6bd,
      ).withValues(alpha: .56 + .35 * math.sin(_time * 2 + i));
      canvas.drawCircle(
        ui.Offset(x * size.width, y * size.height),
        unit * (.016 + .03 * a),
        brush,
      );
    }
  }

  void _butterflies() {
    renderer.layer = 6e5;
    final start = (_cameraX / 7).floor();
    for (var i = start - 1; i <= start + 1; i++) {
      final phase = _time * 2 + i * 3;
      final at = V3(
        i * 7 + 2 * math.sin(i * 17) + .55 * math.cos(phase * .56),
        5.7 + _noise(i, 57) * 2.1 + .36 * math.sin(phase),
        -6,
      );
      final flap = reducedMotion ? .6 : .66 + .55 * math.sin(phase * 5);
      for (final s in const [-1.0, 1.0]) {
        final basis = Basis3.yaw(
          s * flap,
        ).multiply(Basis3.axisAngle(const V3(0, 0, 1), -.68 * s));
        renderer.mesh(
          ToyMeshes.sphere,
          i.isEven ? Material3.orange : Material3.aqua,
          at + basis.y * .185,
          basis: basis,
          scale: const V3(.125, .234, .041),
        );
        renderer.mesh(
          ToyMeshes.sphere,
          i.isEven ? Material3.lemon : Material3.lavender,
          at + V3(s * .113, -.075, 0),
          scale: const V3(.11, .105, .041),
        );
      }
      renderer.mesh(
        ToyMeshes.bead,
        Material3.ink,
        at,
        scale: const V3(.047, .127, .05),
        bias: -1,
      );
    }
  }

  // The cap, overhanging leaves and roots sit in front of the soil face.
  void _moss(int c, double y) {
    final layer = renderer.layer;
    final x = c + .5;
    for (var j = 0; j < 3; j++) {
      final d = _noise(c, j + 20);
      if (d < .42) continue;
      renderer.mesh(
        ToyMeshes.boulder,
        Material3.wood,
        V3(
          x + (d - .72) * .62,
          y - .95 - j * .68 - .29 * _noise(c, j + 35),
          1.34,
        ),
        basis: Basis3.yaw(7 * d),
        scale: V3(.42 * d, .27 * d, .20),
        tint: j == 0 ? 0xffeab291 : 0xffc88983,
      );
    }
    renderer.layer = layer - 410;
    for (var j = 0; j < 3; j++) {
      final d = _noise(c, j + 25);
      renderer.mesh(
        ToyMeshes.sphere,
        j.isEven ? Material3.leaf : Material3.grass,
        V3(c + .18 + j * .32, y - .42, 1.49),
        scale: V3(.245 + .08 * d, .13 + .18 * d, .17),
        tint: 0xffb3df87,
      );
    }
    if (_noise(c, 31) < .48) {
      final n = 3 + (_noise(c, 32) * 6).floor();
      for (var j = 0; j < n; j++) {
        final s = j.isEven ? 1.0 : -1.0;
        final k = 1 - j / (n * 1.45);
        renderer.mesh(
          ToyMeshes.sphere,
          j.isEven ? Material3.ear : Material3.leaf,
          V3(
            x + s * .08 * k + .08 * math.sin(j * .72),
            y - .59 - j * .19,
            1.69,
          ),
          basis: Basis3.axisAngle(const V3(0, 0, 1), s * .74),
          scale: V3(.119, .221, .065) * k,
          tint: 0xffaace9a,
          bias: -1 - j * .03,
        );
      }
    }
    renderer.layer = layer;
  }

  void _gardenPlants(int c, double y) {
    final x = c + .25 + _noise(c, 51) * .5;
    final h = _noise(c, 12);
    final swing = reducedMotion ? 0.0 : math.sin(_time * 2.2 + c) * .12;
    renderer.mesh(
      _crown,
      Material3.leaf,
      V3(x, y + .07, -1.24),
      scale: V3(.25 + .47 * h, .08 + h * .33, .34),
      tint: 0xffa5e295,
    );
    if (h < .36) {
      for (final s in const [-1.0, 1.0]) {
        renderer.mesh(
          ToyMeshes.sphere,
          Material3.ear,
          V3(x + s * .125, y + .15, -1.1),
          basis: Basis3.axisAngle(const V3(0, 0, 1), -s * .71 + swing),
          scale: V3(.107, .21 + h * .35, .095),
          tint: 0xffb0db94,
        );
      }
    }
    if (h > .54) {
      renderer.layer -= 4;
      ToyMeshes.addFlower(
        renderer,
        V3(x, y + .17, -.88),
        const [Material3.coral, Material3.white, Material3.lemon][c % 3],
        .13 + .235 * h,
        sway: swing,
      );
    }
    if (_noise(c, 45) < .51) return;
    renderer.layer = -500;
    for (var i = 0; i < 3; i++) {
      final angle = i * .62 - .62 + swing;
      renderer.mesh(
        ToyMeshes.sphere,
        i == 1 ? Material3.sprout : Material3.leaf,
        V3(x + angle * .19, y - .04, 1.34),
        basis: Basis3.axisAngle(const V3(0, 0, 1), -angle),
        scale: V3(.065, .11 + .18 * h, .085),
      );
    }
  }

  void _layerAt(double x, double y) => renderer.layer =
      2e4 + 20 * (x - _cameraX).abs() + 4 * (y - _cameraY).abs();

  void _addPlatforms(bool Function(double from, double to) near) {
    for (final p in _platforms) {
      if (!near(p.from.toDouble(), p.to.toDouble())) continue;
      final width = (p.to - p.from).toDouble();
      final middle = p.from + width / 2;
      _layerAt(middle, p.row.toDouble());
      if (garden) {
        for (var i = p.from; i < p.to; i++) {
          renderer.mesh(
            _crown,
            Material3.leaf,
            V3(i + .5, p.row + .62, 0),
            scale: V3(.55, .28 + .18 * _noise(i, 41), .72),
            bias: 1,
          );
          renderer.mesh(
            ToyMeshes.sphere,
            Material3.sprout,
            V3(i + .5, p.row + .69, .72),
            scale: const V3(.19, .095, .078),
            bias: -1,
          );
        }
      }
      renderer
        ..mesh(
          _block(width - .1, .42, 1.5),
          Material3.wood,
          V3(middle, p.row + .72, 0),
          tint: _look.soil,
        )
        ..mesh(
          _block(width + .06, .26, 1.7),
          Material3.grass,
          V3(middle, p.row + .87, 0),
          tint: _look.grass,
          bias: -2,
        );
    }
    for (var i = 0; i < run.map.lifts.length; i++) {
      final place = run.liftAt(i, run.time);
      if (!near(place.x, place.x + Adventure.liftWidth)) continue;
      const half = Adventure.liftWidth / 2;
      final middle = V3(place.x + half, place.y, 0);
      _layerAt(middle.x, middle.y);
      for (final (x, size) in const [(-.75, .42), (.75, .42), (0.0, .56)]) {
        renderer.mesh(
          ToyMeshes.sphere,
          Material3.cloud,
          middle + V3(x, -.48, .1),
          scale: V3(size, size * .75, size),
          bias: 3,
        );
      }
      renderer.mesh(
        _block(Adventure.liftWidth, .4, 1.5),
        Material3.lavender,
        middle - const V3(0, .2, 0),
      );
      for (final side in const [-1.0, 1.0]) {
        renderer.mesh(
          ToyMeshes.bead,
          Material3.glow,
          middle + V3(side * .95, -.2, .76),
          scale: const V3(.12, .12, .08),
          bias: -2,
        );
      }
    }
  }

  static Material3 _brick(int column) =>
      const [Material3.coral, Material3.aqua, Material3.mint][column % 3];

  void _addHexes(bool Function(double from, double to) near) {
    final map = run.map;
    final first = math.max(0, (_cameraX - 8).floor());
    final last = math.min(map.width - 1, (_cameraX + 8).ceil());
    for (var column = first; column <= last; column++) {
      if (!near(column - 1, column + 2)) continue;
      for (var row = 0; row < map.height; row++) {
        final cell = row * map.width + column;
        final tile = run.tiles[cell];
        if (tile == AdventureTile.thorns) {
          renderer.layer = 1e3;
          for (final (x, z, tilt) in const [
            (.2, -.2, .22),
            (.5, .15, 0.0),
            (.8, -.1, -.22),
          ]) {
            renderer.mesh(
              ToyMeshes.cone,
              Material3.gloom,
              V3(column + x, row - .05, z),
              basis: Basis3.axisAngle(const V3(0, 0, 1), tilt),
              scale: const V3(.42, .82, .42),
            );
          }
          continue;
        }
        if (tile == AdventureTile.gate) {
          final beat = 1 + math.sin(_time * 3 + row * .9) * .04;
          _layerAt(column + .5, row + .5);
          renderer.mesh(
            ToyMeshes.tile,
            row.isEven ? Material3.gloom : Material3.lavender,
            V3(column + .5, row + .5, 0),
            scale: V3(.54 * beat, .6 * beat, 1.1),
          );
          continue;
        }
        if (tile != AdventureTile.brick &&
            tile != AdventureTile.lucky &&
            tile != AdventureTile.spent) {
          continue;
        }
        final hit = _bumps[cell];
        final lift = hit == null ? 0.0 : math.sin(hit / .35 * math.pi) * .3;
        final at = V3(column + .5, row + .5 + lift, 0);
        _layerAt(at.x, at.y);
        final lucky = tile == AdventureTile.lucky;
        final pulse = lucky ? 1 + math.sin(_time * 5) * .035 : 1.0;
        renderer.mesh(
          ToyMeshes.tile,
          tile == AdventureTile.spent
              ? Material3.stone
              : lucky
              ? Material3.glow
              : _brick(column),
          at,
          scale: V3(.51 * pulse, .58 * pulse, .9),
        );
        if (tile == AdventureTile.spent) continue;
        renderer.sprite(
          MaterialAtlas.symbol(
            lucky
                ? TileColorType.values.first
                : TileColorType.values[_brick(column).index],
          ),
          at + const V3(0, 0, .38),
          .66 * pulse,
          .66 * pulse,
          basis: Basis3.identity,
          bias: -2,
        );
      }
    }
  }

  void _addItems(bool Function(double from, double to) near) {
    final map = run.map;
    renderer.layer = 5e3;
    for (final cell in run.petalsLeft) {
      final x = cell % map.width + .5;
      if (!near(x - .5, x + .5)) continue;
      final at = V3(
        x,
        cell ~/ map.width + .5 + math.sin(_time * 3 + x) * .06,
        0,
      );
      final turn = Basis3.yaw(
        garden ? .55 * math.sin(_time * 2.4 + x) : _time * 2.4 + x * .4,
      );
      if (garden) {
        renderer.sprite(
          MaterialAtlas.flash,
          at,
          1.32,
          1.32,
          basis: renderer.camera.facing,
          tint: 0xaffffbc4,
          bias: 1,
        );
      }
      renderer
        ..mesh(
          _coin,
          Material3.pink,
          at,
          basis: turn,
          scale: garden ? const V3(.43, .43, .16) : const V3(.36, .36, .12),
        )
        ..mesh(
          ToyMeshes.bead,
          Material3.glow,
          at,
          basis: turn,
          scale: garden ? const V3(.16, .16, .2) : const V3(.13, .13, .15),
          bias: -.3,
        );
    }
    for (final cell in run.starsLeft) {
      final x = cell % map.width + .5;
      if (!near(x - 1, x + 1)) continue;
      final at = V3(
        x,
        cell ~/ map.width + .5 + math.sin(_time * 2.2 + x) * .1,
        0,
      );
      renderer
        ..sprite(
          MaterialAtlas.flash,
          at,
          2.6 + math.sin(_time * 4) * .2,
          2.6 + math.sin(_time * 4) * .2,
          basis: renderer.camera.facing,
          tint: 0xB0FFE27A,
          bias: 2,
        )
        ..mesh(
          _star,
          Material3.glow,
          at,
          basis: Basis3.yaw(math.sin(_time * 1.8 + x) * .8),
          scale: const V3(.6, .6, .26),
        );
    }
    for (var i = 0; i < map.springs.length; i++) {
      final spring = map.springs[i];
      if (!near(spring.x - 1, spring.x + 1)) continue;
      final used = _springs[i];
      final squash = used == null
          ? 1.0
          : 1 - math.cos(used * 26) * math.exp(-used * 6) * .5;
      renderer.layer = 1e3;
      final cap = V3(spring.x, spring.y + .32 * squash, 0);
      renderer
        ..mesh(
          ToyMeshes.sphere,
          Material3.cream,
          V3(spring.x, spring.y + .18, 0),
          scale: const V3(.3, .34, .3),
          bias: 1,
        )
        ..mesh(_dome, Material3.coral, cap, scale: V3(.78, .72 * squash, .7));
      for (final (x, y, z, s) in const [
        (0.0, .3, .5, .13),
        (-.45, .2, .4, .1),
        (.45, .22, .38, .11),
      ]) {
        renderer.mesh(
          ToyMeshes.bead,
          Material3.white,
          cap + V3(x, y * squash, z),
          scale: V3(s, s * .8, s * .5),
          bias: -1,
        );
      }
    }
    for (var i = 0; i < map.checkpoints.length; i++) {
      final place = map.checkpoints[i];
      if (!near(place.x - 1, place.x + 1)) continue;
      renderer.layer = 8e3;
      final lit = i <= run.checkpoint;
      ToyMeshes.addFlower(
        renderer,
        V3(place.x, place.y, -.5),
        lit ? Material3.lemon : Material3.stone,
        lit ? 1.5 : 1.1,
        sway: math.sin(_time * 1.8) * .06,
      );
    }
  }

  /// Trees and flowers that only decorate the ground.
  void _addPlants(bool Function(double from, double to) near) {
    final map = run.map;
    for (final g in _grounds) {
      for (var c = g.from; c < g.to; c++) {
        if (!near(c - 2, c + 2)) continue;
        final y = g.height.toDouble();
        final kind = _noise(c, 11);
        final edge = c == g.from || c == g.to - 1;
        final inside = c >= 0 && c < map.width;
        renderer.layer = 5e4;
        if (garden) {
          _gardenPlants(c, y);
        } else if (kind < .13 && !edge) {
          _tree(V3(c + .5, y, -1.05), 1 + _noise(c, 12) * .45);
        } else if (kind < .3) {
          renderer.mesh(
            _crown,
            Material3.leaf,
            V3(c + .5, y + .25, -1.1),
            scale: V3(.55 + kind, .45 + kind * .6, .42),
            tint: _look.leaves,
          );
        } else if (kind < .52) {
          ToyMeshes.addFlower(
            renderer,
            V3(c + .5, y, -.95),
            _look.flowers[c % _look.flowers.length],
            .42 + _noise(c, 13) * .25,
            sway: math.sin(_time * 1.6 + c) * .1,
          );
        }
        if (kind > .8 && inside) {
          renderer.layer = -500;
          ToyMeshes.addFlower(
            renderer,
            V3(c + .5, y - .06, 1.3),
            _look.flowers[(c + 1) % _look.flowers.length],
            .27,
            sway: math.sin(_time * 1.9 + c) * .1,
          );
        }
      }
    }
  }

  /// The big flower at the end of every level.
  void _addGoal(bool Function(double from, double to) near) {
    final goal = run.map.goal;
    if (!near(goal.x - 3, goal.x + 3)) return;
    final won = run.status == AdventureStatus.won;
    final sway = math.sin(_time * 1.3) * .08;
    final head = V3(goal.x + sway, goal.y + 3.5, -.7);
    renderer
      ..layer = 9e3
      ..sprite(
        MaterialAtlas.flash,
        head,
        won ? 9 : 6.5,
        won ? 9 : 6.5,
        basis: renderer.camera.facing,
        tint: 0xA0FFF0A8,
        bias: 8,
      )
      ..mesh(
        ToyMeshes.sphere,
        Material3.leaf,
        V3(goal.x + sway * .5, goal.y + 1.6, -.75),
        scale: const V3(.14, 1.8, .14),
        bias: 6,
      );
    for (final side in const [-1.0, 1.0]) {
      renderer.mesh(
        ToyMeshes.sphere,
        Material3.leaf,
        V3(goal.x + side * .55, goal.y + .75, -.7),
        basis: Basis3.axisAngle(const V3(0, 0, 1), side * .5),
        scale: const V3(.62, .2, .3),
        bias: 5,
      );
    }
    final turn = _time * (won ? 1.6 : .25);
    final grow = won ? 1.2 : 1 + math.sin(_time * 2.4) * .03;
    for (var i = 0; i < 8; i++) {
      final angle = turn + i * math.pi / 4;
      renderer.mesh(
        ToyMeshes.sphere,
        i.isEven ? Material3.pink : Material3.coral,
        head + V3(math.cos(angle), math.sin(angle), 0) * (.95 * grow),
        basis: Basis3.axisAngle(const V3(0, 0, 1), angle),
        scale: V3(.68, .44, .22) * grow,
        bias: i.isEven ? 2 : 3,
      );
    }
    renderer.mesh(
      ToyMeshes.sphere,
      Material3.glow,
      head + const V3(0, 0, .15),
      scale: V3(.58, .58, .34) * grow,
      bias: -1,
    );
  }

  void _shadow(double x, double y, double width) {
    for (
      var row = math.min(y + .01, run.map.height - 1).floor();
      row >= 0;
      row--
    ) {
      final tile = run.tileAt(x.floor(), row);
      if (!tile.solid && tile != AdventureTile.platform) continue;
      final top = row + 1.0;
      if (top > y + .1) continue;
      final near = (1 - (y - top) / 6).clamp(0.0, 1.0);
      renderer
        ..layer = 4e3
        ..sprite(
          MaterialAtlas.shadow,
          V3(x, top + .03, 0),
          width * (.6 + .4 * near),
          width * (.6 + .4 * near),
          basis: Basis3.flat,
          tint: (150 * near).round() << 24 | 0xFFFFFF,
        );
      return;
    }
  }

  void _addGloomlings(bool Function(double from, double to) near) {
    for (final g in run.gloomlings) {
      if (!g.alive || !near(g.x - 1, g.x + 1)) continue;
      _shadow(g.x, g.y, 1.2);
      renderer.layer = 1e3;
      final at = V3(g.x, g.y + .46, 0);
      if (g.flies) {
        final flap = math.sin(_time * 16) * .5;
        for (final side in const [-1.0, 1.0]) {
          renderer.mesh(
            ToyMeshes.sphere,
            Material3.lavender,
            at + V3(side * .55, .15 + flap * .15, -.1),
            basis: Basis3.axisAngle(const V3(0, 0, 1), side * (.4 + flap)),
            scale: const V3(.36, .1, .22),
            bias: 2,
          );
        }
      } else {
        for (final side in const [-1.0, 1.0]) {
          final step = math.sin(_time * 9 + side * math.pi / 2);
          renderer.mesh(
            ToyMeshes.bead,
            Material3.ink,
            V3(g.x + side * .18 + step * .08, g.y + .08, .1),
            scale: const V3(.17, .11, .2),
            bias: 2,
          );
        }
      }
      ToyMeshes.addGloom(renderer, at, size: .42, time: _time + g.home);
    }
  }

  void _addBoss(bool Function(double from, double to) near) {
    final b = run.boss;
    if (b == null) return;
    for (final wave in b.waves) {
      renderer.layer = 800;
      for (final (back, size) in const [(0.0, .44), (.4, .32), (.72, .22)]) {
        renderer.mesh(
          _crown,
          Material3.gloom,
          V3(
            wave.x - wave.way * back,
            b.ground + size * .7 + math.sin(_time * 18 + back * 5) * .05,
            .1,
          ),
          scale: V3(size, size * 1.15, size),
          bias: back,
        );
      }
    }
    // Beaten, it drops to the ground, sits there dazed and shrinks away.
    final fade = ((_beaten - 1) / .45).clamp(0.0, 1.0);
    if (fade == 1 || !near(b.x - 2, b.x + 2)) return;
    final y = math.max(b.ground, b.y - 9 * _beaten * _beaten);
    _shadow(b.x, y, 2.7);
    renderer.layer = 1e3;
    final size = 1.02 * (1 - fade);
    final ready = b.awake && !b.beaten && !b.airborne && b.rest < .4;
    ToyMeshes.addGloom(
      renderer,
      V3(b.x, y + size * .86 - (ready ? .12 : 0), 0),
      size: size,
      time: b.awake ? _time * 1.3 : _time * .5,
      jolt: b.beaten ? .6 + .1 * math.sin(_time * 9) : _bossJolt,
      // Turns red just before it leaps, and stays redder the more it is hurt.
      anger: b.beaten || !b.awake
          ? 0
          : ready
          ? 1
          : .6 * (1 - b.health / b.maximumHealth),
      nod: ready ? .25 : 0,
    );
  }

  void _addPip() {
    final lost = run.status == AdventureStatus.lost;
    // Pip blinks while nothing can hurt it.
    if (!lost && run.safe > 0 && (run.safe * 9).floor().isOdd) return;
    final won = run.status == AdventureStatus.won;
    final speed = math.min(1.0, run.vx.abs() / 5.4);
    final air = !run.grounded;
    _shadow(run.x, run.y, 1.3);
    final stretch = (1 + _squash + (air ? .06 : math.sin(_time * 3) * .012))
        .clamp(.7, 1.35);
    renderer.layer = 0;
    PipModel.add(
      renderer,
      V3(run.x, run.y + PipModel.footDepth * _pipSize * stretch, 0),
      size: _pipSize,
      pose: PipPose(
        time: _time,
        yaw: garden ? _yaw * .78 : _yaw,
        pitch: air ? -.08 : speed * .14,
        stretch: stretch,
        face: lost || run.safe > 1.1 ? PipFace.worried : PipFace.happy,
        step: _stepPhase,
        stride: air ? .5 : speed,
        armLift: won
            ? 1.1
            : air
            ? .9
            : .1,
        earLift: (-run.vy * .07).clamp(-1.0, .9) - speed * .3,
      ),
    );
  }

  void _addSparks(Camera3 camera) {
    renderer.layer = -1000;
    for (final spark in _sparks) {
      final t = spark.age / spark.life;
      final size = spark.size * (1 - t * t);
      switch (spark.kind) {
        case _SparkKind.puff:
          renderer.mesh(
            ToyMeshes.bead,
            spark.material,
            spark.position,
            scale: V3(size, size, size),
          );
        case _SparkKind.petal:
          renderer.mesh(
            ToyMeshes.bead,
            spark.material,
            spark.position,
            basis: Basis3.axisAngle(const V3(.4, .3, 1), spark.age * 9),
            scale: V3(size, size * .4, size * 1.3),
          );
        case _SparkKind.flash:
          final wide = spark.size * (.4 + .6 * t);
          renderer.sprite(
            MaterialAtlas.flash,
            spark.position,
            wide,
            wide,
            basis: camera.facing,
            tint: ((1 - t) * 220).round() << 24 | 0xFFF3C4,
          );
      }
    }
  }
}
