import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/level_engine/domain/experience_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generated Levels 6-30 persist and reload with their seeds', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = SaveGameRepository(preferences);
    final first = await LevelCatalog.load(
      repository: repository,
      history: PlayerExperienceHistory(),
    );
    final firstSeeds = {
      for (var level = 6; level <= 30; level++)
        level: first.byNumber(level).seed,
    };
    final payload = repository.loadGeneratedLevels();
    expect(payload['schemaVersion'], 7);
    expect((payload['levels'] as List<dynamic>).length, 25);

    final second = await LevelCatalog.load(
      repository: repository,
      history: PlayerExperienceHistory(),
    );
    expect({
      for (var level = 6; level <= 30; level++)
        level: second.byNumber(level).seed,
    }, firstSeeds);
    expect(second.validationFor(30).valid, isTrue);
  });
}
