import 'dart:collection';
import 'dart:math';

import '../gameplay/domain/tile_model.dart';

/// The same beat drives the Gloom, timer and sound. Count half seconds
/// during the last five seconds, even after a clock adds time.
class TowerCountdown {
  const TowerCountdown(this.left);
  final double left;
  int get seconds => left.ceil();
  bool get urgent => left > 0 && left <= 10;
  int get beat => left > 5 ? seconds + 5 : (left * 2).ceil();
  double get pulse {
    if (!urgent) return 0;
    final ticks = left > 5 ? left : left * 2;
    final phase = 1 - (ticks.ceil() - ticks);
    return phase * phase * phase;
  }
}

/// What a tile does when it is set off. Big groups leave one behind.
enum TowerPower {
  none,

  /// Blasts everything within two tiles.
  bomb,

  /// Sweeps its row all the way around the tower.
  ring,

  /// Takes every tile of its colour.
  rainbow,
}

/// What keeps a tile from being tapped until something next to it pops.
enum TowerCover {
  none,

  /// Has no colour and crumbles.
  stone,

  /// Melts and leaves the tile behind.
  ice,

  /// Thrown by the Gloom; washes off like [ice].
  murk,
}

/// One tile in the wall of the tower.
class TowerPiece {
  TowerPiece(this.id, this.color);

  final int id;
  final TileColorType color;
  TowerPower power = TowerPower.none;
  TowerCover cover = TowerCover.none;

  /// Gives extra time when it pops.
  bool clock = false;

  bool get plain => power == TowerPower.none && cover == TowerCover.none;
}

/// A place in the wall: [column] around the tower, [row] from the ground.
typedef TowerCell = ({int column, int row});

/// What one tap did.
class TowerBlast {
  const TowerBlast({
    required this.popped,
    required this.fired,
    this.freed = const [],
    this.created,
    this.seconds = 0,
  });

  /// Removed tiles with the place they had before anything fell.
  final List<(TowerCell, TowerPiece)> popped;

  /// Powers that went off, in the order they were set off.
  final List<(TowerCell, TowerPiece)> fired;

  /// Tiles that lost their ice or murk, with the place they had before.
  final List<(TowerCell, TowerPiece, TowerCover)> freed;

  /// The tile that turned into a power instead of popping.
  final TowerPiece? created;

  /// Extra time from clocks.
  final int seconds;
}

/// How the top of a tower looks.
enum TowerShape { flat, battlements, spiral }

/// Rules of the Colour Tower. Tap touching tiles of one colour to pop them;
/// big groups leave a power behind. There is always something left to pop.
class ColorTower {
  ColorTower({
    required List<TileColorType> colors,
    this.columns = 12,
    this.rows = 7,
    this.strongest = TowerPower.bomb,
    this.murky = false,
    TowerShape shape = TowerShape.flat,
    int stones = 0,
    int ices = 0,
    int clocks = 0,
    int seed = 1,
  }) : assert(columns.isEven),
       _random = Random(seed) {
    var id = 0;
    for (var c = 0; c < columns; c++) {
      wall.add([
        for (var r = 0; r < _heightOf(c, shape); r++)
          TowerPiece(id++, colors[_random.nextInt(colors.length)]),
      ]);
    }
    // Copy some neighbours, so there are satisfying groups from the start.
    for (var i = 0; i < columns * rows ~/ 2; i++) {
      final cell = (
        column: _random.nextInt(columns),
        row: _random.nextInt(rows),
      );
      final old = pieceAt(cell);
      if (old == null) continue;
      final around = neighbors(cell).toList();
      final source = around[_random.nextInt(around.length)];
      wall[cell.column][cell.row] = TowerPiece(old.id, pieceAt(source)!.color);
    }
    // The two lowest rows never have to go, so nothing special hides there.
    final special = [
      for (final column in wall)
        for (final (row, piece) in column.indexed)
          if (row >= landingRows) piece,
    ]..shuffle(_random);
    for (final (index, piece) in special.indexed) {
      if (index < stones) {
        piece.cover = TowerCover.stone;
      } else if (index < stones + ices) {
        piece.cover = TowerCover.ice;
      } else if (index < stones + ices + clocks) {
        piece.clock = true;
      } else {
        break;
      }
    }
    _ensureMove();
  }

  static const groupMinimum = 2;
  static const bombGroup = 5;
  static const ringGroup = 7;
  static const rainbowGroup = 9;
  static const clockSeconds = 5;

  /// The best power a group can leave behind.
  final TowerPower strongest;

  /// Whether the Gloom throws murk at the wall.
  final bool murky;

  int _heightOf(int column, TowerShape shape) => switch (shape) {
    TowerShape.flat => rows,
    TowerShape.battlements => column % 4 < 2 ? rows : rows - 2,
    TowerShape.spiral => rows - 3 * (columns - 1 - column) ~/ (columns - 1),
  };

  final int columns;
  final int rows;
  final Random _random;

  /// Tiles per column, bottom to top.
  final List<List<TowerPiece>> wall = [];
  int score = 0;

  int get remaining => wall.fold(0, (sum, column) => sum + column.length);
  int get height => wall.fold(0, (best, column) => max(best, column.length));
  bool get cleared => remaining == 0;

  /// The Gloom reaches the ground once no column is taller than this.
  static const landingRows = 2;
  bool get landed => height <= landingRows;

  /// Each column must come down to the landing line, including those at the back.
  int get tilesAboveLanding =>
      wall.fold(0, (sum, column) => sum + max(0, column.length - landingRows));

  /// How far the Gloom has come down, 0 to 1.
  double get progress =>
      ((rows - height) / (rows - landingRows)).clamp(0.0, 1.0);

  /// Removes the last tiles when the round is won.
  List<(TowerCell, TowerPiece)> clear() {
    final rest = [
      for (var c = 0; c < columns; c++)
        for (var r = 0; r < wall[c].length; r++)
          ((column: c, row: r), wall[c][r]),
    ];
    for (final column in wall) {
      column.clear();
    }
    return rest;
  }

  TowerPiece? pieceAt(TowerCell cell) {
    final column = wall[cell.column];
    return cell.row >= 0 && cell.row < column.length ? column[cell.row] : null;
  }

  /// Existing tiles touching [cell]. Odd columns sit half a tile higher.
  Iterable<TowerCell> neighbors(TowerCell cell) {
    final (:column, :row) = cell;
    final shift = column.isOdd ? 1 : -1;
    final left = (column - 1 + columns) % columns;
    final right = (column + 1) % columns;
    return <TowerCell>[
      (column: column, row: row - 1),
      (column: column, row: row + 1),
      (column: left, row: row),
      (column: left, row: row + shift),
      (column: right, row: row),
      (column: right, row: row + shift),
    ].where((next) => pieceAt(next) != null);
  }

  Set<TowerCell> groupAt(TowerCell cell) {
    final color = pieceAt(cell)?.color;
    if (color == null) return const {};
    final group = <TowerCell>{cell};
    final queue = Queue.of([cell]);
    while (queue.isNotEmpty) {
      for (final next in neighbors(queue.removeFirst())) {
        final piece = pieceAt(next)!;
        if (piece.color == color && piece.plain && group.add(next)) {
          queue.add(next);
        }
      }
    }
    return group;
  }

  /// Pops the group at [cell], or sets off its power. Null when nothing pops.
  TowerBlast? tap(TowerCell cell) {
    final piece = pieceAt(cell);
    if (piece == null || piece.cover != TowerCover.none) return null;
    final removed = <TowerCell>{};
    final fired = <(TowerCell, TowerPiece)>[];
    final freed = <(TowerCell, TowerPiece, TowerCover)>[];
    TowerPiece? created;
    if (piece.power != TowerPower.none) {
      final queue = Queue.of([cell]);
      final seen = {cell};
      while (queue.isNotEmpty) {
        final center = queue.removeFirst();
        final source = pieceAt(center)!;
        fired.add((center, source));
        for (final hit in _reachOf(center, source)) {
          removed.add(hit);
          final next = pieceAt(hit)!;
          if (next.power != TowerPower.none && seen.add(hit)) queue.add(hit);
        }
      }
    } else {
      final group = groupAt(cell);
      if (group.length < groupMinimum) return null;
      removed.addAll(group);
      for (final next in {for (final hit in group) ...neighbors(hit)}) {
        final beside = pieceAt(next)!;
        switch (beside.cover) {
          case TowerCover.none:
            break;
          case TowerCover.stone:
            removed.add(next);
          case TowerCover.ice || TowerCover.murk:
            freed.add((next, beside, beside.cover));
            beside.cover = TowerCover.none;
        }
      }
      final power = _powerFor(group.length);
      if (power != TowerPower.none) {
        removed.remove(cell);
        created = piece..power = power;
      }
    }
    final popped = [for (final hit in removed) (hit, pieceAt(hit)!)];
    final gone = {for (final (_, piece) in popped) piece.id};
    for (final column in wall) {
      column.removeWhere((piece) => gone.contains(piece.id));
    }
    score += popped.length * 10 + max(0, popped.length - 3) * 10;
    _ensureMove();
    return TowerBlast(
      popped: popped,
      fired: fired,
      freed: freed,
      created: created,
      seconds: popped.where((entry) => entry.$2.clock).length * clockSeconds,
    );
  }

  TowerPower _powerFor(int group) {
    final power = group >= rainbowGroup
        ? TowerPower.rainbow
        : group >= ringGroup
        ? TowerPower.ring
        : group >= bombGroup
        ? TowerPower.bomb
        : TowerPower.none;
    return power.index > strongest.index ? strongest : power;
  }

  Iterable<TowerCell> _reachOf(TowerCell center, TowerPiece source) =>
      switch (source.power) {
        TowerPower.none => [center],
        TowerPower.bomb => _within(center, 2),
        TowerPower.ring => [
          for (var c = 0; c < columns; c++)
            if (center.row < wall[c].length) (column: c, row: center.row),
        ],
        TowerPower.rainbow => [
          center,
          for (var c = 0; c < columns; c++)
            for (final (r, piece) in wall[c].indexed)
              if (piece.color == source.color &&
                  piece.cover != TowerCover.stone &&
                  piece != source)
                (column: c, row: r),
        ],
      };

  /// A tile high up for the Gloom to throw murk at, if there is one.
  TowerPiece? murkTarget() {
    final top = height;
    final open = [
      for (final column in wall)
        for (final (row, piece) in column.indexed)
          if (piece.plain && row >= landingRows && row >= top - 3) piece,
    ];
    return open.isEmpty ? null : open[_random.nextInt(open.length)];
  }

  /// Covers a tile in murk. False when it is gone or changed meanwhile.
  bool splash(TowerPiece piece) {
    if (!piece.plain || !wall.any((column) => column.contains(piece))) {
      return false;
    }
    piece.cover = TowerCover.murk;
    _ensureMove();
    return true;
  }

  Set<TowerCell> _within(TowerCell center, int distance) {
    final found = {center};
    var edge = {center};
    for (var i = 0; i < distance; i++) {
      edge = {for (final cell in edge) ...neighbors(cell)}..removeAll(found);
      found.addAll(edge);
    }
    return found;
  }

  bool get _hasMove {
    for (var c = 0; c < columns; c++) {
      for (var r = 0; r < wall[c].length; r++) {
        final cell = (column: c, row: r);
        final piece = pieceAt(cell)!;
        if (piece.cover != TowerCover.none) continue;
        if (piece.power != TowerPower.none ||
            groupAt(cell).length >= groupMinimum) {
          return true;
        }
      }
    }
    return false;
  }

  /// Turns a tile into a bomb when nothing else can pop.
  void _ensureMove() {
    if (cleared || _hasMove) return;
    final pieces = [for (final column in wall) ...column];
    final open = [
      for (final piece in pieces)
        if (piece.plain) piece,
    ];
    final choice = open.isEmpty ? pieces : open;
    choice[_random.nextInt(choice.length)]
      ..cover = TowerCover.none
      ..power = TowerPower.bomb;
  }
}
