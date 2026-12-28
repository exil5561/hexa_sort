import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/color_tower/color_tower.dart';
import 'package:hexa_bloom/features/color_tower/tower_levels.dart';
import 'package:hexa_bloom/features/gameplay/domain/tile_model.dart';

ColorTower _tower(int seed) =>
    ColorTower(colors: TileColorType.values.take(5).toList(), seed: seed);

/// Replaces the wall with one colour per letter, bottom to top.
void _build(ColorTower tower, Map<int, String> columns) {
  var id = 1000;
  const colors = {
    'c': TileColorType.coral,
    'a': TileColorType.aqua,
    'l': TileColorType.lemon,
  };
  for (var c = 0; c < tower.columns; c++) {
    tower.wall[c] = [
      for (final letter in (columns[c] ?? '').split(''))
        if (letter.isNotEmpty) TowerPiece(id++, colors[letter]!),
    ];
  }
}

List<TowerCell> _cells(ColorTower tower) => [
  for (var c = 0; c < tower.columns; c++)
    for (var r = 0; r < tower.wall[c].length; r++) (column: c, row: r),
];

void main() {
  test(
    'last ten seconds tick, last five double, clock pickups slow the beat',
    () {
      expect(const TowerCountdown(10.01).urgent, isFalse);
      expect(const TowerCountdown(10).pulse, 1);
      expect(const TowerCountdown(6.5).beat, const TowerCountdown(7).beat);
      expect(const TowerCountdown(5).beat - const TowerCountdown(4.5).beat, 1);
      expect(const TowerCountdown(4.5).pulse, 1);
      expect(
        const TowerCountdown(6.0 + ColorTower.clockSeconds).urgent,
        isFalse,
      );
      expect(const TowerCountdown(0).urgent, isFalse);
      expect(const TowerCountdown(0).pulse, 0);
    },
  );
  test('each opening flower brings the Gloom down one floor', () {
    final first = const TowerLevel(1).build();
    final flowers = first.groupAt((column: 0, row: first.rows - 1));
    expect(flowers, hasLength(3));
    for (final flower in flowers) {
      final tower = const TowerLevel(1).build();
      final above = tower.tilesAboveLanding;
      expect(tower.tap(flower)!.popped, hasLength(3));
      expect(tower.height, tower.rows - 1);
      expect(tower.tilesAboveLanding, above - 3);
    }
  });

  test('progress counts work on each column even before a floor drops', () {
    final tower = _tower(1);
    _build(tower, {0: 'acc', 1: 'laa', 5: 'cc'});
    expect(tower.tilesAboveLanding, 2);
    tower.tap((column: 0, row: 2));
    expect(tower.height, 3);
    expect(tower.tilesAboveLanding, 1);
    tower.tap((column: 1, row: 2));
    expect(tower.tilesAboveLanding, 0);
    expect(tower.landed, isTrue);
  });

  test('touching is mutual all around the tower', () {
    final tower = _tower(1);
    for (final cell in _cells(tower)) {
      for (final next in tower.neighbors(cell)) {
        expect(tower.neighbors(next), contains(cell));
      }
    }
  });

  test('a pair pops and the tiles above fall', () {
    final tower = _tower(1);
    _build(tower, {0: 'ccal'});
    final blast = tower.tap((column: 0, row: 0))!;
    expect(blast.popped, hasLength(2));
    expect(blast.created, isNull);
    expect(tower.wall[0].map((piece) => piece.color), [
      TileColorType.aqua,
      TileColorType.lemon,
    ]);
  });

  test('a single tile does not pop', () {
    final tower = _tower(1);
    _build(tower, {0: 'cal'});
    expect(tower.tap((column: 0, row: 1)), isNull);
    expect(tower.remaining, 3);
  });

  test('a group of five leaves a bomb that clears what it reaches', () {
    final tower = _tower(1);
    _build(tower, {0: 'cccccalalal'});
    final blast = tower.tap((column: 0, row: 2))!;
    expect(blast.popped, hasLength(4));
    expect(blast.created, same(tower.wall[0].first));
    expect(tower.wall[0].first.power, TowerPower.bomb);

    final boom = tower.tap((column: 0, row: 0))!;
    expect(boom.fired, hasLength(1));
    expect(boom.popped, hasLength(3));
    expect(tower.remaining, 4);
  });

  test('bombs set each other off', () {
    final tower = _tower(1);
    _build(tower, {0: 'calcalca'});
    tower.wall[0][0].power = TowerPower.bomb;
    tower.wall[0][2].power = TowerPower.bomb;
    final blast = tower.tap((column: 0, row: 0))!;
    expect(blast.fired, hasLength(2));
    expect(blast.popped, hasLength(5));
  });

  test('every round can be finished', () {
    for (var seed = 0; seed < 60; seed++) {
      final tower = _tower(seed);
      var taps = 0;
      while (!tower.cleared) {
        final popped = _cells(tower).any((cell) => tower.tap(cell) != null);
        expect(popped, isTrue, reason: 'seed $seed got stuck');
        expect(++taps, lessThan(200));
      }
    }
  });

  test('the Gloom can be brought down well within the time', () {
    final needed = <int>[];
    for (var seed = 0; seed < 60; seed++) {
      final tower = _tower(seed);
      var taps = 0;
      while (!tower.landed) {
        // Work on the tallest columns, as the goal suggests.
        final cells = _cells(tower)..sort((a, b) => b.row.compareTo(a.row));
        expect(cells.any((cell) => tower.tap(cell) != null), isTrue);
        taps++;
      }
      expect(tower.progress, 1);
      needed.add(taps);
    }
    needed.sort();
    // Even the longest tower leaves over a second and a half per tap.
    expect(needed.last, lessThan(30), reason: 'taps: $needed');
    // ignore: avoid_print
    print('taps: median ${needed[30]}, most ${needed.last}');
  });

  test('clearing the rest empties the wall', () {
    final tower = _tower(2);
    final count = tower.remaining;
    expect(tower.clear(), hasLength(count));
    expect(tower.cleared, isTrue);
  });

  group('special tiles', () {
    ColorTower strong() => ColorTower(
      colors: TileColorType.values.take(5).toList(),
      strongest: TowerPower.rainbow,
    );

    test('seven leave a ring that sweeps its row', () {
      final tower = strong();
      _build(tower, {0: 'ccccccc', 3: 'al', 6: 'la'});
      final made = tower.tap((column: 0, row: 0))!.created!;
      expect(made.power, TowerPower.ring);
      expect(tower.tap((column: 0, row: 0))!.popped, hasLength(3));
      expect(tower.wall[3].single.color, TileColorType.lemon);
      expect(tower.wall[6].single.color, TileColorType.aqua);
    });

    test('nine leave a rainbow that takes its colour everywhere', () {
      final tower = strong();
      _build(tower, {0: 'ccccccccc', 3: 'aca', 6: 'lc'});
      final made = tower.tap((column: 0, row: 0))!.created!;
      expect(made.power, TowerPower.rainbow);
      expect(tower.tap((column: 0, row: 0))!.popped, hasLength(3));
      expect(tower.remaining, 3);
    });

    test('early towers only make bombs', () {
      final tower = _tower(1);
      _build(tower, {0: 'ccccccccc'});
      expect(tower.tap((column: 0, row: 0))!.created!.power, TowerPower.bomb);
    });

    test('a stone cannot be tapped and breaks beside a pop', () {
      final tower = _tower(1);
      _build(tower, {0: 'cccal'});
      tower.wall[0][2].cover = TowerCover.stone;
      expect(tower.tap((column: 0, row: 2)), isNull);
      expect(tower.tap((column: 0, row: 0))!.popped, hasLength(3));
      expect(tower.remaining, 2);
    });

    for (final cover in const [TowerCover.ice, TowerCover.murk]) {
      test('$cover keeps the tile until something pops beside it', () {
        final tower = _tower(1);
        _build(tower, {0: 'cccal'});
        tower.wall[0][2].cover = cover;
        expect(tower.tap((column: 0, row: 2)), isNull);
        final blast = tower.tap((column: 0, row: 0))!;
        expect(blast.popped, hasLength(2));
        expect(blast.freed.single.$3, cover);
        expect(tower.wall[0].first.cover, TowerCover.none);
      });
    }

    test('a clock gives time', () {
      final tower = _tower(1);
      _build(tower, {0: 'ccal'});
      tower.wall[0][1].clock = true;
      expect(tower.tap((column: 0, row: 0))!.seconds, 5);
    });

    test('murk only lands on open tiles that are still there', () {
      final tower = _tower(1);
      _build(tower, {0: 'ccalalcc'});
      final gone = tower.wall[0][0];
      tower.tap((column: 0, row: 0));
      expect(tower.splash(gone), isFalse);
      expect(tower.splash(tower.wall[0][0]), isTrue);
      expect(tower.splash(tower.wall[0][0]), isFalse);
    });
  });

  test('each of the first towers brings its new thing', () {
    Iterable<TowerPiece> pieces(int number) =>
        TowerLevel(number).build().wall.expand((column) => column);
    expect(const TowerLevel(1).news, isNull);
    expect(const TowerLevel(2).build().strongest, TowerPower.ring);
    expect(pieces(3).where((p) => p.cover == TowerCover.stone), isNotEmpty);
    expect(pieces(4).where((p) => p.clock), hasLength(2));
    expect(const TowerLevel(5).build().murky, isTrue);
    expect(const TowerLevel(6).build().strongest, TowerPower.rainbow);
    expect(pieces(7).where((p) => p.cover == TowerCover.ice), isNotEmpty);
  });

  test('the first 60 towers can be won in time, murk included', () {
    final needed = <int>[];
    for (var number = 1; number <= 60; number++) {
      final tower = TowerLevel(number).build();
      var taps = 0;
      while (!tower.landed) {
        final cells = _cells(tower)..sort((a, b) => b.row.compareTo(a.row));
        expect(
          cells.any((cell) => tower.tap(cell) != null),
          isTrue,
          reason: 'tower $number got stuck',
        );
        taps++;
        // At a tap a second the Gloom throws every fourth or fifth tap.
        if (tower.murky && taps % 4 == 0) {
          final target = tower.murkTarget();
          if (target != null) tower.splash(target);
        }
      }
      needed.add(taps);
    }
    // ignore: avoid_print
    print('taps per tower: $needed');
    expect(needed.every((taps) => taps < 32), isTrue, reason: '$needed');
  });
}
