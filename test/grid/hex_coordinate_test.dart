import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/domain/board_state.dart';
import 'package:hexa_bloom/features/gameplay/domain/hex_coordinate.dart';
import 'package:hexa_bloom/features/gameplay/domain/stack_model.dart';
import 'package:hexa_bloom/features/gameplay/domain/tile_model.dart';

void main() {
  group('HexCoordinate', () {
    test('returns the six exact axial neighbors', () {
      const center = HexCoordinate(0, 0);
      expect(
        center.neighbors.toSet(),
        equals({
          const HexCoordinate(1, 0),
          const HexCoordinate(1, -1),
          const HexCoordinate(0, -1),
          const HexCoordinate(-1, 0),
          const HexCoordinate(-1, 1),
          const HexCoordinate(0, 1),
        }),
      );
    });

    test('cube distance is symmetric and exact', () {
      const a = HexCoordinate(-2, 1);
      const b = HexCoordinate(2, -1);
      expect(a.distanceTo(b), 4);
      expect(b.distanceTo(a), 4);
      expect(a.distanceTo(a), 0);
    });
  });

  test('no-valid-move detection checks active and blocked cells', () {
    const a = HexCoordinate(0, 0);
    const b = HexCoordinate(1, 0);
    final board = BoardState(
      activeCells: const [a, b],
      blockedCells: const [b],
      stacks: {a: _stack(TileColorType.coral)},
    );
    expect(board.hasAnyValidPlacement, isFalse);
    expect(board.allPlayableCellsOccupied, isTrue);
  });
}

StackModel _stack(TileColorType color) =>
    StackModel([TileModel(id: 'tile-${color.key}', color: color)]);
