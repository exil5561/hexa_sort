enum ExperiencePurpose {
  teach,
  practice,
  challenge,
  reward,
  relax,
  surprise,
  celebrate,
  introduce,
  master,
  combine,
}

enum DifficultyBand { confidence, easy, medium, hard, boss }

enum ExperienceFacet {
  learning,
  success,
  challenge,
  reward,
  surprise,
  celebration,
  relaxation,
  curiosity,
}

class LevelExperienceRecord {
  LevelExperienceRecord({
    required this.levelId,
    required this.levelNumber,
    required this.sessionId,
    required this.completedAt,
    required this.completionTime,
    required this.won,
    required this.retries,
    required this.comboCount,
    required this.movesUsed,
    required this.purpose,
    required this.difficulty,
    this.moveLimit,
    this.boosterUsage = const {},
    this.mechanicIds = const {},
    this.objectiveIds = const {},
    this.obstacleIds = const {},
    this.introducedContentId,
    this.isBoss = false,
    this.isRewardLevel = false,
    this.surpriseId,
    this.facets = const {},
    this.trayBatches = 0,
    this.maximumBoardOccupancy = 0,
    this.immediateMergePlacements = 0,
    this.rescueStacksGenerated = 0,
    this.totalStacksGenerated = 0,
    this.failureReason,
    this.objectiveCompletion = 0,
  });

  final String levelId;
  final int levelNumber;
  final String sessionId;
  final DateTime completedAt;
  final Duration completionTime;
  final bool won;
  final int retries;
  final int comboCount;
  final int movesUsed;
  final int? moveLimit;
  final Map<String, int> boosterUsage;
  final ExperiencePurpose purpose;
  final DifficultyBand difficulty;
  final Set<String> mechanicIds;
  final Set<String> objectiveIds;
  final Set<String> obstacleIds;
  final String? introducedContentId;
  final bool isBoss;
  final bool isRewardLevel;
  final String? surpriseId;
  final Set<ExperienceFacet> facets;
  final int trayBatches;
  final int maximumBoardOccupancy;
  final int immediateMergePlacements;
  final int rescueStacksGenerated;
  final int totalStacksGenerated;
  final String? failureReason;
  final double objectiveCompletion;

  int get boostersUsed =>
      boosterUsage.values.fold(0, (sum, value) => sum + value);

  double get moveEfficiency {
    final limit = moveLimit;
    if (limit == null || limit <= 0) return won ? 0.75 : 0.25;
    return (1 - (movesUsed / limit)).clamp(0.0, 1.0);
  }

  String get combinationSignature => buildCombinationSignature(
    mechanicIds: mechanicIds,
    objectiveIds: objectiveIds,
    obstacleIds: obstacleIds,
  );

  Map<String, dynamic> toJson() => {
    'levelId': levelId,
    'levelNumber': levelNumber,
    'sessionId': sessionId,
    'completedAt': completedAt.toUtc().toIso8601String(),
    'completionTimeMs': completionTime.inMilliseconds,
    'won': won,
    'retries': retries,
    'comboCount': comboCount,
    'movesUsed': movesUsed,
    'moveLimit': moveLimit,
    'boosterUsage': boosterUsage,
    'purpose': purpose.name,
    'difficulty': difficulty.name,
    'mechanicIds': mechanicIds.toList(growable: false),
    'objectiveIds': objectiveIds.toList(growable: false),
    'obstacleIds': obstacleIds.toList(growable: false),
    'introducedContentId': introducedContentId,
    'isBoss': isBoss,
    'isRewardLevel': isRewardLevel,
    'surpriseId': surpriseId,
    'facets': facets.map((value) => value.name).toList(growable: false),
    'trayBatches': trayBatches,
    'maximumBoardOccupancy': maximumBoardOccupancy,
    'immediateMergePlacements': immediateMergePlacements,
    'rescueStacksGenerated': rescueStacksGenerated,
    'totalStacksGenerated': totalStacksGenerated,
    'failureReason': failureReason,
    'objectiveCompletion': objectiveCompletion,
  };

  factory LevelExperienceRecord.fromJson(Map<String, dynamic> json) =>
      LevelExperienceRecord(
        levelId: json['levelId'] as String,
        levelNumber: json['levelNumber'] as int,
        sessionId: json['sessionId'] as String,
        completedAt: DateTime.parse(json['completedAt'] as String).toLocal(),
        completionTime: Duration(
          milliseconds: json['completionTimeMs'] as int? ?? 0,
        ),
        won: json['won'] as bool? ?? false,
        retries: json['retries'] as int? ?? 0,
        comboCount: json['comboCount'] as int? ?? 0,
        movesUsed: json['movesUsed'] as int? ?? 0,
        moveLimit: json['moveLimit'] as int?,
        boosterUsage: _intMap(json['boosterUsage']),
        purpose: _enumByName(
          ExperiencePurpose.values,
          json['purpose'] as String?,
          ExperiencePurpose.practice,
        ),
        difficulty: _enumByName(
          DifficultyBand.values,
          json['difficulty'] as String?,
          DifficultyBand.medium,
        ),
        mechanicIds: _stringSet(json['mechanicIds']),
        objectiveIds: _stringSet(json['objectiveIds']),
        obstacleIds: _stringSet(json['obstacleIds']),
        introducedContentId: json['introducedContentId'] as String?,
        isBoss: json['isBoss'] as bool? ?? false,
        isRewardLevel: json['isRewardLevel'] as bool? ?? false,
        surpriseId: json['surpriseId'] as String?,
        facets: _enumSet(ExperienceFacet.values, json['facets']),
        trayBatches: json['trayBatches'] as int? ?? 0,
        maximumBoardOccupancy: json['maximumBoardOccupancy'] as int? ?? 0,
        immediateMergePlacements: json['immediateMergePlacements'] as int? ?? 0,
        rescueStacksGenerated: json['rescueStacksGenerated'] as int? ?? 0,
        totalStacksGenerated: json['totalStacksGenerated'] as int? ?? 0,
        failureReason: json['failureReason'] as String?,
        objectiveCompletion: (json['objectiveCompletion'] as num? ?? 0)
            .toDouble(),
      );
}

class PlayerExperienceHistory {
  PlayerExperienceHistory({
    this.records = const [],
    this.activeSessionId,
    this.sessionStartedAt,
  });

  final List<LevelExperienceRecord> records;
  final String? activeSessionId;
  final DateTime? sessionStartedAt;

  PlayerExperienceHistory copyWith({
    List<LevelExperienceRecord>? records,
    String? activeSessionId,
    DateTime? sessionStartedAt,
  }) => PlayerExperienceHistory(
    records: records ?? this.records,
    activeSessionId: activeSessionId ?? this.activeSessionId,
    sessionStartedAt: sessionStartedAt ?? this.sessionStartedAt,
  );

  Map<String, dynamic> toJson() => {
    'records': records.map((record) => record.toJson()).toList(growable: false),
    'activeSessionId': activeSessionId,
    'sessionStartedAt': sessionStartedAt?.toUtc().toIso8601String(),
  };

  factory PlayerExperienceHistory.fromJson(Map<String, dynamic> json) =>
      PlayerExperienceHistory(
        records: (json['records'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(LevelExperienceRecord.fromJson)
            .toList(growable: false),
        activeSessionId: json['activeSessionId'] as String?,
        sessionStartedAt: json['sessionStartedAt'] == null
            ? null
            : DateTime.parse(json['sessionStartedAt'] as String).toLocal(),
      );
}

class PlayerExperienceProfile {
  const PlayerExperienceProfile({
    required this.levelsSinceNewMechanic,
    required this.levelsSinceObstacle,
    required this.levelsSinceBoss,
    required this.levelsSinceEasyLevel,
    required this.levelsSinceRewardLevel,
    required this.levelsSinceSurprise,
    required this.averageCompletionTime,
    required this.averageRetries,
    required this.comboFrequency,
    required this.boosterUsagePerLevel,
    required this.failStreak,
    required this.winStreak,
    required this.consecutiveHardWins,
    required this.playerSkillEstimate,
    required this.sessionLength,
    required this.dropOffRisk,
    required this.mechanicFrequency,
    required this.combinationFrequency,
    required this.sessionFacets,
    required this.historyLength,
  });

  final int levelsSinceNewMechanic;
  final int levelsSinceObstacle;
  final int levelsSinceBoss;
  final int levelsSinceEasyLevel;
  final int levelsSinceRewardLevel;
  final int levelsSinceSurprise;
  final Duration averageCompletionTime;
  final double averageRetries;
  final double comboFrequency;
  final double boosterUsagePerLevel;
  final int failStreak;
  final int winStreak;
  final int consecutiveHardWins;
  final double playerSkillEstimate;
  final Duration sessionLength;
  final double dropOffRisk;
  final Map<String, double> mechanicFrequency;
  final Map<String, int> combinationFrequency;
  final Set<ExperienceFacet> sessionFacets;
  final int historyLength;
}

String buildCombinationSignature({
  required Iterable<String> mechanicIds,
  required Iterable<String> objectiveIds,
  required Iterable<String> obstacleIds,
}) {
  String part(String prefix, Iterable<String> values) {
    final sorted = values.toList()..sort();
    return '$prefix:${sorted.join(',')}';
  }

  return [
    part('m', mechanicIds),
    part('o', objectiveIds),
    part('x', obstacleIds),
  ].join('|');
}

T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  if (name == null) return fallback;
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}

Set<T> _enumSet<T extends Enum>(List<T> values, Object? raw) {
  final names = _stringSet(raw);
  return values.where((value) => names.contains(value.name)).toSet();
}

Set<String> _stringSet(Object? raw) =>
    (raw as List<dynamic>? ?? const []).whereType<String>().toSet();

Map<String, int> _intMap(Object? raw) =>
    (raw as Map<String, dynamic>? ?? const {}).map(
      (key, value) => MapEntry(key, value as int),
    );
