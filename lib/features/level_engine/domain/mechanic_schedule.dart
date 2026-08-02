import 'experience_models.dart';

enum ScheduledContentKind { mechanic, obstacle, objective, specialTile }

class ScheduledContentDefinition {
  const ScheduledContentDefinition({
    required this.id,
    required this.kind,
    this.availableFromLevel = 1,
    this.major = false,
    this.tutorialEligible = false,
    this.introductionPriority = 100,
    this.minimumSkill = 0,
    this.noveltyWeight = 1,
    this.prerequisiteIds = const {},
    this.incompatibleIds = const {},
    this.tags = const {},
  });

  final String id;
  final ScheduledContentKind kind;
  final int availableFromLevel;
  final bool major;
  final bool tutorialEligible;
  final int introductionPriority;
  final double minimumSkill;
  final double noveltyWeight;
  final Set<String> prerequisiteIds;
  final Set<String> incompatibleIds;
  final Set<String> tags;

  bool isAvailable({
    required int levelNumber,
    required double skill,
    required Set<String> introducedIds,
  }) =>
      levelNumber >= availableFromLevel &&
      skill >= minimumSkill &&
      introducedIds.containsAll(prerequisiteIds);

  factory ScheduledContentDefinition.fromJson(Map<String, dynamic> json) =>
      ScheduledContentDefinition(
        id: json['id'] as String,
        kind: ScheduledContentKind.values.byName(json['kind'] as String),
        availableFromLevel: json['availableFromLevel'] as int? ?? 1,
        major: json['major'] as bool? ?? false,
        tutorialEligible: json['tutorialEligible'] as bool? ?? false,
        introductionPriority: json['introductionPriority'] as int? ?? 100,
        minimumSkill: (json['minimumSkill'] as num? ?? 0).toDouble(),
        noveltyWeight: (json['noveltyWeight'] as num? ?? 1).toDouble(),
        prerequisiteIds: _strings(json['prerequisiteIds']),
        incompatibleIds: _strings(json['incompatibleIds']),
        tags: _strings(json['tags']),
      );
}

class SurpriseDefinition {
  const SurpriseDefinition({
    required this.id,
    this.availableFromLevel = 1,
    this.minimumCooldown = 8,
    this.weight = 1,
    this.tags = const {},
  });

  final String id;
  final int availableFromLevel;
  final int minimumCooldown;
  final double weight;
  final Set<String> tags;

  factory SurpriseDefinition.fromJson(Map<String, dynamic> json) =>
      SurpriseDefinition(
        id: json['id'] as String,
        availableFromLevel: json['availableFromLevel'] as int? ?? 1,
        minimumCooldown: json['minimumCooldown'] as int? ?? 8,
        weight: (json['weight'] as num? ?? 1).toDouble(),
        tags: _strings(json['tags']),
      );
}

class SchedulerContentCatalog {
  const SchedulerContentCatalog({
    this.content = const [],
    this.surprises = const [],
  });

  final List<ScheduledContentDefinition> content;
  final List<SurpriseDefinition> surprises;

  factory SchedulerContentCatalog.fromJson(Map<String, dynamic> json) {
    final catalog = SchedulerContentCatalog(
      content: (json['content'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ScheduledContentDefinition.fromJson)
          .toList(growable: false),
      surprises: (json['surprises'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SurpriseDefinition.fromJson)
          .toList(growable: false),
    );
    catalog.validate();
    return catalog;
  }

  void validate() {
    final ids = <String>{};
    for (final item in content) {
      if (item.id.trim().isEmpty) {
        throw const FormatException('Scheduled content IDs cannot be empty.');
      }
      if (!ids.add(item.id)) {
        throw FormatException('Duplicate scheduled content ID: ${item.id}');
      }
      if (item.availableFromLevel < 1 ||
          item.minimumSkill < 0 ||
          item.minimumSkill > 1 ||
          item.noveltyWeight < 0) {
        throw FormatException('Invalid scheduling metadata for ${item.id}.');
      }
    }
    final surpriseIds = <String>{};
    for (final surprise in surprises) {
      if (surprise.id.trim().isEmpty ||
          !surpriseIds.add(surprise.id) ||
          surprise.availableFromLevel < 1 ||
          surprise.minimumCooldown < 0 ||
          surprise.weight <= 0) {
        throw FormatException(
          'Invalid or duplicate surprise metadata for ${surprise.id}.',
        );
      }
    }
  }
}

class RhythmBeat {
  const RhythmBeat({required this.purpose, required this.difficulty});

  final ExperiencePurpose purpose;
  final DifficultyBand difficulty;

  factory RhythmBeat.fromJson(Map<String, dynamic> json) => RhythmBeat(
    purpose: ExperiencePurpose.values.byName(json['purpose'] as String),
    difficulty: DifficultyBand.values.byName(json['difficulty'] as String),
  );
}

class DifficultyTuning {
  const DifficultyTuning({
    required this.targetCompletionRate,
    required this.favorableSpawnBias,
    required this.moveBuffer,
    required this.congestionMultiplier,
    required this.validationSafetyMultiplier,
  });

  final double targetCompletionRate;
  final double favorableSpawnBias;
  final int moveBuffer;
  final double congestionMultiplier;
  final double validationSafetyMultiplier;

  factory DifficultyTuning.fromJson(Map<String, dynamic> json) =>
      DifficultyTuning(
        targetCompletionRate: (json['targetCompletionRate'] as num).toDouble(),
        favorableSpawnBias: (json['favorableSpawnBias'] as num).toDouble(),
        moveBuffer: json['moveBuffer'] as int,
        congestionMultiplier: (json['congestionMultiplier'] as num).toDouble(),
        validationSafetyMultiplier: (json['validationSafetyMultiplier'] as num)
            .toDouble(),
      );
}

class MechanicSchedulerPolicy {
  const MechanicSchedulerPolicy({
    required this.tutorialLevelCount,
    required this.newContentMinimumGap,
    required this.newContentMaximumGap,
    required this.obstacleMaximumGap,
    required this.easyLevelMaximumGap,
    required this.rewardMaximumGap,
    required this.bossInterval,
    required this.failureConfidenceThreshold,
    required this.hardWinsBeforeBreather,
    required this.dropOffRiskThreshold,
    required this.fatigueWindow,
    required this.maximumCombinationRepeats,
    required this.surpriseChance,
    required this.sessionCoverageReviewMinutes,
    required this.rhythm,
    required this.difficultyTuning,
  });

  final int tutorialLevelCount;
  final int newContentMinimumGap;
  final int newContentMaximumGap;
  final int obstacleMaximumGap;
  final int easyLevelMaximumGap;
  final int rewardMaximumGap;
  final int bossInterval;
  final int failureConfidenceThreshold;
  final int hardWinsBeforeBreather;
  final double dropOffRiskThreshold;
  final int fatigueWindow;
  final int maximumCombinationRepeats;
  final double surpriseChance;
  final int sessionCoverageReviewMinutes;
  final List<RhythmBeat> rhythm;
  final Map<DifficultyBand, DifficultyTuning> difficultyTuning;

  factory MechanicSchedulerPolicy.fromJson(Map<String, dynamic> json) {
    final tuningJson = json['difficultyTuning'] as Map<String, dynamic>;
    final policy = MechanicSchedulerPolicy(
      tutorialLevelCount: json['tutorialLevelCount'] as int,
      newContentMinimumGap: json['newContentMinimumGap'] as int,
      newContentMaximumGap: json['newContentMaximumGap'] as int,
      obstacleMaximumGap: json['obstacleMaximumGap'] as int,
      easyLevelMaximumGap: json['easyLevelMaximumGap'] as int,
      rewardMaximumGap: json['rewardMaximumGap'] as int,
      bossInterval: json['bossInterval'] as int,
      failureConfidenceThreshold: json['failureConfidenceThreshold'] as int,
      hardWinsBeforeBreather: json['hardWinsBeforeBreather'] as int,
      dropOffRiskThreshold: (json['dropOffRiskThreshold'] as num).toDouble(),
      fatigueWindow: json['fatigueWindow'] as int,
      maximumCombinationRepeats: json['maximumCombinationRepeats'] as int,
      surpriseChance: (json['surpriseChance'] as num).toDouble(),
      sessionCoverageReviewMinutes: json['sessionCoverageReviewMinutes'] as int,
      rhythm: (json['rhythm'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(RhythmBeat.fromJson)
          .toList(growable: false),
      difficultyTuning: {
        for (final band in DifficultyBand.values)
          band: DifficultyTuning.fromJson(
            tuningJson[band.name] as Map<String, dynamic>,
          ),
      },
    );
    policy.validate();
    return policy;
  }

  void validate() {
    if (tutorialLevelCount < 0 ||
        newContentMinimumGap < 1 ||
        newContentMaximumGap < newContentMinimumGap ||
        obstacleMaximumGap < 1 ||
        easyLevelMaximumGap < 1 ||
        rewardMaximumGap < 1 ||
        bossInterval < 0 ||
        failureConfidenceThreshold < 1 ||
        hardWinsBeforeBreather < 1 ||
        dropOffRiskThreshold < 0 ||
        dropOffRiskThreshold > 1 ||
        fatigueWindow < 1 ||
        maximumCombinationRepeats < 1 ||
        surpriseChance < 0 ||
        surpriseChance > 1 ||
        sessionCoverageReviewMinutes < 0 ||
        rhythm.isEmpty ||
        difficultyTuning.length != DifficultyBand.values.length) {
      throw const FormatException('Invalid MECHANIC_SCHEDULER policy.');
    }
  }
}

class MechanicScheduleRequest {
  const MechanicScheduleRequest({
    required this.nextLevelNumber,
    required this.worldId,
    required this.seed,
    required this.profile,
    required this.history,
    required this.introducedContentIds,
    required this.catalog,
  });

  final int nextLevelNumber;
  final String worldId;
  final int seed;
  final PlayerExperienceProfile profile;
  final PlayerExperienceHistory history;
  final Set<String> introducedContentIds;
  final SchedulerContentCatalog catalog;
}

class GenerationAssist {
  const GenerationAssist({
    required this.targetCompletionRate,
    required this.favorableSpawnBias,
    required this.moveBuffer,
    required this.congestionMultiplier,
    required this.validationSafetyMultiplier,
  });

  final double targetCompletionRate;
  final double favorableSpawnBias;
  final int moveBuffer;
  final double congestionMultiplier;
  final double validationSafetyMultiplier;
}

class ScheduledExperience {
  const ScheduledExperience({
    required this.levelNumber,
    required this.worldId,
    required this.seed,
    required this.purpose,
    required this.difficulty,
    required this.facets,
    required this.mechanicIds,
    required this.objectiveIds,
    required this.obstacleIds,
    required this.isBoss,
    required this.isRewardLevel,
    required this.assist,
    required this.rationale,
    this.blockingReasons = const [],
    this.introducedContentId,
    this.surpriseId,
  });

  final int levelNumber;
  final String worldId;
  final int seed;
  final ExperiencePurpose purpose;
  final DifficultyBand difficulty;
  final Set<ExperienceFacet> facets;
  final Set<String> mechanicIds;
  final Set<String> objectiveIds;
  final Set<String> obstacleIds;
  final bool isBoss;
  final bool isRewardLevel;
  final String? introducedContentId;
  final String? surpriseId;
  final GenerationAssist assist;
  final List<String> rationale;
  final List<String> blockingReasons;

  bool get canGenerate => blockingReasons.isEmpty;

  String get combinationSignature => buildCombinationSignature(
    mechanicIds: mechanicIds,
    objectiveIds: objectiveIds,
    obstacleIds: obstacleIds,
  );
}

Set<String> _strings(Object? raw) =>
    (raw as List<dynamic>? ?? const []).whereType<String>().toSet();
