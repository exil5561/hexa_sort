import 'package:flutter/material.dart';

class WorldLightingPalette {
  const WorldLightingPalette({
    required this.skyTop,
    required this.skyMiddle,
    required this.skyBottom,
    required this.haze,
    required this.accent,
  });

  final Color skyTop;
  final Color skyMiddle;
  final Color skyBottom;
  final Color haze;
  final Color accent;

  factory WorldLightingPalette.fromJson(Map<String, dynamic> json) =>
      WorldLightingPalette(
        skyTop: _color(json['skyTop'] as String),
        skyMiddle: _color(json['skyMiddle'] as String),
        skyBottom: _color(json['skyBottom'] as String),
        haze: _color(json['haze'] as String),
        accent: _color(json['accent'] as String),
      );
}

class WorldDefinition {
  const WorldDefinition({
    required this.id,
    required this.name,
    required this.firstLevel,
    required this.lastLevel,
    required this.backgroundTheme,
    required this.boardSkin,
    required this.traySkin,
    required this.tileMaterial,
    required this.cloudSet,
    required this.farIslandSet,
    required this.nearIslandSet,
    required this.foregroundSet,
    required this.creatureSet,
    required this.particleSet,
    required this.ambientSound,
    required this.gameplayMusic,
    required this.mapDecorationSet,
    required this.lighting,
    required this.mascotReactions,
    required this.mechanicsIntroduced,
    required this.bossRecipe,
    required this.rewardTheme,
  });

  final String id;
  final String name;
  final int firstLevel;
  final int lastLevel;
  final String backgroundTheme;
  final String boardSkin;
  final String traySkin;
  final String tileMaterial;
  final List<String> cloudSet;
  final List<String> farIslandSet;
  final List<String> nearIslandSet;
  final List<String> foregroundSet;
  final List<String> creatureSet;
  final String particleSet;
  final String ambientSound;
  final String gameplayMusic;
  final String mapDecorationSet;
  final WorldLightingPalette lighting;
  final List<String> mascotReactions;
  final List<String> mechanicsIntroduced;
  final String bossRecipe;
  final String rewardTheme;

  bool containsLevel(int level) => level >= firstLevel && level <= lastLevel;

  Iterable<String> get assetPaths => {
    ...cloudSet,
    ...farIslandSet,
    ...nearIslandSet,
    ...foregroundSet,
    ...creatureSet,
    'assets/images/worlds/common/world_gate.png',
    'assets/images/worlds/common/reward_props.png',
  };

  factory WorldDefinition.fromJson(Map<String, dynamic> json) =>
      WorldDefinition(
        id: json['id'] as String,
        name: json['name'] as String,
        firstLevel: json['firstLevel'] as int,
        lastLevel: json['lastLevel'] as int,
        backgroundTheme: json['backgroundTheme'] as String,
        boardSkin: json['boardSkin'] as String,
        traySkin: json['traySkin'] as String,
        tileMaterial: json['tileMaterial'] as String,
        cloudSet: _strings(json['cloudSet']),
        farIslandSet: _strings(json['farIslandSet']),
        nearIslandSet: _strings(json['nearIslandSet']),
        foregroundSet: _strings(json['foregroundSet']),
        creatureSet: _strings(json['creatureSet']),
        particleSet: json['particleSet'] as String,
        ambientSound: json['ambientSound'] as String,
        gameplayMusic: json['gameplayMusic'] as String,
        mapDecorationSet: json['mapDecorationSet'] as String,
        lighting: WorldLightingPalette.fromJson(
          json['lighting'] as Map<String, dynamic>,
        ),
        mascotReactions: _strings(json['mascotReactions']),
        mechanicsIntroduced: _strings(json['mechanicsIntroduced']),
        bossRecipe: json['bossRecipe'] as String,
        rewardTheme: json['rewardTheme'] as String,
      );
}

List<String> _strings(Object? raw) =>
    (raw as List<dynamic>? ?? const []).whereType<String>().toList();

Color _color(String value) =>
    Color(0xFF000000 | int.parse(value.substring(1), radix: 16));
