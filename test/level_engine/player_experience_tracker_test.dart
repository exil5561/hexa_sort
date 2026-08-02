import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/level_engine/domain/experience_models.dart';
import 'package:hexa_bloom/features/level_engine/services/player_experience_tracker.dart';

import 'level_engine_fixtures.dart';

void main() {
  test('tracks the complete recent player experience profile', () {
    final tracker = PlayerExperienceTracker()
      ..startSession(
        sessionId: 'session-a',
        startedAt: DateTime.utc(2026, 8, 1, 12),
      )
      ..record(
        testRecord(
          level: 1,
          seconds: 60,
          introducedContentId: 'merge',
          isReward: true,
          surpriseId: 'gift',
          difficulty: DifficultyBand.easy,
        ),
      )
      ..record(
        testRecord(
          level: 2,
          seconds: 120,
          retries: 0,
          difficulty: DifficultyBand.hard,
          obstacles: const {'stone'},
        ),
      )
      ..record(
        testRecord(
          level: 3,
          seconds: 180,
          retries: 1,
          difficulty: DifficultyBand.hard,
        ),
      )
      ..record(testRecord(level: 4, won: false, retries: 2, combos: 0))
      ..record(
        testRecord(
          level: 5,
          won: false,
          retries: 4,
          combos: 0,
          boosters: const {'hammer': 2},
        ),
      );

    final profile = tracker.buildProfile(now: DateTime.utc(2026, 8, 1, 12, 20));

    expect(profile.levelsSinceNewMechanic, 4);
    expect(profile.levelsSinceObstacle, 3);
    expect(profile.levelsSinceBoss, 5);
    expect(profile.levelsSinceEasyLevel, 4);
    expect(profile.levelsSinceRewardLevel, 4);
    expect(profile.levelsSinceSurprise, 4);
    expect(profile.averageCompletionTime, const Duration(minutes: 2));
    expect(profile.averageRetries, closeTo(1.4, 0.001));
    expect(profile.comboFrequency, closeTo(0.6, 0.001));
    expect(profile.boosterUsagePerLevel, closeTo(0.4, 0.001));
    expect(profile.failStreak, 2);
    expect(profile.winStreak, 0);
    expect(profile.consecutiveHardWins, 0);
    expect(profile.sessionLength, const Duration(minutes: 20));
    expect(profile.playerSkillEstimate, inInclusiveRange(0, 1));
    expect(profile.dropOffRisk, inInclusiveRange(0, 1));
    expect(profile.mechanicFrequency['merge'], 1);
  });

  test('experience history survives serialization', () {
    final history = PlayerExperienceHistory(
      records: [testRecord(level: 7, introducedContentId: 'combo')],
      activeSessionId: 'session-a',
      sessionStartedAt: DateTime.utc(2026, 8, 1, 12),
    );

    final restored = PlayerExperienceHistory.fromJson(history.toJson());

    expect(restored.activeSessionId, 'session-a');
    expect(restored.records, hasLength(1));
    expect(restored.records.single.introducedContentId, 'combo');
    expect(
      restored.records.single.combinationSignature,
      history.records.single.combinationSignature,
    );
  });
}
