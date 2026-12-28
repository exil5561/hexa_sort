import 'dart:math' as math;

enum AdventureTile {
  empty,
  ground,

  /// Can be entered from below and stood on.
  platform,

  /// A hex brick that pops when hit from below.
  brick,

  /// A glowing hex that gives petals once.
  lucky,
  spent,
  thorns,

  /// Closes the way out until the Gloom is beaten.
  gate;

  bool get solid =>
      this == ground ||
      this == brick ||
      this == lucky ||
      this == spent ||
      this == gate;
}

enum AdventureStatus { playing, won, lost }

enum AdventureEventKind {
  jump,
  land,
  petal,
  star,
  stomp,
  bump,
  smash,
  spring,
  checkpoint,
  hurt,
  fall,
  won,
  lost,
  bossWake,
  bossLeap,
  bossSlam,
  bossHit,
  bossDown,
}

typedef AdventureEvent = ({AdventureEventKind kind, double x, double y});

/// The fixed layout of a level. Cell (0, 0) is the lower left corner, and a
/// cell covers its column to the next and its row to the next.
class AdventureMap {
  AdventureMap._(this.width, this.height, this.power)
    : tiles = List.filled(width * height, AdventureTile.empty);

  /// Reads rows of text, top row first:
  ///
  ///     #  ground          =  platform        b  brick     ?  lucky hex
  ///     ^  thorns          o  petal           *  star      S  spring
  ///     g  Gloomling       f  flying one      C  checkpoint
  ///     h  lift sideways   v  lift upwards    P  start     F  goal
  ///     B  the Gloom       G  gate behind it
  ///
  /// [power] from 0 to 3 is how much the Gloom can do.
  factory AdventureMap.parse(List<String> rows, {int power = 0}) {
    final map = AdventureMap._(rows.first.length, rows.length, power);
    for (var line = 0; line < rows.length; line++) {
      final y = rows.length - 1 - line;
      assert(rows[line].length == map.width, 'Row $line has another width.');
      for (var x = 0; x < map.width; x++) {
        final cell = y * map.width + x;
        final middle = x + .5;
        switch (rows[line][x]) {
          case '#':
            map.tiles[cell] = AdventureTile.ground;
          case '=':
            map.tiles[cell] = AdventureTile.platform;
          case 'b':
            map.tiles[cell] = AdventureTile.brick;
          case '?':
            map.tiles[cell] = AdventureTile.lucky;
          case '^':
            map.tiles[cell] = AdventureTile.thorns;
          case 'o':
            map.petals.add(cell);
          case '*':
            map.stars.add(cell);
          case 'S':
            map.springs.add((x: middle, y: y.toDouble()));
          case 'C':
            map.checkpoints.add((x: middle, y: y.toDouble()));
          case 'g':
            map.gloomlings.add((x: middle, y: y.toDouble(), flies: false));
          case 'f':
            map.gloomlings.add((x: middle, y: y.toDouble(), flies: true));
          case 'h':
            map.lifts.add((x: x.toDouble(), y: y + 1.0, vertical: false));
          case 'v':
            map.lifts.add((x: x.toDouble(), y: y + 1.0, vertical: true));
          case 'P':
            map.start = (x: middle, y: y.toDouble());
          case 'F':
            map.goal = (x: middle, y: y.toDouble());
          case 'B':
            map.boss = (x: middle, y: y.toDouble());
          case 'G':
            map.tiles[cell] = AdventureTile.gate;
            map.gate = x.toDouble();
        }
      }
    }
    return map;
  }

  final int width;
  final int height;
  final int power;
  final List<AdventureTile> tiles;
  final Set<int> petals = {};
  final Set<int> stars = {};
  final List<({double x, double y})> springs = [];
  final List<({double x, double y})> checkpoints = [];
  final List<({double x, double y, bool flies})> gloomlings = [];

  /// Left end and walking height of every lift at rest.
  final List<({double x, double y, bool vertical})> lifts = [];
  ({double x, double y}) start = (x: 1, y: 2);
  ({double x, double y}) goal = (x: double.infinity, y: 0);

  /// Where the Gloom waits, and the left edge of the gate behind it.
  ({double x, double y})? boss;
  double gate = double.infinity;
}

class Gloomling {
  Gloomling(this.x, this.y, {required this.flies, this.direction = -1})
    : home = y;

  double x;
  double y;
  final double home;
  final bool flies;
  double direction;
  bool alive = true;
}

/// The big Gloom at the end of a garden. It leaps at Pip, rests for a moment
/// after every landing and is beaten by jumping on its head.
class AdventureBoss {
  AdventureBoss(this.x, this.ground, {required this.gate, required this.power})
    : y = ground,
      health = healthFor(power);

  AdventureBoss.copy(AdventureBoss o)
    : x = o.x,
      y = o.y,
      ground = o.ground,
      gate = o.gate,
      power = o.power,
      health = o.health,
      vx = o.vx,
      vy = o.vy,
      awake = o.awake,
      airborne = o.airborne,
      safe = o.safe,
      rest = o.rest,
      leaps = o.leaps,
      waves = [for (final wave in o.waves) (x: wave.x, way: wave.way)];

  static int healthFor(int power) => const [3, 3, 4, 5][power.clamp(0, 3)];
  static const halfWidth = .8;
  static const height = 1.6;

  /// Width of the ground in front of the gate that belongs to the Gloom.
  static const arena = 15.0;
  static const _gravity = 30.0;
  static const _leapSpeed = 13.0;
  static const _waveSpeed = 5.0;

  double x;
  double y;
  final double ground;
  final double gate;
  final int power;
  int health;
  double vx = 0;
  double vy = 0;
  bool awake = false;
  bool airborne = false;

  /// Seconds for which another hit does nothing.
  double safe = 0;

  /// Seconds until the next leap.
  double rest = 0;
  int leaps = 0;

  /// Waves that run along the ground after a landing.
  List<({double x, double way})> waves = [];

  int get maximumHealth => healthFor(power);
  bool get beaten => health <= 0;
  double get left => gate - arena;
}

/// One run through a level: Pip, everything that moves and what was taken.
///
/// Call [step] with a fixed time step; the result only depends on the input.
class Adventure {
  Adventure(this.map)
    : tiles = [...map.tiles],
      petalsLeft = {...map.petals},
      starsLeft = {...map.stars},
      gloomlings = [
        for (final (:x, :y, :flies) in map.gloomlings)
          Gloomling(x, y, flies: flies),
      ],
      boss = map.boss == null
          ? null
          : AdventureBoss(
              map.boss!.x,
              map.boss!.y,
              gate: map.gate,
              power: map.power,
            ),
      x = map.start.x,
      y = map.start.y;

  /// An independent copy, used to look ahead when checking levels.
  Adventure.copy(Adventure o)
    : map = o.map,
      tiles = [...o.tiles],
      petalsLeft = {...o.petalsLeft},
      starsLeft = {...o.starsLeft},
      gloomlings = [
        for (final g in o.gloomlings)
          Gloomling(g.x, g.home, flies: g.flies, direction: g.direction)
            ..y = g.y
            ..alive = g.alive,
      ],
      boss = o.boss == null ? null : AdventureBoss.copy(o.boss!),
      x = o.x,
      y = o.y,
      vx = o.vx,
      vy = o.vy,
      time = o.time,
      grounded = o.grounded,
      facing = o.facing,
      hearts = o.hearts,
      petals = o.petals,
      checkpoint = o.checkpoint,
      status = o.status,
      safe = o.safe,
      _coyote = o._coyote,
      _buffer = o._buffer,
      _held = o._held,
      _launched = o._launched,
      _lift = o._lift;

  static const stepTime = 1 / 120;
  static const maximumHearts = 3;
  static const halfWidth = .34;
  static const bodyHeight = .95;
  static const liftWidth = 2.4;
  static const _speed = 5.4;
  static const _jumpSpeed = 16.3;
  static const _stompSpeed = 11.5;
  static const _springSpeed = 25.0;
  static const _bounceSpeed = 14.0;

  final AdventureMap map;
  final List<AdventureTile> tiles;
  final Set<int> petalsLeft;
  final Set<int> starsLeft;
  final List<Gloomling> gloomlings;
  final AdventureBoss? boss;

  /// Middle of Pip's feet.
  double x;
  double y;
  double vx = 0;
  double vy = 0;
  double time = 0;
  bool grounded = true;
  double facing = 1;
  int hearts = maximumHearts;
  int petals = 0;

  /// Index of the last checkpoint reached, or -1.
  int checkpoint = -1;
  AdventureStatus status = AdventureStatus.playing;

  /// Seconds for which nothing can hurt Pip.
  double safe = 0;

  double _coyote = 0;
  double _buffer = 0;
  bool _held = false;
  bool _launched = false;
  int _lift = -1;

  /// What happened since the scene last looked.
  final List<AdventureEvent> events = [];

  int get stars => map.stars.length - starsLeft.length;

  AdventureTile tileAt(int column, int row) {
    if (column < 0 || column >= map.width) return AdventureTile.ground;
    if (row < 0 || row >= map.height) return AdventureTile.empty;
    return tiles[row * map.width + column];
  }

  /// Left end and walking height of lift [index] at [at] seconds.
  ({double x, double y}) liftAt(int index, double at) {
    final lift = map.lifts[index];
    final travel = 1 - math.cos(at * 1.15);
    return lift.vertical
        ? (x: lift.x, y: lift.y + travel * 2.6)
        : (x: lift.x + travel * 2.1, y: lift.y);
  }

  void _emit(AdventureEventKind kind, [double? atX, double? atY]) =>
      events.add((kind: kind, x: atX ?? x, y: atY ?? y));

  /// The only player input is jump. Inside a closed arena Pip turns at the
  /// boundaries, then heads for the exit as soon as the gate opens.
  void stepRunner({required bool jump}) {
    final b = boss;
    var direction = 1.0;
    if (b != null && b.awake && !b.beaten) {
      direction = facing;
      if (x >= b.gate - .76) direction = -1;
      if (x <= b.left + .76) direction = 1;
    }
    step(move: direction, jump: jump);
  }

  /// Advances by [stepTime]. [move] runs from -1 (left) to 1 (right).
  void step({double move = 0, bool jump = false}) {
    const dt = stepTime;
    final before = time;
    time += dt;
    _moveGloomlings(dt);
    _moveBoss(dt);
    if (status != AdventureStatus.playing) {
      _held = jump;
      _settle(dt);
      return;
    }
    safe = math.max(0, safe - dt);

    if (_lift >= 0) {
      final from = liftAt(_lift, before);
      final to = liftAt(_lift, time);
      _moveSideways(to.x - from.x);
      y = to.y;
    }

    if (move != 0) facing = move.sign;
    final change = (grounded ? 46 : 32) * dt;
    vx += (move * _speed - vx).clamp(-change, change);

    if (jump && !_held) _buffer = .12;
    _held = jump;
    _coyote = grounded ? .1 : math.max(0, _coyote - dt);
    if (_buffer > 0 && _coyote > 0) {
      vy = _jumpSpeed;
      grounded = false;
      _lift = -1;
      _buffer = 0;
      _coyote = 0;
      _launched = false;
      _emit(AdventureEventKind.jump);
    }
    _buffer = math.max(0, _buffer - dt);

    // Letting go early makes a small jump; falling is quicker than rising.
    final gravity = vy > 0 ? (jump || _launched ? 40.0 : 95.0) : 50.0;
    vy = math.max(-19, vy - gravity * dt);
    _moveSideways(vx * dt);
    _moveUpDown(vy * dt);
    _touch();
  }

  /// Lets Pip land after the level ended.
  void _settle(double dt) {
    vx = 0;
    if (status != AdventureStatus.won) return;
    vy = math.max(-19, vy - 40 * dt);
    _moveUpDown(vy * dt);
    if (grounded) {
      vy = 9;
      grounded = false;
    }
  }

  void _moveSideways(double distance) {
    if (distance == 0) return;
    x += distance;
    final side = distance.sign;
    final column = (x + side * halfWidth).floor();
    final low = (y + .03).floor();
    final high = (y + bodyHeight - .03).floor();
    for (var row = low; row <= high; row++) {
      if (!tileAt(column, row).solid) continue;
      x = side > 0 ? column - halfWidth - 1e-6 : column + 1 + halfWidth + 1e-6;
      vx = 0;
      return;
    }
  }

  void _moveUpDown(double distance) {
    final from = y;
    y += distance;
    final left = (x - halfWidth + .04).floor();
    final right = (x + halfWidth - .04).floor();
    if (distance > 0) {
      grounded = false;
      final row = (y + bodyHeight).floor();
      // The block above the middle of Pip takes the hit.
      final middle = x.floor();
      for (final column in {middle, left, right}) {
        if (!tileAt(column, row).solid) continue;
        y = row - bodyHeight - 1e-6;
        vy = -1;
        _hitFromBelow(column, row);
        return;
      }
      return;
    }

    final impact = vy;
    final wasGrounded = grounded;
    var landed = false;
    final row = y.floor();
    for (var column = left; column <= right; column++) {
      final tile = tileAt(column, row);
      final top = row + 1.0;
      if (tile.solid ||
          (tile == AdventureTile.platform && from >= top - .001)) {
        y = top;
        landed = true;
        _lift = -1;
        break;
      }
    }
    if (!landed) {
      final ride = _lift;
      _lift = -1;
      for (var i = 0; i < map.lifts.length; i++) {
        final place = liftAt(i, time);
        if (x + halfWidth < place.x || x - halfWidth > place.x + liftWidth) {
          continue;
        }
        final above = from >= place.y - .08 || ride == i;
        if (above && y <= place.y) {
          y = place.y;
          landed = true;
          _lift = i;
          break;
        }
      }
    }
    grounded = landed;
    if (landed) {
      vy = 0;
      _launched = false;
      if (!wasGrounded && impact < -6) _emit(AdventureEventKind.land);
    }
  }

  void _hitFromBelow(int column, int row) {
    final cell = row * map.width + column;
    switch (tileAt(column, row)) {
      case AdventureTile.lucky:
        tiles[cell] = AdventureTile.spent;
        petals += 3;
        _emit(AdventureEventKind.bump, column + .5, row + .5);
        _emit(AdventureEventKind.petal, column + .5, row + 1.5);
      case AdventureTile.brick:
        tiles[cell] = AdventureTile.empty;
        _emit(AdventureEventKind.smash, column + .5, row + .5);
      default:
        _emit(AdventureEventKind.bump, column + .5, row + .5);
    }
  }

  void _moveGloomlings(double dt) {
    for (var i = 0; i < gloomlings.length; i++) {
      final g = gloomlings[i];
      if (!g.alive) continue;
      if (g.flies) {
        g.y = g.home + math.sin(time * 1.7 + g.home + i) * 1.1;
        continue;
      }
      g.x += g.direction * 1.35 * dt;
      final ahead = (g.x + g.direction * .42).floor();
      final row = g.y.floor();
      final next = tileAt(ahead, row);
      final floor = tileAt(ahead, row - 1);
      if (next.solid ||
          next == AdventureTile.thorns ||
          !(floor.solid || floor == AdventureTile.platform)) {
        g.direction = -g.direction;
        g.x += g.direction * 1.35 * dt * 2;
      }
    }
  }

  void _moveBoss(double dt) {
    final b = boss;
    if (b == null || b.beaten || status == AdventureStatus.lost) return;
    if (!b.awake) {
      if (x < b.left + 2) return;
      b
        ..awake = true
        ..rest = 1.2;
      _emit(AdventureEventKind.bossWake, b.x, b.y);
      return;
    }
    b.safe = math.max(0, b.safe - dt);
    b.waves = [
      for (final (:x, :way) in b.waves)
        if (x > b.left && x < b.gate)
          (x: x + way * AdventureBoss._waveSpeed * dt, way: way),
    ];
    if (!b.airborne) {
      b.rest -= dt;
      if (b.rest > 0) return;
      const flight = 2 * AdventureBoss._leapSpeed / AdventureBoss._gravity;
      final reach = 4.5 + b.power * .6;
      b
        ..airborne = true
        ..leaps += 1
        ..vy = AdventureBoss._leapSpeed
        ..vx = ((x - b.x) / flight).clamp(-reach, reach);
      _emit(AdventureEventKind.bossLeap, b.x, b.y);
      return;
    }
    b
      ..vy -= AdventureBoss._gravity * dt
      ..y += b.vy * dt
      ..x = (b.x + b.vx * dt).clamp(b.left + 1, b.gate - 1);
    if (b.y > b.ground) return;
    b
      ..y = b.ground
      ..airborne = false
      ..rest = 1.45 - .1 * b.power - .12 * (b.maximumHealth - b.health);
    _emit(AdventureEventKind.bossSlam, b.x, b.y);
    if (b.power >= 1) {
      b.waves = [
        ...b.waves,
        for (final way in const [-1.0, 1.0]) (x: b.x + way, way: way),
      ];
    }
    if (b.power >= 2 && b.leaps % 3 == 0) {
      final helpers = gloomlings.where((g) => g.alive && g.x > b.left).length;
      if (helpers < 2) {
        gloomlings.add(
          Gloomling(b.x, b.ground, flies: false, direction: x < b.x ? 1 : -1),
        );
      }
    }
  }

  void _touchBoss() {
    final b = boss;
    if (b == null || b.beaten) return;
    for (final wave in b.waves) {
      if ((wave.x - x).abs() < .5 && y < b.ground + .5) _hurt(wave.way);
    }
    if ((b.x - x).abs() > AdventureBoss.halfWidth + halfWidth ||
        y > b.y + AdventureBoss.height ||
        y + bodyHeight < b.y) {
      return;
    }
    if (y < b.y + AdventureBoss.height * .5) {
      _hurt(x < b.x ? -1 : 1);
      return;
    }
    // Already on the way up from its head.
    if (vy > 0 && vy >= b.vy) return;
    // Its head always throws Pip back up, even right after a hit.
    vy = _bounceSpeed;
    grounded = false;
    _launched = true;
    if (b.safe > 0) return;
    b
      ..health -= 1
      ..safe = 1.3;
    if (!b.beaten) {
      if (!b.airborne) b.rest = math.max(b.rest, .8);
      _emit(AdventureEventKind.bossHit, b.x, b.y + 1);
      return;
    }
    petals += 10;
    b.waves = [];
    for (final g in gloomlings) {
      if (g.x > b.left && g.x < b.gate) g.alive = false;
    }
    for (var i = 0; i < tiles.length; i++) {
      if (tiles[i] == AdventureTile.gate) tiles[i] = AdventureTile.empty;
    }
    _emit(AdventureEventKind.bossDown, b.x, b.y + 1);
  }

  void _touch() {
    if (y < -3) return _fall();
    _touchBoss();

    for (var column = (x - .6).floor(); column <= (x + .6).floor(); column++) {
      for (var row = (y - .3).floor(); row <= (y + 1.2).floor(); row++) {
        if (column < 0 || column >= map.width || row < 0) continue;
        final cell = row * map.width + column;
        if (petalsLeft.contains(cell)) {
          petalsLeft.remove(cell);
          petals++;
          _emit(AdventureEventKind.petal, column + .5, row + .5);
        }
        if (starsLeft.remove(cell)) {
          _emit(AdventureEventKind.star, column + .5, row + .5);
        }
        if (tileAt(column, row) == AdventureTile.thorns &&
            (column + .5 - x).abs() < .38 + halfWidth - .1 &&
            y < row + .6) {
          _hurt(x < column + .5 ? -1 : 1);
        }
      }
    }

    for (final spring in map.springs) {
      if (vy <= 0 &&
          (spring.x - x).abs() < .72 &&
          y >= spring.y - .05 &&
          y < spring.y + .7) {
        vy = _springSpeed;
        y = spring.y + .7;
        grounded = false;
        _launched = true;
        _coyote = 0;
        _emit(AdventureEventKind.spring, spring.x, spring.y);
      }
    }

    for (final g in gloomlings) {
      if (!g.alive || (g.x - x).abs() > .4 + halfWidth) continue;
      if (y > g.y + .85 || y + bodyHeight < g.y) continue;
      if (vy < 0 && y > g.y + .25) {
        g.alive = false;
        vy = _stompSpeed;
        _launched = true;
        grounded = false;
        _emit(AdventureEventKind.stomp, g.x, g.y);
      } else {
        _hurt(x < g.x ? -1 : 1);
      }
    }

    for (var i = checkpoint + 1; i < map.checkpoints.length; i++) {
      if ((map.checkpoints[i].x - x).abs() > .7) continue;
      checkpoint = i;
      _emit(
        AdventureEventKind.checkpoint,
        map.checkpoints[i].x,
        map.checkpoints[i].y,
      );
    }

    if (status == AdventureStatus.playing && (map.goal.x - x).abs() < .7) {
      status = AdventureStatus.won;
      _emit(AdventureEventKind.won);
    }
  }

  void _hurt(double push) {
    if (safe > 0 || status != AdventureStatus.playing) return;
    _loseHeart(AdventureEventKind.hurt);
    safe = 1.8;
    vx = push * 6;
    vy = 8;
    _launched = true;
    grounded = false;
  }

  void _fall() {
    _loseHeart(AdventureEventKind.fall);
    if (status != AdventureStatus.playing) return;
    final back = checkpoint < 0 ? map.start : map.checkpoints[checkpoint];
    x = back.x;
    y = back.y;
    vx = vy = 0;
    grounded = true;
    _lift = -1;
    safe = 1.8;
  }

  void _loseHeart(AdventureEventKind kind) {
    hearts--;
    _emit(kind);
    if (hearts > 0) return;
    status = AdventureStatus.lost;
    _emit(AdventureEventKind.lost);
  }
}
