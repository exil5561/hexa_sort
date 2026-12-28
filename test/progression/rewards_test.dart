import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/gameplay/services/game_session_controller.dart';
import 'package:hexa_bloom/features/progression/application/progress_controller.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProviderContainer container;
  ProgressController controller() => container.read(progressProvider.notifier);
  PlayerProgress progress() => container.read(progressProvider);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        saveGameRepositoryProvider.overrideWithValue(
          SaveGameRepository(preferences),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  test('the daily gift is paid once per calendar day', () {
    final day = DateTime(2026, 3, 28, 23, 50);
    expect(controller().claimDailyReward(now: day)!.petals, 40);
    expect(controller().claimDailyReward(now: day), isNull);
    // Setting the clock back does not pay again either.
    expect(controller().claimDailyReward(now: DateTime(2026, 3, 27)), isNull);
    expect(
      controller().claimDailyReward(now: DateTime(2026, 3, 29, 0, 5))!.petals,
      50,
    );
    expect(progress().currency, 120 + 90);
  });

  test('a seven-day streak ends with a brush and starts over', () {
    final brushes = progress().boosterCount(BoosterType.brush);
    for (var day = 1; day <= 7; day++) {
      final reward = controller().claimDailyReward(
        now: DateTime(2026, 3, day),
      )!;
      expect(reward.petals, PlayerProgress.dailyPetals[day - 1]);
    }
    expect(progress().boosterCount(BoosterType.brush), brushes + 1);
    expect(progress().dailyIndex(DateTime(2026, 3, 8)), 0);
  });

  test('a missed day restarts the streak', () {
    controller().claimDailyReward(now: DateTime(2026, 3, 1));
    controller().claimDailyReward(now: DateTime(2026, 3, 2));
    expect(progress().dailyIndex(DateTime(2026, 3, 3)), 2);
    expect(progress().dailyIndex(DateTime(2026, 3, 4)), 0);
  });

  test('replays keep the best stars and only pay for new ones', () {
    expect(controller().completeLevel(3, stars: 1).petals, 30);
    expect(controller().completeLevel(3, stars: 1).petals, 5);
    expect(controller().completeLevel(3, stars: 3).petals, 10);
    expect(controller().completeLevel(3, stars: 2).petals, 5);
    expect(progress().stars[3], 3);
    expect(progress().currentLevel, 4);
  });

  test('gift and boss levels pay extra', () {
    expect(controller().completeLevel(5, stars: 3).petals, 80);
    final boss = controller().completeLevel(25, stars: 3);
    expect(boss.petals, 140);
    expect(boss.booster, BoosterType.hammer);
    expect(progress().unlockedWorldIds, contains('butterfly_meadow'));
  });

  test('boosters are bought and used without going below zero', () {
    final hammers = progress().boosterCount(BoosterType.hammer);
    expect(controller().buyBooster(BoosterType.hammer), isTrue);
    expect(progress().currency, 0);
    expect(controller().buyBooster(BoosterType.hammer), isFalse);
    expect(progress().boosterCount(BoosterType.hammer), hammers + 1);
    for (var i = 0; i < hammers + 5; i++) {
      controller().useBooster(BoosterType.hammer);
    }
    expect(progress().boosterCount(BoosterType.hammer), 0);
  });

  test('gifts, stories and stars survive a restart', () {
    controller()
      ..claimDailyReward(now: DateTime(2026, 3, 1))
      ..markStorySeen(['wake'])
      ..completeLevel(1, stars: 2);
    final restored = PlayerProgress.fromJson(
      container.read(saveGameRepositoryProvider).loadProgress(),
    );
    expect(restored.canClaimDaily(DateTime(2026, 3, 1)), isFalse);
    expect(restored.dailyIndex(DateTime(2026, 3, 2)), 1);
    expect(restored.seenStories, {'wake'});
    expect(restored.stars, {1: 2});
  });
}
