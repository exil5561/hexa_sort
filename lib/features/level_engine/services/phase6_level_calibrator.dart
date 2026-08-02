import '../../gameplay/domain/hex_coordinate.dart';
import '../../gameplay/domain/level_definition.dart';
import '../../gameplay/domain/stack_model.dart';

/// Scoped, deterministic Phase 6 tuning.
///
/// Only levels identified by the Phase 5 report are changed. The adjustments
/// are visible recipe parameters: usable capacity, tray role mix, and rescue
/// onset. No active-session adaptation or future-batch knowledge is involved.
class Phase6LevelCalibrator {
  const Phase6LevelCalibrator();

  static const recipeVersion = 7;

  static const Map<int, Phase6CalibrationProfile> profiles = {
    5: Phase6CalibrationProfile(
      extraBlockedCells: 2,
      rescueOccupancyThreshold: .68,
      roleCycle: _moderateRisk,
      rationale: 'Reduce oversized safe perimeter and one automatic rescue.',
    ),
    6: Phase6CalibrationProfile(
      extraBlockedCells: 5,
      rescueOccupancyThreshold: .72,
      roleCycle: _highRisk,
      rationale: 'Add an early board-space decision without changing goals.',
    ),
    7: Phase6CalibrationProfile(
      extraBlockedCells: 4,
      rescueOccupancyThreshold: .76,
      roleCycle: _highRisk,
      rationale: 'Increase setup pressure while preserving deterministic help.',
    ),
    9: Phase6CalibrationProfile(
      extraBlockedCells: 5,
      rescueOccupancyThreshold: .62,
      extraRescueSlotThreshold: .78,
      roleCycle: _highRisk,
      rationale: 'Remove one surplus safe cell and reduce helpful-stack share.',
    ),
    11: Phase6CalibrationProfile(
      extraBlockedCells: 4,
      rescueOccupancyThreshold: .75,
      roleCycle: _highRisk,
      rationale: 'Create a sustained 70% occupancy phase with two fewer beds.',
    ),
    12: Phase6CalibrationProfile(
      extraBlockedCells: 2,
      rescueOccupancyThreshold: .62,
      extraRescueSlotThreshold: .78,
      roleCycle: _moderateRisk,
      rationale:
          'Delay rescue until genuine pressure and add mixed-stack risk.',
    ),
    14: Phase6CalibrationProfile(
      extraBlockedCells: 4,
      rescueOccupancyThreshold: .70,
      roleCycle: _highRisk,
      rationale: 'Reduce excess capacity without inflating objective duration.',
    ),
    15: Phase6CalibrationProfile(
      extraBlockedCells: 4,
      rescueOccupancyThreshold: .76,
      roleCycle: _highRisk,
      rationale: 'Make exposed-color planning matter before rescue begins.',
    ),
    16: Phase6CalibrationProfile(
      extraBlockedCells: 1,
      rescueOccupancyThreshold: .62,
      extraRescueSlotThreshold: .78,
      roleCycle: _moderateRisk,
      rationale: 'Turn existing pressure into meaningful safe-cell choices.',
    ),
    18: Phase6CalibrationProfile(
      extraBlockedCells: 4,
      rescueOccupancyThreshold: .74,
      roleCycle: _highRisk,
      rationale:
          'Tighten capacity and rotate away from repeated helpful stacks.',
    ),
    30: Phase6CalibrationProfile(
      extraBlockedCells: 2,
      rescueOccupancyThreshold: .88,
      extraRescueSlotThreshold: .95,
      roleCycle: _bossRisk,
      rationale:
          'Sustain boss-level pressure while retaining late fair rescue.',
    ),
  };

  LevelDefinition apply(LevelDefinition level) {
    final profile = profiles[level.number];
    if (profile == null) return level;
    final blocked = {...level.blockedCells};
    final candidates =
        level.activeCells.where((cell) => !blocked.contains(cell)).toList()
          ..sort((a, b) {
            final edgeA = _distance(a);
            final edgeB = _distance(b);
            final byEdge = edgeB.compareTo(edgeA);
            if (byEdge != 0) return byEdge;
            final hashA = _stableCellHash(level.seed, a);
            final hashB = _stableCellHash(level.seed, b);
            final byHash = hashA.compareTo(hashB);
            return byHash != 0 ? byHash : a.compareTo(b);
          });
    final newlyBlocked = candidates.take(profile.extraBlockedCells).toList();
    blocked.addAll(newlyBlocked);
    final oldPolicy = level.trayPolicy;
    final policy = TrayGenerationPolicy(
      traySize: oldPolicy.traySize,
      authoredStackLimit: oldPolicy.authoredStackLimit,
      minimumLayers: oldPolicy.minimumLayers,
      maximumLayers: oldPolicy.maximumLayers,
      maximumColors: oldPolicy.maximumColors,
      refillAfterResolution: oldPolicy.refillAfterResolution,
      allowRescue: oldPolicy.allowRescue,
      rescueOccupancyThreshold: profile.rescueOccupancyThreshold,
      extraRescueSlotThreshold: profile.extraRescueSlotThreshold,
      roleCycle: profile.roleCycle,
    );
    return LevelDefinition(
      number: level.number,
      name: level.name,
      seed: level.seed,
      activeCells: level.activeCells,
      blockedCells: blocked,
      initialStacks: <HexCoordinate, StackModel>{
        for (final entry in level.initialStacks.entries)
          entry.key: entry.value.copy(),
      },
      traySequence: level.traySequence,
      trayPolicy: policy,
      availableColors: level.availableColors,
      clearThreshold: level.clearThreshold,
      objectives: level.objectives,
      tutorialMessages: level.tutorialMessages,
      minimumExpectedPlacements: level.minimumExpectedPlacements,
      maximumExpectedPlacements: level.maximumExpectedPlacements,
      moveLimit: level.moveLimit,
      theme: level.theme,
      boardShape: level.boardShape,
      difficulty: level.difficulty,
      generated: level.generated,
      debugMetadata: {
        ...level.debugMetadata,
        'recipeVersion': recipeVersion,
        'phase6Calibration': {
          'extraBlockedCells': profile.extraBlockedCells,
          'rescueOccupancyThreshold': profile.rescueOccupancyThreshold,
          'extraRescueSlotThreshold': profile.extraRescueSlotThreshold,
          'roleCycle': profile.roleCycle.map((role) => role.name).toList(),
          'rationale': profile.rationale,
          'newlyBlockedCells': newlyBlocked
              .map((cell) => cell.toJson())
              .toList(growable: false),
          'baseTrayPolicy': oldPolicy.toJson(),
        },
      },
    );
  }

  /// Reconstructs the exact pre-calibration recipe for before/after reports.
  LevelDefinition baselineOf(LevelDefinition calibrated) {
    final raw = calibrated.debugMetadata['phase6Calibration'];
    if (raw is! Map<String, dynamic>) return calibrated;
    final newlyBlocked =
        (raw['newlyBlockedCells'] as List<dynamic>? ?? const [])
            .map((value) => HexCoordinate.fromJson(value as List<dynamic>))
            .toSet();
    final basePolicy = TrayGenerationPolicy.fromJson(
      raw['baseTrayPolicy'] as Map<String, dynamic>?,
    );
    return LevelDefinition(
      number: calibrated.number,
      name: calibrated.name,
      seed: calibrated.seed,
      activeCells: calibrated.activeCells,
      blockedCells: calibrated.blockedCells.difference(newlyBlocked),
      initialStacks: <HexCoordinate, StackModel>{
        for (final entry in calibrated.initialStacks.entries)
          entry.key: entry.value.copy(),
      },
      traySequence: calibrated.traySequence,
      trayPolicy: basePolicy,
      availableColors: calibrated.availableColors,
      clearThreshold: calibrated.clearThreshold,
      objectives: calibrated.objectives,
      tutorialMessages: calibrated.tutorialMessages,
      minimumExpectedPlacements: calibrated.minimumExpectedPlacements,
      maximumExpectedPlacements: calibrated.maximumExpectedPlacements,
      moveLimit: calibrated.moveLimit,
      theme: calibrated.theme,
      boardShape: calibrated.boardShape,
      difficulty: calibrated.difficulty,
      generated: calibrated.generated,
      debugMetadata: {...calibrated.debugMetadata, 'recipeVersion': 6}
        ..remove('phase6Calibration'),
    );
  }

  static int _distance(HexCoordinate cell) =>
      (cell.q.abs() + cell.r.abs() + (-cell.q - cell.r).abs()) ~/ 2;

  static int _stableCellHash(int seed, HexCoordinate cell) =>
      (seed * 31 + cell.q * 131 + cell.r * 197) & 0x7fffffff;
}

class Phase6CalibrationProfile {
  const Phase6CalibrationProfile({
    required this.extraBlockedCells,
    required this.rescueOccupancyThreshold,
    required this.roleCycle,
    required this.rationale,
    this.extraRescueSlotThreshold = .86,
  });

  final int extraBlockedCells;
  final double rescueOccupancyThreshold;
  final double extraRescueSlotThreshold;
  final List<TrayStackRole> roleCycle;
  final String rationale;
}

const _moderateRisk = [
  TrayStackRole.risky,
  TrayStackRole.setup,
  TrayStackRole.risky,
  TrayStackRole.complementary,
  TrayStackRole.setup,
];

const _highRisk = [
  TrayStackRole.risky,
  TrayStackRole.setup,
  TrayStackRole.risky,
  TrayStackRole.risky,
  TrayStackRole.complementary,
];

const _bossRisk = [
  TrayStackRole.risky,
  TrayStackRole.risky,
  TrayStackRole.setup,
  TrayStackRole.risky,
  TrayStackRole.complementary,
];
