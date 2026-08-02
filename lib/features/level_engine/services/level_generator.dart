import 'dart:math';

import '../../gameplay/domain/hex_coordinate.dart';
import '../../gameplay/domain/level_definition.dart';
import '../../gameplay/domain/stack_model.dart';
import '../../gameplay/domain/tile_model.dart';
import '../domain/level_recipe.dart';

class LevelGenerator {
  const LevelGenerator();

  LevelDefinition generate(LevelRecipe recipe) {
    final random = Random(recipe.seed);
    final colors = TileColorType.values.take(recipe.colorCount).toList();
    final tray = <TrayStackDefinition>[];
    // Only the opening two batches are authored. The replenishing generator
    // owns the rest of the level so retries remain varied but fair.
    for (var triad = 0; triad < min(2, recipe.triadCount); triad++) {
      final first = colors[triad % colors.length];
      final second = colors[(triad + 1) % colors.length];
      final third = colors[(triad + 2) % colors.length];
      tray.addAll([
        _mixed(second, 4, first, 2, TrayStackRole.setup),
        _mixed(third, 4, second, 2, TrayStackRole.risky),
        _mixed(first, 4, third, 2, TrayStackRole.setup),
      ]);
    }
    final schedule = recipe.schedule;
    return LevelDefinition(
      number: recipe.levelNumber,
      name: 'Generated Bloom ${recipe.levelNumber}',
      seed: recipe.seed,
      activeCells: _board(recipe.boardShape),
      blockedCells: _blockedCells(recipe, random),
      initialStacks: const {},
      traySequence: List.unmodifiable(tray),
      trayPolicy: TrayGenerationPolicy(
        minimumLayers: 6,
        maximumLayers: 9,
        maximumColors: recipe.colorCount,
        roleCycle: [
          TrayStackRole.complementary,
          TrayStackRole.setup,
          TrayStackRole.risky,
          TrayStackRole.setup,
          TrayStackRole.risky,
          TrayStackRole.complementary,
        ],
      ),
      availableColors: List.unmodifiable(colors),
      clearThreshold: 10,
      objectives: [
        LevelObjective(
          id: 'generated-clear-layers',
          type: LevelObjectiveType.clearLayers,
          target: recipe.triadCount * 16,
        ),
        LevelObjective(
          id: 'generated-chain-blooms',
          type: LevelObjectiveType.completeChains,
          target: max(1, recipe.triadCount ~/ 4),
        ),
      ],
      tutorialMessages: const [],
      minimumExpectedPlacements: recipe.minimumExpectedPlacements,
      maximumExpectedPlacements: recipe.maximumExpectedPlacements,
      theme: recipe.worldId,
      boardShape: recipe.boardShape,
      difficulty: schedule.difficulty.index + 1,
      generated: true,
      debugMetadata: {
        'purpose': schedule.purpose.name,
        'worldId': recipe.worldId,
        'worldName': recipe.worldName,
        'recipeVersion': 7,
        'difficulty': schedule.difficulty.name,
        'mechanics': schedule.mechanicIds.toList()..sort(),
        'objectives': schedule.objectiveIds.toList()..sort(),
        'obstacles': schedule.obstacleIds.toList()..sort(),
        'expectedPlacements':
            '${recipe.minimumExpectedPlacements}-${recipe.maximumExpectedPlacements}',
        'schedulerReasoning': schedule.rationale,
        'seed': recipe.seed,
        'isBoss': schedule.isBoss,
        'isRewardLevel': schedule.isRewardLevel,
        'surpriseId': schedule.surpriseId,
        'introducedContentId': schedule.introducedContentId,
        'facets': schedule.facets.map((facet) => facet.name).toList(),
      },
    );
  }

  TrayStackDefinition _mixed(
    TileColorType bottom,
    int bottomCount,
    TileColorType top,
    int topCount,
    TrayStackRole role,
  ) => TrayStackDefinition(
    role: role,
    layersBottomToTop: [
      ...List.filled(bottomCount, bottom),
      ...List.filled(topCount, top),
    ],
  );

  Set<HexCoordinate> _radiusTwoBoard() => {
    for (var q = -2; q <= 2; q++)
      for (var r = -2; r <= 2; r++)
        if ((-q - r).abs() <= 2) HexCoordinate(q, r),
  };

  Set<HexCoordinate> _board(String shape) {
    final radius = _radiusTwoBoard();
    return switch (shape) {
      'petalArc' => {
        ...radius,
        const HexCoordinate(-3, 1),
        const HexCoordinate(3, -1),
      },
      'gardenDiamond' => {
        for (var q = -2; q <= 2; q++)
          for (var r = -2; r <= 2; r++)
            if (q.abs() + r.abs() <= 3) HexCoordinate(q, r),
      },
      'twinBeds' => {
        ...radius,
        const HexCoordinate(-3, 0),
        const HexCoordinate(3, 0),
      },
      'bossCrown' => {
        ...radius,
        const HexCoordinate(-3, 1),
        const HexCoordinate(-3, 2),
        const HexCoordinate(3, -1),
        const HexCoordinate(3, -2),
      },
      _ => radius,
    };
  }

  Set<HexCoordinate> _blockedCells(LevelRecipe recipe, Random random) {
    final progressionPressure = switch (recipe.levelNumber) {
      <= 5 => 0,
      <= 9 => 1,
      <= 15 => 3,
      <= 20 => 3,
      <= 25 => 4,
      _ => 4,
    };
    final difficultyPressure = switch (recipe.schedule.difficulty.name) {
      'easy' => recipe.levelNumber <= 10 ? 4 : 2,
      'medium' => recipe.levelNumber <= 10 ? 4 : 3,
      'hard' => recipe.levelNumber == 20 ? 1 : 2,
      _ => 0,
    };
    final obstaclePressure =
        recipe.schedule.obstacleIds.isEmpty || recipe.levelNumber > 25 ? 0 : 1;
    final bossPressure = recipe.schedule.isBoss ? 1 : 0;
    final candidates =
        _board(
            recipe.boardShape,
          ).where((cell) => cell.q.abs() == 2 || cell.r.abs() == 2).toList()
          ..shuffle(random);
    final count =
        (progressionPressure +
                difficultyPressure +
                obstaclePressure +
                bossPressure)
            .clamp(0, candidates.length);
    return candidates.take(count).toSet();
  }
}
