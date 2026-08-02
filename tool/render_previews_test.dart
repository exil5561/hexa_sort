// This file is a Flutter test harness kept in tool/ so its generated previews
// stay separate from the normal unit-test suite.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hexa_bloom/app/app.dart';
import 'package:hexa_bloom/core/audio/audio_manager.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';

class _SilentAudioManager implements AudioManager {
  @override
  Future<void> configure({required bool music, required bool sfx}) async {}

  @override
  Future<void> playMusic(String track) async {}

  @override
  Future<void> sfx(String name, {double volume = .7}) async {}

  @override
  Future<void> pauseAll() async {}

  @override
  Future<void> resumeAll() async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LevelCatalog catalog;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    catalog = await LevelCatalog.load();
  });

  Future<void> pumpApp(
    WidgetTester tester,
    Size size, {
    String localeTag = 'en',
  }) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.binding.setSurfaceSize(size);
    final preferences = await SharedPreferences.getInstance();
    await SaveGameRepository(
      preferences,
    ).saveSettings(<String, dynamic>{'localeTag': localeTag});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          saveGameRepositoryProvider.overrideWithValue(
            SaveGameRepository(preferences),
          ),
          audioManagerProvider.overrideWithValue(_SilentAudioManager()),
        ],
        child: RepaintBoundary(
          key: const Key('preview'),
          child: HexaBloomApp(catalog: catalog),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
  }

  testWidgets('renders the responsive visual preview set', (tester) async {
    await pumpApp(tester, const Size(360, 800));
    await expectLater(
      find.byKey(const Key('preview')),
      matchesGoldenFile('../artifacts/previews/home_360x800.png'),
    );

    await pumpApp(tester, const Size(390, 844));
    await tester.tap(find.text('PLAY'));
    await tester.pump(const Duration(milliseconds: 800));
    await expectLater(
      find.byKey(const Key('preview')),
      matchesGoldenFile('../artifacts/previews/game_390x844.png'),
    );

    await pumpApp(tester, const Size(430, 932));
    await tester.tap(find.text('PLAY'));
    await tester.pump(const Duration(milliseconds: 800));
    await expectLater(
      find.byKey(const Key('preview')),
      matchesGoldenFile('../artifacts/previews/game_430x932.png'),
    );

    await pumpApp(tester, const Size(768, 1024));
    await tester.tap(find.text('Map'));
    await tester.pump(const Duration(milliseconds: 800));
    await expectLater(
      find.byKey(const Key('preview')),
      matchesGoldenFile('../artifacts/previews/map_768x1024.png'),
    );

    await pumpApp(tester, const Size(820, 1180));
    await tester.tap(find.text('PLAY'));
    await tester.pump(const Duration(milliseconds: 800));
    await expectLater(
      find.byKey(const Key('preview')),
      matchesGoldenFile('../artifacts/previews/game_820x1180.png'),
    );

    await pumpApp(tester, const Size(360, 800), localeTag: 'de');
    await expectLater(
      find.byKey(const Key('preview')),
      matchesGoldenFile('../artifacts/previews/home_de_360x800.png'),
    );

    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(
      find.byKey(const Key('preview')),
      matchesGoldenFile('../artifacts/previews/settings_de_360x800.png'),
    );

    await pumpApp(tester, const Size(360, 800), localeTag: 'ar');
    await expectLater(
      find.byKey(const Key('preview')),
      matchesGoldenFile('../artifacts/previews/home_ar_360x800.png'),
    );

    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(
      find.byKey(const Key('preview')),
      matchesGoldenFile('../artifacts/previews/settings_ar_360x800.png'),
    );
  });
}
