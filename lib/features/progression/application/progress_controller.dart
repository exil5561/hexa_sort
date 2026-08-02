import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/application/settings_controller.dart';

class PlayerProgress {
  const PlayerProgress({
    this.currentLevel = 1,
    this.completedLevels = const {},
    this.stars = const {},
    this.currency = 120,
    this.boosters = const {
      'hammer': 3,
      'shuffle': 3,
      'extraSlot': 2,
      'colorBrush': 2,
    },
    this.unlockedWorldIds = const {'seed_garden'},
    this.discoveredMechanics = const {},
    this.homeGardenStage = 0,
    this.completionResults = const {},
  });

  final int currentLevel;
  final Set<int> completedLevels;
  final Map<int, int> stars;
  final int currency;
  final Map<String, int> boosters;
  final Set<String> unlockedWorldIds;
  final Set<String> discoveredMechanics;
  final int homeGardenStage;
  final Map<int, String> completionResults;

  PlayerProgress copyWith({
    int? currentLevel,
    Set<int>? completedLevels,
    Map<int, int>? stars,
    int? currency,
    Map<String, int>? boosters,
    Set<String>? unlockedWorldIds,
    Set<String>? discoveredMechanics,
    int? homeGardenStage,
    Map<int, String>? completionResults,
  }) => PlayerProgress(
    currentLevel: currentLevel ?? this.currentLevel,
    completedLevels: completedLevels ?? this.completedLevels,
    stars: stars ?? this.stars,
    currency: currency ?? this.currency,
    boosters: boosters ?? this.boosters,
    unlockedWorldIds: unlockedWorldIds ?? this.unlockedWorldIds,
    discoveredMechanics: discoveredMechanics ?? this.discoveredMechanics,
    homeGardenStage: homeGardenStage ?? this.homeGardenStage,
    completionResults: completionResults ?? this.completionResults,
  );

  Map<String, dynamic> toJson() => {
    'currentLevel': currentLevel,
    'completedLevels': completedLevels.toList(),
    'stars': stars.map((key, value) => MapEntry('$key', value)),
    'currency': currency,
    'boosters': boosters,
    'unlockedWorldIds': unlockedWorldIds.toList(growable: false),
    'discoveredMechanics': discoveredMechanics.toList(growable: false),
    'homeGardenStage': homeGardenStage,
    'completionResults': completionResults.map(
      (key, value) => MapEntry('$key', value),
    ),
  };

  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    final completed = (json['completedLevels'] as List<dynamic>? ?? const [])
        .whereType<num>()
        .map((value) => value.toInt())
        .toSet();
    var current = (json['currentLevel'] as num?)?.toInt() ?? 1;
    // v1 capped players at five/six even after completing Level 5.
    if (completed.contains(5) && current <= 5) current = 6;
    return PlayerProgress(
      currentLevel: current,
      completedLevels: completed,
      stars: (json['stars'] as Map<String, dynamic>? ?? const {}).map(
        (key, value) => MapEntry(int.parse(key), value as int),
      ),
      currency: json['currency'] as int? ?? 120,
      boosters: (json['boosters'] as Map<String, dynamic>? ?? const {}).map(
        (key, value) => MapEntry(key, value as int),
      ),
      unlockedWorldIds:
          (json['unlockedWorldIds'] as List<dynamic>? ?? const ['seed_garden'])
              .whereType<String>()
              .toSet(),
      discoveredMechanics:
          (json['discoveredMechanics'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toSet(),
      homeGardenStage:
          (json['homeGardenStage'] as num?)?.toInt() ??
          _gardenStageFor(current),
      completionResults:
          (json['completionResults'] as Map<String, dynamic>? ?? const {}).map(
            (key, value) => MapEntry(int.parse(key), value as String),
          ),
    );
  }
}

int _gardenStageFor(int level) => switch (level) {
  >= 25 => 4,
  >= 15 => 3,
  >= 10 => 2,
  >= 5 => 1,
  _ => 0,
};

final progressProvider = NotifierProvider<ProgressController, PlayerProgress>(
  ProgressController.new,
);

class ProgressController extends Notifier<PlayerProgress> {
  @override
  PlayerProgress build() => PlayerProgress.fromJson(
    ref.read(saveGameRepositoryProvider).loadProgress(),
  );

  void completeLevel(
    int level, {
    int stars = 3,
    Iterable<String> mechanics = const [],
  }) {
    final completed = {...state.completedLevels, level};
    final starMap = {...state.stars, level: stars};
    state = state.copyWith(
      currentLevel: state.currentLevel > level + 1
          ? state.currentLevel
          : level + 1,
      completedLevels: completed,
      stars: starMap,
      currency: state.currency + 25,
      unlockedWorldIds: {
        ...state.unlockedWorldIds,
        'seed_garden',
        if (level + 1 >= 26) 'butterfly_meadow',
        if (level + 1 >= 51) 'crystal_lake',
        if (level + 1 >= 76) 'bloom_forest',
      },
      discoveredMechanics: {...state.discoveredMechanics, ...mechanics},
      homeGardenStage: _gardenStageFor(level + 1),
      completionResults: {...state.completionResults, level: 'won'},
    );
    _persist();
  }

  void claimDailyReward() {
    state = state.copyWith(currency: state.currency + 50);
    _persist();
  }

  void addCurrency(int amount) {
    state = state.copyWith(currency: state.currency + amount);
    _persist();
  }

  Future<void> reset() async {
    await ref.read(saveGameRepositoryProvider).reset();
    state = const PlayerProgress();
  }

  void _persist() =>
      ref.read(saveGameRepositoryProvider).saveProgress(state.toJson());
}
