import '../domain/experience_models.dart';

class PlayerExperienceTracker {
  PlayerExperienceTracker({
    PlayerExperienceHistory? history,
    this.profileWindow = 20,
    this.maximumStoredRecords = 200,
  }) : _history = history ?? PlayerExperienceHistory();

  final int profileWindow;
  final int maximumStoredRecords;
  PlayerExperienceHistory _history;

  PlayerExperienceHistory get history => _history;

  void startSession({required String sessionId, required DateTime startedAt}) {
    _history = PlayerExperienceHistory(
      records: _history.records,
      activeSessionId: sessionId,
      sessionStartedAt: startedAt,
    );
  }

  void record(LevelExperienceRecord record) {
    final next = [..._history.records, record];
    final overflow = next.length - maximumStoredRecords;
    _history = PlayerExperienceHistory(
      records: overflow > 0 ? next.sublist(overflow) : next,
      activeSessionId: _history.activeSessionId ?? record.sessionId,
      sessionStartedAt:
          _history.sessionStartedAt ??
          record.completedAt.subtract(record.completionTime),
    );
  }

  PlayerExperienceProfile buildProfile({required DateTime now}) {
    final all = _history.records;
    final recent = all.length <= profileWindow
        ? all
        : all.sublist(all.length - profileWindow);
    final successful = recent.where((record) => record.won).toList();
    final timedRecords = successful.isEmpty ? recent : successful;

    final averageCompletionMs = timedRecords.isEmpty
        ? 0.0
        : timedRecords
                  .map((record) => record.completionTime.inMilliseconds)
                  .fold<double>(0, (sum, value) => sum + value) /
              timedRecords.length;
    final averageRetries = _average(
      recent.map((record) => record.retries.toDouble()),
    );
    final comboFrequency = recent.isEmpty
        ? 0.0
        : recent.where((record) => record.comboCount > 0).length /
              recent.length;
    final boosterUsage = recent.isEmpty
        ? 0.0
        : recent.fold<int>(0, (sum, record) => sum + record.boostersUsed) /
              recent.length;
    final moveEfficiency = _average(
      recent
          .where((record) => record.won)
          .map((record) => record.moveEfficiency),
    );
    final winRate = recent.isEmpty
        ? 0.5
        : recent.where((record) => record.won).length / recent.length;
    final noBoosterWinRate = recent.isEmpty
        ? 0.5
        : recent
                  .where((record) => record.won && record.boostersUsed == 0)
                  .length /
              recent.length;

    final failStreak = _tailCount(all, (record) => !record.won);
    final winStreak = _tailCount(all, (record) => record.won);
    final consecutiveHardWins = _tailCount(
      all,
      (record) =>
          record.won &&
          (record.difficulty == DifficultyBand.hard ||
              record.difficulty == DifficultyBand.boss),
    );
    final sessionLength = _history.sessionStartedAt == null
        ? Duration.zero
        : now.difference(_history.sessionStartedAt!).isNegative
        ? Duration.zero
        : now.difference(_history.sessionStartedAt!);

    final mechanicFrequency = <String, double>{};
    for (final record in recent) {
      for (final id in {
        ...record.mechanicIds,
        ...record.objectiveIds,
        ...record.obstacleIds,
      }) {
        mechanicFrequency.update(id, (value) => value + 1, ifAbsent: () => 1);
      }
    }
    if (recent.isNotEmpty) {
      for (final entry in mechanicFrequency.entries.toList()) {
        mechanicFrequency[entry.key] = entry.value / recent.length;
      }
    }

    final combinationFrequency = <String, int>{};
    for (final record in recent) {
      combinationFrequency.update(
        record.combinationSignature,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }

    final sessionRecords = _history.activeSessionId == null
        ? const <LevelExperienceRecord>[]
        : all
              .where((record) => record.sessionId == _history.activeSessionId)
              .toList(growable: false);
    final sessionFacets = <ExperienceFacet>{
      for (final record in sessionRecords) ...record.facets,
    };

    final retryConfidence = (1 - averageRetries / 4).clamp(0.0, 1.0);
    final skill =
        winRate * 0.45 +
        retryConfidence * 0.20 +
        moveEfficiency * 0.15 +
        comboFrequency * 0.15 +
        noBoosterWinRate * 0.05;

    final repetition = mechanicFrequency.values.isEmpty
        ? 0.0
        : mechanicFrequency.values.reduce((a, b) => a > b ? a : b);
    final longAverageLevel = (averageCompletionMs / 480000).clamp(0.0, 1.0);
    final sessionFatigue = (sessionLength.inMinutes / 40).clamp(0.0, 1.0);
    final risk =
        (failStreak / 5).clamp(0.0, 1.0) * 0.35 +
        (averageRetries / 4).clamp(0.0, 1.0) * 0.20 +
        longAverageLevel * 0.10 +
        sessionFatigue * 0.15 +
        repetition * 0.10 +
        (1 - comboFrequency) * 0.10 -
        (winStreak / 8).clamp(0.0, 1.0) * 0.10;

    return PlayerExperienceProfile(
      levelsSinceNewMechanic: _levelsSince(
        all,
        (record) => record.introducedContentId != null,
      ),
      levelsSinceObstacle: _levelsSince(
        all,
        (record) => record.obstacleIds.isNotEmpty,
      ),
      levelsSinceBoss: _levelsSince(all, (record) => record.isBoss),
      levelsSinceEasyLevel: _levelsSince(
        all,
        (record) =>
            record.difficulty == DifficultyBand.easy ||
            record.difficulty == DifficultyBand.confidence,
      ),
      levelsSinceRewardLevel: _levelsSince(
        all,
        (record) => record.isRewardLevel,
      ),
      levelsSinceSurprise: _levelsSince(
        all,
        (record) => record.surpriseId != null,
      ),
      averageCompletionTime: Duration(
        milliseconds: averageCompletionMs.round(),
      ),
      averageRetries: averageRetries,
      comboFrequency: comboFrequency,
      boosterUsagePerLevel: boosterUsage,
      failStreak: failStreak,
      winStreak: winStreak,
      consecutiveHardWins: consecutiveHardWins,
      playerSkillEstimate: skill.clamp(0.0, 1.0),
      sessionLength: sessionLength,
      dropOffRisk: risk.clamp(0.0, 1.0),
      mechanicFrequency: Map.unmodifiable(mechanicFrequency),
      combinationFrequency: Map.unmodifiable(combinationFrequency),
      sessionFacets: Set.unmodifiable(sessionFacets),
      historyLength: all.length,
    );
  }
}

double _average(Iterable<double> values) {
  var count = 0;
  var total = 0.0;
  for (final value in values) {
    count++;
    total += value;
  }
  return count == 0 ? 0 : total / count;
}

int _levelsSince(
  List<LevelExperienceRecord> records,
  bool Function(LevelExperienceRecord record) predicate,
) {
  var distance = 0;
  for (final record in records.reversed) {
    if (predicate(record)) return distance;
    distance++;
  }
  return records.length;
}

int _tailCount(
  List<LevelExperienceRecord> records,
  bool Function(LevelExperienceRecord record) predicate,
) {
  var count = 0;
  for (final record in records.reversed) {
    if (!predicate(record)) break;
    count++;
  }
  return count;
}
