// Writes the calibrated story levels to assets/levels/journey_levels.json.
// Run it after tool/calibrate_journey_test.dart:
//   flutter test tool/bundle_journey_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundle', () async {
    final catalog = await LevelCatalog.load(ensureThrough: 100);
    // A fallback recipe is fine as long as the planner can finish it.
    final unsolved = [
      for (final level in catalog.levels.where((level) => level.generated))
        if (!'${level.debugMetadata['validatorResult']}'.startsWith('PASS'))
          level.number,
    ];
    File(
      LevelCatalog.journeyAsset,
    ).writeAsStringSync(jsonEncode(catalog.exportGenerated()));
    expect(catalog.highestGeneratedLevel, 100);
    expect(unsolved, isEmpty);
  });
}
