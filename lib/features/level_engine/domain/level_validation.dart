class LevelSimulationResult {
  const LevelSimulationResult({
    required this.won,
    required this.failed,
    required this.placements,
    required this.clearedLayers,
    required this.blooms,
    required this.chainReactions,
    required this.replaySignature,
  });

  final bool won;
  final bool failed;
  final int placements;
  final int clearedLayers;
  final int blooms;
  final int chainReactions;
  final String replaySignature;
}

class LevelValidationCheck {
  const LevelValidationCheck({
    required this.id,
    required this.passed,
    required this.detail,
  });

  final String id;
  final bool passed;
  final String detail;
}

class LevelValidationResult {
  const LevelValidationResult({
    required this.levelNumber,
    required this.valid,
    required this.checks,
    required this.simulation,
  });

  final int levelNumber;
  final bool valid;
  final List<LevelValidationCheck> checks;
  final LevelSimulationResult simulation;

  String get summary => valid
      ? 'PASS: ${simulation.placements} placements, '
            '${simulation.clearedLayers} layers, '
            '${simulation.chainReactions} chains'
      : 'FAIL: ${checks.where((check) => !check.passed).map((check) => check.id).join(', ')}';
}
