import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/core/analytics/analytics_service.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/progression/application/progress_controller.dart';
import 'package:hexa_bloom/features/quests/daily_quests.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Recorder implements AnalyticsService {
  final events = <String>[];

  @override
  void event(String name, [Map<String, Object> parameters = const {}]) =>
      events.add(name);
}

void main() {
  late ProviderContainer container;
  late _Recorder analytics;
  var now = DateTime(2026, 3, 1, 12);
  ProgressController controller() => container.read(progressProvider.notifier);
  PlayerProgress progress() => container.read(progressProvider);
  DailyQuests quests() => progress().questsOn(now);

  setUp(() async {
    now = DateTime(2026, 3, 1, 12);
    analytics = _Recorder();
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        saveGameRepositoryProvider.overrideWithValue(
          SaveGameRepository(preferences),
        ),
        analyticsProvider.overrideWithValue(analytics),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
  });

  void playAll() {
    for (var i = 1; i <= 3; i++) {
      controller()
        ..completeLevel(i, stars: 3)
        ..completeAdventure(i, stars: 1, petals: 12)
        ..collectAdventurePetals(12)
        ..completeTower(won: true, petals: 20);
    }
  }

  test('every day has one reachable quest for each game', () {
    final seen = <QuestKind>{};
    for (var day = 0; day < 60; day++) {
      now = DateTime(2026, 3, 1 + day);
      final kinds = [for (final quest in quests().quests) quest.kind];
      expect(kinds, hasLength(3));
      expect(kinds[0].name, startsWith('garden'));
      expect(kinds[1].name, startsWith('adventure'));
      expect(kinds[2], QuestKind.towers);
      expect(quests().quests.every((quest) => quest.target > 0), isTrue);
      seen.addAll(kinds);
    }
    expect(seen, QuestKind.values.toSet());
  });

  test('playing all three games opens the chest exactly once', () {
    expect(controller().openQuestChest(), isNull);
    playAll();
    expect(quests().ready, isTrue);
    final petals = progress().currency;
    final booster = quests().booster;
    final boosters = progress().boosterCount(booster);
    expect(controller().openQuestChest()!.petals, DailyQuests.chestPetals);
    expect(progress().currency, petals + DailyQuests.chestPetals);
    expect(progress().boosterCount(booster), boosters + 1);
    expect(controller().openQuestChest(), isNull);
    expect(
      analytics.events.where((name) => name == AnalyticsEvent.questDone),
      hasLength(3),
    );
    expect(analytics.events.last, AnalyticsEvent.questChest);
  });

  test('a lost tower does not count', () {
    controller().completeTower(won: false, petals: 5);
    expect(quests().count(quests().quests[2]), 0);
  });

  test('a new day brings new quests, an earlier one does not', () {
    playAll();
    controller().openQuestChest();
    now = DateTime(2026, 2, 27);
    expect(quests().claimed, isTrue);
    now = DateTime(2026, 3, 2, 0, 1);
    expect(quests().claimed, isFalse);
    expect(quests().counts, isEmpty);
  });

  test('quests survive a restart and damaged saves are ignored', () {
    playAll();
    controller().openQuestChest();
    final saved = container.read(saveGameRepositoryProvider).loadProgress();
    final restored = PlayerProgress.fromJson(saved).questsOn(now);
    expect(restored.claimed, isTrue);
    expect(restored.counts, quests().counts);
    for (final broken in [
      'x',
      {'day': 'today'},
      {'day': 7},
    ]) {
      expect(DailyQuests.fromJson(broken), isNull);
    }
  });
}
