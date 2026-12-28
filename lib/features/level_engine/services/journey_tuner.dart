import 'dart:math';

import '../../gameplay/domain/hex_coordinate.dart';
import '../../gameplay/domain/level_definition.dart';
import '../../gameplay/domain/stack_model.dart';
import '../../gameplay/domain/tile_model.dart';
import '../data/journey_pressure.dart';
import '../domain/board_shapes.dart';

/// Turns a scheduled level into a step of the journey.
///
/// Levels follow a five-step rhythm: breather, build-up, twist, spike, relief.
/// A level number always produces the same level for every player, which is
/// what makes the offline calibration in [journeyPressure] meaningful.
class JourneyTuner {
  const JourneyTuner();

  static const recipeVersion = 8;
  static const firstTunedLevel = 6;
  static const maximumPressure = 13;

  /// Alternative layouts for a level, tried when no pressure fits its target.
  static const variants = 4;

  /// Table entries store the layout variant above the pressure.
  static int encode(int force, int variant) => variant * 16 + force;

  /// First level at which the Gloom appears.
  static const gloomLevel = 10;

  static const _shapes = [
    'bloomRing',
    'heart',
    'butterfly',
    'diamond',
    'crown',
    'hourglass',
    'river',
    'lake',
    'moon',
  ];

  /// Share of careless simulated players that should win each step.
  static double targetWinRate(int level) {
    if (level % 25 == 0) return .5;
    final world = min(3, (level - 1) ~/ 25);
    final base = switch (level % 5) {
      1 => .95,
      2 => .88,
      3 => .80,
      4 => .60,
      _ => .86,
    };
    return base - world * .03;
  }

  LevelDefinition apply(LevelDefinition level, {int? pressure}) {
    if (level.number < firstTunedLevel) {
      return level.copyWith(stoneDurability: 1);
    }
    final number = level.number;
    final encoded = pressure ?? pressureFor(number);
    final variant = encoded ~/ 16;
    // The lowest settings are deliberately softer than the neutral recipe.
    final force = encoded % 16 - 3;
    final seed = 0x5B1000 + number * 1009 + variant * 7919;
    final random = Random(seed);
    final boss = number % 25 == 0;
    final step = number % 5;
    final world = (number - 1) ~/ 25;

    final shape = boss
        ? 'bossCrown'
        : _shapes[(number + number ~/ 5) % _shapes.length];
    final cells = BoardShapes.cells(shape);
    final colorCount =
        (boss || step == 4 ? 5 : 4) +
        (world >= 2 && (step == 3 || (step == 4 && force > 0)) ? 1 : 0);
    final firstColor = number > 25 ? number % TileColorType.values.length : 0;
    final colors = [
      for (var i = 0; i < colorCount; i++)
        TileColorType.values[(firstColor + i) % TileColorType.values.length],
    ];
    final triads = switch (number) {
      <= 10 => 5,
      <= 15 => 6,
      <= 20 => 7,
      <= 30 => 8,
      _ => 8 + number ~/ 10 % 3,
    };

    // Every point of pressure takes a little space and delays rescue stacks.
    final spare = cells.length - 13;
    final stones = (1 + spare * .5 + force * .5).round().clamp(
      number == firstTunedLevel ? 2 : 1,
      cells.length - 10,
    );
    final stoneCandidates =
        cells.where((cell) => _neighborsIn(cell, cells) >= 3).toList()
          ..sort()
          ..shuffle(random);
    final blocked = stoneCandidates.take(stones).toSet();

    final hasGloom =
        number == gloomLevel ||
        boss ||
        (number > gloomLevel && (step == 3 || step == 4)) ||
        (world >= 1 && step == 2) ||
        (world >= 2 && step == 0);
    final gloom = hasGloom
        ? max(2, (boss ? 4 : 5) - force ~/ 4 + (force < 0 ? 1 : 0))
        : null;

    final openCells = cells.where((cell) => !blocked.contains(cell)).toList()
      ..sort()
      ..shuffle(random);
    final planted = number < 12 || force < 0
        ? 0
        : min(3, step ~/ 2 + (force >= 6 ? 1 : 0));
    final initial = <HexCoordinate, StackModel>{
      for (var i = 0; i < planted; i++)
        openCells[i]: _plantedStack(number, i, colors, random),
    };

    return level.copyWith(
      seed: seed,
      activeCells: cells,
      blockedCells: blocked,
      initialStacks: initial,
      boardShape: shape,
      availableColors: colors,
      traySequence: _openingTray(colors),
      stoneDurability: number <= 20 ? 1 : 2,
      gloomInterval: gloom,
      trayPolicy: TrayGenerationPolicy(
        minimumLayers: 6,
        maximumLayers: 9,
        maximumColors: colorCount,
        rescueOccupancyThreshold: (.56 + force * .032).clamp(.5, .92),
        extraRescueSlotThreshold: (.72 + force * .022).clamp(.7, .97),
        roleCycle: force < 3
            ? _gentle
            : force < 7
            ? _balanced
            : _demanding,
      ),
      objectives: _objectives(number, triads, colors, boss, step),
      minimumExpectedPlacements: number <= 30 ? triads * 3 : triads * 2,
      maximumExpectedPlacements: triads * 3 + (number <= 30 ? 12 : 26),
      debugMetadata: {
        ...level.debugMetadata,
        'recipeVersion': recipeVersion,
        'journeyPressure': encoded,
        'isBoss': boss,
      },
    );
  }

  /// Quiet help after repeated losses: rescue stacks arrive sooner and the
  /// Gloom is slower. The board and goals stay the same.
  LevelDefinition assist(LevelDefinition level, int failures) {
    if (failures < 2) return level;
    final help = min(3, failures - 1);
    final policy = level.trayPolicy;
    return level.copyWith(
      gloomInterval: level.gloomInterval == null
          ? null
          : level.gloomInterval! + (help + 1) ~/ 2,
      trayPolicy: TrayGenerationPolicy(
        traySize: policy.traySize,
        authoredStackLimit: policy.authoredStackLimit,
        minimumLayers: policy.minimumLayers,
        maximumLayers: policy.maximumLayers,
        maximumColors: policy.maximumColors,
        refillAfterResolution: policy.refillAfterResolution,
        rescueOccupancyThreshold: max(
          .45,
          policy.rescueOccupancyThreshold - help * .08,
        ),
        extraRescueSlotThreshold: max(
          .6,
          policy.extraRescueSlotThreshold - help * .08,
        ),
        roleCycle: _gentle,
      ),
    );
  }

  static int pressureFor(int number) {
    if (number <= journeyPressure.length) return journeyPressure[number - 1];
    // Beyond the story the last world repeats with fresh layouts.
    final looped = 76 + (number - 76) % 25;
    return looped <= journeyPressure.length ? journeyPressure[looped - 1] : 4;
  }

  static int _neighborsIn(HexCoordinate cell, Set<HexCoordinate> cells) =>
      cell.neighbors.where(cells.contains).length;

  static List<LevelObjective> _objectives(
    int number,
    int triads,
    List<TileColorType> colors,
    bool boss,
    int step,
  ) {
    final layers = LevelObjective(
      id: boss ? 'boss-health' : 'generated-clear-layers',
      type: LevelObjectiveType.clearLayers,
      target: triads * 16 + (boss ? 30 : 0),
    );
    if (boss) return [layers];
    return [
      layers,
      if (step == 2 || step == 4)
        LevelObjective(
          id: 'generated-clear-color',
          type: LevelObjectiveType.clearColor,
          color: colors[number % colors.length],
          target: 20 + (number > 50 ? 10 : 0),
        ),
      if (step != 2)
        LevelObjective(
          id: 'generated-chain-blooms',
          type: LevelObjectiveType.completeChains,
          target: max(1, triads ~/ 4),
        ),
    ];
  }

  static StackModel _plantedStack(
    int number,
    int index,
    List<TileColorType> colors,
    Random random,
  ) {
    final bottom = colors[random.nextInt(colors.length)];
    final top =
        colors[(colors.indexOf(bottom) +
                1 +
                random.nextInt(colors.length - 1)) %
            colors.length];
    return StackModel([
      for (var layer = 0; layer < 6; layer++)
        TileModel(
          id: 'planted-$number-$index-$layer',
          color: layer < 3 ? bottom : top,
        ),
    ]);
  }

  static List<TrayStackDefinition> _openingTray(List<TileColorType> colors) => [
    for (var triad = 0; triad < 2; triad++)
      for (final (bottom, top, role) in [
        (1, 0, TrayStackRole.setup),
        (2, 1, TrayStackRole.risky),
        (0, 2, TrayStackRole.setup),
      ])
        TrayStackDefinition(
          role: role,
          layersBottomToTop: [
            ...List.filled(4, colors[(triad + bottom) % colors.length]),
            ...List.filled(2, colors[(triad + top) % colors.length]),
          ],
        ),
  ];
}

const _gentle = [
  TrayStackRole.complementary,
  TrayStackRole.setup,
  TrayStackRole.complementary,
  TrayStackRole.setup,
  TrayStackRole.risky,
  TrayStackRole.complementary,
];

const _balanced = [
  TrayStackRole.risky,
  TrayStackRole.setup,
  TrayStackRole.complementary,
  TrayStackRole.risky,
  TrayStackRole.setup,
];

const _demanding = [
  TrayStackRole.risky,
  TrayStackRole.setup,
  TrayStackRole.risky,
  TrayStackRole.risky,
  TrayStackRole.complementary,
];
