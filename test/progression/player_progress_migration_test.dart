import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/progression/application/progress_controller.dart';

void main() {
  test('v1 five-level cap migrates a completed player to Level 6', () {
    final progress = PlayerProgress.fromJson({
      'version': 1,
      'currentLevel': 5,
      'completedLevels': [1, 2, 3, 4, 5],
    });
    expect(progress.currentLevel, 6);
    expect(progress.homeGardenStage, 1);
    expect(progress.unlockedWorldIds, contains('seed_garden'));
  });

  test('garden restoration milestones are restored from saved level', () {
    final progress = PlayerProgress.fromJson({
      'currentLevel': 26,
      'completedLevels': List.generate(25, (index) => index + 1),
      'unlockedWorldIds': ['seed_garden', 'butterfly_meadow'],
    });
    expect(progress.homeGardenStage, 4);
    expect(progress.unlockedWorldIds, contains('butterfly_meadow'));
  });
}
