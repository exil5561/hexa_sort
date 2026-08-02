// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/gameplay/domain/level_definition.dart';
import 'package:hexa_bloom/features/gameplay/services/balance_simulator.dart';
import 'package:hexa_bloom/features/level_engine/domain/experience_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'write the deterministic Phase 5 Levels 1-30 balance report',
    () async {
      const normalRuns = int.fromEnvironment(
        'PHASE5_NORMAL_RUNS',
        defaultValue: 40,
      );
      const strategicRuns = int.fromEnvironment(
        'PHASE5_STRATEGIC_RUNS',
        defaultValue: 8,
      );
      const poorRuns = int.fromEnvironment('PHASE5_POOR_RUNS', defaultValue: 8);
      const enforceMinimum = bool.fromEnvironment(
        'PHASE5_ENFORCE_MINIMUM',
        defaultValue: true,
      );
      SharedPreferences.setMockInitialValues({});
      final catalog = await LevelCatalog.load(
        history: PlayerExperienceHistory(),
        ensureThrough: 30,
      );
      const simulator = BalanceSimulator();
      final reports = <LevelBalanceReport>[];
      for (var number = 1; number <= 30; number++) {
        reports.add(
          simulator.report(
            catalog.byNumber(number),
            normalRuns: normalRuns,
            strategicRuns: strategicRuns,
            poorRuns: poorRuns,
          ),
        );
      }

      final totalSimulations =
          reports.length * (normalRuns + strategicRuns + poorRuns);
      final levelsByNumber = <int, LevelDefinition>{
        for (final level in catalog.levels.take(30)) level.number: level,
      };
      final rejections = <int, List<String>>{
        for (final report in reports)
          if (_rejectionIssues(
            report,
            levelsByNumber[report.levelNumber]!,
          ).isNotEmpty)
            report.levelNumber: _rejectionIssues(
              report,
              levelsByNumber[report.levelNumber]!,
            ),
      };
      final targetWarnings = <int, String>{
        for (final report in reports)
          if (_targetWarning(report, levelsByNumber[report.levelNumber]!) !=
              null)
            report.levelNumber: _targetWarning(
              report,
              levelsByNumber[report.levelNumber]!,
            )!,
      };
      final outputDirectory = Directory('artifacts/balance');
      outputDirectory.createSync(recursive: true);
      final payload = <String, dynamic>{
        'schemaVersion': 1,
        'scope': 'Phase 5 deterministic balance verification, Levels 1-30',
        'normalRunsPerLevel': normalRuns,
        'strategicRunsPerLevel': strategicRuns,
        'deliberatePoorRunsPerLevel': poorRuns,
        'totalSimulations': totalSimulations,
        'safetyPlacementLimit': 180,
        'automatedRejectionGate': rejections.isEmpty ? 'PASS' : 'FAIL',
        'rejectedLevels': rejections.map(
          (level, issues) => MapEntry(level.toString(), issues),
        ),
        'targetBandWarnings': targetWarnings.map(
          (level, warning) => MapEntry(level.toString(), warning),
        ),
        'levels': [
          for (final report in reports)
            {
              ...report.toJson(),
              'minimumRequiredPlacements':
                  levelsByNumber[report.levelNumber]!.minimumExpectedPlacements,
              'rejectionIssues': rejections[report.levelNumber] ?? const [],
              if (targetWarnings[report.levelNumber] != null)
                'targetBandWarning': targetWarnings[report.levelNumber],
            },
        ],
      };
      File(
        '${outputDirectory.path}/phase5_balance_report.json',
      ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(payload));
      File(
        '${outputDirectory.path}/phase5_balance_report.csv',
      ).writeAsStringSync(_csv(reports));
      File(
        '${outputDirectory.path}/phase5_balance_report.md',
      ).writeAsStringSync(
        _markdown(
          reports,
          totalSimulations: totalSimulations,
          normalRuns: normalRuns,
          strategicRuns: strategicRuns,
          poorRuns: poorRuns,
          rejections: rejections,
          targetWarnings: targetWarnings,
        ),
      );

      expect(reports, hasLength(30));
      if (enforceMinimum) {
        expect(totalSimulations, greaterThanOrEqualTo(1000));
        expect(rejections, isEmpty, reason: rejections.toString());
      }
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}

String _csv(List<LevelBalanceReport> reports) {
  final rows = <String>[
    'level,difficulty,normal_runs,first_attempt_win_rate,average_placements,'
        'average_tray_batches,average_maximum_board_occupancy,'
        'average_maximum_board_occupancy_ratio,dead_board_probability,'
        'objective_completion_probability,average_objective_progress,'
        'average_clears,average_chain_reactions,rescue_stack_frequency,'
        'immediate_merge_placement_rate,safety_limit_probability,'
        'strategic_win_rate,poor_play_failure_rate,color_seed_win_rate_spread',
    for (final report in reports)
      [
        report.levelNumber,
        report.difficulty,
        report.runs,
        _fixed(report.firstAttemptWinRate),
        _fixed(report.averagePlacements),
        _fixed(report.averageTrayBatches),
        _fixed(report.averageMaximumBoardOccupancy),
        _fixed(report.averageMaximumBoardOccupancyRatio),
        _fixed(report.deadBoardProbability),
        _fixed(report.objectiveCompletionProbability),
        _fixed(report.averageObjectiveProgress),
        _fixed(report.averageClears),
        _fixed(report.averageChainReactions),
        _fixed(report.rescueStackFrequency),
        _fixed(report.immediateMergePlacementRate),
        _fixed(report.safetyLimitProbability),
        _fixed(report.strategicWinRate),
        _fixed(report.poorPlayFailureRate),
        _fixed(report.colorSeedWinRateSpread),
      ].join(','),
  ];
  return '${rows.join('\n')}\n';
}

String _markdown(
  List<LevelBalanceReport> reports, {
  required int totalSimulations,
  required int normalRuns,
  required int strategicRuns,
  required int poorRuns,
  required Map<int, List<String>> rejections,
  required Map<int, String> targetWarnings,
}) {
  final buffer = StringBuffer()
    ..writeln('# Phase 5 deterministic balance report')
    ..writeln()
    ..writeln('- Total simulations: $totalSimulations')
    ..writeln('- Normal cohort per level: $normalRuns')
    ..writeln('- Strategic control per level: $strategicRuns')
    ..writeln('- Deliberately poor control per level: $poorRuns')
    ..writeln('- Deterministic placement safety limit: 180')
    ..writeln(
      '- Automated rejection gate: ${rejections.isEmpty ? 'PASS' : 'FAIL'}',
    )
    ..writeln(
      '- Approximate target-band warnings: '
      '${targetWarnings.isEmpty ? 'none' : targetWarnings.entries.map((entry) => 'L${entry.key} ${entry.value}').join('; ')}',
    )
    ..writeln()
    ..writeln(
      '| Lv | Diff | Win | Places | Batches | Max occ. | Dead | Objective | '
      'Clears | Chains | Rescue | Immediate merge | Strategic | Poor fails | '
      'Seed spread |',
    )
    ..writeln(
      '|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|'
      '---:|---:|',
    );
  for (final report in reports) {
    buffer.writeln(
      '| ${report.levelNumber} | ${report.difficulty} | '
      '${_percent(report.firstAttemptWinRate)} | '
      '${report.averagePlacements.toStringAsFixed(1)} | '
      '${report.averageTrayBatches.toStringAsFixed(1)} | '
      '${_percent(report.averageMaximumBoardOccupancyRatio)} | '
      '${_percent(report.deadBoardProbability)} | '
      '${_percent(report.objectiveCompletionProbability)} | '
      '${report.averageClears.toStringAsFixed(1)} | '
      '${report.averageChainReactions.toStringAsFixed(1)} | '
      '${_percent(report.rescueStackFrequency)} | '
      '${_percent(report.immediateMergePlacementRate)} | '
      '${_percent(report.strategicWinRate)} | '
      '${_percent(report.poorPlayFailureRate)} | '
      '${_percent(report.colorSeedWinRateSpread)} |',
    );
  }
  return buffer.toString();
}

String _percent(double value) => '${(value * 100).toStringAsFixed(1)}%';
String _fixed(double value) => value.toStringAsFixed(6);

List<String> _rejectionIssues(
  LevelBalanceReport report,
  LevelDefinition level,
) => [
  if (report.levelNumber > 3 && report.firstAttemptWinRate >= 1)
    '100% simulated win rate after Level 3',
  if (report.averagePlacements < level.minimumExpectedPlacements)
    'average placements below authored minimum',
  if (report.immediateMergePlacementRate >= .85)
    'nearly every placement guarantees an immediate merge',
  if (report.levelNumber >= 5 && report.averageMaximumBoardOccupancyRatio < .45)
    'no meaningful board-pressure phase',
  if (report.strategicWinRate < 1)
    'at least one deterministic tray seed has no demonstrated strategic win',
  if (report.safetyLimitProbability > 0)
    'simulation hit the placement safety limit',
  if (report.colorSeedWinRateSpread > .35)
    'strong dependence on one tray color/seed bucket',
  if (report.firstAttemptWinRate < .35)
    'excessive unavoidable failure estimate',
];

String? _targetWarning(LevelBalanceReport report, LevelDefinition level) {
  final (minimum, maximum) = switch (report.levelNumber) {
    <= 3 => (.90, .95),
    <= 5 => (.80, .90),
    <= 10 => (.70, .85),
    _ => switch (level.debugMetadata['difficulty']) {
      'hard' => (.45, .65),
      'medium' => (.60, .75),
      _ => (.70, .90),
    },
  };
  if (report.firstAttemptWinRate >= minimum &&
      report.firstAttemptWinRate <= maximum) {
    return null;
  }
  return '${_percent(report.firstAttemptWinRate)} outside '
      '${_percent(minimum)}-${_percent(maximum)}; retained only if all hard '
      'rejection gates pass.';
}
