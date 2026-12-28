import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../gameplay/services/game_session_controller.dart';
import '../../garden/garden_decor.dart';
import '../../quests/daily_quests.dart';
import '../../settings/application/settings_controller.dart';

/// Petals and, sometimes, a booster handed to the player.
class Reward {
  const Reward({this.petals = 0, this.booster});

  final int petals;
  final BoosterType? booster;
}

class PlayerProgress {
  const PlayerProgress({
    this.currentLevel = 1,
    this.completedLevels = const {},
    this.stars = const {},
    this.currency = 120,
    this.boosters = defaultBoosters,
    this.unlockedWorldIds = const {'seed_garden'},
    this.discoveredMechanics = const {},
    this.homeGardenStage = 0,
    this.completionResults = const {},
    this.dailyStreak = 0,
    this.lastDailyClaim,
    this.seenStories = const {},
    this.adventureStars = const {},
    this.adventurePetals = const {},
    this.moonBest = 0,
    this.towerWins = 0,
    this.ownedDecor = const {},
    this.placedDecor = const {},
    this.savedQuests,
  });

  static const defaultBoosters = {
    'hammer': 3,
    'shuffle': 3,
    'extraSlot': 2,
    'colorBrush': 2,
  };

  /// One gift per day; the seventh day also adds a booster.
  static const dailyPetals = [40, 50, 60, 80, 100, 120, 200];

  final int currentLevel;
  final Set<int> completedLevels;
  final Map<int, int> stars;
  final int currency;
  final Map<String, int> boosters;
  final Set<String> unlockedWorldIds;
  final Set<String> discoveredMechanics;
  final int homeGardenStage;
  final Map<int, String> completionResults;
  final int dailyStreak;

  /// Local calendar day of the last daily gift, stored as yyyy-mm-dd.
  final String? lastDailyClaim;
  final Set<String> seenStories;

  /// Best result of every finished level of Pip's Adventure.
  final Map<int, int> adventureStars;
  final Map<int, int> adventurePetals;

  /// Most lights brought home on a successful Moonlit Lake run.
  final int moonBest;

  /// Colour Towers brought down so far; the next one is a little harder.
  final int towerWins;

  /// Decorations that were bought, and where those on the island stand.
  final Set<GardenDecor> ownedDecor;
  final Map<GardenDecor, GardenSpot> placedDecor;

  /// The quests played last, possibly on an earlier day; see [questsOn].
  final DailyQuests? savedQuests;

  /// The quests of the day. Setting the clock back does not bring new ones.
  DailyQuests questsOn(DateTime now) {
    final saved = savedQuests;
    final today = _dayKey(now);
    return saved != null && saved.day.compareTo(today) >= 0
        ? saved
        : DailyQuests(today);
  }

  /// A level opens once the one before it is finished.
  bool adventureOpen(int level) =>
      level == 1 || adventureStars.containsKey(level - 1);

  int boosterCount(BoosterType type) => boosters[type.saveKey] ?? 0;

  bool canClaimDaily(DateTime now) =>
      lastDailyClaim == null || _dayKey(now).compareTo(lastDailyClaim!) > 0;

  /// Position in the seven-day gift row of the next claim, 0 to 6.
  int dailyIndex(DateTime now) {
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final kept = lastDailyClaim == _dayKey(yesterday) || !canClaimDaily(now);
    return kept ? dailyStreak % dailyPetals.length : 0;
  }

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
    int? dailyStreak,
    String? lastDailyClaim,
    Set<String>? seenStories,
    Map<int, int>? adventureStars,
    Map<int, int>? adventurePetals,
    int? moonBest,
    int? towerWins,
    Set<GardenDecor>? ownedDecor,
    Map<GardenDecor, GardenSpot>? placedDecor,
    DailyQuests? savedQuests,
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
    dailyStreak: dailyStreak ?? this.dailyStreak,
    lastDailyClaim: lastDailyClaim ?? this.lastDailyClaim,
    seenStories: seenStories ?? this.seenStories,
    adventureStars: adventureStars ?? this.adventureStars,
    adventurePetals: adventurePetals ?? this.adventurePetals,
    moonBest: moonBest ?? this.moonBest,
    towerWins: towerWins ?? this.towerWins,
    ownedDecor: ownedDecor ?? this.ownedDecor,
    placedDecor: placedDecor ?? this.placedDecor,
    savedQuests: savedQuests ?? this.savedQuests,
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
    'dailyStreak': dailyStreak,
    if (lastDailyClaim != null) 'lastDailyClaim': lastDailyClaim,
    'seenStories': seenStories.toList(growable: false),
    'adventureStars': adventureStars.map(
      (key, value) => MapEntry('$key', value),
    ),
    'adventurePetals': adventurePetals.map(
      (key, value) => MapEntry('$key', value),
    ),
    'moonBest': moonBest,
    'towerWins': towerWins,
    'ownedDecor': [for (final decor in ownedDecor) decor.name],
    'placedDecor': {
      for (final entry in placedDecor.entries)
        entry.key.name: entry.value.toJson(),
    },
    if (savedQuests != null) 'quests': savedQuests!.toJson(),
  };

  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    final completed = (json['completedLevels'] as List<dynamic>? ?? const [])
        .whereType<num>()
        .map((value) => value.toInt())
        .toSet();
    var current = (json['currentLevel'] as num?)?.toInt() ?? 1;
    // v1 capped players at five/six even after completing Level 5.
    if (completed.contains(5) && current <= 5) current = 6;
    final owned = _ownedDecor(json['ownedDecor'], current);
    return PlayerProgress(
      currentLevel: current,
      completedLevels: completed,
      stars: (json['stars'] as Map<String, dynamic>? ?? const {}).map(
        (key, value) => MapEntry(int.parse(key), value as int),
      ),
      currency: json['currency'] as int? ?? 120,
      boosters: (json['boosters'] as Map<String, dynamic>? ?? defaultBoosters)
          .map((key, value) => MapEntry(key, value as int)),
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
      dailyStreak: (json['dailyStreak'] as num?)?.toInt() ?? 0,
      lastDailyClaim: json['lastDailyClaim'] as String?,
      seenStories: (json['seenStories'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toSet(),
      adventureStars: _numbers(json['adventureStars']),
      adventurePetals: _numbers(json['adventurePetals']),
      moonBest: (json['moonBest'] as num?)?.toInt() ?? 0,
      towerWins: (json['towerWins'] as num?)?.toInt() ?? 0,
      ownedDecor: owned,
      placedDecor: _placedDecor(json['placedDecor'], owned),
      savedQuests: DailyQuests.fromJson(json['quests']),
    );
  }

  /// Before the garden could be decorated, crystals and a chest appeared on
  /// the island by themselves. Players who had already earned them keep them.
  static Set<GardenDecor> _ownedDecor(Object? json, int level) =>
      json is List<dynamic>
      ? {for (final name in json.whereType<String>()) ?GardenDecor.named(name)}
      : {
          if (level > 10) GardenDecor.crystals,
          if (level > 20) GardenDecor.chest,
        };

  static Map<GardenDecor, GardenSpot> _placedDecor(
    Object? json,
    Set<GardenDecor> owned,
  ) => {
    for (final decor in owned)
      if (json is! Map<String, dynamic>)
        decor: decor.home
      else
        decor: ?GardenSpot.fromJson(json[decor.name]),
  };

  static Map<int, int> _numbers(Object? json) =>
      (json as Map<String, dynamic>? ?? const {}).map(
        (key, value) => MapEntry(int.parse(key), value as int),
      );
}

String _dayKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

/// How far the garden of the current chapter has recovered, 0 to 4.
int chapterStage(int level) => ((level - 1) % 25) ~/ 5;

int _gardenStageFor(int level) => switch (level) {
  >= 25 => 4,
  >= 15 => 3,
  >= 10 => 2,
  >= 5 => 1,
  _ => 0,
};

/// The current time; tests put their own day here.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final progressProvider = NotifierProvider<ProgressController, PlayerProgress>(
  ProgressController.new,
);

class ProgressController extends Notifier<PlayerProgress> {
  @override
  PlayerProgress build() => PlayerProgress.fromJson(
    ref.read(saveGameRepositoryProvider).loadProgress(),
  );

  /// Stores a win and returns what it earned. Replays keep the best star
  /// result and only pay for newly earned stars.
  Reward completeLevel(
    int level, {
    int stars = 3,
    Iterable<String> mechanics = const [],
  }) {
    final first = !state.completedLevels.contains(level);
    final before = state.stars[level] ?? 0;
    final best = stars > before ? stars : before;
    final boss = level % 25 == 0;
    final reward = first
        ? Reward(
            petals:
                25 +
                stars * 5 +
                (boss
                    ? 100
                    : level % 5 == 0
                    ? 40
                    : 0),
            booster: boss ? BoosterType.hammer : null,
          )
        : Reward(petals: best > before ? (best - before) * 5 : 5);
    state = state.copyWith(
      currentLevel: state.currentLevel > level + 1
          ? state.currentLevel
          : level + 1,
      completedLevels: {...state.completedLevels, level},
      stars: {...state.stars, level: best},
      unlockedWorldIds: {
        ...state.unlockedWorldIds,
        'seed_garden',
        if (level + 1 >= 26) 'butterfly_meadow',
        if (level + 1 >= 51) 'crystal_lake',
        if (level + 1 >= 76) 'bloom_forest',
      },
      discoveredMechanics: {...state.discoveredMechanics, ...mechanics},
      homeGardenStage: _gardenStageFor(
        state.currentLevel > level + 1 ? state.currentLevel : level + 1,
      ),
      completionResults: {...state.completionResults, level: 'won'},
    );
    _count(QuestKind.gardenLevels, 1);
    _count(QuestKind.gardenStars, stars);
    _grant(reward);
    return reward;
  }

  /// Stores a finished adventure level. Only what beats the best result is
  /// paid, so replaying a level cannot be used to collect petals endlessly.
  Reward completeAdventure(
    int level, {
    required int stars,
    required int petals,
  }) {
    final starsBefore = state.adventureStars[level] ?? 0;
    final petalsBefore = state.adventurePetals[level] ?? 0;
    final newStars = stars > starsBefore ? stars - starsBefore : 0;
    final newPetals = petals > petalsBefore ? petals - petalsBefore : 0;
    state = state.copyWith(
      adventureStars: {...state.adventureStars, level: starsBefore + newStars},
      adventurePetals: {
        ...state.adventurePetals,
        level: petalsBefore + newPetals,
      },
    );
    _count(QuestKind.adventureLevels, 1);
    final reward = Reward(petals: newPetals + newStars * 5);
    _grant(reward);
    return reward;
  }

  /// A bonus win counts for today's adventure quest, independently of the
  /// numbered levels. Lights are a score, not spendable petals.
  void completeMoonRun(int lights) {
    if (lights > state.moonBest) state = state.copyWith(moonBest: lights);
    _count(QuestKind.adventureLevels, 1);
    _persist();
  }

  /// Pays for a round of the Colour Tower; a won one opens the next.
  void completeTower({required bool won, required int petals}) {
    if (won) {
      state = state.copyWith(towerWins: state.towerWins + 1);
      _count(QuestKind.towers, 1);
    }
    _grant(Reward(petals: petals));
  }

  /// Counts petals picked up in the adventure, also when the level was lost
  /// or left, so that the quest never takes back what was collected.
  void collectAdventurePetals(int petals) {
    if (petals <= 0) return;
    _count(QuestKind.adventurePetals, petals);
    _persist();
  }

  void _count(QuestKind kind, int amount) {
    final before = state.questsOn(_now());
    final after = before.counted(kind, amount);
    state = state.copyWith(savedQuests: after);
    for (final quest in after.quests) {
      if (quest.kind == kind && after.done(quest) && !before.done(quest)) {
        _report(AnalyticsEvent.questDone, {'quest': kind.name});
      }
    }
  }

  /// Opens the chest for all three quests, or returns null when some are left
  /// or it was already opened.
  Reward? openQuestChest() {
    final quests = state.questsOn(_now());
    if (!quests.ready) return null;
    final reward = Reward(
      petals: DailyQuests.chestPetals,
      booster: quests.booster,
    );
    state = state.copyWith(savedQuests: quests.opened);
    _grant(reward);
    _report(AnalyticsEvent.questChest);
    return reward;
  }

  /// Buys a decoration and puts it on the island.
  bool buyDecor(GardenDecor decor) {
    if (state.ownedDecor.contains(decor) || !spend(decor.price)) return false;
    state = state.copyWith(ownedDecor: {...state.ownedDecor, decor});
    placeDecor(decor, decor.home);
    _report(AnalyticsEvent.decorBought, {
      'decor': decor.name,
      'price': decor.price,
    });
    return true;
  }

  /// Puts an owned decoration at [spot], or away when that is null.
  void placeDecor(GardenDecor decor, GardenSpot? spot) {
    if (!state.ownedDecor.contains(decor)) return;
    state = state.copyWith(
      placedDecor: {...state.placedDecor, decor: ?spot}
        ..removeWhere((key, _) => key == decor && spot == null),
    );
    _persist();
  }

  /// Claims today's gift, or returns null when it was already collected.
  Reward? claimDailyReward({DateTime? now}) {
    final today = now ?? _now();
    if (!state.canClaimDaily(today)) return null;
    final index = state.dailyIndex(today);
    final reward = Reward(
      petals: PlayerProgress.dailyPetals[index],
      booster: index == PlayerProgress.dailyPetals.length - 1
          ? BoosterType.brush
          : null,
    );
    state = state.copyWith(
      dailyStreak: index + 1,
      lastDailyClaim: _dayKey(today),
    );
    _grant(reward);
    _report(AnalyticsEvent.dailyGift, {'day': index + 1});
    return reward;
  }

  void _grant(Reward reward) {
    final booster = reward.booster;
    state = state.copyWith(
      currency: state.currency + reward.petals,
      boosters: booster == null
          ? null
          : {
              ...state.boosters,
              booster.saveKey: state.boosterCount(booster) + 1,
            },
    );
    _persist();
  }

  bool spend(int petals) {
    if (state.currency < petals) return false;
    state = state.copyWith(currency: state.currency - petals);
    _persist();
    return true;
  }

  bool buyBooster(BoosterType type) {
    if (!spend(type.price)) return false;
    _grant(Reward(booster: type));
    _report(AnalyticsEvent.boosterBought, {
      'booster': type.name,
      'price': type.price,
    });
    return true;
  }

  void useBooster(BoosterType type) {
    final count = state.boosterCount(type);
    if (count == 0) return;
    state = state.copyWith(
      boosters: {...state.boosters, type.saveKey: count - 1},
    );
    _persist();
  }

  void markStorySeen(Iterable<String> ids) {
    state = state.copyWith(seenStories: {...state.seenStories, ...ids});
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

  DateTime _now() => ref.read(clockProvider)();

  void _report(String event, [Map<String, Object> parameters = const {}]) =>
      ref.read(analyticsProvider).event(event, parameters);

  void _persist() =>
      ref.read(saveGameRepositoryProvider).saveProgress(state.toJson());
}
