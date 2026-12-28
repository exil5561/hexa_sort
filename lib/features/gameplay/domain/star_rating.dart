import 'level_definition.dart';

/// Turns the number of placements used into one to three stars.
///
/// [par] is what the validator's planner needs for the same level, so a star
/// target always corresponds to a route that is known to exist.
class StarRating {
  const StarRating({required this.par});

  factory StarRating.forLevel(LevelDefinition level, {int? simulated}) =>
      StarRating(
        par:
            (level.debugMetadata['parPlacements'] as num?)?.toInt() ??
            simulated ??
            level.minimumExpectedPlacements,
      );

  final int par;

  int get threeStarLimit => (par * 1.3).ceil();
  int get twoStarLimit => (par * 1.75).ceil();

  int starsFor(int placements) => placements <= threeStarLimit
      ? 3
      : placements <= twoStarLimit
      ? 2
      : 1;

  /// Placements left before the next star is lost, or null at one star.
  int? remainingFor(int placements) => switch (starsFor(placements)) {
    3 => threeStarLimit - placements,
    2 => twoStarLimit - placements,
    _ => null,
  };
}
