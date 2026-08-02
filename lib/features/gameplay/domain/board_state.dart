import 'hex_coordinate.dart';
import 'stack_model.dart';

enum SpecialCellType { none, locked, ice, flower, butterfly, portal }

class HexCellModel {
  const HexCellModel({
    required this.coordinate,
    this.isActive = true,
    this.isBlocked = false,
    this.specialType = SpecialCellType.none,
    this.theme = 'skyGarden',
  });

  final HexCoordinate coordinate;
  final bool isActive;
  final bool isBlocked;
  final SpecialCellType specialType;
  final String theme;
}

class BoardState {
  BoardState({
    required Iterable<HexCoordinate> activeCells,
    Iterable<HexCoordinate> blockedCells = const [],
    Map<HexCoordinate, StackModel>? stacks,
  }) : activeCells = Set<HexCoordinate>.of(activeCells),
       blockedCells = Set<HexCoordinate>.of(blockedCells),
       stacks = Map<HexCoordinate, StackModel>.of(stacks ?? const {});

  final Set<HexCoordinate> activeCells;
  final Set<HexCoordinate> blockedCells;
  final Map<HexCoordinate, StackModel> stacks;

  bool isValidPlacement(HexCoordinate coordinate) =>
      activeCells.contains(coordinate) &&
      !blockedCells.contains(coordinate) &&
      !stacks.containsKey(coordinate);

  bool get hasAnyValidPlacement => activeCells.any(isValidPlacement);

  bool get allPlayableCellsOccupied => activeCells
      .where((coordinate) => !blockedCells.contains(coordinate))
      .every(stacks.containsKey);

  StackModel? stackAt(HexCoordinate coordinate) => stacks[coordinate];

  List<HexCoordinate> activeNeighbors(HexCoordinate coordinate) =>
      coordinate.neighbors.where(activeCells.contains).toList(growable: false);

  void place(HexCoordinate coordinate, StackModel stack) {
    if (!isValidPlacement(coordinate)) {
      throw StateError('Invalid placement at $coordinate');
    }
    stacks[coordinate] = stack;
  }

  BoardState copy() => BoardState(
    activeCells: activeCells,
    blockedCells: blockedCells,
    stacks: stacks.map(
      (coordinate, stack) => MapEntry(coordinate, stack.copy()),
    ),
  );

  String get fingerprint {
    final coordinates = stacks.keys.toList()..sort();
    return coordinates
        .map((coordinate) {
          final colors = stacks[coordinate]!.tiles
              .map((tile) => tile.color.key)
              .join();
          return '${coordinate.q},${coordinate.r}:$colors';
        })
        .join('|');
  }
}
