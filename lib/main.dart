import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/audio/audio_manager.dart';
import 'core/storage/save_game_repository.dart';
import 'features/gameplay/data/level_catalog.dart';
import 'features/progression/application/progress_controller.dart';
import 'features/settings/application/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    try {
      await MobileAds.instance.initialize();
    } catch (error, stackTrace) {
      debugPrint('AdMob: SDK initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
  final preferences = await SharedPreferences.getInstance();
  final saveGame = SaveGameRepository(preferences);
  final savedProgress = PlayerProgress.fromJson(saveGame.loadProgress());
  final catalog = await LevelCatalog.load(
    history: saveGame.loadExperience(),
    repository: saveGame,
    ensureThrough: savedProgress.currentLevel + 12 > 30
        ? savedProgress.currentLevel + 12
        : 30,
  );
  final audio = DeviceAudioManager();
  runApp(
    ProviderScope(
      overrides: [
        saveGameRepositoryProvider.overrideWithValue(saveGame),
        audioManagerProvider.overrideWithValue(audio),
      ],
      child: HexaBloomApp(catalog: catalog),
    ),
  );
}
