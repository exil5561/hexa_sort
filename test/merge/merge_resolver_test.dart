import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/domain/board_state.dart';
import 'package:hexa_bloom/features/gameplay/domain/hex_coordinate.dart';
import 'package:hexa_bloom/features/gameplay/domain/merge_operation.dart';
import 'package:hexa_bloom/features/gameplay/domain/stack_model.dart';
import 'package:hexa_bloom/features/gameplay/domain/tile_model.dart';
import 'package:hexa_bloom/features/gameplay/services/merge_resolver.dart';

void main() {
  group('StackModel', () {
    test('counts only the contiguous top-color segment', () {
      final stack = _stack([
        TileColorType.aqua,
        TileColorType.coral,
        TileColorType.coral,
        TileColorType.coral,
      ]);
      expect(stack.topColor, TileColorType.coral);
      expect(stack.topRunCount, 3);
    });

    test('removes only the top segment and exposes the lower color', () {
      final stack = _stack([
        TileColorType.mint,
        TileColorType.mint,
        TileColorType.coral,
        TileColorType.coral,
      ]);
      final removed = stack.removeTopSegment();
      expect(
        removed.map((tile) => tile.color),
        everyElement(TileColorType.coral),
      );
      expect(stack.colorsBottomToTop, [TileColorType.mint, TileColorType.mint]);
      expect(stack.topColor, TileColorType.mint);
      expect(stack.tiles.map((tile) => tile.logicalOrder), [0, 1]);
      expect(stack.tiles.map((tile) => tile.visualOrder), [0, 1]);
    });
  });

  group('MergeResolver', () {
    test('prioritizes the newly placed stack as destination', () {
      const placed = HexCoordinate(0, 0);
      const neighbor = HexCoordinate(1, 0);
      final board = _board({
        placed: _stack([TileColorType.aqua, TileColorType.aqua]),
        neighbor: _stack([
          TileColorType.aqua,
          TileColorType.aqua,
          TileColorType.aqua,
        ]),
      });
      final result = const MergeResolver(
        clearThreshold: 10,
      ).resolve(board, newlyPlaced: placed);
      final transfer = result.operations.single as TransferOperation;
      expect(transfer.source, neighbor);
      expect(transfer.destination, placed);
      expect(board.stackAt(placed)!.height, 5);
    });

    test('transfers top tiles and removes an emptied source stack', () {
      const placed = HexCoordinate(0, 0);
      const neighbor = HexCoordinate(1, 0);
      final board = _board({
        placed: _stack([TileColorType.mint, TileColorType.mint]),
        neighbor: _stack([TileColorType.mint, TileColorType.mint]),
      });
      const MergeResolver(
        clearThreshold: 10,
      ).resolve(board, newlyPlaced: placed);
      expect(board.stackAt(neighbor), isNull);
      expect(board.stackAt(placed)!.height, 4);
    });

    test('never teleports a segment through an emptied neighbor', () {
      const placed = HexCoordinate(0, 0);
      const bridge = HexCoordinate(1, 0);
      const distant = HexCoordinate(2, 0);
      final board = _board({
        placed: _stack(List.filled(2, TileColorType.aqua)),
        bridge: _stack(List.filled(2, TileColorType.aqua)),
        distant: _stack(List.filled(2, TileColorType.aqua)),
      });
      final result = const MergeResolver(
        clearThreshold: 10,
      ).resolve(board, newlyPlaced: placed);
      expect(result.operations.whereType<TransferOperation>(), hasLength(1));
      expect(board.stackAt(placed)!.height, 4);
      expect(board.stackAt(distant)!.height, 2);
    });

    test('clears exactly the configured threshold', () {
      const placed = HexCoordinate(0, 0);
      const neighbor = HexCoordinate(1, 0);
      final board = _board({
        placed: _stack(List.filled(6, TileColorType.lemon)),
        neighbor: _stack(List.filled(6, TileColorType.lemon)),
      });
      final result = const MergeResolver(
        clearThreshold: 10,
      ).resolve(board, newlyPlaced: placed);
      expect(result.totalCleared, 10);
      expect(
        result.operations.whereType<ClearOperation>().single.tileIds.length,
        10,
      );
      expect(board.stackAt(placed)!.height, 2);
      expect(
        result.destinationDecisions.single.reason,
        'newly placed location',
      );
    });

    test('resolves a two-color chain reaction in stable order', () {
      const placed = HexCoordinate(0, 0);
      const neighbor = HexCoordinate(1, 0);
      final layered = [
        ...List.filled(5, TileColorType.coral),
        ...List.filled(5, TileColorType.aqua),
      ];
      final board = _board({
        placed: _stack(layered),
        neighbor: _stack(layered),
      });
      final result = const MergeResolver(
        clearThreshold: 10,
      ).resolve(board, newlyPlaced: placed);
      expect(result.totalCleared, 20);
      expect(result.chainDepth, 2);
      expect(result.operations.map((operation) => operation.runtimeType), [
        TransferOperation,
        ClearOperation,
        TransferOperation,
        ClearOperation,
      ]);
      expect(board.stacks, isEmpty);
    });

    test('produces identical operations for identical board states', () {
      const placed = HexCoordinate(0, 0);
      const east = HexCoordinate(1, 0);
      const southEast = HexCoordinate(0, 1);
      final initial = _board({
        placed: _stack(List.filled(3, TileColorType.lavender)),
        east: _stack(List.filled(4, TileColorType.lavender)),
        southEast: _stack(List.filled(2, TileColorType.lavender)),
      });
      final first = const MergeResolver(
        clearThreshold: 10,
      ).resolve(initial.copy(), newlyPlaced: placed);
      final second = const MergeResolver(
        clearThreshold: 10,
      ).resolve(initial.copy(), newlyPlaced: placed);
      String signature(MergeResolution value) => value.operations
          .map((operation) {
            if (operation is TransferOperation) {
              return '${operation.source}>${operation.destination}:${operation.tileIds.length}';
            }
            final clear = operation as ClearOperation;
            return 'clear@${clear.coordinate}:${clear.tileIds.length}';
          })
          .join('|');
      expect(signature(first), signature(second));
    });
  });
}

int _id = 0;

StackModel _stack(List<TileColorType> colors) => StackModel([
  for (final color in colors) TileModel(id: 'test-${_id++}', color: color),
]);

BoardState _board(Map<HexCoordinate, StackModel> stacks) => BoardState(
  activeCells: {
    ...stacks.keys,
    for (final coordinate in stacks.keys) ...coordinate.neighbors,
  },
  stacks: stacks,
);
