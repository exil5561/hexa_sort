import 'mechanic_schedule.dart';

class LevelRecipe {
  const LevelRecipe({
    required this.levelNumber,
    required this.seed,
    required this.boardShape,
    required this.colorCount,
    required this.triadCount,
    required this.minimumExpectedPlacements,
    required this.maximumExpectedPlacements,
    required this.schedule,
    required this.worldId,
    required this.worldName,
  });

  final int levelNumber;
  final int seed;
  final String boardShape;
  final int colorCount;
  final int triadCount;
  final int minimumExpectedPlacements;
  final int maximumExpectedPlacements;
  final ScheduledExperience schedule;
  final String worldId;
  final String worldName;

  factory LevelRecipe.fromSchedule(
    ScheduledExperience schedule, {
    String? worldName,
  }) {
    final level = schedule.levelNumber;
    final baseTriads = switch (level) {
      <= 10 => 5,
      <= 15 => 6,
      <= 20 => 7,
      <= 24 => 8,
      25 => 8,
      <= 30 => 9,
      _ => 8 + ((level ~/ 10) % 3),
    };
    final triadCount = baseTriads;
    final colorCount = switch (schedule.difficulty.name) {
      'confidence' || 'easy' => 4,
      'medium' => 4,
      _ => 5,
    };
    return LevelRecipe(
      levelNumber: schedule.levelNumber,
      seed: schedule.seed,
      boardShape: schedule.isBoss
          ? 'bossCrown'
          : const ['bloomRing', 'petalArc', 'gardenDiamond', 'twinBeds'][level %
                4],
      colorCount: colorCount,
      triadCount: triadCount,
      minimumExpectedPlacements: triadCount * 3,
      maximumExpectedPlacements: triadCount * 3 + 12,
      schedule: schedule,
      worldId: schedule.worldId,
      worldName: worldName ?? schedule.worldId,
    );
  }
}

class LevelRecipeBuilder {
  const LevelRecipeBuilder();

  LevelRecipe build(
    ScheduledExperience schedule, {
    required String worldName,
  }) => LevelRecipe.fromSchedule(schedule, worldName: worldName);
}
