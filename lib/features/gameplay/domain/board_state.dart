import 'hex_coordinate.dart';
import 'stack_model.dart';

enum SpecialCellType { none, locked, ice, flower, butterfly, portal }

enum BoardEventType { stoneCracked, stoneBroken, gloomCleared, gloomSpread }

/// A board change caused by a bloom or by the Gloom.
class BoardEvent {
  const BoardEvent({
    required this.type,
    required this.coordinate,
    this.operationIndex,
  });

  final BoardEventType type;
  final HexCoordinate coordinate;

  /// Index of the clear that caused this event. Null means it happens after
  /// every merge operation has finished.
  final int? operationIndex;
}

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
    Map<HexCoordinate, int> stoneHealth = const {},
    Iterable<HexCoordinate> gloomCells = const [],
  }) : activeCells = Set<HexCoordinate>.of(activeCells),
       blockedCells = Set<HexCoordinate>.of(blockedCells),
       stacks = Map<HexCoordinate, StackModel>.of(stacks ?? const {}),
       stoneHealth = Map<HexCoordinate, int>.of(stoneHealth),
       gloomCells = Set<HexCoordinate>.of(gloomCells) {
    this.blockedCells.addAll(this.gloomCells);
  }

  final Set<HexCoordinate> activeCells;
  final Set<HexCoordinate> blockedCells;
  final Map<HexCoordinate, StackModel> stacks;

  /// Remaining bloom hits. Stones without a health entry need the hammer.
  final Map<HexCoordinate, int> stoneHealth;

  /// Cells covered by the Gloom. Always a subset of [blockedCells].
  final Set<HexCoordinate> gloomCells;

  Iterable<HexCoordinate> get stones =>
      blockedCells.where((cell) => !gloomCells.contains(cell));

  Iterable<HexCoordinate> get openCells => activeCells.where(isValidPlacement);

  void spreadGloom(HexCoordinate coordinate) {
    if (!isValidPlacement(coordinate)) return;
    gloomCells.add(coordinate);
    blockedCells.add(coordinate);
  }

  /// Applies one bloom hit. Returns null if the bloom has no effect.
  BoardEventType? damageObstacle(HexCoordinate coordinate) {
    if (gloomCells.remove(coordinate)) {
      blockedCells.remove(coordinate);
      return BoardEventType.gloomCleared;
    }
    final health = stoneHealth[coordinate];
    if (health == null) return null;
    if (health > 1) {
      stoneHealth[coordinate] = health - 1;
      return BoardEventType.stoneCracked;
    }
    stoneHealth.remove(coordinate);
    blockedCells.remove(coordinate);
    return BoardEventType.stoneBroken;
  }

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
    stoneHealth: stoneHealth,
    gloomCells: gloomCells,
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
