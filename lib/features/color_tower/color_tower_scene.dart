import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import '../../shared/graphics3d/material_atlas.dart';
import '../../shared/graphics3d/math3.dart';
import '../../shared/graphics3d/renderer3.dart';
import '../../shared/graphics3d/toy_look.dart';
import '../../shared/graphics3d/toy_meshes.dart';
import '../gameplay/domain/tile_model.dart';
import 'color_tower.dart';
import 'tower_magic.dart';

class _Particle {
  _Particle({
    required this.kind,
    required this.material,
    required this.position,
    required this.velocity,
    required this.size,
    required this.life,
    this.axis = V3.up,
    this.spin = 0,
    this.delay = 0,
  });

  final _ParticleKind kind;
  final Material3 material;
  V3 position;
  V3 velocity;
  final double size;
  final double life;
  final V3 axis;
  final double spin;
  double delay;
  double age = 0;
}

enum _ParticleKind { tile, puff, petal, flash }

/// Murk on its way from the Gloom to a tile.
class _Throw {
  _Throw(this.piece, this.from);
  final TowerPiece piece;
  final V3 from;
  double age = 0;
  static const flight = .6;
}

class _Popup {
  _Popup(this.text, this.position);
  final TextPainter text;
  V3 position;
  double age = 0;
}

/// The Colour Tower in 3D: a wall of toy tiles around a trunk, with the Gloom
/// riding on top. Holds all motion; the rules live in [ColorTower].
class ColorTowerScene {
  ColorTowerScene(this.tower, MaterialAtlas atlas, {int world = 0})
    : renderer = Renderer3(atlas),
      _look = ToyLook.all[world % ToyLook.all.length] {
    _bossHeight = tower.height * _rowHeight + _base;
  }

  final ColorTower tower;
  final Renderer3 renderer;
  final ToyLook _look;
  final math.Random _random = math.Random(7);

  static const _rowHeight = 1.7320508;
  static const _base = 1.15;

  double angle = .2;
  double spin = 0;
  bool dragging = false;
  Set<TowerCell> hint = const {};

  /// Find a useful, reachable move on the side currently facing the player.
  /// The first cell is the target for the fingertip.
  void suggestMove() {
    spin = 0;
    final visible = [
      for (var c = 0; c < tower.columns; c++)
        if (math.cos(_turnOf(c)) > .45) c,
    ]..sort((a, b) => math.cos(_turnOf(b)).compareTo(math.cos(_turnOf(a))));
    hint = const {};
    for (var r = tower.height - 1; r >= 0; r--) {
      for (final c in visible) {
        final cell = (column: c, row: r);
        final piece = tower.pieceAt(cell);
        if (piece == null || piece.cover != TowerCover.none) continue;
        if (!piece.plain) {
          hint = {cell};
          return;
        }
        final group = tower.groupAt(cell);
        if (group.length < ColorTower.groupMinimum) continue;
        final facing = group.where((it) => visible.contains(it.column)).toSet();
        if (facing.length >= ColorTower.groupMinimum) {
          hint = facing;
          return;
        }
      }
    }
  }

  double _time = 0;
  double _shake = 0;
  double _bossHeight = 0;
  double _bossSpeed = 0;
  double _bossJolt = 0;
  TowerCountdown countdown = const TowerCountdown(double.infinity);
  double _stretch = 0;
  double? _finale;

  /// Seconds since the Gloom was poked, or null while it is calm.
  double? _charge;
  List<List<ui.Offset>> _cracks = const [];
  void Function()? onImpact;

  /// Called when murk lands on a tile.
  void Function()? onSplash;

  /// While set, the Gloom of a murky tower throws.
  bool throwing = false;
  double _untilThrow = 3;
  final List<_Throw> _throws = [];

  static const _throwEvery = 4.5;

  /// The Gloom turns red this long before it throws.
  static const _warning = .8;
  ui.Picture? _backdrop;
  ui.Picture? _ground;
  ui.Size? _layerSize;
  final Map<int, double> _lift = {};
  final Map<int, double> _fallSpeed = {};
  final Map<int, double> _grow = {};
  final List<_Particle> _particles = [];
  final List<_Popup> _popups = [];

  double get _ringRadius => tower.columns * 1.5 / (2 * math.pi);

  /// True while tiles fall or pieces fly.
  bool get busy => _lift.isNotEmpty || _particles.isNotEmpty;

  double _turnOf(int column) => angle + column * 2 * math.pi / tower.columns;

  V3 _placeOf(TowerCell cell, {double out = 0}) {
    final turn = _turnOf(cell.column);
    final radius = _ringRadius + out;
    return V3(
      math.sin(turn) * radius,
      _base + (cell.row + (cell.column.isOdd ? .5 : 0)) * _rowHeight,
      math.cos(turn) * radius,
    );
  }

  void update(double dt) {
    _time += dt;
    if (!dragging && hint.isEmpty) {
      angle += (spin + .12) * dt;
      spin *= math.exp(-2.4 * dt);
    }
    _shake = math.max(0, _shake - dt * 1.8);
    _bossJolt = math.max(0, _bossJolt - dt * 1.6);
    final targetStretch = countdown.urgent
        ? (.09 + .14 * (1 - countdown.left / 10) + .18 * countdown.pulse) *
              (1 - _bossJolt)
        : 0.0;
    _stretch += (targetStretch - _stretch) * (1 - math.exp(-16 * dt));

    for (final id in _lift.keys.toList()) {
      final speed = (_fallSpeed[id] ?? 0) + 30 * dt;
      final lift = _lift[id]! - speed * dt;
      if (lift > 0) {
        _lift[id] = lift;
        _fallSpeed[id] = speed;
      } else if (speed > 3.5) {
        // One small bounce makes the tiles feel like rubber toys.
        _lift[id] = .001;
        _fallSpeed[id] = -speed * .26;
      } else {
        _lift.remove(id);
        _fallSpeed.remove(id);
      }
    }
    for (final id in _grow.keys.toList()) {
      _grow[id] = _grow[id]! + dt * 2.6;
      if (_grow[id]! >= 1) _grow.remove(id);
    }

    final finale = _finale;
    if (finale != null) _finale = finale + dt;
    _updateCharge(dt);
    _updateThrows(dt);
    final rest = finale != null ? 0.0 : tower.height * _rowHeight + _base;
    _bossSpeed -= 26 * dt;
    _bossHeight += _bossSpeed * dt;
    if (_bossHeight <= rest) {
      _bossHeight = rest;
      _bossSpeed = _bossSpeed < -3 ? -_bossSpeed * .3 : 0;
    }

    for (final particle in _particles) {
      if (particle.delay > 0) {
        particle.delay -= dt;
        continue;
      }
      particle.age += dt;
      final gravity = switch (particle.kind) {
        _ParticleKind.tile => 17.0,
        _ParticleKind.petal => 6.0,
        _ => 0.0,
      };
      final drag = particle.kind == _ParticleKind.tile ? .2 : 2.4;
      particle.velocity =
          particle.velocity * math.exp(-drag * dt) - V3(0, gravity * dt, 0);
      particle.position += particle.velocity * dt;
    }
    _particles.removeWhere((particle) => particle.age >= particle.life);
    for (final popup in _popups) {
      popup
        ..age += dt
        ..position += V3(0, dt * 1.5, 0);
    }
    _popups.removeWhere((popup) {
      if (popup.age < 1) return false;
      popup.text.dispose();
      return true;
    });
  }

  void _updateThrows(double dt) {
    if (_finale != null) {
      _throws.clear();
      return;
    }
    // A poked Gloom is too angry to aim.
    if (tower.murky && throwing && _charge == null) {
      _untilThrow -= dt;
      if (_untilThrow <= 0) {
        _untilThrow = _throwEvery;
        // Rather something the player can see.
        TowerPiece? target;
        for (var i = 0; i < 8; i++) {
          target = tower.murkTarget();
          if (target == null) break;
          if (math.cos(_turnOf(_cellOf(target)!.column)) > .4) break;
        }
        if (target != null) {
          _throws.add(_Throw(target, _bossSeat));
          _bossJolt = 1;
        }
      }
    }
    for (final item in _throws) {
      item.age += dt;
      if (item.age < _Throw.flight) continue;
      final cell = _cellOf(item.piece);
      if (cell == null) continue;
      if (tower.splash(item.piece)) {
        _grow[item.piece.id] = 0;
        onSplash?.call();
      }
      _puffs(_placeOf(cell, out: .7), Material3.gloom, 6);
    }
    _throws.removeWhere((item) => item.age >= _Throw.flight);
  }

  TowerCell? _cellOf(TowerPiece piece) {
    for (var c = 0; c < tower.columns; c++) {
      final row = tower.wall[c].indexOf(piece);
      if (row >= 0) return (column: c, row: row);
    }
    return null;
  }

  void _puffs(V3 position, Material3 material, int count) {
    for (var i = 0; i < count; i++) {
      _particles.add(
        _Particle(
          kind: _ParticleKind.puff,
          material: material,
          position: position,
          velocity: V3(_spread(4), _spread(4), _spread(2)),
          size: .24 + _random.nextDouble() * .2,
          life: .5,
        ),
      );
    }
  }

  void _addThrows() {
    for (final item in _throws) {
      final cell = _cellOf(item.piece);
      if (cell == null) continue;
      final to = _placeOf(cell, out: .6);
      final t = (item.age / _Throw.flight).clamp(0.0, 1.0);
      final arc = math.sin(t * math.pi);
      final turn = _turnOf(cell.column);
      final at =
          item.from +
          (to - item.from) * t +
          V3(math.sin(turn) * 1.6, 1.2, math.cos(turn) * 1.6) * arc;
      renderer.mesh(
        ToyMeshes.puff,
        Material3.gloom,
        at,
        basis: Basis3.axisAngle(const V3(1, 0, 0), item.age * 9),
        scale: const V3(.55, .55, .55),
        bias: -2,
      );
    }
  }

  /// The tile under a screen position, if any.
  TowerCell? cellAt(ui.Offset point, ui.Size size) {
    final camera = _camera(size, shake: false);
    TowerCell? best;
    var bestDepth = double.infinity;
    for (var c = 0; c < tower.columns; c++) {
      for (var r = 0; r < tower.wall[c].length; r++) {
        final cell = (column: c, row: r);
        final place = _placeOf(cell, out: .4);
        final turn = _turnOf(c);
        final normal = V3(math.sin(turn), 0, math.cos(turn));
        if (normal.dot(camera.eye - place) < 0) continue;
        final reach = camera.scaleAt(place) * .92;
        final depth = camera.depthOf(place);
        if ((camera.project(place) - point).distance < reach &&
            depth < bestDepth) {
          best = cell;
          bestDepth = depth;
        }
      }
    }
    return best;
  }

  TowerBlast? tap(TowerCell cell) {
    final before = {
      for (var c = 0; c < tower.columns; c++)
        for (var r = 0; r < tower.wall[c].length; r++) tower.wall[c][r].id: r,
    };
    final origin = _placeOf(cell, out: .6);
    final previousScore = tower.score;
    final blast = tower.tap(cell);
    if (blast == null) return null;
    hint = const {};

    for (final column in tower.wall) {
      for (var r = 0; r < column.length; r++) {
        final drop = before[column[r].id]! - r;
        if (drop > 0) {
          _lift[column[r].id] = (_lift[column[r].id] ?? 0) + drop * _rowHeight;
        }
      }
    }
    final created = blast.created;
    if (created != null) _grow[created.id] = 0;

    final big = blast.fired.isNotEmpty;
    for (final (hit, piece) in blast.popped) {
      _burst(hit, piece, origin, big: big);
    }
    for (final (cell, piece) in blast.fired) {
      switch (piece.power) {
        case TowerPower.none:
          break;
        case TowerPower.bomb:
          _explode(_placeOf(cell, out: .5));
        case TowerPower.ring:
          for (var c = 0; c < tower.columns; c++) {
            _flash(_placeOf((column: c, row: cell.row), out: .7), 3.4);
          }
        case TowerPower.rainbow:
          _flash(_placeOf(cell, out: .7), 5);
          for (final (hit, _) in blast.popped) {
            _flash(_placeOf(hit, out: .7), 2.2);
          }
      }
    }
    for (final (cell, _, cover) in blast.freed) {
      _puffs(
        _placeOf(cell, out: .8),
        cover == TowerCover.ice ? Material3.white : Material3.gloom,
        5,
      );
    }
    if (blast.seconds > 0) {
      _addPopup(
        '+${blast.seconds} s',
        origin + const V3(0, 1.7, 0),
        42,
        const Color(0xFFFFE36B),
      );
    }
    _shake = math.min(1, _shake + (big ? .9 : blast.popped.length * .03));
    _bossJolt = 1;
    _bossSpeed = big ? 7 : 3.5;
    _addPopup(
      '+${tower.score - previousScore}',
      origin,
      big ? 46 : 34,
      const Color(0xFFFFFFFF),
    );
    return blast;
  }

  void _addPopup(String text, V3 position, double size, Color color) =>
      _popups.add(
        _Popup(
          TextPainter(
            text: TextSpan(
              text: text,
              style: TextStyle(
                fontFamily: 'NotoSans',
                fontSize: size,
                fontWeight: FontWeight.w900,
                color: color,
                shadows: const [
                  Shadow(color: Color(0xCC4A2F7E), offset: Offset(0, 3)),
                  Shadow(color: Color(0x994A2F7E), blurRadius: 6),
                ],
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout(),
          position,
        ),
      );

  /// Bursts the rest of the tower, so the Gloom tumbles to the ground.
  void finish() {
    if (_finale != null) return;
    final origin = V3(0, _bossHeight * .5, _ringRadius);
    for (final (cell, piece) in tower.clear()) {
      _burst(cell, piece, origin, big: true);
    }
    for (final height in const [1.5, 4.0]) {
      _explode(V3(0, height, _ringRadius));
    }
    _lift.clear();
    _fallSpeed.clear();
    _finale = 0;
    _bossSpeed = 9;
    _bossJolt = 1;
    _shake = 1;
  }

  /// Everything that never moves on its own is recorded once and replayed.
  void _paintLayers(ui.Canvas canvas, ui.Size size, Camera3 camera) {
    final still = _camera(size, shake: false);
    if (_layerSize != size) {
      _disposeLayers();
      ui.Picture record(void Function() add) {
        final recorder = ui.PictureRecorder();
        renderer.begin(still, upright: true);
        add();
        renderer.render(ui.Canvas(recorder));
        return recorder.endRecording();
      }

      _backdrop = record(
        () =>
            paintToyBackdrop(renderer, 0, grass: _look.grass, soil: _look.soil),
      );
      _ground = record(
        () => paintToyGround(
          renderer,
          0,
          radius: _ringRadius + 2,
          grass: _look.grass,
          soil: _look.soil,
        ),
      );
      _layerSize = size;
    }
    final shift = camera.project(V3.zero) - still.project(V3.zero);
    final unit = still.scaleAt(V3.zero);
    for (final (picture, offset) in [
      (
        _backdrop!,
        shift +
            ui.Offset(
              math.sin(_time * .25) * unit * .3,
              math.sin(_time * .8) * unit * .1,
            ),
      ),
      (_ground!, shift),
    ]) {
      canvas
        ..save()
        ..translate(offset.dx, offset.dy)
        ..drawPicture(picture)
        ..restore();
    }
  }

  void _disposeLayers() {
    _backdrop?.dispose();
    _ground?.dispose();
    _backdrop = null;
    _ground = null;
  }

  static const _bossSize = 1.55;
  static const _windUp = .55;
  static const _impact = .8;
  static const _letGo = 1.15;
  static const _home = 1.75;
  static const _calm = 2.5;

  V3 get _bossSeat => V3(0, _bossHeight + 1.05 + _stretch * .9, 0);

  /// Whether a screen position is on the Gloom.
  bool bossAt(ui.Offset point, ui.Size size) {
    final camera = _camera(size, shake: false);
    return (camera.project(_bossSeat) - point).distance <
        camera.scaleAt(_bossSeat) * 1.75;
  }

  /// Makes the Gloom lose its temper and headbutt the screen.
  bool poke() {
    if (_charge != null || _finale != null) return false;
    _charge = 0;
    return true;
  }

  void _updateCharge(double dt) {
    final before = _charge;
    if (before == null) return;
    if (_finale != null) {
      _charge = null;
      return;
    }
    final now = before + dt;
    _charge = now < _calm ? now : null;
    if (before < _windUp && (now * 9).floor() != (before * 9).floor()) {
      // Steam from both ears.
      for (final side in const [-1.0, 1.0]) {
        _particles.add(
          _Particle(
            kind: _ParticleKind.puff,
            material: Material3.cloud,
            position: _bossSeat + V3(side * 1.5, .5, .4),
            velocity: V3(side * 4, 2.5, 0),
            size: .42,
            life: .5,
          ),
        );
      }
    }
    if (before < _impact && now >= _impact) {
      _shake = 1;
      _cracks = _shatter();
      onImpact?.call();
    }
  }

  /// Crack lines around the origin, in shares of the screen width.
  List<List<ui.Offset>> _shatter() {
    const rays = 13;
    final lines = <List<ui.Offset>>[];
    for (var i = 0; i < rays; i++) {
      var direction = (i + _random.nextDouble() * .7) / rays * math.pi * 2;
      final length = .3 + _random.nextDouble() * .45;
      var at = ui.Offset.fromDirection(direction, .03);
      final line = [at];
      for (var step = 0; step < 4; step++) {
        direction += _spread(.3);
        at += ui.Offset.fromDirection(direction, length / 4);
        line.add(at);
      }
      lines.add(line);
    }
    for (final ring in const [1, 2]) {
      for (var i = 0; i < rays; i++) {
        if (_random.nextDouble() < .3) continue;
        lines.add([lines[i][ring], lines[(i + 1) % rays][ring]]);
      }
    }
    return lines;
  }

  void _paintCracks(ui.Canvas canvas, ui.Size size) {
    final charge = _charge;
    if (charge == null || charge < _impact) return;
    final fade = 1 - ((charge - 1.7) / (_calm - 1.7)).clamp(0.0, 1.0);
    final flash = 1 - ((charge - _impact) / .16).clamp(0.0, 1.0);
    if (flash > 0) {
      canvas.drawRect(
        ui.Offset.zero & size,
        ui.Paint()..color = ui.Color.fromRGBO(255, 255, 255, flash * .55),
      );
    }
    final path = ui.Path();
    for (final line in _cracks) {
      path.addPolygon([for (final p in line) p * size.width], false);
    }
    canvas
      ..save()
      ..translate(size.width / 2, size.height * .42);
    for (final (width, offset, color) in [
      (4.5, 1.6, ui.Color.fromRGBO(40, 30, 90, .35 * fade)),
      (2.2, 0.0, ui.Color.fromRGBO(255, 255, 255, .95 * fade)),
    ]) {
      canvas.drawPath(
        path.shift(ui.Offset(offset, offset)),
        ui.Paint()
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeJoin = ui.StrokeJoin.round
          ..color = color,
      );
    }
    canvas.restore();
  }

  /// The headbutt: lean back, dash at the viewer, stick, and float home.
  void _addCharge(Camera3 camera, double charge) {
    // Right in front of the viewer, slightly above the middle.
    final glass =
        camera.eye + camera.forward * 11.5 + camera.up * (_bossSize * .55);
    final lean = Curves.easeOut.transform((charge / _windUp).clamp(0.0, 1.0));
    final back = _bossSeat + V3(0, .5 * lean, -1.3 * lean);
    final dash = Curves.easeInCubic.transform(
      ((charge - _windUp) / (_impact - _windUp)).clamp(0.0, 1.0),
    );
    final homeward = Curves.easeInOut.transform(
      ((charge - _letGo) / (_home - _letGo)).clamp(0.0, 1.0),
    );
    final V3 position;
    if (charge < _impact) {
      final tremble = charge < _windUp ? math.sin(charge * 85) * .09 : 0.0;
      position = back + (glass - back) * dash + V3(tremble, 0, 0);
    } else {
      final slip = V3(0, -.35 * (charge - _impact), 0);
      position =
          glass +
          slip +
          (_bossSeat - glass) * homeward +
          V3(0, math.sin(homeward * math.pi) * 1.5, 0);
    }
    final pressed = charge < _impact
        ? 0.0
        : 1 - ((charge - _impact) / (_letGo - _impact)).clamp(0.0, 1.0);
    final anger = charge < _letGo
        ? lean
        : 1 - ((charge - _letGo) / (_home - _letGo)).clamp(0.0, 1.0);
    ToyMeshes.addGloom(
      renderer,
      position,
      size: _bossSize,
      time: _time,
      // Dazed on the way home.
      jolt: charge > _letGo && charge < _home ? .6 : 0,
      anger: anger,
      pressed: pressed,
      nod: charge < _windUp ? -.35 * lean : -.35 + .8 * dash - .45 * homeward,
      close: dash > 0 && homeward < .8,
    );
  }

  double _spread(double amount) => (_random.nextDouble() - .5) * 2 * amount;

  void _burst(
    TowerCell cell,
    TowerPiece piece,
    V3 origin, {
    required bool big,
  }) {
    final turn = _turnOf(cell.column);
    final outward = V3(math.sin(turn), 0, math.cos(turn));
    final position = _placeOf(cell, out: .1);
    final away = (position - origin) * (big ? 1.3 : .8);
    final delay = (position - origin).length * (big ? .02 : .035);
    final material = piece.cover == TowerCover.stone
        ? Material3.stone
        : Material3.of(piece.color);
    _particles
      ..add(
        _Particle(
          kind: _ParticleKind.tile,
          material: material,
          position: position,
          velocity:
              outward * (big ? 8 : 5) +
              away +
              V3(_spread(1.5), 4 + _random.nextDouble() * 3, _spread(1.5)),
          size: .95,
          life: 1.15,
          axis: V3(_spread(1), _spread(1), _spread(1)),
          spin: 5 + _random.nextDouble() * 5,
        ),
      )
      ..add(
        _Particle(
          kind: _ParticleKind.puff,
          material: Material3.cloud,
          position: position + outward * .4,
          velocity: outward * 1.6 + V3(_spread(1), _spread(1), 0),
          size: .55 + _random.nextDouble() * .25,
          life: .5,
          delay: delay,
        ),
      );
    for (var i = 0; i < 4; i++) {
      _particles.add(
        _Particle(
          kind: _ParticleKind.petal,
          material: material,
          position: position + outward * .4,
          velocity:
              outward * (3 + _random.nextDouble() * 3) +
              V3(_spread(4), 1 + _spread(4), _spread(4)),
          size: .13 + _random.nextDouble() * .1,
          life: .9 + _random.nextDouble() * .5,
          axis: V3(_spread(1), _spread(1), _spread(1)),
          spin: 9,
          delay: delay,
        ),
      );
    }
  }

  void _flash(V3 position, double size) => _particles.add(
    _Particle(
      kind: _ParticleKind.flash,
      material: Material3.white,
      position: position,
      velocity: V3.zero,
      size: size,
      life: .34,
    ),
  );

  void _explode(V3 position) {
    _flash(position, 6.5);
    for (var i = 0; i < 16; i++) {
      final a = i / 16 * math.pi * 2;
      final outward = V3(position.x, 0, position.z).normalized;
      final side = V3(outward.z, 0, -outward.x);
      final direction = side * math.cos(a) + V3.up * math.sin(a);
      _particles.add(
        _Particle(
          kind: _ParticleKind.puff,
          material: i.isEven ? Material3.cloud : Material3.lemon,
          position: position + direction * .5,
          velocity: direction * (8 + _random.nextDouble() * 3) + outward * 2,
          size: .5 + _random.nextDouble() * .35,
          life: .55 + _random.nextDouble() * .25,
        ),
      );
    }
  }

  Camera3 _camera(ui.Size size, {bool shake = true}) {
    // Frame the tower by width on phones and by height on wide screens.
    final top = tower.rows * _rowHeight + 5;
    final distance = 30.0;
    // Leave space for the goal and gesture prompt even on short phones.
    final field = (size.height - 236).clamp(
      size.height * .54,
      size.height * .69,
    );
    final unit = math.min(size.width / 8.6, field / top);
    final wobble = shake ? _shake * _shake * .28 : 0.0;
    final target = V3(
      math.sin(_time * 71) * wobble,
      top * .46 + math.sin(_time * 83) * wobble,
      0,
    );
    const pitch = .25;
    return Camera3(
      eye:
          target +
          V3(0, math.sin(pitch) * distance, math.cos(pitch) * distance),
      target: target,
      focal: unit * distance,
      center: ui.Offset(size.width / 2, size.height * .53),
    );
  }

  void paint(ui.Canvas canvas, ui.Size size) {
    paintToySky(canvas, size, colors: _look.sky);
    final camera = _camera(size);
    paintStarlight(canvas, size, _time);
    _paintLayers(canvas, size, camera);
    if (_finale == null && _charge == null) {
      paintEnchantment(
        canvas,
        camera.project(_bossSeat),
        camera.scaleAt(_bossSeat) * 2.1,
        _time,
        _bossJolt,
        countdown,
      );
    }
    renderer.begin(camera, upright: true);
    _addTrunk();
    _addWall(camera);
    // Beaten, it sits dazed in the grass for a moment and then vanishes.
    final beaten = _finale;
    final fade = beaten == null ? 0.0 : ((beaten - 2) / .4).clamp(0.0, 1.0);
    final charge = _charge;
    if (charge != null) {
      _addCharge(camera, charge);
    } else if (fade < 1) {
      final bossSize = _bossSize * (1 - fade);
      ToyMeshes.addGloom(
        renderer,
        beaten == null ? _bossSeat : V3(0, _bossHeight + bossSize * .85, 0),
        size: bossSize,
        time: _time,
        stretch: beaten == null ? _stretch : 0,
        jolt: beaten == null ? _bossJolt : .6 + .1 * math.sin(_time * 9),
        anger: tower.murky && throwing && beaten == null
            ? (1 - _untilThrow / _warning).clamp(0.0, 1.0)
            : 0,
      );
    }
    _addThrows();
    _addParticles(camera);
    renderer.render(canvas);
    if (hint.isNotEmpty) {
      for (final cell in hint) {
        final center = _placeOf(cell, out: .34);
        final right = Basis3.yaw(_turnOf(cell.column)).x;
        paintTileGlow(
          canvas,
          _time,
          (x, y) => camera.project(center + right * x + V3.up * y),
        );
      }
      final target = _placeOf(hint.first, out: .46);
      paintTap(canvas, camera.project(target), camera.scaleAt(target), _time);
    }
    _paintCracks(canvas, size);

    for (final popup in _popups) {
      final at = camera.project(popup.position);
      final scale =
          Curves.elasticOut.transform((popup.age * 2).clamp(0.0, 1.0)) *
          (1 - Curves.easeIn.transform(((popup.age - .75) * 4).clamp(0, 1)));
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..scale(scale);
      popup.text.paint(
        canvas,
        ui.Offset(-popup.text.width / 2, -popup.text.height / 2),
      );
      canvas.restore();
    }
  }

  void _addTrunk() {
    final height = _bossHeight - .45;
    if (_finale != null || height < .1) return;
    final width = _ringRadius - .32;
    renderer.mesh(
      ToyMeshes.trunk,
      Material3.wood,
      const V3(0, .1, 0),
      basis: Basis3.yaw(-angle),
      scale: V3(width, height, width),
    );
    renderer.mesh(
      ToyMeshes.cut,
      Material3.cream,
      V3(0, height + .1, 0),
      scale: V3(width, 1, width),
    );
  }

  void _addWall(Camera3 camera) {
    for (var c = 0; c < tower.columns; c++) {
      final turn = _turnOf(c);
      final basis = Basis3.yaw(turn);
      final column = tower.wall[c];
      for (var r = 0; r < column.length; r++) {
        final piece = column[r];
        final place =
            _placeOf((column: c, row: r)) +
            V3(0, math.max(0, _lift[piece.id] ?? 0), 0);
        // Tiles on the far side recede into a cooler light, and the ones
        // straight behind the trunk cannot be seen at all.
        final front = (basis.z.dot(camera.forward * -1) + 1) / 2;
        if (front < .1 && place.y + 1.4 < _bossHeight) continue;
        final shade = (190 + 65 * front.clamp(0, 1)).round();
        final tint = hint.isNotEmpty && !hint.contains((column: c, row: r))
            ? 0xFF8781AC
            : 0xFF000000 | shade << 16 | shade << 8 | 0xFF;
        _addPiece(piece, place, basis, front: front, tint: tint);
      }
    }
  }

  void _addPiece(
    TowerPiece piece,
    V3 place,
    Basis3 basis, {
    required double front,
    required int tint,
  }) {
    final born = _grow[piece.id];
    final grow = born == null
        ? 1.0
        : Curves.elasticOut.transform(born.clamp(0.0, 1.0));
    final pulse = grow * (1 + math.sin(_time * 7 + piece.id) * .045);
    switch (piece.power) {
      case TowerPower.none:
        break;
      case TowerPower.bomb:
        ToyMeshes.addSeedBomb(
          renderer,
          place + basis.z * .25,
          basis: basis,
          size: .8 * pulse,
          color: piece.color,
          tint: tint,
        );
        return;
      case TowerPower.ring:
        ToyMeshes.addRingSeed(
          renderer,
          place + basis.z * .25,
          basis: basis,
          size: .82 * pulse,
          time: _time,
          color: piece.color,
          tint: tint,
        );
        return;
      case TowerPower.rainbow:
        ToyMeshes.addRainbowSeed(
          renderer,
          place + basis.z * .25,
          basis: basis,
          size: .86 * pulse,
          color: piece.color,
          tint: tint,
        );
        return;
    }
    final stone = piece.cover == TowerCover.stone;
    renderer.mesh(
      front > .56 ? ToyMeshes.wallFront : ToyMeshes.wallBack,
      stone ? Material3.stone : Material3.of(piece.color),
      place,
      basis: basis,
      tint: tint,
    );
    if (front <= .45) return;
    if (stone) {
      renderer.mesh(
        ToyMeshes.boulder,
        Material3.stone,
        place + basis.z * .4,
        basis: basis.multiply(
          Basis3.axisAngle(const V3(0, 0, 1), piece.id * 1.3),
        ),
        scale: const V3(.68, .62, .34),
        tint: tint,
        bias: -.01,
      );
      return;
    }
    if (piece.cover == TowerCover.murk) {
      ToyMeshes.addMurk(
        renderer,
        place + basis.z * .5,
        basis: basis,
        size: .84 * grow,
        time: _time + piece.id,
        tint: tint,
      );
      return;
    }
    if (piece.clock) {
      ToyMeshes.addClock(
        renderer,
        place + basis.z * .5,
        basis: basis,
        size: .56,
        time: _time,
        tint: tint,
      );
    } else {
      renderer.sprite(
        MaterialAtlas.symbol(piece.color),
        place + basis.z * .455,
        1.12,
        1.12,
        basis: basis,
        tint: tint,
        sortWith: place,
        bias: -.001,
      );
    }
    if (piece.cover == TowerCover.ice) _addIce(place, basis);
  }

  void _addIce(V3 place, Basis3 basis) {
    renderer.mesh(
      ToyMeshes.wallFront,
      Material3.white,
      place + basis.z * .3,
      basis: basis,
      scale: const V3(1, 1, 1.05),
      tint: 0xA6BFEFFF,
      bias: -.02,
    );
    // Frost on the upper edge.
    for (final (x, size) in const [(-.42, .2), (-.05, .27), (.38, .22)]) {
      renderer.mesh(
        ToyMeshes.sphere,
        Material3.cloud,
        place + basis.x * x + V3.up * (.72 - x.abs() * .25) + basis.z * .62,
        basis: basis,
        scale: V3(size * 1.3, size * .75, size * .6),
        bias: -.05,
      );
    }
  }

  /// Draws one tile alone, to introduce it.
  static void paintAlone(
    ui.Canvas canvas,
    ui.Size size,
    MaterialAtlas atlas,
    TowerPiece piece,
  ) {
    final scene = ColorTowerScene(
      ColorTower(colors: const [TileColorType.coral], rows: 1),
      atlas,
    );
    const target = V3(0, 0, .3);
    scene.renderer.begin(
      Camera3(
        eye: target + const V3(-3, 3.4, 12),
        target: target,
        focal: size.shortestSide / 2.5 * 12.8,
        center: size.center(ui.Offset.zero),
      ),
    );
    scene._addPiece(
      piece,
      V3.zero,
      Basis3.identity,
      front: 1,
      tint: 0xFFFFFFFF,
    );
    scene.renderer.render(canvas);
  }

  void _addParticles(Camera3 camera) {
    for (final particle in _particles) {
      if (particle.delay > 0) continue;
      final t = (particle.age / particle.life).clamp(0.0, 1.0);
      switch (particle.kind) {
        case _ParticleKind.tile:
          final size = particle.size * (1 - Curves.easeInCubic.transform(t));
          renderer.mesh(
            ToyMeshes.wallBack,
            particle.material,
            particle.position,
            basis: Basis3.axisAngle(particle.axis, particle.spin * particle.age)
                .multiply(
                  Basis3.yaw(
                    math.atan2(particle.position.x, particle.position.z),
                  ),
                ),
            scale: V3(size, size, size),
          );
        case _ParticleKind.puff:
          final size =
              particle.size *
              (.5 + .5 * Curves.easeOut.transform(math.min(1, t * 3))) *
              (1 - Curves.easeIn.transform(t));
          renderer.mesh(
            ToyMeshes.sphere,
            particle.material,
            particle.position,
            scale: V3(size, size, size),
          );
        case _ParticleKind.petal:
          final size = particle.size * (1 - t * t);
          renderer.mesh(
            ToyMeshes.bead,
            particle.material,
            particle.position,
            basis: Basis3.axisAngle(
              particle.axis,
              particle.spin * particle.age,
            ),
            scale: V3(size, size * .4, size * 1.5),
          );
        case _ParticleKind.flash:
          final size =
              particle.size * (.35 + .65 * Curves.easeOut.transform(t));
          renderer.sprite(
            MaterialAtlas.flash,
            particle.position,
            size,
            size,
            basis: camera.facing,
            tint: ((1 - t) * 235).round() << 24 | 0xFFF3C4,
            bias: -3,
          );
      }
    }
  }

  void dispose() {
    _disposeLayers();
    for (final popup in _popups) {
      popup.text.dispose();
    }
    _popups.clear();
  }
}
