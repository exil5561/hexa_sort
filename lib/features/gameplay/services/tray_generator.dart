import 'dart:math';

import '../domain/board_state.dart';
import '../domain/hex_coordinate.dart';
import '../domain/level_definition.dart';
import '../domain/stack_model.dart';
import '../domain/tile_model.dart';
import 'merge_resolver.dart';

class TrayGenerator {
  TrayGenerator(this.level, {int? generationSeed})
    : generationSeed = generationSeed ?? level.seed;

  final LevelDefinition level;
  final int generationSeed;

  /// Lets a shuffle skip the authored opening instead of repeating it.
  void skipAuthored() => _sequenceIndex = level.traySequence.length;
  int _sequenceIndex = 0;
  int _generatedIndex = 0;
  int _planningTileId = 0;
  BoardState? _batchPlanningBoard;

  int get sequenceIndex => _sequenceIndex;

  TrayStackDefinition next(
    BoardState board, {
    Set<TileColorType> priorityColors = const {},
  }) {
    final authoredLimit = min(
      level.traySequence.length,
      level.trayPolicy.authoredStackLimit ?? level.traySequence.length,
    );
    if (_sequenceIndex < authoredLimit) {
      return level.traySequence[_sequenceIndex++];
    }
    final roles = level.trayPolicy.roleCycle;
    final requestedRole = roles[_generatedIndex % roles.length];
    final batchSlot = _generatedIndex % level.trayPolicy.traySize;
    _generatedIndex++;
    return _generate(
      requestedRole,
      board,
      batchSlot: batchSlot,
      priorityColors: priorityColors,
    );
  }

  void reset() {
    _sequenceIndex = 0;
    _generatedIndex = 0;
    _planningTileId = 0;
    _batchPlanningBoard = null;
  }

  TrayStackDefinition _generate(
    TrayStackRole requestedRole,
    BoardState board, {
    required int batchSlot,
    required Set<TileColorType> priorityColors,
  }) {
    final colors = level.availableColors;
    final topCounts = <TileColorType, int>{
      for (final color in colors) color: 0,
    };
    for (final stack in board.stacks.values) {
      final color = stack.topColor;
      if (color != null && topCounts.containsKey(color)) {
        topCounts[color] = topCounts[color]! + stack.topRunCount;
      }
    }
    final orderedMostExposed = [...colors]
      ..sort((a, b) {
        final byCount = topCounts[b]!.compareTo(topCounts[a]!);
        return byCount != 0 ? byCount : a.index.compareTo(b.index);
      });
    final requestedCoverage = colors.where(priorityColors.contains).toList();
    final coveragePool = requestedCoverage.isEmpty ? colors : requestedCoverage;
    final coverage = coveragePool[_generatedIndex % coveragePool.length];
    final mostExposed = orderedMostExposed.first;
    final leastExposed = orderedMostExposed.last;
    final alternateSpan = colors.length <= 1 ? 1 : colors.length - 1;
    final alternate =
        colors[(colors.indexOf(mostExposed) +
                1 +
                (_generatedIndex + level.number) % alternateSpan) %
            colors.length];
    final heightRange =
        level.trayPolicy.maximumLayers - level.trayPolicy.minimumLayers + 1;
    final height =
        level.trayPolicy.minimumLayers +
        (_generatedIndex + level.number) % heightRange;

    final usableCells = board.activeCells.difference(board.blockedCells).length;
    final occupancy = usableCells == 0
        ? 0.0
        : board.stacks.length / usableCells;
    if (batchSlot == 0) _batchPlanningBoard = board.copy();
    final rescueSlot =
        batchSlot == 0 ||
        occupancy >= .84 ||
        (level.generated &&
            level.difficulty >= 4 &&
            occupancy >= level.trayPolicy.extraRescueSlotThreshold &&
            batchSlot == 1);
    final rescuePlan =
        level.trayPolicy.allowRescue &&
            occupancy >= level.trayPolicy.rescueOccupancyThreshold &&
            rescueSlot
        ? _rescuePlan(_batchPlanningBoard ?? board)
        : null;
    final role = rescuePlan != null
        ? TrayStackRole.rescue
        : requestedRole == TrayStackRole.rescue
        ? TrayStackRole.risky
        : requestedRole;
    final setupTop = _leastExposedRotated(colors, topCounts);
    final riskyTop = topCounts[leastExposed] == 0 ? leastExposed : setupTop;
    final layers =
        (rescuePlan == null
            ? null
            : List.filled(rescuePlan.layers, rescuePlan.color)) ??
        switch (role) {
          TrayStackRole.singleColor => List.filled(height, mostExposed),
          TrayStackRole.complementary => _stackWithTopRun(
            height,
            bottomColors: [coverage, alternate],
            topColor: mostExposed,
            topRun: min(4, height - 1),
          ),
          TrayStackRole.setup => _stackWithTopRun(
            height,
            bottomColors: [coverage, mostExposed],
            topColor: setupTop,
            topRun: min(3, height - 1),
          ),
          TrayStackRole.risky => _stackWithTopRun(
            height,
            bottomColors: [coverage, alternate, mostExposed],
            topColor: riskyTop,
            topRun: min(2, height - 1),
          ),
          TrayStackRole.rescue => throw StateError('Rescue requires a plan.'),
        };
    if (rescuePlan != null) {
      _applyRescuePlan(_batchPlanningBoard!, rescuePlan, layers);
    }
    return TrayStackDefinition(layersBottomToTop: layers, role: role);
  }

  TileColorType _leastExposedRotated(
    List<TileColorType> colors,
    Map<TileColorType, int> counts,
  ) {
    final minimum = counts.values.reduce(min);
    final candidates = colors
        .where((color) => counts[color] == minimum)
        .toList();
    return candidates[_generatedIndex % candidates.length];
  }

  _RescueCandidate? _rescuePlan(BoardState board) {
    _RescueCandidate? best;
    final openCells = board.activeCells.where(board.isValidPlacement).toList()
      ..sort();
    for (final coordinate in openCells) {
      for (final color in level.availableColors) {
        final matchingLayers = coordinate.neighbors.fold<int>(0, (
          sum,
          neighbor,
        ) {
          final stack = board.stackAt(neighbor);
          return sum + (stack?.topColor == color ? stack!.topRunCount : 0);
        });
        if (matchingLayers <= 0) continue;
        final needed =
            level.clearThreshold - (matchingLayers % level.clearThreshold);
        if (needed <= 0 || needed > level.trayPolicy.maximumLayers) continue;
        final candidate = _RescueCandidate(
          color: color,
          layers: needed,
          matchingLayers: matchingLayers,
          coordinate: coordinate,
        );
        if (best == null || candidate.score > best.score) best = candidate;
      }
    }
    return best;
  }

  void _applyRescuePlan(
    BoardState board,
    _RescueCandidate plan,
    List<TileColorType> layers,
  ) {
    if (!board.isValidPlacement(plan.coordinate)) return;
    board.place(
      plan.coordinate,
      StackModel([
        for (final color in layers)
          TileModel(id: 'planned-rescue-${_planningTileId++}', color: color),
      ]),
    );
    MergeResolver(
      clearThreshold: level.clearThreshold,
    ).resolve(board, newlyPlaced: plan.coordinate);
  }

  List<TileColorType> _stackWithTopRun(
    int height, {
    required List<TileColorType> bottomColors,
    required TileColorType topColor,
    required int topRun,
  }) {
    final result = <TileColorType>[];
    final bottomLength = height - topRun;
    for (var index = 0; index < bottomLength; index++) {
      var color = bottomColors[index % bottomColors.length];
      if (index == bottomLength - 1 && color == topColor) {
        color = level.availableColors.firstWhere(
          (candidate) => candidate != topColor,
          orElse: () => color,
        );
      }
      result.add(color);
    }
    result.addAll(List.filled(topRun, topColor));
    return result;
  }
}

class _RescueCandidate {
  const _RescueCandidate({
    required this.color,
    required this.layers,
    required this.matchingLayers,
    required this.coordinate,
  });

  final TileColorType color;
  final int layers;
  final int matchingLayers;
  final HexCoordinate coordinate;

  int get score =>
      matchingLayers * 100 -
      layers * 4 -
      coordinate.distanceTo(const HexCoordinate(0, 0));
}
