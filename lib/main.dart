import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/boot_screen.dart';
import 'core/audio/audio_manager.dart';
import 'core/storage/save_game_repository.dart';
import 'features/gameplay/data/level_catalog.dart';
import 'features/progression/application/progress_controller.dart';
import 'features/settings/application/settings_controller.dart';
import 'shared/graphics/shader_library.dart';
import 'shared/graphics3d/material_atlas.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BootScreen());
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final preferences = await SharedPreferences.getInstance();
  final saveGame = SaveGameRepository(preferences);
  final audio = DeviceAudioManager();
  runApp(
    ProviderScope(
      overrides: [
        saveGameRepositoryProvider.overrideWithValue(saveGame),
        audioManagerProvider.overrideWithValue(audio),
      ],
      child: FutureBuilder<LevelCatalog>(
        future: _loadGame(saveGame),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            Error.throwWithStackTrace(snapshot.error!, snapshot.stackTrace!);
          }
          return HexaBloomApp(catalog: snapshot.data);
        },
      ),
    ),
  );
}

Future<LevelCatalog> _loadGame(SaveGameRepository saveGame) async {
  // Let the opening player start initializing before building the atlas.
  await WidgetsBinding.instance.endOfFrame;
  final savedProgress = PlayerProgress.fromJson(saveGame.loadProgress());
  final (catalog, _, _) = await (
    LevelCatalog.load(
      history: saveGame.loadExperience(),
      repository: saveGame,
      ensureThrough: savedProgress.currentLevel,
      useBundledJourney: true,
    ),
    ShaderLibrary.load(),
    MaterialAtlas.shared(),
  ).wait;
  return catalog;
}
