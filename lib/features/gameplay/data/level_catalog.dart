import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../core/storage/save_game_repository.dart';
import '../../level_engine/data/mechanic_scheduler_policy_loader.dart';
import '../../level_engine/data/scheduler_content_catalog_loader.dart';
import '../../level_engine/domain/experience_models.dart';
import '../../level_engine/domain/level_recipe.dart';
import '../../level_engine/domain/level_validation.dart';
import '../../level_engine/domain/mechanic_schedule.dart';
import '../../level_engine/services/level_generator.dart';
import '../../level_engine/services/level_validator.dart';
import '../../level_engine/services/mechanic_scheduler.dart';
import '../../level_engine/services/player_experience_tracker.dart';
import '../../level_engine/services/phase6_level_calibrator.dart';
import '../../worlds/data/world_catalog.dart';
import '../../worlds/domain/world_definition.dart';
import '../../worlds/services/world_progression_controller.dart';
import '../domain/level_definition.dart';

class LevelCatalog extends ChangeNotifier {
  LevelCatalog._(
    List<LevelDefinition> levels,
    Map<int, LevelValidationResult> validations,
    this._policy,
    this._content,
    this.worlds,
    this._repository,
    List<Map<String, dynamic>> generationLog,
  ) : _levels = levels,
      _validationResults = validations,
      _worldProgression = WorldProgressionController(worlds),
      _generationLog = generationLog;

  final List<LevelDefinition> _levels;
  final Map<int, LevelValidationResult> _validationResults;
  final MechanicSchedulerPolicy _policy;
  final SchedulerContentCatalog _content;
  final SaveGameRepository? _repository;
  final WorldProgressionController _worldProgression;
  final List<Map<String, dynamic>> _generationLog;
  final List<WorldDefinition> worlds;
  Future<void>? _pendingGeneration;
  int _requestedTarget = 0;
  PlayerExperienceHistory _latestHistory = PlayerExperienceHistory();

  List<LevelDefinition> get levels => UnmodifiableListView(_levels);
  Map<int, LevelValidationResult> get validationResults =>
      UnmodifiableMapView(_validationResults);
  List<Map<String, dynamic>> get generationLog =>
      UnmodifiableListView(_generationLog);
  int get highestGeneratedLevel =>
      _levels.fold(0, (highest, level) => math.max(highest, level.number));
  bool get isGenerating => _pendingGeneration != null;

  WorldDefinition worldForLevel(int level) =>
      _worldProgression.worldForLevel(level);

  static Future<LevelCatalog> load({
    PlayerExperienceHistory? history,
    SaveGameRepository? repository,
    int ensureThrough = 30,
  }) async {
    final loaded = await Future.wait([
      rootBundle.loadString('assets/levels/starter_levels.json'),
      MechanicSchedulerPolicyLoader.load(),
      SchedulerContentCatalogLoader.load(),
      WorldCatalog.load(),
    ]);
    final raw = loaded[0] as String;
    final values = (jsonDecode(raw) as List<dynamic>)
        .whereType<Map<String, dynamic>>();
    final starters = values
        .map(LevelDefinition.fromJson)
        .map(const Phase6LevelCalibrator().apply)
        .toList();
    final policy = loaded[1] as MechanicSchedulerPolicy;
    final content = loaded[2] as SchedulerContentCatalog;
    final worldCatalog = loaded[3] as WorldCatalog;
    const validator = LevelValidator();
    final validations = {
      for (final level in starters) level.number: validator.validate(level),
    };
    final cached = _loadCachedLevels(repository);
    for (final level in cached) {
      final validation = validator.validate(level);
      if (validation.valid) {
        starters.add(level);
        validations[level.number] = validation;
      }
    }
    starters.sort((a, b) => a.number.compareTo(b.number));
    final catalog = LevelCatalog._(
      starters,
      validations,
      policy,
      content,
      worldCatalog.worlds,
      repository,
      repository?.loadGenerationLog() ?? <Map<String, dynamic>>[],
    );
    await catalog.ensureGeneratedThrough(
      ensureThrough,
      history: history ?? PlayerExperienceHistory(),
    );
    return catalog;
  }

  static List<LevelDefinition> _loadCachedLevels(
    SaveGameRepository? repository,
  ) {
    final payload = repository?.loadGeneratedLevels() ?? const {};
    if (payload['schemaVersion'] != 7) return [];
    try {
      return (payload['levels'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(LevelDefinition.fromJson)
          .where(
            (level) =>
                level.generated &&
                level.number >= 6 &&
                level.debugMetadata['recipeVersion'] == 7 &&
                level.number <= 100,
          )
          .toList();
    } on Object {
      return [];
    }
  }

  Future<void> ensureGeneratedThrough(
    int target, {
    required PlayerExperienceHistory history,
  }) {
    final supportedTarget = target.clamp(1, worlds.last.lastLevel);
    _requestedTarget = math.max(_requestedTarget, supportedTarget);
    _latestHistory = history;
    return _pendingGeneration ??= _drainGeneration().whenComplete(() {
      _pendingGeneration = null;
    });
  }

  Future<void> _drainGeneration() async {
    var changed = false;
    while (highestGeneratedLevel < _requestedTarget) {
      final levelNumber = math.max(6, highestGeneratedLevel + 1);
      _generateLevel(levelNumber, _latestHistory);
      changed = true;
      notifyListeners();
      await Future<void>.delayed(Duration.zero);
    }
    if (changed) await _persistGeneratedState();
  }

  void _generateLevel(int levelNumber, PlayerExperienceHistory history) {
    final world = worldForLevel(levelNumber);
    final planningHistory = _planningHistory(levelNumber, history);
    final tracker = PlayerExperienceTracker(history: planningHistory);
    final introduced = <String>{
      ..._starterContentIds,
      for (final record in history.records)
        if (record.introducedContentId != null) record.introducedContentId!,
      for (final level in _levels)
        if (level.debugMetadata['introducedContentId'] is String)
          level.debugMetadata['introducedContentId'] as String,
    };
    LevelDefinition? accepted;
    LevelValidationResult? acceptedValidation;
    ScheduledExperience? lastSchedule;
    for (var attempt = 0; attempt < 3; attempt++) {
      final seed = _seedFor(levelNumber, attempt);
      var schedule = MechanicScheduler(_policy).schedule(
        MechanicScheduleRequest(
          nextLevelNumber: levelNumber,
          worldId: world.id,
          seed: seed,
          profile: tracker.buildProfile(now: DateTime.now()),
          history: tracker.history,
          introducedContentIds: introduced,
          catalog: _content,
        ),
      );
      lastSchedule = schedule;
      if (!schedule.canGenerate) continue;
      final recipe = const LevelRecipeBuilder().build(
        schedule,
        worldName: world.name,
      );
      final candidate = const Phase6LevelCalibrator().apply(
        const LevelGenerator().generate(recipe),
      );
      final validation = const LevelValidator().validate(candidate);
      _log(
        levelNumber,
        'attempt',
        validation.valid ? 'validated' : 'rejected',
        {
          'attempt': attempt + 1,
          'seed': seed,
          'world': world.id,
          'schedule': schedule.purpose.name,
          'validation': validation.summary,
        },
      );
      if (!validation.valid) continue;
      candidate.debugMetadata['validatorResult'] = validation.summary;
      candidate.debugMetadata['generationAttempts'] = attempt + 1;
      accepted = candidate;
      acceptedValidation = validation;
      break;
    }
    if (accepted == null || acceptedValidation == null) {
      final schedule = _safeSchedule(
        levelNumber,
        world.id,
        _seedFor(levelNumber, 99),
        lastSchedule,
      );
      final recipe = const LevelRecipeBuilder().build(
        schedule,
        worldName: world.name,
      );
      accepted = const Phase6LevelCalibrator().apply(
        const LevelGenerator().generate(recipe),
      );
      acceptedValidation = const LevelValidator().validate(accepted);
      accepted.debugMetadata['safeFallback'] = true;
      accepted.debugMetadata['validatorResult'] = acceptedValidation.summary;
      if (!acceptedValidation.valid) {
        throw StateError(
          'Level $levelNumber failed retries and safe fallback: '
          '${acceptedValidation.summary}',
        );
      }
      _log(levelNumber, 'fallback', 'validated', {
        'seed': schedule.seed,
        'validation': acceptedValidation.summary,
      });
    }
    _levels.add(accepted);
    _levels.sort((a, b) => a.number.compareTo(b.number));
    _validationResults[levelNumber] = acceptedValidation;
    _log(levelNumber, 'repository', 'cached', {
      'world': world.id,
      'purpose': accepted.debugMetadata['purpose'],
    });
  }

  ScheduledExperience _safeSchedule(
    int level,
    String worldId,
    int seed,
    ScheduledExperience? source,
  ) => ScheduledExperience(
    levelNumber: level,
    worldId: worldId,
    seed: seed,
    purpose: ExperiencePurpose.relax,
    difficulty: DifficultyBand.easy,
    facets: const {ExperienceFacet.success, ExperienceFacet.relaxation},
    mechanicIds: const {'mixed_stacks', 'top_segment_transfer'},
    objectiveIds: const {'clear_layers'},
    obstacleIds: const {},
    isBoss: level % 25 == 0,
    isRewardLevel: false,
    assist:
        source?.assist ??
        const GenerationAssist(
          targetCompletionRate: .9,
          favorableSpawnBias: .8,
          moveBuffer: 4,
          congestionMultiplier: .75,
          validationSafetyMultiplier: 1.2,
        ),
    rationale: const [
      'Safe validated recipe after bounded generation retries.',
    ],
  );

  int _seedFor(int level, int attempt) =>
      0x5B1000 + level * 1009 + attempt * 7919;

  PlayerExperienceHistory _planningHistory(
    int nextLevel,
    PlayerExperienceHistory actual,
  ) {
    final records = [...actual.records];
    final actualHighest = actual.records.fold<int>(
      0,
      (value, record) => math.max(value, record.levelNumber),
    );
    final planned = _levels.where(
      (level) =>
          level.generated &&
          level.number > actualHighest &&
          level.number < nextLevel,
    );
    for (final level in planned) {
      final metadata = level.debugMetadata;
      records.add(
        LevelExperienceRecord(
          levelId: 'planned-${level.number}',
          levelNumber: level.number,
          sessionId: 'phase4-planning',
          completedAt: DateTime.utc(
            2026,
            1,
            1,
          ).add(Duration(minutes: level.number * 2)),
          completionTime: const Duration(minutes: 2),
          won: true,
          retries: 0,
          comboCount: 1,
          movesUsed: level.minimumExpectedPlacements,
          moveLimit: level.moveLimit,
          purpose: _purpose(metadata['purpose'] as String?),
          difficulty: _difficulty(metadata['difficulty'] as String?),
          mechanicIds: (metadata['mechanics'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toSet(),
          objectiveIds: (metadata['objectives'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toSet(),
          obstacleIds: (metadata['obstacles'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toSet(),
          introducedContentId: metadata['introducedContentId'] as String?,
          isBoss: metadata['isBoss'] as bool? ?? false,
          isRewardLevel: metadata['isRewardLevel'] as bool? ?? false,
          surpriseId: metadata['surpriseId'] as String?,
        ),
      );
    }
    return PlayerExperienceHistory(
      records: records,
      activeSessionId: actual.activeSessionId,
      sessionStartedAt: actual.sessionStartedAt,
    );
  }

  ExperiencePurpose _purpose(String? name) {
    for (final value in ExperiencePurpose.values) {
      if (value.name == name) return value;
    }
    return ExperiencePurpose.practice;
  }

  DifficultyBand _difficulty(String? name) {
    for (final value in DifficultyBand.values) {
      if (value.name == name) return value;
    }
    return DifficultyBand.medium;
  }

  void _log(
    int level,
    String step,
    String status,
    Map<String, dynamic> detail,
  ) {
    _generationLog.insert(0, {
      'at': DateTime.now().toUtc().toIso8601String(),
      'level': level,
      'step': step,
      'status': status,
      ...detail,
    });
    if (_generationLog.length > 300) _generationLog.removeLast();
  }

  Future<void> _persistGeneratedState() async {
    final repository = _repository;
    if (repository == null) return;
    await Future.wait([
      repository.saveGeneratedLevels({
        'schemaVersion': 7,
        'recipeVersion': 7,
        'levels': _levels
            .where((level) => level.generated)
            .map((level) => level.toJson())
            .toList(growable: false),
      }),
      repository.saveGenerationLog(_generationLog),
    ]);
  }

  void regenerateLevel6(PlayerExperienceHistory history) {
    final index = _levels.indexWhere((level) => level.number == 6);
    if (index >= 0) {
      _levels.removeAt(index);
      _validationResults.remove(6);
    }
    _generateLevel(6, history);
    notifyListeners();
    unawaited(_persistGeneratedState());
  }

  LevelDefinition byNumber(int number) {
    for (final level in _levels) {
      if (level.number == number) return level;
    }
    throw StateError(
      'Level $number has not been generated. '
      'Call ensureGeneratedThrough($number) before navigation.',
    );
  }

  LevelValidationResult validationFor(int number) {
    final result = _validationResults[number];
    if (result == null) throw StateError('No validation for Level $number.');
    return result;
  }
}

const _starterContentIds = {
  'mixed_stacks',
  'top_segment_transfer',
  'chain_bloom',
  'rescue_stack',
  'clear_layers',
  'complete_chains',
  'clear_color',
  'garden_stone',
};
