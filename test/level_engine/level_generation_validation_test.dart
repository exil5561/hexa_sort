import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/gameplay/domain/stack_model.dart';
import 'package:hexa_bloom/features/level_engine/domain/experience_models.dart';
import 'package:hexa_bloom/features/level_engine/services/level_validator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Levels 1-5 meet their real simulated placement ranges', () async {
    final catalog = await LevelCatalog.load();
    for (final level in catalog.levels.take(5)) {
      final validation = catalog.validationFor(level.number);
      expect(validation.valid, isTrue, reason: validation.summary);
      expect(
        validation.simulation.placements,
        inInclusiveRange(
          level.minimumExpectedPlacements,
          level.maximumExpectedPlacements,
        ),
      );
    }
  });

  test('generated Level 6 is validated, deterministic and playable', () async {
    final catalog = await LevelCatalog.load();
    final level = catalog.byNumber(6);
    final validation = catalog.validationFor(6);
    expect(level.generated, isTrue);
    expect(level.traySequence, isNotEmpty);
    expect(
      level.traySequence.any(
        (stack) => stack.role != TrayStackRole.singleColor,
      ),
      isTrue,
    );
    expect(validation.valid, isTrue, reason: validation.summary);
    expect(validation.simulation.won, isTrue);
    expect(level.debugMetadata['validatorResult'], startsWith('PASS'));
    final replay = const LevelValidator().simulate(level);
    expect(replay.replaySignature, validation.simulation.replaySignature);
  });

  test('player results feed back into the Level 6 recipe', () async {
    final catalog = await LevelCatalog.load();
    final now = DateTime(2026, 8, 1, 12);
    final history = PlayerExperienceHistory(
      records: [
        for (var index = 0; index < 4; index++)
          LevelExperienceRecord(
            levelId: 'failed-$index',
            levelNumber: index + 1,
            sessionId: 'feedback-session',
            completedAt: now.add(Duration(minutes: index)),
            completionTime: const Duration(minutes: 3),
            won: false,
            retries: index + 1,
            comboCount: 0,
            movesUsed: 8,
            purpose: ExperiencePurpose.challenge,
            difficulty: DifficultyBand.hard,
            mechanicIds: const {'mixed_stacks', 'top_segment_transfer'},
            objectiveIds: const {'clear_layers'},
          ),
      ],
      activeSessionId: 'feedback-session',
      sessionStartedAt: now,
    );
    catalog.regenerateLevel6(history);
    final level = catalog.byNumber(6);
    expect(level.debugMetadata['difficulty'], DifficultyBand.confidence.name);
    expect(level.minimumExpectedPlacements, 15);
    expect(catalog.validationFor(6).valid, isTrue);
  });

  test('Levels 6-30 are generated, validated, varied and playable', () async {
    final catalog = await LevelCatalog.load();
    expect(catalog.highestGeneratedLevel, greaterThanOrEqualTo(30));
    for (var number = 6; number <= 30; number++) {
      final level = catalog.byNumber(number);
      final validation = catalog.validationFor(number);
      expect(level.generated, isTrue, reason: 'Level $number is generated');
      expect(validation.valid, isTrue, reason: validation.summary);
      expect(validation.simulation.won, isTrue, reason: 'Level $number wins');
      final range = switch (number) {
        <= 10 => (14, 24),
        <= 20 => (18, 30),
        _ => (22, 36),
      };
      expect(
        validation.simulation.placements,
        inInclusiveRange(range.$1, range.$2),
        reason: 'Level $number duration',
      );
    }
    expect(catalog.byNumber(25).debugMetadata['isBoss'], isTrue);
    expect(
      catalog.levels
          .skip(5)
          .take(25)
          .map((level) => level.debugMetadata['purpose'])
          .toSet(),
      hasLength(greaterThanOrEqualTo(4)),
    );
    expect(
      catalog.levels
          .skip(5)
          .take(25)
          .any((level) => level.debugMetadata['isRewardLevel'] == true),
      isTrue,
    );
    expect(
      catalog.levels.skip(5).take(25).map((level) => level.boardShape).toSet(),
      hasLength(greaterThanOrEqualTo(4)),
    );
  });
}
