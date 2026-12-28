import '../gameplay/services/game_session_controller.dart';

/// What the daily quests count, each in one of the three games.
enum QuestKind {
  gardenLevels,
  gardenStars,
  adventureLevels,
  adventurePetals,
  towers,
}

class Quest {
  const Quest(this.kind, this.target);
  final QuestKind kind;
  final int target;
}

/// The quests of one calendar day and how far the player has come.
class DailyQuests {
  const DailyQuests(this.day, {this.counts = const {}, this.claimed = false});

  /// yyyy-mm-dd, so that later days compare as larger.
  final String day;
  final Map<String, int> counts;

  /// Whether the chest has been opened.
  final bool claimed;

  static const chestPetals = 80;

  /// Counts the days, so that everyone gets the same quests on the same day.
  int get _number {
    final parts = day.split('-').map(int.parse).toList();
    return DateTime.utc(parts[0], parts[1], parts[2]).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
  }

  /// One quest for each game.
  List<Quest> get quests {
    final n = _number;
    return [
      const [
        Quest(QuestKind.gardenLevels, 2),
        Quest(QuestKind.gardenStars, 5),
        Quest(QuestKind.gardenLevels, 3),
      ][n % 3],
      const [
        Quest(QuestKind.adventurePetals, 20),
        Quest(QuestKind.adventureLevels, 1),
        Quest(QuestKind.adventurePetals, 30),
        Quest(QuestKind.adventureLevels, 2),
      ][n % 4],
      Quest(QuestKind.towers, 1 + n % 2),
    ];
  }

  /// The booster next to the petals in the chest.
  BoosterType get booster =>
      BoosterType.values[_number % BoosterType.values.length];

  int count(Quest quest) =>
      (counts[quest.kind.name] ?? 0).clamp(0, quest.target);
  bool done(Quest quest) => count(quest) == quest.target;
  bool get ready => !claimed && quests.every(done);

  DailyQuests counted(QuestKind kind, int amount) => DailyQuests(
    day,
    counts: {...counts, kind.name: (counts[kind.name] ?? 0) + amount},
    claimed: claimed,
  );

  DailyQuests get opened => DailyQuests(day, counts: counts, claimed: true);

  Map<String, dynamic> toJson() => {
    'day': day,
    'counts': counts,
    'claimed': claimed,
  };

  static DailyQuests? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final day = json['day'];
    if (day is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(day)) {
      return null;
    }
    return DailyQuests(
      day,
      counts: {
        for (final entry
            in (json['counts'] as Map<String, dynamic>? ?? const {}).entries)
          if (entry.value case final num value) entry.key: value.toInt(),
      },
      claimed: json['claimed'] as bool? ?? false,
    );
  }
}
