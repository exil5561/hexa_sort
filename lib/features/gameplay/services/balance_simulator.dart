import 'dart:math' as math;

import '../domain/hex_coordinate.dart';
import '../domain/level_definition.dart';
import '../domain/merge_operation.dart';
import '../domain/stack_model.dart';
import 'game_session_controller.dart';
import 'merge_resolver.dart';

/// Deterministic, visibility-fair player models.
///
/// The legacy [strategic] and [deliberatePoor] names remain because the debug
/// inspector and Phase 5 acceptance tests use them. They correspond to the
/// Phase 6 Expert and Poor cohorts respectively.
enum BalancePlayStyle { normal, strategic, deliberatePoor, casual }

class BalanceRunResult {
  const BalanceRunResult({
    required this.won,
    required this.boardLocked,
    required this.hitSafetyLimit,
    required this.placements,
    required this.trayBatches,
    required this.maximumBoardOccupancy,
    required this.usableCells,
    required this.objectiveProgress,
    required this.clearedLayers,
    required this.chainReactions,
    required this.rescueStacksGenerated,
    required this.totalStacksGenerated,
    required this.immediateMergePlacements,
    required this.generationSeed,
    required this.averageBoardOccupancyRatio,
    required this.highPressureStateRate,
    required this.meaningfulChoiceStates,
    required this.onlyOneSafeMoveStates,
    required this.decisionStates,
    required this.averageMeaningfulPlacementChoices,
  });

  final bool won;
  final bool boardLocked;
  final bool hitSafetyLimit;
  final int placements;
  final int trayBatches;
  final int maximumBoardOccupancy;
  final int usableCells;
  final double objectiveProgress;
  final int clearedLayers;
  final int chainReactions;
  final int rescueStacksGenerated;
  final int totalStacksGenerated;
  final int immediateMergePlacements;
  final int generationSeed;
  final double averageBoardOccupancyRatio;
  final double highPressureStateRate;
  final int meaningfulChoiceStates;
  final int onlyOneSafeMoveStates;
  final int decisionStates;
  final double averageMeaningfulPlacementChoices;

  double get maximumOccupancyRatio =>
      usableCells == 0 ? 0 : maximumBoardOccupancy / usableCells;
  double get rescueFrequency => totalStacksGenerated == 0
      ? 0
      : rescueStacksGenerated / totalStacksGenerated;
  double get immediateMergeRate =>
      placements == 0 ? 0 : immediateMergePlacements / placements;
  double get meaningfulChoiceStateRate =>
      decisionStates == 0 ? 0 : meaningfulChoiceStates / decisionStates;
  double get onlyOneSafeMoveStateRate =>
      decisionStates == 0 ? 0 : onlyOneSafeMoveStates / decisionStates;
}

class PlayerModelReport {
  const PlayerModelReport({
    required this.style,
    required this.runs,
    required this.winRate,
    required this.deadBoardProbability,
    required this.averagePlacements,
    required this.averageTrayBatches,
    required this.averageBoardOccupancyRatio,
    required this.averageMaximumBoardOccupancyRatio,
    required this.averageHighPressureStateRate,
    required this.averageClears,
    required this.averageChainReactions,
    required this.chainReactionRunFrequency,
    required this.immediateMergePlacementRate,
    required this.rescueStackFrequency,
    required this.averageMeaningfulPlacementChoices,
    required this.meaningfulChoiceStateRate,
    required this.onlyOneSafeMoveStateRate,
    required this.safetyLimitProbability,
    required this.estimatedFrustrationRisk,
  });

  final BalancePlayStyle style;
  final int runs;
  final double winRate;
  final double deadBoardProbability;
  final double averagePlacements;
  final double averageTrayBatches;
  final double averageBoardOccupancyRatio;
  final double averageMaximumBoardOccupancyRatio;
  final double averageHighPressureStateRate;
  final double averageClears;
  final double averageChainReactions;
  final double chainReactionRunFrequency;
  final double immediateMergePlacementRate;
  final double rescueStackFrequency;
  final double averageMeaningfulPlacementChoices;
  final double meaningfulChoiceStateRate;
  final double onlyOneSafeMoveStateRate;
  final double safetyLimitProbability;
  final double estimatedFrustrationRisk;

  Map<String, dynamic> toJson() => {
    'model': switch (style) {
      BalancePlayStyle.strategic => 'expert',
      BalancePlayStyle.normal => 'normal',
      BalancePlayStyle.casual => 'casual',
      BalancePlayStyle.deliberatePoor => 'poor',
    },
    'runs': runs,
    'winRate': winRate,
    'deadBoardProbability': deadBoardProbability,
    'averagePlacements': averagePlacements,
    'averageTrayBatches': averageTrayBatches,
    'averageBoardOccupancyRatio': averageBoardOccupancyRatio,
    'averageMaximumBoardOccupancyRatio': averageMaximumBoardOccupancyRatio,
    'averageHighPressureStateRate': averageHighPressureStateRate,
    'averageClears': averageClears,
    'averageChainReactions': averageChainReactions,
    'chainReactionRunFrequency': chainReactionRunFrequency,
    'immediateMergePlacementRate': immediateMergePlacementRate,
    'rescueStackFrequency': rescueStackFrequency,
    'averageMeaningfulPlacementChoices': averageMeaningfulPlacementChoices,
    'meaningfulChoiceStateRate': meaningfulChoiceStateRate,
    'onlyOneSafeMoveStateRate': onlyOneSafeMoveStateRate,
    'safetyLimitProbability': safetyLimitProbability,
    'estimatedFrustrationRisk': estimatedFrustrationRisk,
  };
}

class LevelBalanceReport {
  const LevelBalanceReport({
    required this.levelNumber,
    required this.difficulty,
    required this.runs,
    required this.firstAttemptWinRate,
    required this.averagePlacements,
    required this.averageTrayBatches,
    required this.averageMaximumBoardOccupancy,
    required this.averageMaximumBoardOccupancyRatio,
    required this.deadBoardProbability,
    required this.objectiveCompletionProbability,
    required this.averageObjectiveProgress,
    required this.averageClears,
    required this.averageChainReactions,
    required this.rescueStackFrequency,
    required this.immediateMergePlacementRate,
    required this.safetyLimitProbability,
    required this.strategicWinRate,
    required this.poorPlayFailureRate,
    required this.colorSeedWinRateSpread,
  });

  final int levelNumber;
  final int difficulty;
  final int runs;
  final double firstAttemptWinRate;
  final double averagePlacements;
  final double averageTrayBatches;
  final double averageMaximumBoardOccupancy;
  final double averageMaximumBoardOccupancyRatio;
  final double deadBoardProbability;
  final double objectiveCompletionProbability;
  final double averageObjectiveProgress;
  final double averageClears;
  final double averageChainReactions;
  final double rescueStackFrequency;
  final double immediateMergePlacementRate;
  final double safetyLimitProbability;
  final double strategicWinRate;
  final double poorPlayFailureRate;
  final double colorSeedWinRateSpread;

  Map<String, dynamic> toJson() => {
    'level': levelNumber,
    'difficulty': difficulty,
    'runs': runs,
    'firstAttemptWinRate': firstAttemptWinRate,
    'averagePlacements': averagePlacements,
    'averageTrayBatches': averageTrayBatches,
    'averageMaximumBoardOccupancy': averageMaximumBoardOccupancy,
    'averageMaximumBoardOccupancyRatio': averageMaximumBoardOccupancyRatio,
    'deadBoardProbability': deadBoardProbability,
    'objectiveCompletionProbability': objectiveCompletionProbability,
    'averageObjectiveProgress': averageObjectiveProgress,
    'averageClears': averageClears,
    'averageChainReactions': averageChainReactions,
    'rescueStackFrequency': rescueStackFrequency,
    'immediateMergePlacementRate': immediateMergePlacementRate,
    'safetyLimitProbability': safetyLimitProbability,
    'strategicWinRate': strategicWinRate,
    'poorPlayFailureRate': poorPlayFailureRate,
    'colorSeedWinRateSpread': colorSeedWinRateSpread,
  };
}

class BalanceSimulator {
  const BalanceSimulator({
    this.safetyPlacementLimit = 180,
    this.highPressureThreshold = .70,
  });

  final int safetyPlacementLimit;
  final double highPressureThreshold;

  BalanceMove? chooseMove(
    GameSessionController session,
    BalancePlayStyle style, {
    int decisionSeed = 0,
    double playerSkill = .7,
  }) => _choose(session, math.Random(decisionSeed), style, playerSkill).move;

  BalanceRunResult run(
    LevelDefinition level, {
    required int runIndex,
    BalancePlayStyle style = BalancePlayStyle.normal,
  }) {
    final decisionRandom = math.Random(
      level.seed * 65537 + runIndex * 104729 + style.index * 7919,
    );
    final generationSeed = level.seed + runIndex * 104729;
    final session = GameSessionController(
      level,
      generationSeed: generationSeed,
    );
    var occupancyTotal = 0.0;
    var highPressureStates = 0;
    var meaningfulChoiceStates = 0;
    var onlyOneSafeMoveStates = 0;
    var meaningfulChoicesTotal = 0;
    var decisionStates = 0;
    while (session.status == GameSessionStatus.playing &&
        session.placements < safetyPlacementLimit) {
      final occupancy = session.usableCellCount == 0
          ? 0.0
          : session.board.stacks.length / session.usableCellCount;
      occupancyTotal += occupancy;
      if (occupancy > highPressureThreshold) highPressureStates++;
      decisionStates++;
      final choice = _choose(session, decisionRandom, style, .7);
      final analysis = choice.analysis;
      if (analysis != null) {
        meaningfulChoicesTotal += analysis.meaningfulChoiceCount;
        if (analysis.meaningfulChoiceCount >= 2) meaningfulChoiceStates++;
        if (analysis.safeMoveCount == 1) onlyOneSafeMoveStates++;
      }
      if (choice.move == null) break;
      final outcome = session.place(
        choice.move!.pieceId,
        choice.move!.coordinate,
      );
      if (!outcome.accepted) break;
      session.completeResolution(outcome);
    }
    final result = BalanceRunResult(
      won: session.status == GameSessionStatus.won,
      boardLocked:
          session.status == GameSessionStatus.failed &&
          session.failureReason == GameFailureReason.boardLocked,
      hitSafetyLimit:
          session.status == GameSessionStatus.playing &&
          session.placements >= safetyPlacementLimit,
      placements: session.placements,
      trayBatches: session.trayBatches,
      maximumBoardOccupancy: session.maximumBoardOccupancy,
      usableCells: session.usableCellCount,
      objectiveProgress: session.objectiveProgress,
      clearedLayers: session.clearedTiles,
      chainReactions: session.chainReactions,
      rescueStacksGenerated: session.rescueStacksGenerated,
      totalStacksGenerated: session.totalStacksGenerated,
      immediateMergePlacements: session.immediateMergePlacements,
      generationSeed: generationSeed,
      averageBoardOccupancyRatio: decisionStates == 0
          ? 0
          : occupancyTotal / decisionStates,
      highPressureStateRate: decisionStates == 0
          ? 0
          : highPressureStates / decisionStates,
      meaningfulChoiceStates: meaningfulChoiceStates,
      onlyOneSafeMoveStates: onlyOneSafeMoveStates,
      decisionStates: decisionStates,
      averageMeaningfulPlacementChoices: decisionStates == 0
          ? 0
          : meaningfulChoicesTotal / decisionStates,
    );
    session.dispose();
    return result;
  }

  PlayerModelReport playerModelReport(
    LevelDefinition level, {
    required BalancePlayStyle style,
    int runs = 40,
    int runOffset = 0,
  }) {
    final results = [
      for (var run = 0; run < runs; run++)
        this.run(level, runIndex: runOffset + run, style: style),
    ];
    final dead = _rate(results, (run) => run.boardLocked);
    final highPressure = _average(results, (run) => run.highPressureStateRate);
    final oneSafe = _average(results, (run) => run.onlyOneSafeMoveStateRate);
    final rescue = _average(results, (run) => run.rescueFrequency);
    final frustration =
        (dead * .45 + highPressure * .20 + oneSafe * .25 + rescue * .10).clamp(
          0.0,
          1.0,
        );
    return PlayerModelReport(
      style: style,
      runs: runs,
      winRate: _rate(results, (run) => run.won),
      deadBoardProbability: dead,
      averagePlacements: _average(results, (run) => run.placements.toDouble()),
      averageTrayBatches: _average(
        results,
        (run) => run.trayBatches.toDouble(),
      ),
      averageBoardOccupancyRatio: _average(
        results,
        (run) => run.averageBoardOccupancyRatio,
      ),
      averageMaximumBoardOccupancyRatio: _average(
        results,
        (run) => run.maximumOccupancyRatio,
      ),
      averageHighPressureStateRate: highPressure,
      averageClears: _average(results, (run) => run.clearedLayers.toDouble()),
      averageChainReactions: _average(
        results,
        (run) => run.chainReactions.toDouble(),
      ),
      chainReactionRunFrequency: _rate(
        results,
        (run) => run.chainReactions > 0,
      ),
      immediateMergePlacementRate: _average(
        results,
        (run) => run.immediateMergeRate,
      ),
      rescueStackFrequency: rescue,
      averageMeaningfulPlacementChoices: _average(
        results,
        (run) => run.averageMeaningfulPlacementChoices,
      ),
      meaningfulChoiceStateRate: _average(
        results,
        (run) => run.meaningfulChoiceStateRate,
      ),
      onlyOneSafeMoveStateRate: oneSafe,
      safetyLimitProbability: _rate(results, (run) => run.hitSafetyLimit),
      estimatedFrustrationRisk: frustration,
    );
  }

  LevelBalanceReport report(
    LevelDefinition level, {
    int normalRuns = 40,
    int strategicRuns = 8,
    int poorRuns = 8,
  }) {
    final normal = [
      for (var run = 0; run < normalRuns; run++) this.run(level, runIndex: run),
    ];
    final strategic = [
      for (var run = 0; run < strategicRuns; run++)
        this.run(
          level,
          runIndex: 10000 + run,
          style: BalancePlayStyle.strategic,
        ),
    ];
    final poor = [
      for (var run = 0; run < poorRuns; run++)
        this.run(
          level,
          runIndex: 20000 + run,
          style: BalancePlayStyle.deliberatePoor,
        ),
    ];
    final seedBuckets = <int, List<BalanceRunResult>>{};
    for (var index = 0; index < strategic.length; index++) {
      seedBuckets
          .putIfAbsent(index % level.availableColors.length, () => [])
          .add(strategic[index]);
    }
    final bucketRates = seedBuckets.values
        .map((runs) => _rate(runs, (run) => run.won))
        .toList();
    return LevelBalanceReport(
      levelNumber: level.number,
      difficulty: level.difficulty,
      runs: normalRuns,
      firstAttemptWinRate: _rate(normal, (run) => run.won),
      averagePlacements: _average(normal, (run) => run.placements.toDouble()),
      averageTrayBatches: _average(normal, (run) => run.trayBatches.toDouble()),
      averageMaximumBoardOccupancy: _average(
        normal,
        (run) => run.maximumBoardOccupancy.toDouble(),
      ),
      averageMaximumBoardOccupancyRatio: _average(
        normal,
        (run) => run.maximumOccupancyRatio,
      ),
      deadBoardProbability: _rate(normal, (run) => run.boardLocked),
      objectiveCompletionProbability: _rate(normal, (run) => run.won),
      averageObjectiveProgress: _average(
        normal,
        (run) => run.objectiveProgress,
      ),
      averageClears: _average(normal, (run) => run.clearedLayers.toDouble()),
      averageChainReactions: _average(
        normal,
        (run) => run.chainReactions.toDouble(),
      ),
      rescueStackFrequency: _average(normal, (run) => run.rescueFrequency),
      immediateMergePlacementRate: _average(
        normal,
        (run) => run.immediateMergeRate,
      ),
      safetyLimitProbability: _rate(normal, (run) => run.hitSafetyLimit),
      strategicWinRate: _rate(strategic, (run) => run.won),
      poorPlayFailureRate: _rate(poor, (run) => run.boardLocked),
      colorSeedWinRateSpread: bucketRates.isEmpty
          ? 0
          : bucketRates.reduce(math.max) - bucketRates.reduce(math.min),
    );
  }

  _MoveChoice _choose(
    GameSessionController session,
    math.Random random,
    BalancePlayStyle style,
    double playerSkill,
  ) {
    final choices = <BalanceMove>[];
    final coordinates = session.board.activeCells.toList()..sort();
    for (var pieceIndex = 0; pieceIndex < session.tray.length; pieceIndex++) {
      final piece = session.tray[pieceIndex];
      for (final coordinate in coordinates) {
        if (!session.canPlacePiece(piece, coordinate)) continue;
        choices.add(_score(session, piece, pieceIndex, coordinate));
      }
    }
    if (choices.isEmpty) return const _MoveChoice();
    choices.sort((a, b) {
      final byScore = b.strategicScore.compareTo(a.strategicScore);
      if (byScore != 0) return byScore;
      final byPiece = a.pieceIndex.compareTo(b.pieceIndex);
      return byPiece != 0 ? byPiece : a.coordinate.compareTo(b.coordinate);
    });
    final safeCount = choices.where((choice) => choice.isSafe).length;
    final signatures = choices
        .map((choice) => choice.strategicSignature)
        .toSet();
    final analysis = BalanceDecisionAnalysis(
      validPlacementCount: choices.length,
      meaningfulChoiceCount: signatures.length,
      safeMoveCount: safeCount,
      dangerousMoveCount: choices.where((choice) => choice.isDangerous).length,
      setupMoveCount: choices.where((choice) => choice.isSetupMove).length,
      chainOpportunityCount: choices
          .where((choice) => choice.chainDepth > 1)
          .length,
    );
    final move = switch (style) {
      BalancePlayStyle.strategic => choices.first,
      BalancePlayStyle.deliberatePoor => _poorChoice(choices, random),
      BalancePlayStyle.casual => _casualChoice(choices, random),
      BalancePlayStyle.normal => _normalChoice(choices, random, playerSkill),
    };
    return _MoveChoice(move: move, analysis: analysis);
  }

  BalanceMove _normalChoice(
    List<BalanceMove> choices,
    math.Random random,
    double playerSkill,
  ) {
    final roll = random.nextDouble();
    if (roll < .24) return choices.first;
    if (roll < .65) {
      final visibleMergeChoices = choices
          .where((choice) => choice.transferLayers > 0)
          .take(8)
          .toList();
      final pool = visibleMergeChoices.isNotEmpty
          ? visibleMergeChoices
          : choices.take(math.min(8, choices.length)).toList();
      return pool[random.nextInt(pool.length)];
    }
    final poolSize = math.min(choices.length, 18);
    return choices[random.nextInt(poolSize)];
  }

  BalanceMove _casualChoice(List<BalanceMove> choices, math.Random random) {
    final obvious = [...choices]
      ..sort((a, b) {
        final visibleA = a.transferLayers * 100 + a.matchingNeighbors * 30;
        final visibleB = b.transferLayers * 100 + b.matchingNeighbors * 30;
        final comparison = visibleB.compareTo(visibleA);
        return comparison != 0
            ? comparison
            : _distanceFromOrigin(
                a.coordinate,
              ).compareTo(_distanceFromOrigin(b.coordinate));
      });
    if (random.nextDouble() < .58) {
      return obvious[random.nextInt(math.min(5, obvious.length))];
    }
    final nearest = [...choices]
      ..sort(
        (a, b) => _distanceFromOrigin(
          a.coordinate,
        ).compareTo(_distanceFromOrigin(b.coordinate)),
      );
    return nearest[random.nextInt(math.min(8, nearest.length))];
  }

  BalanceMove _poorChoice(List<BalanceMove> choices, math.Random random) {
    final poor = [...choices]
      ..sort((a, b) => b.poorScore.compareTo(a.poorScore));
    if (random.nextDouble() < .86) {
      return poor[random.nextInt(math.min(4, poor.length))];
    }
    return choices[random.nextInt(choices.length)];
  }

  int _distanceFromOrigin(HexCoordinate coordinate) =>
      (coordinate.q.abs() +
          coordinate.r.abs() +
          (-coordinate.q - coordinate.r).abs()) ~/
      2;

  BalanceMove _score(
    GameSessionController session,
    TrayPieceModel piece,
    int pieceIndex,
    HexCoordinate coordinate,
  ) {
    final beforeCount = session.board.stacks.length;
    final board = session.board.copy();
    board.place(coordinate, piece.stack.copy());
    final resolution = MergeResolver(
      clearThreshold: session.level.clearThreshold,
    ).resolve(board, newlyPlaced: coordinate);
    final transferLayers = resolution.operations
        .whereType<TransferOperation>()
        .fold<int>(0, (sum, operation) => sum + operation.tileIds.length);
    final freedCells = beforeCount + 1 - board.stacks.length;
    final matchingBefore = coordinate.neighbors.where((neighbor) {
      return session.board.stackAt(neighbor)?.topColor == piece.stack.topColor;
    }).length;
    final openNeighbors = coordinate.neighbors
        .where(session.board.isValidPlacement)
        .length;
    final objectiveColorClears = session.level.objectives
        .where((objective) => objective.type == LevelObjectiveType.clearColor)
        .fold<int>(
          0,
          (sum, objective) =>
              sum + (resolution.clearedByColor[objective.color] ?? 0),
        );
    final remainingCells = session.usableCellCount - board.stacks.length;
    final projectedOccupancy = session.usableCellCount == 0
        ? 1.0
        : board.stacks.length / session.usableCellCount;
    final strategicScore =
        resolution.totalCleared * 1200 +
        objectiveColorClears * 900 +
        resolution.chainDepth * 520 +
        freedCells * 180 +
        transferLayers * 12 +
        matchingBefore * 35 +
        openNeighbors * 5 -
        board.stacks.length * 18 +
        (piece.role == TrayStackRole.rescue &&
                session.maximumBoardOccupancyRatio > .7
            ? 90
            : 0);
    final poorScore =
        board.stacks.length * 130 +
        openNeighbors * 12 -
        matchingBefore * 90 -
        transferLayers * 100 -
        resolution.totalCleared * 2400 -
        freedCells * 360;
    final isSafe =
        resolution.totalCleared > 0 || freedCells > 0 || remainingCells >= 3;
    final isDangerous =
        resolution.totalCleared == 0 &&
        transferLayers == 0 &&
        projectedOccupancy >= highPressureThreshold;
    return BalanceMove(
      pieceId: piece.id,
      pieceIndex: pieceIndex,
      coordinate: coordinate,
      strategicScore: strategicScore,
      poorScore: poorScore,
      transferLayers: transferLayers,
      matchingNeighbors: matchingBefore,
      clearedLayers: resolution.totalCleared,
      chainDepth: resolution.chainDepth,
      projectedOccupancy: projectedOccupancy,
      isSafe: isSafe,
      isDangerous: isDangerous,
      isSetupMove: transferLayers == 0 && resolution.totalCleared == 0,
    );
  }

  static double _rate(
    List<BalanceRunResult> runs,
    bool Function(BalanceRunResult) test,
  ) => runs.isEmpty ? 0 : runs.where(test).length / runs.length;

  static double _average(
    List<BalanceRunResult> runs,
    double Function(BalanceRunResult) value,
  ) => runs.isEmpty
      ? 0
      : runs.fold<double>(0, (sum, run) => sum + value(run)) / runs.length;
}

class BalanceDecisionAnalysis {
  const BalanceDecisionAnalysis({
    required this.validPlacementCount,
    required this.meaningfulChoiceCount,
    required this.safeMoveCount,
    required this.dangerousMoveCount,
    required this.setupMoveCount,
    required this.chainOpportunityCount,
  });

  final int validPlacementCount;
  final int meaningfulChoiceCount;
  final int safeMoveCount;
  final int dangerousMoveCount;
  final int setupMoveCount;
  final int chainOpportunityCount;
}

class _MoveChoice {
  const _MoveChoice({this.move, this.analysis});

  final BalanceMove? move;
  final BalanceDecisionAnalysis? analysis;
}

class BalanceMove {
  const BalanceMove({
    required this.pieceId,
    required this.pieceIndex,
    required this.coordinate,
    required this.strategicScore,
    required this.poorScore,
    this.transferLayers = 0,
    this.matchingNeighbors = 0,
    this.clearedLayers = 0,
    this.chainDepth = 0,
    this.projectedOccupancy = 0,
    this.isSafe = true,
    this.isDangerous = false,
    this.isSetupMove = false,
  });

  final String pieceId;
  final int pieceIndex;
  final HexCoordinate coordinate;
  final int strategicScore;
  final int poorScore;
  final int transferLayers;
  final int matchingNeighbors;
  final int clearedLayers;
  final int chainDepth;
  final double projectedOccupancy;
  final bool isSafe;
  final bool isDangerous;
  final bool isSetupMove;

  String get strategicSignature =>
      '${transferLayers > 0}:${clearedLayers > 0}:${chainDepth > 1}:'
      '$isDangerous:$pieceIndex:${(projectedOccupancy * 10).floor()}';
}
