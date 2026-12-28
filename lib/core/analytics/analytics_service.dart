import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the game reports what players do. Nothing leaves the device until a
/// service that sends events is put here; see [DebugAnalyticsService].
final analyticsProvider = Provider<AnalyticsService>(
  (ref) => const DebugAnalyticsService(),
);

/// Names of all events. They hold no personal data, only what happened in the
/// game. Names and parameters fit the rules of Firebase Analytics: snake_case,
/// at most 40 characters, and values that are text or numbers.
abstract final class AnalyticsEvent {
  /// level, attempt
  static const levelStart = 'garden_level_start';

  /// level, attempt, result (won, failed, quit), stars, moves, seconds,
  /// continued, goal_percent
  static const levelEnd = 'garden_level_end';

  /// level
  static const continueUsed = 'continue_used';

  /// level, booster
  static const boosterUsed = 'booster_used';

  /// booster, price
  static const boosterBought = 'booster_bought';

  /// level
  static const adventureStart = 'adventure_start';

  /// level, result (won, failed, quit), stars, petals, seconds
  static const adventureEnd = 'adventure_end';

  /// tower
  static const towerStart = 'tower_start';

  /// tower, result (won, failed)
  static const towerEnd = 'tower_end';

  /// day: position in the seven-day row, 1 to 7
  static const dailyGift = 'daily_gift';

  /// quest
  static const questDone = 'quest_done';
  static const questChest = 'quest_chest';

  /// decor, price
  static const decorBought = 'decor_bought';

  /// mode, level
  static const adShown = 'interstitial_shown';
}

abstract interface class AnalyticsService {
  void event(String name, [Map<String, Object> parameters = const {}]);
}

/// Prints events while developing and does nothing in a release.
class DebugAnalyticsService implements AnalyticsService {
  const DebugAnalyticsService();

  @override
  void event(String name, [Map<String, Object> parameters = const {}]) {
    if (kDebugMode) debugPrint('Analytics: $name $parameters');
  }
}
