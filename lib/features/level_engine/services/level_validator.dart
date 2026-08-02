import '../../gameplay/domain/hex_coordinate.dart';
import '../../gameplay/domain/level_definition.dart';
import '../../gameplay/domain/merge_operation.dart';
import '../../gameplay/domain/board_state.dart';
import '../../gameplay/services/game_session_controller.dart';
import '../../gameplay/services/merge_resolver.dart';
import '../domain/level_validation.dart';

class LevelValidator {
  const LevelValidator();

  LevelValidationResult validate(LevelDefinition level) {
    final first = simulate(level);
    final second = simulate(level);
    final usableCells = level.activeCells.difference(level.blockedCells);
    final availableLayerCount = level.traySequence.fold<int>(
      0,
      (sum, definition) => sum + definition.layersBottomToTop.length,
    );
    final maximumLayerObjective = level.objectives
        .where((objective) => objective.type == LevelObjectiveType.clearLayers)
        .fold<int>(
          0,
          (value, objective) =>
              value > objective.target ? value : objective.target,
        );
    final legalStart =
        level.activeCells.isNotEmpty &&
        level.blockedCells.difference(level.activeCells).isEmpty &&
        level.initialStacks.keys.every(usableCells.contains) &&
        level.initialStacks.values.every((stack) => !stack.isEmpty);
    final initialSession = GameSessionController(level);
    final checks = <LevelValidationCheck>[
      _check(
        'legal_start',
        legalStart,
        'Board coordinates and stacks are legal.',
      ),
      _check(
        'board_capacity',
        usableCells.length >= level.trayPolicy.traySize + 3,
        '${usableCells.length} usable cells for a ${level.trayPolicy.traySize}-piece tray.',
      ),
      _check(
        'objective_not_complete',
        !initialSession.objectivesComplete,
        'All objective targets begin above zero progress.',
      ),
      _check(
        'objective_achievable',
        level.trayPolicy.refillAfterResolution ||
            availableLayerCount >= maximumLayerObjective,
        level.trayPolicy.refillAfterResolution
            ? 'The deterministic replenishing generator covers every available and objective color.'
            : '$availableLayerCount authored layers are available for a $maximumLayerObjective-layer target.',
      ),
      _check(
        'tray_placeable',
        initialSession.hasAnyLegalTrayPlacement,
        'At least one initial tray-piece/cell pair is legal.',
      ),
      _check(
        'expected_placements',
        first.won &&
            first.placements >= level.minimumExpectedPlacements &&
            first.placements <= level.maximumExpectedPlacements,
        'Simulation used ${first.placements}; expected ${level.minimumExpectedPlacements}-${level.maximumExpectedPlacements}.',
      ),
      _check(
        'expected_clears',
        first.clearedLayers >= maximumLayerObjective && first.blooms > 0,
        'Simulation produced ${first.clearedLayers} cleared layers and ${first.blooms} blooms.',
      ),
      _check(
        'expected_chains',
        _chainTarget(level) == 0 || first.chainReactions >= _chainTarget(level),
        'Simulation produced ${first.chainReactions} chains; target ${_chainTarget(level)}.',
      ),
      _check(
        'no_immediate_dead_state',
        initialSession.hasAnyLegalTrayPlacement && !first.failed,
        'The start is playable and the bounded route does not dead-end.',
      ),
      _check(
        'deterministic_replay',
        first.replaySignature == second.replaySignature,
        'Two runs from seed ${level.seed} produced the same replay.',
      ),
    ];
    initialSession.dispose();
    return LevelValidationResult(
      levelNumber: level.number,
      valid: checks.every((check) => check.passed),
      checks: List.unmodifiable(checks),
      simulation: first,
    );
  }

  LevelSimulationResult simulate(LevelDefinition level) {
    final session = GameSessionController(level);
    final resolver = MergeResolver(clearThreshold: level.clearThreshold);
    final replay = <String>[];
    final limit = level.maximumExpectedPlacements + 8;
    while (session.status == GameSessionStatus.playing &&
        session.placements < limit) {
      final choice = _bestChoice(session, resolver);
      if (choice == null) break;
      final outcome = session.place(choice.pieceId, choice.coordinate);
      if (!outcome.accepted) break;
      replay.add(
        '${choice.pieceSignature}@${choice.coordinate.q},${choice.coordinate.r}:'
        '${_operationSignature(outcome.resolution!)}',
      );
      session.completeResolution(outcome);
    }
    final result = LevelSimulationResult(
      won: session.status == GameSessionStatus.won,
      failed: session.status == GameSessionStatus.failed,
      placements: session.placements,
      clearedLayers: session.clearedTiles,
      blooms: session.blooms,
      chainReactions: session.chainReactions,
      replaySignature: replay.join('|'),
    );
    session.dispose();
    return result;
  }

  _SimulationChoice? _bestChoice(
    GameSessionController session,
    MergeResolver resolver,
  ) {
    _SimulationChoice? best;
    final coordinates = session.board.activeCells.toList()..sort();
    for (var pieceIndex = 0; pieceIndex < session.tray.length; pieceIndex++) {
      final piece = session.tray[pieceIndex];
      for (final coordinate in coordinates) {
        if (!session.canPlacePiece(piece, coordinate)) continue;
        final board = session.board.copy();
        board.place(coordinate, piece.stack.copy());
        final resolution = resolver.resolve(board, newlyPlaced: coordinate);
        final transferLayers = resolution.operations
            .whereType<TransferOperation>()
            .fold<int>(0, (sum, operation) => sum + operation.tileIds.length);
        final nearbyMatches = _matchingNeighborLayers(board, coordinate);
        final score =
            resolution.totalCleared * 100000 +
            resolution.chainDepth * 10000 +
            transferLayers * 100 +
            nearbyMatches * 10 -
            board.stacks.length;
        final candidate = _SimulationChoice(
          pieceId: piece.id,
          pieceSignature: piece.stack.colorsBottomToTop
              .map((color) => color.key)
              .join('.'),
          coordinate: coordinate,
          score: score,
          pieceIndex: pieceIndex,
        );
        if (best == null || candidate.compareTo(best) < 0) best = candidate;
      }
    }
    return best;
  }

  int _matchingNeighborLayers(BoardState board, HexCoordinate coordinate) {
    final color = board.stackAt(coordinate)?.topColor;
    if (color == null) return 0;
    return coordinate.neighbors
        .where((neighbor) => board.stackAt(neighbor)?.topColor == color)
        .fold<int>(
          board.stackAt(coordinate)!.topRunCount,
          (sum, neighbor) => sum + board.stackAt(neighbor)!.topRunCount,
        );
  }

  String _operationSignature(MergeResolution resolution) => resolution
      .operations
      .map(
        (operation) => switch (operation) {
          TransferOperation value =>
            'T${value.source}>${value.destination}:${value.tileIds.length}',
          ClearOperation value =>
            'C${value.coordinate}:${value.tileIds.length}',
        },
      )
      .join(',');

  int _chainTarget(LevelDefinition level) => level.objectives
      .where((objective) => objective.type == LevelObjectiveType.completeChains)
      .fold<int>(0, (sum, objective) => sum + objective.target);

  LevelValidationCheck _check(String id, bool passed, String detail) =>
      LevelValidationCheck(id: id, passed: passed, detail: detail);
}

class _SimulationChoice implements Comparable<_SimulationChoice> {
  const _SimulationChoice({
    required this.pieceId,
    required this.pieceSignature,
    required this.coordinate,
    required this.score,
    required this.pieceIndex,
  });

  final String pieceId;
  final String pieceSignature;
  final HexCoordinate coordinate;
  final int score;
  final int pieceIndex;

  @override
  int compareTo(_SimulationChoice other) {
    final byScore = other.score.compareTo(score);
    if (byScore != 0) return byScore;
    final byPiece = pieceIndex.compareTo(other.pieceIndex);
    if (byPiece != 0) return byPiece;
    return coordinate.compareTo(other.coordinate);
  }
}
