import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/level_engine/data/mechanic_scheduler_policy_loader.dart';
import 'package:hexa_bloom/features/level_engine/domain/experience_models.dart';
import 'package:hexa_bloom/features/level_engine/domain/mechanic_schedule.dart';
import 'package:hexa_bloom/features/level_engine/services/mechanic_scheduler.dart';

import 'level_engine_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MechanicScheduleRequest request({
    int level = 18,
    int seed = 42,
    PlayerExperienceProfile? profile,
    List<LevelExperienceRecord> records = const [],
    Set<String> introduced = const {'merge', 'combo', 'clear', 'stone'},
    SchedulerContentCatalog catalog = testCatalog,
  }) => MechanicScheduleRequest(
    nextLevelNumber: level,
    worldId: 'seed_garden',
    seed: seed,
    profile: profile ?? testProfile(),
    history: PlayerExperienceHistory(records: records),
    introducedContentIds: introduced,
    catalog: catalog,
  );

  test('four failures schedule a confidence-building experience', () {
    final scheduler = MechanicScheduler(testPolicy());

    final result = scheduler.schedule(
      request(
        profile: testProfile(
          failStreak: 4,
          dropOffRisk: 0.8,
          levelsSinceNewMechanic: 20,
        ),
      ),
    );

    expect(result.purpose, ExperiencePurpose.relax);
    expect(result.difficulty, DifficultyBand.confidence);
    expect(result.introducedContentId, isNull);
    expect(result.assist.favorableSpawnBias, 0.12);
    expect(result.facets, contains(ExperienceFacet.relaxation));
  });

  test('new content is introduced deliberately after the maximum gap', () {
    final scheduler = MechanicScheduler(testPolicy());
    final introduced = {'merge', 'combo', 'clear', 'stone'};

    final result = scheduler.schedule(
      request(
        level: 18,
        introduced: introduced,
        profile: testProfile(levelsSinceNewMechanic: 15),
      ),
    );
    final selected = {
      ...result.mechanicIds,
      ...result.objectiveIds,
      ...result.obstacleIds,
    };

    expect(result.purpose, ExperiencePurpose.introduce);
    expect(result.difficulty, DifficultyBand.easy);
    expect(result.introducedContentId, 'butterfly');
    expect(selected.difference(introduced), {'butterfly'});
  });

  test('boss cadence wins over an overdue introduction', () {
    final scheduler = MechanicScheduler(testPolicy());

    final result = scheduler.schedule(
      request(level: 25, profile: testProfile(levelsSinceNewMechanic: 20)),
    );

    expect(result.isBoss, isTrue);
    expect(result.difficulty, DifficultyBand.boss);
    expect(result.introducedContentId, isNull);
  });

  test('reward drought schedules a reward level', () {
    final scheduler = MechanicScheduler(testPolicy());

    final result = scheduler.schedule(
      request(profile: testProfile(levelsSinceRewardLevel: 7)),
    );

    expect(result.purpose, ExperiencePurpose.reward);
    expect(result.isRewardLevel, isTrue);
    expect(result.facets, contains(ExperienceFacet.reward));
  });

  test('sustained hard wins schedule an easy breather', () {
    final scheduler = MechanicScheduler(testPolicy());

    final result = scheduler.schedule(
      request(profile: testProfile(consecutiveHardWins: 2)),
    );

    expect(result.purpose, ExperiencePurpose.relax);
    expect(result.difficulty, DifficultyBand.easy);
  });

  test('an obstacle drought mixes in an introduced obstacle', () {
    final scheduler = MechanicScheduler(testPolicy());

    final result = scheduler.schedule(
      request(level: 16, profile: testProfile(levelsSinceObstacle: 8)),
    );

    expect(result.obstacleIds, contains('stone'));
  });

  test('an overused exact combination is rotated', () {
    final scheduler = MechanicScheduler(testPolicy());
    final repeatedSignature = buildCombinationSignature(
      mechanicIds: const {'merge', 'combo'},
      objectiveIds: const {'clear'},
      obstacleIds: const {},
    );
    final profile = testProfile(
      mechanicFrequency: const {
        'merge': 0.1,
        'combo': 0.1,
        'vine': 0.9,
        'clear': 0.1,
        'collect_leaf': 0.9,
      },
      combinationFrequency: {repeatedSignature: 2},
    );

    final result = scheduler.schedule(
      request(
        level: 16,
        profile: profile,
        introduced: const {
          'merge',
          'combo',
          'vine',
          'clear',
          'collect_leaf',
          'stone',
        },
      ),
    );

    expect(result.combinationSignature, isNot(repeatedSignature));
    expect(
      result.rationale.any((message) => message.contains('rotated')),
      isTrue,
    );
  });

  test('surprises obey catalog eligibility and deterministic seeds', () {
    final scheduler = MechanicScheduler(testPolicy(surpriseChance: 1));
    final value = request(
      level: 18,
      seed: 99,
      profile: testProfile(levelsSinceSurprise: 8),
    );

    final first = scheduler.schedule(value);
    final second = scheduler.schedule(value);

    expect(first.purpose, ExperiencePurpose.surprise);
    expect(first.surpriseId, isNotNull);
    expect(second.surpriseId, first.surpriseId);
    expect(second.combinationSignature, first.combinationSignature);
  });

  test('surprise cooldown prevents back-to-back special events', () {
    final scheduler = MechanicScheduler(testPolicy(surpriseChance: 1));

    final result = scheduler.schedule(
      request(level: 18, profile: testProfile(levelsSinceSurprise: 5)),
    );

    expect(result.surpriseId, isNull);
  });

  test('generation blocks when overdue novelty has no eligible content', () {
    final scheduler = MechanicScheduler(testPolicy());
    const exhaustedCatalog = SchedulerContentCatalog(
      content: [
        ScheduledContentDefinition(
          id: 'merge',
          kind: ScheduledContentKind.mechanic,
        ),
        ScheduledContentDefinition(
          id: 'clear',
          kind: ScheduledContentKind.objective,
        ),
      ],
    );

    final result = scheduler.schedule(
      request(
        level: 18,
        profile: testProfile(levelsSinceNewMechanic: 15),
        introduced: const {'merge', 'clear'},
        catalog: exhaustedCatalog,
      ),
    );

    expect(result.canGenerate, isFalse);
    expect(
      result.blockingReasons.any(
        (reason) => reason.contains('Novelty cadence'),
      ),
      isTrue,
    );
  });

  test('the runtime scheduler policy is loaded from data', () async {
    final policy = await MechanicSchedulerPolicyLoader.load();

    expect(policy.newContentMinimumGap, 12);
    expect(policy.newContentMaximumGap, 15);
    expect(policy.bossInterval, 25);
    expect(policy.rhythm, isNotEmpty);
    expect(policy.difficultyTuning.keys, containsAll(DifficultyBand.values));
  });
}
