import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/worlds/domain/world_definition.dart';
import 'package:hexa_bloom/shared/widgets/dynamic_world_background.dart';

void main() {
  const world = WorldDefinition(
    id: 'test_garden',
    name: 'Test Garden',
    firstLevel: 1,
    lastLevel: 25,
    backgroundTheme: 'morning',
    boardSkin: 'glass',
    traySkin: 'stone',
    tileMaterial: 'resin',
    cloudSet: ['cloud.png'],
    farIslandSet: ['far.png'],
    nearIslandSet: ['near.png'],
    foregroundSet: ['front.png'],
    creatureSet: ['birds.png'],
    particleSet: 'pollen',
    ambientSound: 'breeze',
    gameplayMusic: 'gameplay',
    mapDecorationSet: 'route',
    lighting: WorldLightingPalette(
      skyTop: Color(0xFF000001),
      skyMiddle: Color(0xFF000002),
      skyBottom: Color(0xFF000003),
      haze: Color(0xFF000004),
      accent: Color(0xFF000005),
    ),
    mascotReactions: [],
    mechanicsIntroduced: [],
    bossRecipe: 'boss',
    rewardTheme: 'reward',
  );

  test('world composition is deterministic for seed and stage', () {
    final first = DynamicWorldLayout.generate(
      world: world,
      seed: 42,
      progressionStage: 3,
    );
    final second = DynamicWorldLayout.generate(
      world: world,
      seed: 42,
      progressionStage: 3,
    );
    final different = DynamicWorldLayout.generate(
      world: world,
      seed: 43,
      progressionStage: 3,
    );
    expect(first.signature, second.signature);
    expect(first.signature, isNot(different.signature));
    expect(
      first.layers.map((layer) => layer.kind).toSet(),
      containsAll([
        WorldLayerKind.distantCloud,
        WorldLayerKind.farIsland,
        WorldLayerKind.midCloud,
        WorldLayerKind.creature,
        WorldLayerKind.nearIsland,
        WorldLayerKind.foreground,
      ]),
    );
  });

  test('quality mode scales decorative particle density', () {
    final low = DynamicWorldLayout.generate(
      world: world,
      seed: 4,
      quality: WorldVisualQuality.low,
    );
    final high = DynamicWorldLayout.generate(
      world: world,
      seed: 4,
      quality: WorldVisualQuality.high,
    );
    expect(high.particles.length, greaterThan(low.particles.length));
    expect(high.layers.length, greaterThan(low.layers.length));
  });
}
