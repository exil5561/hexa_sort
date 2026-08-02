import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/gameplay/services/balance_simulator.dart';
import 'package:hexa_bloom/features/level_engine/domain/experience_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Levels 1-30 have a deterministic strategic route across tray seeds',
    () async {
      final catalog = await LevelCatalog.load(
        history: PlayerExperienceHistory(),
        ensureThrough: 30,
      );
      const simulator = BalanceSimulator();
      for (var levelNumber = 1; levelNumber <= 30; levelNumber++) {
        final level = catalog.byNumber(levelNumber);
        for (var seedRun = 0; seedRun < 8; seedRun++) {
          final result = simulator.run(
            level,
            runIndex: 10000 + seedRun,
            style: BalancePlayStyle.strategic,
          );
          expect(
            result.won,
            isTrue,
            reason: 'Level $levelNumber seed $seedRun',
          );
          expect(result.hitSafetyLimit, isFalse);
          expect(result.placements, greaterThan(3));
          expect(result.trayBatches, greaterThan(1));
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test(
    'poor decisions can lock Level 5 while strategy creates space',
    () async {
      final catalog = await LevelCatalog.load(
        history: PlayerExperienceHistory(),
        ensureThrough: 10,
      );
      const simulator = BalanceSimulator();
      final level5 = catalog.byNumber(5);
      final poorRuns = [
        for (var run = 0; run < 12; run++)
          simulator.run(
            level5,
            runIndex: 20000 + run,
            style: BalancePlayStyle.deliberatePoor,
          ),
      ];
      final strategic = simulator.run(
        level5,
        runIndex: 10000,
        style: BalancePlayStyle.strategic,
      );

      expect(poorRuns.any((run) => run.boardLocked), isTrue);
      expect(
        poorRuns
            .where((run) => run.boardLocked)
            .every((run) => run.objectiveProgress < 1),
        isTrue,
      );
      expect(strategic.won, isTrue);
      expect(strategic.chainReactions, greaterThan(0));
      expect(strategic.clearedLayers, greaterThanOrEqualTo(120));
    },
  );

  test(
    'normal play develops pressure without guaranteed merges',
    () async {
      final catalog = await LevelCatalog.load(
        history: PlayerExperienceHistory(),
        ensureThrough: 30,
      );
      const simulator = BalanceSimulator();
      for (final levelNumber in [5, 10, 16, 20, 25, 30]) {
        final report = simulator.report(
          catalog.byNumber(levelNumber),
          normalRuns: 12,
          strategicRuns: 4,
          poorRuns: 4,
        );
        expect(report.averagePlacements, greaterThan(5));
        expect(report.averageTrayBatches, greaterThan(2));
        expect(report.averageMaximumBoardOccupancyRatio, greaterThan(.45));
        expect(report.immediateMergePlacementRate, lessThan(.85));
        expect(report.strategicWinRate, 1);
        expect(report.safetyLimitProbability, 0);
      }
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
