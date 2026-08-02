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

  double get maximumBoardOccupancyRatio =>
      usableCellCount == 0 ? 0 : maximumBoardOccupancy / usableCellCount;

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
    final finalSnapshot = board.copy();
    lastResolution = resolution;
    return PlacementOutcome(
      accepted: true,
      placedSnapshot: placedSnapshot,
      finalSnapshot: finalSnapshot,
      resolution: resolution,
    );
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
