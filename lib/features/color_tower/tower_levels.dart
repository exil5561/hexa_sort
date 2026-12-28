import 'dart:math' as math;

import '../gameplay/domain/tile_model.dart';
import 'color_tower.dart';

/// Something a tower shows for the first time.
enum TowerNews { ring, stone, clock, boss, rainbow, ice }

/// The endless row of towers. The first ones bring one new thing each.
class TowerLevel {
  const TowerLevel(this.number);

  /// Counted from one.
  final int number;

  static const _news = {
    2: TowerNews.ring,
    3: TowerNews.stone,
    4: TowerNews.clock,
    5: TowerNews.boss,
    6: TowerNews.rainbow,
    7: TowerNews.ice,
  };

  TowerNews? get news => _news[number];

  bool _has(TowerNews thing) =>
      _news.entries.any((e) => e.value == thing && number >= e.key);

  /// The Gloom fights back on every fifth tower.
  bool get boss => number % 5 == 0;

  /// Extra petals for winning.
  int get bonus => boss ? 20 : 0;

  /// The scenery changes after every boss.
  int get world => (number - 1) ~/ 5 % 4;

  /// Shows [thing] only where it is new, and on some of the later towers.
  int _amount(TowerNews thing, int turn, int count) =>
      _has(thing) && (news == thing || number > 7 && number % 3 != turn)
      ? count + math.min(4, number ~/ 8)
      : 0;

  ColorTower build() {
    final tower = ColorTower(
      colors: TileColorType.values.take(number < 4 ? 4 : 5).toList(),
      rows: switch (number) {
        1 => 6,
        < 7 => 7,
        < 20 => 8,
        _ => 9,
      },
      strongest: _has(TowerNews.rainbow)
          ? TowerPower.rainbow
          : _has(TowerNews.ring)
          ? TowerPower.ring
          : TowerPower.bomb,
      shape: number < 3
          ? TowerShape.flat
          : TowerShape.values[number % TowerShape.values.length],
      stones: _amount(TowerNews.stone, 0, 7),
      ices: _amount(TowerNews.ice, 1, 7),
      clocks: _has(TowerNews.clock) ? 2 : 0,
      murky: boss,
      seed: 2 + number,
    );
    if (number == 1) {
      // Only the three flowers facing the player support the top floor.
      // Popping any one of them visibly lowers the Gloom on the first tap.
      for (final (c, column) in tower.wall.indexed) {
        if (c > 1 && c < tower.columns - 1) {
          column.removeLast();
          continue;
        }
        final below = column.length - 2;
        column.last = TowerPiece(column.last.id, TileColorType.coral);
        column[below] = TowerPiece(column[below].id, TileColorType.aqua);
      }
    }
    return tower;
  }
}
