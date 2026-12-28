import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/gameplay/domain/level_definition.dart';
import 'package:hexa_bloom/features/level_engine/domain/experience_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the bundled story covers 100 levels and plays on past them', () async {
    final catalog = await LevelCatalog.load(
      ensureThrough: 12,
      useBundledJourney: true,
    );
    expect(catalog.highestGeneratedLevel, 100);
    for (var number = 1; number <= 100; number++) {
      final level = catalog.byNumber(number);
      expect(level.number, number);
      expect(level.isBoss, number % 25 == 0, reason: 'Level $number');
      expect(level.openingCells, greaterThan(5), reason: 'Level $number');
      if (level.generated) {
        expect(level.debugMetadata['parPlacements'], greaterThan(5));
        expect(
          '${level.debugMetadata['validatorResult']}',
          startsWith('PASS'),
          reason: 'Level $number',
        );
      }
    }
    expect([
      for (var number = 1; number <= 100; number++)
        if (catalog.byNumber(number).gloomInterval != null) number,
    ], isNotEmpty);
    // The road goes on after the last boss, back in the first garden.
    await catalog.ensureGeneratedThrough(
      104,
      history: PlayerExperienceHistory(),
    );
    expect(catalog.byNumber(104).activeCells, isNotEmpty);
    expect(catalog.worldForLevel(101).id, catalog.worldForLevel(1).id);
  });
}

extension on LevelDefinition {
  int get openingCells =>
      activeCells.length - blockedCells.length - initialStacks.length;
}
