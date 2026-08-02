import 'dart:math';

import '../domain/experience_models.dart';
import '../domain/mechanic_schedule.dart';

class MechanicScheduler {
  const MechanicScheduler(this.policy);

  final MechanicSchedulerPolicy policy;

  ScheduledExperience schedule(MechanicScheduleRequest request) {
    policy.validate();
    request.catalog.validate();
    if (policy.rhythm.isEmpty) {
      throw StateError('MECHANIC_SCHEDULER requires at least one rhythm beat.');
    }
    final random = Random(request.seed);
    final rationale = <String>[];
    final blockingReasons = <String>[];
    final rhythm =
        policy.rhythm[(request.nextLevelNumber - 1) % policy.rhythm.length];
    var purpose = rhythm.purpose;
    var difficulty = rhythm.difficulty;
    var isBoss = false;
    var isRewardLevel = false;
    String? introducedContentId;
    String? surpriseId;

    final eligibleNewContent = _eligibleNewContent(request);
    final tutorialCandidate = eligibleNewContent
        .where((content) => content.tutorialEligible)
        .firstOrNull;
    final tutorialLevel = request.nextLevelNumber <= policy.tutorialLevelCount;
    final bossDue =
        policy.bossInterval > 0 &&
        request.nextLevelNumber % policy.bossInterval == 0;
    final previous = request.history.records.lastOrNull;

    if (!tutorialLevel &&
        request.profile.levelsSinceNewMechanic >= policy.newContentMaximumGap &&
        eligibleNewContent.isEmpty) {
      blockingReasons.add(
        'Novelty cadence is overdue, but the active world catalog has no '
        'eligible new content. Generation must wait for a valid unlock.',
      );
    }

    if (tutorialLevel) {
      difficulty = DifficultyBand.easy;
      if (tutorialCandidate != null) {
        purpose = ExperiencePurpose.teach;
        introducedContentId = tutorialCandidate.id;
        rationale.add(
          'Tutorial pacing introduces exactly one tutorial-eligible concept.',
        );
      } else {
        purpose = ExperiencePurpose.practice;
        rationale.add(
          'Tutorial pacing reinforces already introduced concepts.',
        );
      }
    } else if (bossDue) {
      purpose = ExperiencePurpose.challenge;
      difficulty = DifficultyBand.boss;
      isBoss = true;
      rationale.add(
        'Boss cadence is due at level ${request.nextLevelNumber}; no new '
        'major concept is introduced on the same level.',
      );
    } else if (request.profile.failStreak >=
            policy.failureConfidenceThreshold ||
        request.profile.dropOffRisk >= policy.dropOffRiskThreshold) {
      purpose = ExperiencePurpose.relax;
      difficulty = DifficultyBand.confidence;
      rationale.add(
        'A confidence-building level responds to the current failure/risk '
        'signal without changing the rules.',
      );
    } else if (previous != null && previous.isBoss && previous.won) {
      purpose = ExperiencePurpose.celebrate;
      difficulty = DifficultyBand.easy;
      isRewardLevel = true;
      rationale.add('A completed boss is followed by celebration and reward.');
    } else if (_shouldIntroduce(request, rhythm) &&
        eligibleNewContent.isNotEmpty) {
      purpose = ExperiencePurpose.introduce;
      difficulty = DifficultyBand.easy;
      introducedContentId = eligibleNewContent.first.id;
      rationale.add(
        'New content is due after ${request.profile.levelsSinceNewMechanic} '
        'levels without an introduction.',
      );
    } else if (request.profile.levelsSinceRewardLevel >=
        policy.rewardMaximumGap) {
      purpose = ExperiencePurpose.reward;
      difficulty = DifficultyBand.easy;
      isRewardLevel = true;
      rationale.add('Reward drought reached the configured maximum gap.');
    } else if (request.profile.consecutiveHardWins >=
            policy.hardWinsBeforeBreather ||
        request.profile.levelsSinceEasyLevel >= policy.easyLevelMaximumGap) {
      purpose = ExperiencePurpose.relax;
      difficulty = DifficultyBand.easy;
      rationale.add(
        'A breather follows sustained challenge or an easy-level gap.',
      );
    } else {
      final coveragePurpose = _sessionCoveragePurpose(request.profile);
      if (coveragePurpose != null) {
        purpose = coveragePurpose;
        difficulty = _coverageDifficulty(coveragePurpose);
        rationale.add(
          'Session coverage prioritizes a missing player-experience facet.',
        );
      } else {
        rationale.add('The configured cinematic rhythm supplies this beat.');
      }
    }

    if (purpose == ExperiencePurpose.reward ||
        purpose == ExperiencePurpose.celebrate) {
      isRewardLevel = true;
    }

    final surprise = _chooseSurprise(
      request,
      random,
      canSchedule:
          !tutorialLevel &&
          !isBoss &&
          introducedContentId == null &&
          difficulty != DifficultyBand.confidence,
      force: purpose == ExperiencePurpose.surprise,
    );
    if (surprise != null) {
      purpose = ExperiencePurpose.surprise;
      if (difficulty == DifficultyBand.hard) {
        difficulty = DifficultyBand.medium;
      }
      surpriseId = surprise.id;
      isRewardLevel = surprise.tags.contains('reward');
      rationale.add(
        'A cooldown-safe surprise was selected from the world content catalog.',
      );
    }

    final selection = _selectContent(
      request: request,
      introducedContentId: introducedContentId,
      purpose: purpose,
      difficulty: difficulty,
      random: random,
      rationale: rationale,
      blockingReasons: blockingReasons,
    );
    final facets = _facetsFor(
      purpose,
      difficulty: difficulty,
      isRewardLevel: isRewardLevel,
      hasSurprise: surpriseId != null,
    );
    final assist = _buildAssist(
      difficulty,
      highRisk: request.profile.dropOffRisk >= policy.dropOffRiskThreshold,
    );

    return ScheduledExperience(
      levelNumber: request.nextLevelNumber,
      worldId: request.worldId,
      seed: request.seed,
      purpose: purpose,
      difficulty: difficulty,
      facets: Set.unmodifiable(facets),
      mechanicIds: Set.unmodifiable(selection.mechanicIds),
      objectiveIds: Set.unmodifiable(selection.objectiveIds),
      obstacleIds: Set.unmodifiable(selection.obstacleIds),
      isBoss: isBoss,
      isRewardLevel: isRewardLevel,
      introducedContentId: introducedContentId,
      surpriseId: surpriseId,
      assist: assist,
      rationale: List.unmodifiable(rationale),
      blockingReasons: List.unmodifiable(blockingReasons),
    );
  }

  bool _shouldIntroduce(MechanicScheduleRequest request, RhythmBeat rhythm) {
    final gap = request.profile.levelsSinceNewMechanic;
    if (gap >= policy.newContentMaximumGap) return true;
    return gap >= policy.newContentMinimumGap &&
        rhythm.purpose == ExperiencePurpose.introduce;
  }

  List<ScheduledContentDefinition> _eligibleNewContent(
    MechanicScheduleRequest request,
  ) {
    final values = request.catalog.content.where((content) {
      return !request.introducedContentIds.contains(content.id) &&
          content.isAvailable(
            levelNumber: request.nextLevelNumber,
            skill: request.profile.playerSkillEstimate,
            introducedIds: request.introducedContentIds,
          );
    }).toList();
    values.sort((a, b) {
      final byPriority = a.introductionPriority.compareTo(
        b.introductionPriority,
      );
      if (byPriority != 0) return byPriority;
      final byLevel = a.availableFromLevel.compareTo(b.availableFromLevel);
      if (byLevel != 0) return byLevel;
      return a.id.compareTo(b.id);
    });
    return values;
  }

  SurpriseDefinition? _chooseSurprise(
    MechanicScheduleRequest request,
    Random random, {
    required bool canSchedule,
    required bool force,
  }) {
    if (!canSchedule) return null;
    final eligible = request.catalog.surprises.where((surprise) {
      return request.nextLevelNumber >= surprise.availableFromLevel &&
          request.profile.levelsSinceSurprise >= surprise.minimumCooldown;
    }).toList();
    if (eligible.isEmpty) return null;
    if (!force && random.nextDouble() >= policy.surpriseChance) return null;

    final recentSurprises = request.history.records.reversed
        .map((record) => record.surpriseId)
        .whereType<String>()
        .take(3)
        .toSet();
    final fresh = eligible
        .where((surprise) => !recentSurprises.contains(surprise.id))
        .toList();
    final pool = fresh.isEmpty ? eligible : fresh;
    final totalWeight = pool.fold<double>(0, (sum, item) => sum + item.weight);
    var cursor = random.nextDouble() * totalWeight;
    for (final surprise in pool) {
      cursor -= surprise.weight;
      if (cursor <= 0) return surprise;
    }
    return pool.last;
  }

  _ContentSelection _selectContent({
    required MechanicScheduleRequest request,
    required String? introducedContentId,
    required ExperiencePurpose purpose,
    required DifficultyBand difficulty,
    required Random random,
    required List<String> rationale,
    required List<String> blockingReasons,
  }) {
    final mechanics = <String>{};
    final objectives = <String>{};
    final obstacles = <String>{};
    final definitions = {
      for (final item in request.catalog.content) item.id: item,
    };

    void add(ScheduledContentDefinition item) {
      switch (item.kind) {
        case ScheduledContentKind.mechanic:
        case ScheduledContentKind.specialTile:
          mechanics.add(item.id);
        case ScheduledContentKind.objective:
          objectives.add(item.id);
        case ScheduledContentKind.obstacle:
          obstacles.add(item.id);
      }
    }

    final introduced = introducedContentId == null
        ? null
        : definitions[introducedContentId];
    if (introduced != null) add(introduced);

    final familiar = request.catalog.content.where((item) {
      return request.introducedContentIds.contains(item.id) &&
          item.isAvailable(
            levelNumber: request.nextLevelNumber,
            skill: request.profile.playerSkillEstimate,
            introducedIds: request.introducedContentIds,
          );
    }).toList();

    int mechanicTarget() => switch (difficulty) {
      DifficultyBand.confidence || DifficultyBand.easy => 1,
      DifficultyBand.medium || DifficultyBand.hard => 2,
      DifficultyBand.boss => 3,
    };
    int objectiveTarget() => switch (difficulty) {
      DifficultyBand.confidence ||
      DifficultyBand.easy ||
      DifficultyBand.medium => 1,
      DifficultyBand.hard || DifficultyBand.boss => 2,
    };
    final wantsObstacle =
        introduced?.kind == ScheduledContentKind.obstacle ||
        difficulty == DifficultyBand.hard ||
        difficulty == DifficultyBand.boss ||
        (request.profile.levelsSinceObstacle >= policy.obstacleMaximumGap &&
            purpose != ExperiencePurpose.teach &&
            purpose != ExperiencePurpose.relax &&
            purpose != ExperiencePurpose.reward &&
            purpose != ExperiencePurpose.celebrate);
    final obstacleTarget = difficulty == DifficultyBand.boss
        ? 2
        : wantsObstacle
        ? 1
        : 0;

    _fillKind(
      kind: ScheduledContentKind.mechanic,
      alternateKind: ScheduledContentKind.specialTile,
      target: mechanicTarget(),
      destination: mechanics,
      candidates: familiar,
      selectedIds: () => {...mechanics, ...objectives, ...obstacles},
      definitions: definitions,
      request: request,
      random: random,
    );
    _fillKind(
      kind: ScheduledContentKind.objective,
      target: objectiveTarget(),
      destination: objectives,
      candidates: familiar,
      selectedIds: () => {...mechanics, ...objectives, ...obstacles},
      definitions: definitions,
      request: request,
      random: random,
    );
    _fillKind(
      kind: ScheduledContentKind.obstacle,
      target: obstacleTarget,
      destination: obstacles,
      candidates: familiar,
      selectedIds: () => {...mechanics, ...objectives, ...obstacles},
      definitions: definitions,
      request: request,
      random: random,
    );

    final selection = _ContentSelection(mechanics, objectives, obstacles);
    if (_combinationOverused(selection, request.profile)) {
      final rotated = _rotateCombination(
        selection: selection,
        candidates: familiar,
        definitions: definitions,
        protectedId: introducedContentId,
        request: request,
        random: random,
      );
      if (rotated) {
        rationale.add(
          'An overused mechanic combination was rotated to reduce fatigue.',
        );
      } else {
        blockingReasons.add(
          'The recent mechanic combination reached its repeat limit and the '
          'active catalog has no compatible alternate. Generation is blocked.',
        );
      }
    }
    return selection;
  }

  void _fillKind({
    required ScheduledContentKind kind,
    ScheduledContentKind? alternateKind,
    required int target,
    required Set<String> destination,
    required List<ScheduledContentDefinition> candidates,
    required Set<String> Function() selectedIds,
    required Map<String, ScheduledContentDefinition> definitions,
    required MechanicScheduleRequest request,
    required Random random,
  }) {
    if (destination.length >= target) return;
    final ranked = _rankByFatigue(
      candidates.where(
        (item) => item.kind == kind || item.kind == alternateKind,
      ),
      request,
      random,
    );
    for (final candidate in ranked) {
      if (destination.length >= target) break;
      if (destination.contains(candidate.id)) continue;
      if (!_compatible(candidate, selectedIds(), definitions)) continue;
      destination.add(candidate.id);
    }
  }

  List<ScheduledContentDefinition> _rankByFatigue(
    Iterable<ScheduledContentDefinition> values,
    MechanicScheduleRequest request,
    Random random,
  ) {
    final scored = <(ScheduledContentDefinition, double)>[];
    for (final value in values) {
      var score = request.profile.mechanicFrequency[value.id] ?? 0;
      var recencyIndex = 0;
      final window = max(1, policy.fatigueWindow);
      for (final record in request.history.records.reversed.take(window)) {
        if ({
          ...record.mechanicIds,
          ...record.objectiveIds,
          ...record.obstacleIds,
        }.contains(value.id)) {
          score += (window - recencyIndex) / window * 0.6;
        }
        recencyIndex++;
      }
      score -= value.noveltyWeight * 0.05;
      score += random.nextDouble() * 0.001;
      scored.add((value, score));
    }
    scored.sort((a, b) {
      final byScore = a.$2.compareTo(b.$2);
      return byScore != 0 ? byScore : a.$1.id.compareTo(b.$1.id);
    });
    return scored.map((entry) => entry.$1).toList(growable: false);
  }

  bool _compatible(
    ScheduledContentDefinition candidate,
    Set<String> selectedIds,
    Map<String, ScheduledContentDefinition> definitions,
  ) {
    if (candidate.incompatibleIds.any(selectedIds.contains)) return false;
    for (final selectedId in selectedIds) {
      if (definitions[selectedId]?.incompatibleIds.contains(candidate.id) ??
          false) {
        return false;
      }
    }
    return true;
  }

  bool _combinationOverused(
    _ContentSelection selection,
    PlayerExperienceProfile profile,
  ) {
    final signature = buildCombinationSignature(
      mechanicIds: selection.mechanicIds,
      objectiveIds: selection.objectiveIds,
      obstacleIds: selection.obstacleIds,
    );
    return (profile.combinationFrequency[signature] ?? 0) >=
        policy.maximumCombinationRepeats;
  }

  bool _rotateCombination({
    required _ContentSelection selection,
    required List<ScheduledContentDefinition> candidates,
    required Map<String, ScheduledContentDefinition> definitions,
    required String? protectedId,
    required MechanicScheduleRequest request,
    required Random random,
  }) {
    final ranked = _rankByFatigue(candidates, request, random);
    for (final destination in [
      selection.obstacleIds,
      selection.objectiveIds,
      selection.mechanicIds,
    ]) {
      final replaceable = destination
          .where((id) => id != protectedId)
          .toList(growable: false);
      for (final oldId in replaceable) {
        final oldKind = definitions[oldId]!.kind;
        for (final candidate in ranked.where((item) => item.kind == oldKind)) {
          if (destination.contains(candidate.id)) continue;
          final otherIds = {
            ...selection.mechanicIds,
            ...selection.objectiveIds,
            ...selection.obstacleIds,
          }..remove(oldId);
          if (!_compatible(candidate, otherIds, definitions)) continue;
          destination
            ..remove(oldId)
            ..add(candidate.id);
          if (!_combinationOverused(selection, request.profile)) return true;
          destination
            ..remove(candidate.id)
            ..add(oldId);
        }
      }
    }
    return false;
  }

  ExperiencePurpose? _sessionCoveragePurpose(PlayerExperienceProfile profile) {
    if (profile.sessionLength.inMinutes < policy.sessionCoverageReviewMinutes) {
      return null;
    }
    final missing = ExperienceFacet.values
        .where((facet) => !profile.sessionFacets.contains(facet))
        .toSet();
    for (final facet in const [
      ExperienceFacet.relaxation,
      ExperienceFacet.reward,
      ExperienceFacet.challenge,
      ExperienceFacet.learning,
      ExperienceFacet.surprise,
      ExperienceFacet.celebration,
      ExperienceFacet.curiosity,
      ExperienceFacet.success,
    ]) {
      if (!missing.contains(facet)) continue;
      return switch (facet) {
        ExperienceFacet.relaxation => ExperiencePurpose.relax,
        ExperienceFacet.reward => ExperiencePurpose.reward,
        ExperienceFacet.challenge => ExperiencePurpose.challenge,
        ExperienceFacet.learning => ExperiencePurpose.practice,
        ExperienceFacet.surprise => ExperiencePurpose.surprise,
        ExperienceFacet.celebration => ExperiencePurpose.celebrate,
        ExperienceFacet.curiosity => ExperiencePurpose.combine,
        ExperienceFacet.success => ExperiencePurpose.practice,
      };
    }
    return null;
  }

  DifficultyBand _coverageDifficulty(ExperiencePurpose purpose) =>
      switch (purpose) {
        ExperiencePurpose.challenge ||
        ExperiencePurpose.master => DifficultyBand.hard,
        ExperiencePurpose.combine => DifficultyBand.medium,
        _ => DifficultyBand.easy,
      };

  Set<ExperienceFacet> _facetsFor(
    ExperiencePurpose purpose, {
    required DifficultyBand difficulty,
    required bool isRewardLevel,
    required bool hasSurprise,
  }) {
    final facets = switch (purpose) {
      ExperiencePurpose.teach || ExperiencePurpose.introduce => {
        ExperienceFacet.learning,
        ExperienceFacet.curiosity,
      },
      ExperiencePurpose.practice => {
        ExperienceFacet.learning,
        ExperienceFacet.success,
      },
      ExperiencePurpose.challenge => {
        ExperienceFacet.challenge,
        ExperienceFacet.curiosity,
      },
      ExperiencePurpose.reward => {
        ExperienceFacet.reward,
        ExperienceFacet.success,
      },
      ExperiencePurpose.relax => {
        ExperienceFacet.relaxation,
        ExperienceFacet.success,
      },
      ExperiencePurpose.surprise => {
        ExperienceFacet.surprise,
        ExperienceFacet.curiosity,
      },
      ExperiencePurpose.celebrate => {
        ExperienceFacet.celebration,
        ExperienceFacet.reward,
        ExperienceFacet.success,
      },
      ExperiencePurpose.master => {
        ExperienceFacet.challenge,
        ExperienceFacet.success,
      },
      ExperiencePurpose.combine => {
        ExperienceFacet.learning,
        ExperienceFacet.challenge,
        ExperienceFacet.curiosity,
      },
    };
    if (difficulty == DifficultyBand.easy ||
        difficulty == DifficultyBand.confidence) {
      facets.add(ExperienceFacet.success);
    }
    if (isRewardLevel) facets.add(ExperienceFacet.reward);
    if (hasSurprise) facets.add(ExperienceFacet.surprise);
    return facets;
  }

  GenerationAssist _buildAssist(
    DifficultyBand difficulty, {
    required bool highRisk,
  }) {
    final tuning = policy.difficultyTuning[difficulty];
    if (tuning == null) {
      throw StateError('Missing difficulty tuning for ${difficulty.name}.');
    }
    if (!highRisk || difficulty == DifficultyBand.confidence) {
      return GenerationAssist(
        targetCompletionRate: tuning.targetCompletionRate,
        favorableSpawnBias: tuning.favorableSpawnBias,
        moveBuffer: tuning.moveBuffer,
        congestionMultiplier: tuning.congestionMultiplier,
        validationSafetyMultiplier: tuning.validationSafetyMultiplier,
      );
    }
    final confidence = policy.difficultyTuning[DifficultyBand.confidence]!;
    return GenerationAssist(
      targetCompletionRate: (tuning.targetCompletionRate + 0.08).clamp(
        0.0,
        0.92,
      ),
      favorableSpawnBias:
          (tuning.favorableSpawnBias + confidence.favorableSpawnBias * 0.5)
              .clamp(0.0, confidence.favorableSpawnBias),
      moveBuffer: tuning.moveBuffer + 1,
      congestionMultiplier: min(tuning.congestionMultiplier, 0.92).toDouble(),
      validationSafetyMultiplier: max(
        tuning.validationSafetyMultiplier,
        1.12,
      ).toDouble(),
    );
  }
}

class _ContentSelection {
  const _ContentSelection(
    this.mechanicIds,
    this.objectiveIds,
    this.obstacleIds,
  );

  final Set<String> mechanicIds;
  final Set<String> objectiveIds;
  final Set<String> obstacleIds;
}
