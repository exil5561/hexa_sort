import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/garden/garden_decor.dart';
import 'package:hexa_bloom/features/garden/garden_view.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/progression/application/progress_controller.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProviderContainer container;
  ProgressController controller() => container.read(progressProvider.notifier);
  PlayerProgress progress() => container.read(progressProvider);
  PlayerProgress restored() => PlayerProgress.fromJson(
    container.read(saveGameRepositoryProvider).loadProgress(),
  );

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

  test('every decoration has its picture', () {
    for (final decor in GardenDecor.values) {
      expect(File(decor.asset).existsSync(), isTrue, reason: decor.asset);
    }
  });

  test('a decoration is bought once and stands on the island', () {
    expect(controller().buyDecor(GardenDecor.gate), isFalse);
    expect(controller().buyDecor(GardenDecor.mushrooms), isTrue);
    expect(progress().currency, 120 - GardenDecor.mushrooms.price);
    expect(controller().buyDecor(GardenDecor.mushrooms), isFalse);
    expect(progress().currency, 120 - GardenDecor.mushrooms.price);
    expect(progress().placedDecor.keys, [GardenDecor.mushrooms]);
  });

  test('places survive a restart, also when something was put away', () {
    controller()
      ..addCurrency(1000)
      ..buyDecor(GardenDecor.mushrooms)
      ..buyDecor(GardenDecor.column)
      ..placeDecor(
        GardenDecor.mushrooms,
        const GardenSpot(.25, .75, flipped: true),
      )
      ..placeDecor(GardenDecor.column, null)
      // Not owned, so nothing happens.
      ..placeDecor(GardenDecor.gate, const GardenSpot(0, 0));
    final after = restored();
    expect(after.ownedDecor, {GardenDecor.mushrooms, GardenDecor.column});
    expect(after.placedDecor.keys, [GardenDecor.mushrooms]);
    final spot = after.placedDecor[GardenDecor.mushrooms]!;
    expect((spot.x, spot.y, spot.flipped), (.25, .75, true));
  });

  test('older saves keep what the island already showed', () {
    Set<GardenDecor> kept(int level) => PlayerProgress.fromJson({
      'currentLevel': level,
    }).placedDecor.keys.toSet();
    expect(kept(1), isEmpty);
    expect(kept(11), {GardenDecor.crystals});
    expect(kept(40), {GardenDecor.crystals, GardenDecor.chest});
  });

  testWidgets('dragging moves a decoration and tapping turns it', (
    tester,
  ) async {
    late LevelCatalog catalog;
    await tester.runAsync(() async {
      catalog = await LevelCatalog.load(
        ensureThrough: 5,
        useBundledJourney: true,
      );
    });
    var spot = const GardenSpot(.5, .9);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: BloomLocales.supportedLocales,
        home: StatefulBuilder(
          builder: (context, setState) => Center(
            child: SizedBox(
              width: 360,
              height: 400,
              child: GardenView(
                world: catalog.worldForLevel(1),
                level: 1,
                storyFinished: false,
                reducedMotion: true,
                decor: {GardenDecor.chest: spot},
                onChanged: (_, value) => setState(() => spot = value),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => precacheImage(
        AssetImage(GardenDecor.chest.asset),
        tester.element(find.byType(GardenView)),
      ),
    );
    await tester.pump();
    final chest = find.descendant(
      of: find.byKey(const ValueKey(GardenDecor.chest)),
      matching: find.byType(Image),
    );
    await tester.tap(chest);
    await tester.pump(const Duration(milliseconds: 300));
    expect(spot.flipped, isTrue);
    await tester.drag(chest, const Offset(80, 0));
    await tester.pump(const Duration(milliseconds: 300));
    expect(spot.x, greaterThan(.6));
    expect(spot.flipped, isTrue);
    // It never leaves the island.
    await tester.drag(chest, const Offset(900, -900));
    await tester.pump(const Duration(milliseconds: 300));
    expect((spot.x, spot.y), (1.0, 0.0));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
