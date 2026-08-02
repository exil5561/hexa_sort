// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/gameplay/domain/level_definition.dart';
import 'package:hexa_bloom/features/gameplay/services/balance_simulator.dart';
import 'package:hexa_bloom/features/level_engine/domain/experience_models.dart';
import 'package:hexa_bloom/features/level_engine/services/phase6_level_calibrator.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _flagged = {5, 6, 7, 9, 11, 12, 14, 15, 16, 18, 30};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'generate Phase 6 visibility-fair four-model calibration report',
    () async {
      const normalRuns = int.fromEnvironment(
        'PHASE6_NORMAL_RUNS',
        defaultValue: 40,
      );
      const expertRuns = int.fromEnvironment(
        'PHASE6_EXPERT_RUNS',
        defaultValue: 24,
      );
      const casualRuns = int.fromEnvironment(
        'PHASE6_CASUAL_RUNS',
        defaultValue: 32,
      );
      const poorRuns = int.fromEnvironment(
        'PHASE6_POOR_RUNS',
        defaultValue: 24,
      );
      const enforceGate = bool.fromEnvironment(
        'PHASE6_ENFORCE_GATE',
        defaultValue: true,
      );
      SharedPreferences.setMockInitialValues({});
      final catalog = await LevelCatalog.load(
        history: PlayerExperienceHistory(),
        ensureThrough: 30,
      );
      const simulator = BalanceSimulator(highPressureThreshold: .70);
      const calibrator = Phase6LevelCalibrator();
      final after = <int, _FourModelLevelReport>{};
      final before = <int, _FourModelLevelReport>{};
      for (var levelNumber = 1; levelNumber <= 30; levelNumber++) {
        final level = catalog.byNumber(levelNumber);
        after[levelNumber] = _measure(
          simulator,
          level,
          normalRuns: normalRuns,
          expertRuns: expertRuns,
          casualRuns: casualRuns,
          poorRuns: poorRuns,
        );
        if (_flagged.contains(levelNumber)) {
          before[levelNumber] = _measure(
            simulator,
            calibrator.baselineOf(level),
            normalRuns: normalRuns,
            expertRuns: expertRuns,
            casualRuns: casualRuns,
            poorRuns: poorRuns,
          );
        }
        for (final style in BalancePlayStyle.values) {
          final first = simulator.run(
            level,
            runIndex: 90000 + levelNumber,
            style: style,
          );
          final replay = simulator.run(
            level,
            runIndex: 90000 + levelNumber,
            style: style,
          );
          expect(_stableSignature(first), _stableSignature(replay));
        }
      }

      final warnings = <int, List<String>>{
        for (final entry in after.entries)
          if (_warnings(entry.key, entry.value).isNotEmpty)
            entry.key: _warnings(entry.key, entry.value),
      };
      final hardFailures = <int, List<String>>{
        for (final entry in after.entries)
          if (_hardFailures(entry.key, entry.value).isNotEmpty)
            entry.key: _hardFailures(entry.key, entry.value),
      };
      final payload = <String, dynamic>{
        'schemaVersion': 1,
        'recipeVersion': Phase6LevelCalibrator.recipeVersion,
        'scope':
            'Phase 6 fine calibration and visibility-fair human-like playtesting',
        'highPressureThreshold': .70,
        'runsPerLevel': {
          'expert': expertRuns,
          'normal': normalRuns,
          'casual': casualRuns,
          'poor': poorRuns,
        },
        'futureInformationUsed': false,
        'deterministicReplay': 'PASS',
        'acceptanceGate': hardFailures.isEmpty ? 'PASS' : 'FAIL',
        'warnings': warnings.map(
          (level, issues) => MapEntry(level.toString(), issues),
        ),
        'hardFailures': hardFailures.map(
          (level, issues) => MapEntry(level.toString(), issues),
        ),
        'levels': [
          for (var level = 1; level <= 30; level++)
            {
              ...after[level]!.toJson(),
              'targetNormalWinRate': _target(level).toJson(),
              'warnings': warnings[level] ?? const [],
              'hardFailures': hardFailures[level] ?? const [],
              if (_flagged.contains(level))
                'beforeCalibration': before[level]!.toJson(),
              if (_flagged.contains(level))
                'calibration': Phase6LevelCalibrator.profiles[level]!.toJson(),
            },
        ],
      };
      File(
        'phase6_calibration_results.json',
      ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(payload));
      File(
        'phase6_calibration_results.csv',
      ).writeAsStringSync(_csv(after, before));
      File('PHASE6_CALIBRATION_REPORT.md').writeAsStringSync(
        _markdown(
          after,
          before,
          warnings: warnings,
          hardFailures: hardFailures,
          runCounts: {
            'expert': expertRuns,
            'normal': normalRuns,
            'casual': casualRuns,
            'poor': poorRuns,
          },
        ),
      );

      if (enforceGate) {
        expect(hardFailures, isEmpty, reason: hardFailures.toString());
      }
    },
    timeout: const Timeout(Duration(minutes: 10)),
  );
}

_FourModelLevelReport _measure(
  BalanceSimulator simulator,
  LevelDefinition level, {
  required int normalRuns,
  required int expertRuns,
  required int casualRuns,
  required int poorRuns,
}) => _FourModelLevelReport(
  level: level.number,
  usableCells: level.activeCells.difference(level.blockedCells).length,
  expert: simulator.playerModelReport(
    level,
    style: BalancePlayStyle.strategic,
    runs: expertRuns,
    runOffset: 10000,
  ),
  normal: simulator.playerModelReport(
    level,
    style: BalancePlayStyle.normal,
    runs: normalRuns,
  ),
  casual: simulator.playerModelReport(
    level,
    style: BalancePlayStyle.casual,
    runs: casualRuns,
    runOffset: 30000,
  ),
  poor: simulator.playerModelReport(
    level,
    style: BalancePlayStyle.deliberatePoor,
    runs: poorRuns,
    runOffset: 20000,
  ),
);

class _FourModelLevelReport {
  const _FourModelLevelReport({
    required this.level,
    required this.usableCells,
    required this.expert,
    required this.normal,
    required this.casual,
    required this.poor,
  });

  final int level;
  final int usableCells;
  final PlayerModelReport expert;
  final PlayerModelReport normal;
  final PlayerModelReport casual;
  final PlayerModelReport poor;

  Map<String, dynamic> toJson() => {
    'level': level,
    'usableCells': usableCells,
    'expert': expert.toJson(),
    'normal': normal.toJson(),
    'casual': casual.toJson(),
    'poor': poor.toJson(),
  };
}

extension on Phase6CalibrationProfile {
  Map<String, dynamic> toJson() => {
    'extraBlockedCells': extraBlockedCells,
    'rescueOccupancyThreshold': rescueOccupancyThreshold,
    'extraRescueSlotThreshold': extraRescueSlotThreshold,
    'roleCycle': roleCycle.map((role) => role.name).toList(),
    'rationale': rationale,
  };
}

String _stableSignature(BalanceRunResult result) => [
  result.won,
  result.boardLocked,
  result.placements,
  result.trayBatches,
  result.maximumBoardOccupancy,
  result.clearedLayers,
  result.chainReactions,
  result.rescueStacksGenerated,
  result.immediateMergePlacements,
].join(':');

({double minimum, double maximum}) _target(int level) => switch (level) {
  <= 3 => (minimum: .95, maximum: 1.00),
  <= 5 => (minimum: .82, maximum: .92),
  <= 10 => (minimum: .72, maximum: .85),
  <= 20 => (minimum: .62, maximum: .78),
  <= 29 => (minimum: .55, maximum: .72),
  _ => (minimum: .50, maximum: .68),
};

extension on ({double minimum, double maximum}) {
  Map<String, double> toJson() => {'minimum': minimum, 'maximum': maximum};
}

List<String> _warnings(int level, _FourModelLevelReport report) {
  final target = _target(level);
  return [
    if (report.normal.winRate < target.minimum ||
        report.normal.winRate > target.maximum)
      'Normal win rate ${_percent(report.normal.winRate)} outside target '
          '${_percent(target.minimum)}-${_percent(target.maximum)}.',
    if (report.normal.onlyOneSafeMoveStateRate > .40)
      'More than 40% of normal decision states have only one safe move.',
    if (report.normal.meaningfulChoiceStateRate < .35 && level > 3)
      'Meaningful strategic alternatives appear in fewer than 35% of states.',
    if (report.casual.estimatedFrustrationRisk > .60)
      'Casual frustration estimate is above 60%.',
  ];
}

List<String> _hardFailures(int level, _FourModelLevelReport report) => [
  if (level <= 3 && report.normal.winRate < .95)
    'Tutorial normal win rate fell below 95%.',
  if (report.expert.winRate < .95) 'Expert completion fell below 95%.',
  if (report.expert.safetyLimitProbability > 0 ||
      report.normal.safetyLimitProbability > 0 ||
      report.casual.safetyLimitProbability > 0 ||
      report.poor.safetyLimitProbability > 0)
    'At least one cohort hit the placement safety limit.',
  if (level >= 5 && report.poor.deadBoardProbability == 0)
    'Poor play did not demonstrate a genuine board lock.',
  if (level > 3 && report.normal.averageHighPressureStateRate == 0)
    'Normal play never entered the configured high-pressure state.',
];

String _csv(
  Map<int, _FourModelLevelReport> after,
  Map<int, _FourModelLevelReport> before,
) {
  final rows = <String>[
    'phase,level,model,runs,win_rate,average_placements,average_tray_batches,'
        'average_occupancy,maximum_occupancy,high_pressure_state_rate,'
        'dead_board_probability,average_clears,average_chains,'
        'chain_reaction_frequency,immediate_merge_rate,rescue_frequency,'
        'meaningful_choices,meaningful_choice_state_rate,'
        'only_one_safe_move_rate,frustration_risk',
  ];
  void add(String phase, _FourModelLevelReport level) {
    for (final model in [
      level.expert,
      level.normal,
      level.casual,
      level.poor,
    ]) {
      rows.add(
        [
          phase,
          level.level,
          model.toJson()['model'],
          model.runs,
          _fixed(model.winRate),
          _fixed(model.averagePlacements),
          _fixed(model.averageTrayBatches),
          _fixed(model.averageBoardOccupancyRatio),
          _fixed(model.averageMaximumBoardOccupancyRatio),
          _fixed(model.averageHighPressureStateRate),
          _fixed(model.deadBoardProbability),
          _fixed(model.averageClears),
          _fixed(model.averageChainReactions),
          _fixed(model.chainReactionRunFrequency),
          _fixed(model.immediateMergePlacementRate),
          _fixed(model.rescueStackFrequency),
          _fixed(model.averageMeaningfulPlacementChoices),
          _fixed(model.meaningfulChoiceStateRate),
          _fixed(model.onlyOneSafeMoveStateRate),
          _fixed(model.estimatedFrustrationRisk),
        ].join(','),
      );
    }
  }

  for (final level in before.values) {
    add('before', level);
  }
  for (final level in after.values) {
    add('after', level);
  }
  return '${rows.join('\n')}\n';
}

String _markdown(
  Map<int, _FourModelLevelReport> after,
  Map<int, _FourModelLevelReport> before, {
  required Map<int, List<String>> warnings,
  required Map<int, List<String>> hardFailures,
  required Map<String, int> runCounts,
}) {
  final buffer = StringBuffer()
    ..writeln('# Phase 6 calibration report')
    ..writeln()
    ..writeln('- Recipe version: ${Phase6LevelCalibrator.recipeVersion}')
    ..writeln('- High-pressure threshold: board occupancy above 70%')
    ..writeln('- Player information: current board + visible tray only')
    ..writeln('- Future tray/rescue/validator information: never inspected')
    ..writeln('- Deterministic replay: PASS')
    ..writeln('- Cohort runs per level: $runCounts')
    ..writeln(
      '- Automated hard gate: ${hardFailures.isEmpty ? 'PASS' : 'FAIL'}',
    )
    ..writeln()
    ..writeln('## Flagged levels: before and after')
    ..writeln()
    ..writeln(
      '| Lv | Target | Normal before | Normal after | Expert | Casual | Poor | '
      'Max occ. | High pressure | One safe | Frustration |',
    )
    ..writeln('|---:|:---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|');
  for (final level in _flagged.toList()..sort()) {
    final old = before[level]!;
    final value = after[level]!;
    final target = _target(level);
    buffer.writeln(
      '| $level | ${_percent(target.minimum)}-${_percent(target.maximum)} | '
      '${_percent(old.normal.winRate)} | ${_percent(value.normal.winRate)} | '
      '${_percent(value.expert.winRate)} | ${_percent(value.casual.winRate)} | '
      '${_percent(value.poor.winRate)} | '
      '${_percent(value.normal.averageMaximumBoardOccupancyRatio)} | '
      '${_percent(value.normal.averageHighPressureStateRate)} | '
      '${_percent(value.normal.onlyOneSafeMoveStateRate)} | '
      '${_percent(value.normal.estimatedFrustrationRisk)} |',
    );
  }
  buffer
    ..writeln()
    ..writeln('## All levels after calibration')
    ..writeln()
    ..writeln(
      '| Lv | Expert | Normal | Casual | Poor | Places | Batches | Avg occ. | '
      'Max occ. | High pressure | Dead | Clears | Chains | Chain runs | Merge | '
      'Rescue | Choices | One safe | Frustration |',
    )
    ..writeln(
      '|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|'
      '---:|---:|---:|---:|---:|---:|',
    );
  for (final entry in after.entries) {
    final value = entry.value;
    final normal = value.normal;
    buffer.writeln(
      '| ${entry.key} | ${_percent(value.expert.winRate)} | '
      '${_percent(normal.winRate)} | ${_percent(value.casual.winRate)} | '
      '${_percent(value.poor.winRate)} | '
      '${normal.averagePlacements.toStringAsFixed(1)} | '
      '${normal.averageTrayBatches.toStringAsFixed(1)} | '
      '${_percent(normal.averageBoardOccupancyRatio)} | '
      '${_percent(normal.averageMaximumBoardOccupancyRatio)} | '
      '${_percent(normal.averageHighPressureStateRate)} | '
      '${_percent(normal.deadBoardProbability)} | '
      '${normal.averageClears.toStringAsFixed(1)} | '
      '${normal.averageChainReactions.toStringAsFixed(1)} | '
      '${_percent(normal.chainReactionRunFrequency)} | '
      '${_percent(normal.immediateMergePlacementRate)} | '
      '${_percent(normal.rescueStackFrequency)} | '
      '${normal.averageMeaningfulPlacementChoices.toStringAsFixed(1)} | '
      '${_percent(normal.onlyOneSafeMoveStateRate)} | '
      '${_percent(normal.estimatedFrustrationRisk)} |',
    );
  }
  buffer
    ..writeln()
    ..writeln('## Calibration rationale')
    ..writeln();
  for (final level in _flagged.toList()..sort()) {
    final profile = Phase6LevelCalibrator.profiles[level]!;
    buffer.writeln(
      '- Level $level: ${profile.rationale} '
      'Capacity -${profile.extraBlockedCells}; rescue at '
      '${_percent(profile.rescueOccupancyThreshold)}.',
    );
  }
  buffer
    ..writeln()
    ..writeln('## Warnings')
    ..writeln();
  if (warnings.isEmpty) {
    buffer.writeln('- None.');
  } else {
    for (final entry in warnings.entries) {
      buffer.writeln('- Level ${entry.key}: ${entry.value.join(' ')}');
    }
  }
  if (hardFailures.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln('## Hard failures')
      ..writeln();
    for (final entry in hardFailures.entries) {
      buffer.writeln('- Level ${entry.key}: ${entry.value.join(' ')}');
    }
  }
  return buffer.toString();
}

String _percent(double value) => '${(value * 100).toStringAsFixed(1)}%';
String _fixed(double value) => value.toStringAsFixed(6);
