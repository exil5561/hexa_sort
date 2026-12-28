import 'dart:math';

import 'package:flutter/foundation.dart';

import '../domain/board_state.dart';
import '../domain/hex_coordinate.dart';
import '../domain/level_definition.dart';
import '../domain/merge_operation.dart';
import '../domain/stack_model.dart';
import '../domain/tile_model.dart';
import 'merge_resolver.dart';
import 'tray_generator.dart';

enum BoosterType {
  /// Smashes one stack, stone or Gloom cell.
  hammer('hammer', 120, 4),

  /// Replaces the remaining tray stacks.
  shuffle('shuffle', 80, 6),

  /// Paints a whole stack in its top colour.
  brush('colorBrush', 150, 9);

  const BoosterType(this.saveKey, this.price, this.unlockLevel);
  final String saveKey;
  final int price;
  final int unlockLevel;

  /// Petals for one second chance after a full board.
  static const continuePrice = 150;
}

enum GameSessionStatus { playing, won, failed }

enum GameFailureReason {
  boardLocked(
    'Board locked: objectives remain, every usable flower bed is occupied, '
    'and no rescue action is available.',
  );

  const GameFailureReason(this.description);
  final String description;
}

class GameSessionController extends ChangeNotifier {
  GameSessionController(this.level, {int? generationSeed})
    : board = BoardState(
        activeCells: level.activeCells,
        blockedCells: level.blockedCells,
        stacks: level.initialStacks.map(
          (key, value) => MapEntry(key, value.copy()),
        ),
        stoneHealth: level.stoneDurability <= 0
            ? const {}
            : {
                for (final cell in level.blockedCells)
                  cell: level.stoneDurability,
              },
      ),
      _resolver = MergeResolver(clearThreshold: level.clearThreshold),
      generationSeed = generationSeed ?? level.seed,
      _trayGenerator = TrayGenerator(level, generationSeed: generationSeed) {
    _refillTray();
  }

  final LevelDefinition level;
  final int generationSeed;
  final BoardState board;
  final MergeResolver _resolver;
  final TrayGenerator _trayGenerator;
  final List<TrayPieceModel> tray = [];
  final Map<TileColorType, int> clearedByColor = {};
  final DateTime startedAt = DateTime.now();
  int _tileId = 0;
  int _pieceId = 0;
  int placements = 0;
  int clearedTiles = 0;
  int blooms = 0;
  int chainReactions = 0;
  int score = 0;
  int combo = 0;
  int trayBatches = 0;
  int totalStacksGenerated = 0;
  int rescueStacksGenerated = 0;
  int maximumBoardOccupancy = 0;
  int immediateMergePlacements = 0;
  bool inputLocked = false;
  GameSessionStatus status = GameSessionStatus.playing;
  GameFailureReason? failureReason;
  MergeResolution? lastResolution;

  /// Placements in a row without a bloom. Drives [LevelDefinition.gloomInterval].
  int gloomCharge = 0;
  int bloomStreak = 0;
  int boostersUsed = 0;
  bool continueUsed = false;

  int? get placementsUntilGloom =>
      level.gloomInterval == null ? null : level.gloomInterval! - gloomCharge;

  LevelObjective get activeObjective => level.objectives.firstWhere(
    (objective) => objectiveValue(objective) < objective.target,
    orElse: () => level.objectives.last,
  );

  double get objectiveProgress {
    if (level.objectives.isEmpty) return 1;
    final total = level.objectives.fold<double>(
      0,
      (sum, objective) =>
          sum + (objectiveValue(objective) / objective.target).clamp(0.0, 1.0),
    );
    return total / level.objectives.length;
  }

  int objectiveValue(LevelObjective objective) => switch (objective.type) {
    LevelObjectiveType.clearLayers => clearedTiles,
    LevelObjectiveType.clearColor => clearedByColor[objective.color] ?? 0,
    LevelObjectiveType.createBlooms => blooms,
    LevelObjectiveType.completeChains => chainReactions,
  };

  bool get objectivesComplete => level.objectives.every(
    (objective) => objectiveValue(objective) >= objective.target,
  );

  int? get remainingPlacements => level.moveLimit == null
      ? null
      : (level.moveLimit! - placements).clamp(0, level.moveLimit!);

  Duration get elapsed => DateTime.now().difference(startedAt);

  int get usableCellCount =>
      board.activeCells.difference(board.blockedCells).length;

  double get maximumBoardOccupancyRatio => usableCellCount == 0
      ? 0
      : min(1, maximumBoardOccupancy / usableCellCount);

  double get immediateMergeRate =>
      placements == 0 ? 0 : immediateMergePlacements / placements;

  double get rescueStackFrequency => totalStacksGenerated == 0
      ? 0
      : rescueStacksGenerated / totalStacksGenerated;

  bool canPlacePiece(TrayPieceModel piece, HexCoordinate coordinate) =>
      status == GameSessionStatus.playing &&
      piece.stack.isEmpty == false &&
      board.isValidPlacement(coordinate);

  bool get hasAnyLegalTrayPlacement {
    for (final piece in tray) {
      for (final coordinate in board.activeCells) {
        if (canPlacePiece(piece, coordinate)) return true;
      }
    }
    return false;
  }

  bool get hasValidRescueState =>
      level.trayPolicy.allowRescue &&
      tray.any((piece) => piece.role == TrayStackRole.rescue) &&
      board.hasAnyValidPlacement;

  PlacementOutcome place(String pieceId, HexCoordinate coordinate) {
    if (inputLocked || status != GameSessionStatus.playing) {
      return const PlacementOutcome(accepted: false);
    }
    final index = tray.indexWhere((piece) => piece.id == pieceId);
    if (index < 0 || !canPlacePiece(tray[index], coordinate)) {
      return const PlacementOutcome(accepted: false);
    }

    inputLocked = true;
    final piece = tray.removeAt(index);
    board.place(coordinate, piece.stack.copy());
    placements++;
    maximumBoardOccupancy = max(maximumBoardOccupancy, board.stacks.length);
    final placedSnapshot = board.copy();
    final resolution = _resolver.resolve(board, newlyPlaced: coordinate);
    if (resolution.operations.any(
      (operation) => operation is TransferOperation,
    )) {
      immediateMergePlacements++;
    }
    final events = _damageNeighbors(resolution);
    if (resolution.clearCount > 0) {
      gloomCharge = 0;
      bloomStreak++;
    } else {
      bloomStreak = 0;
      final spread = _advanceGloom();
      if (spread != null) events.add(spread);
    }
    lastResolution = resolution;
    return PlacementOutcome(
      accepted: true,
      placedSnapshot: placedSnapshot,
      finalSnapshot: board.copy(),
      resolution: resolution,
      events: List.unmodifiable(events),
    );
  }

  /// Blooms crack stones and drive back the Gloom on neighbouring beds.
  List<BoardEvent> _damageNeighbors(MergeResolution resolution) {
    final events = <BoardEvent>[];
    for (var index = 0; index < resolution.operations.length; index++) {
      final operation = resolution.operations[index];
      if (operation is! ClearOperation) continue;
      for (final neighbor in operation.coordinate.neighbors) {
        if (!board.blockedCells.contains(neighbor)) continue;
        final type = board.damageObstacle(neighbor);
        if (type == null) continue;
        events.add(
          BoardEvent(type: type, coordinate: neighbor, operationIndex: index),
        );
      }
    }
    return events;
  }

  BoardEvent? _advanceGloom() {
    final interval = level.gloomInterval;
    if (interval == null) return null;
    gloomCharge++;
    if (gloomCharge < interval) return null;
    gloomCharge = 0;
    final open = board.openCells.toList()..sort();
    // The Gloom adds pressure but never takes one of the last three beds, so
    // it cannot end a run by itself.
    if (open.length <= 3) return null;
    final random = Random(generationSeed * 31 + placements * 7919);
    final coordinate = open[random.nextInt(open.length)];
    board.spreadGloom(coordinate);
    return BoardEvent(type: BoardEventType.gloomSpread, coordinate: coordinate);
  }

  bool get _canUseBooster =>
      !inputLocked && status == GameSessionStatus.playing;

  bool canHammer(HexCoordinate coordinate) =>
      _canUseBooster &&
      (board.stackAt(coordinate) != null ||
          board.gloomCells.contains(coordinate) ||
          board.stoneHealth.containsKey(coordinate));

  /// Removes a stack or obstacle. Returns false when nothing can be hit.
  bool useHammer(HexCoordinate coordinate) {
    if (!canHammer(coordinate)) return false;
    if (board.stacks.remove(coordinate) == null) {
      board.stoneHealth.remove(coordinate);
      board.gloomCells.remove(coordinate);
      board.blockedCells.remove(coordinate);
    }
    boostersUsed++;
    notifyListeners();
    return true;
  }

  bool useShuffle() {
    if (!_canUseBooster || tray.isEmpty) return false;
    final count = tray.length;
    tray.clear();
    _trayGenerator.skipAuthored();
    while (tray.length < count) {
      tray.add(_createPiece(_trayGenerator.next(board)));
    }
    boostersUsed++;
    notifyListeners();
    return true;
  }

  bool canBrush(HexCoordinate coordinate) =>
      _canUseBooster &&
      (board.stackAt(coordinate)?.distinctColorCount ?? 0) > 1;

  /// Paints a stack in its top colour, then resolves any bloom it completes.
  PlacementOutcome useBrush(HexCoordinate coordinate) {
    if (!canBrush(coordinate)) return const PlacementOutcome(accepted: false);
    inputLocked = true;
    final stack = board.stackAt(coordinate)!;
    final color = stack.topColor!;
    board.stacks[coordinate] = StackModel([
      for (final tile in stack.tiles) TileModel(id: tile.id, color: color),
    ]);
    boostersUsed++;
    final paintedSnapshot = board.copy();
    final resolution = _resolver.resolve(board, newlyPlaced: coordinate);
    final events = _damageNeighbors(resolution);
    if (resolution.clearCount > 0) gloomCharge = 0;
    lastResolution = resolution;
    return PlacementOutcome(
      accepted: true,
      placedSnapshot: paintedSnapshot,
      finalSnapshot: board.copy(),
      resolution: resolution,
      events: List.unmodifiable(events),
    );
  }

  /// One second chance per attempt: clears the Gloom and the three stacks that
  /// are furthest from blooming, keeping all objective progress.
  bool continueAfterFailure() {
    if (status != GameSessionStatus.failed || continueUsed) return false;
    continueUsed = true;
    for (final coordinate in board.gloomCells.toList()) {
      board.damageObstacle(coordinate);
    }
    final hardest = board.stacks.keys.toList()
      ..sort((a, b) {
        final colorsA = board.stacks[a]!.distinctColorCount;
        final colorsB = board.stacks[b]!.distinctColorCount;
        if (colorsA != colorsB) return colorsB.compareTo(colorsA);
        final byHeight = board.stacks[b]!.height.compareTo(
          board.stacks[a]!.height,
        );
        return byHeight != 0 ? byHeight : a.compareTo(b);
      });
    hardest.take(3).forEach(board.stacks.remove);
    gloomCharge = 0;
    failureReason = null;
    status = GameSessionStatus.playing;
    inputLocked = false;
    notifyListeners();
    return true;
  }

  void completeResolution(PlacementOutcome outcome) {
    if (!outcome.accepted || !inputLocked) return;
    final resolution = outcome.resolution!;
    clearedTiles += resolution.totalCleared;
    for (final entry in resolution.clearedByColor.entries) {
      clearedByColor.update(
        entry.key,
        (value) => value + entry.value,
        ifAbsent: () => entry.value,
      );
    }
    blooms += resolution.clearCount;
    chainReactions += max(0, resolution.clearCount - 1);
    combo = resolution.chainDepth;
    score += resolution.totalCleared * 10 + max(0, combo - 1) * 100;

    if (objectivesComplete) {
      status = GameSessionStatus.won;
    } else {
      // A tray is one strategic batch. It replenishes only after all three
      // pieces have been committed, never after each individual placement.
      if (tray.isEmpty && level.trayPolicy.refillAfterResolution) {
        _refillTray();
      }
      if (!hasAnyLegalTrayPlacement && !hasValidRescueState) {
        status = GameSessionStatus.failed;
        failureReason = GameFailureReason.boardLocked;
      }
    }
    inputLocked = status != GameSessionStatus.playing;
    notifyListeners();
  }

  void regenerateTrayFromSeed() {
    if (inputLocked) return;
    tray.clear();
    _trayGenerator.reset();
    _tileId = 0;
    _pieceId = 0;
    _refillTray();
    notifyListeners();
  }

  void forceTrayStack(
    List<TileColorType> layers, {
    TrayStackRole role = TrayStackRole.setup,
  }) {
    if (!kDebugMode || inputLocked || layers.isEmpty) return;
    final piece = _createPiece(
      TrayStackDefinition(layersBottomToTop: layers, role: role),
    );
    if (tray.isEmpty) {
      tray.add(piece);
    } else {
      tray[0] = piece;
    }
    notifyListeners();
  }

  Map<String, int> get objectiveCalculations => {
    for (final objective in level.objectives)
      objective.id: objectiveValue(objective),
  };

  void _refillTray() {
    if (tray.isNotEmpty) return;
    trayBatches++;
    while (tray.length < level.trayPolicy.traySize) {
      final priorityColors = level.objectives
          .where(
            (objective) =>
                objective.type == LevelObjectiveType.clearColor &&
                objective.color != null &&
                objectiveValue(objective) < objective.target,
          )
          .map((objective) => objective.color!)
          .toSet();
      final piece = _createPiece(
        _trayGenerator.next(board, priorityColors: priorityColors),
      );
      tray.add(piece);
      totalStacksGenerated++;
      if (piece.role == TrayStackRole.rescue) rescueStacksGenerated++;
    }
  }

  TrayPieceModel _createPiece(TrayStackDefinition definition) {
    final pieceNumber = _pieceId++;
    return TrayPieceModel(
      id: 'piece-${level.number}-$pieceNumber',
      role: definition.role,
      stack: StackModel([
        for (final color in definition.layersBottomToTop)
          TileModel(id: 'tile-${level.number}-${_tileId++}', color: color),
      ]),
    );
  }
}
