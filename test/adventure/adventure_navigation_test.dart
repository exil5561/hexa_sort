import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/app/app.dart';
import 'package:hexa_bloom/app/theme/bloom_theme.dart';
import 'package:hexa_bloom/core/audio/audio_manager.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/adventure/adventure_screen.dart';
import 'package:hexa_bloom/features/adventure/moon_screen.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';
import 'package:hexa_bloom/shared/graphics3d/material_atlas.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SilentAudio implements AudioManager {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  testWidgets('Map offers jump-only play and a persistent bonus score', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    late SaveGameRepository repository;
    await tester.runAsync(() async {
      repository = SaveGameRepository(await SharedPreferences.getInstance());
      await MaterialAtlas.shared();
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          saveGameRepositoryProvider.overrideWithValue(repository),
          audioManagerProvider.overrideWithValue(_SilentAudio()),
        ],
        child: MaterialApp(
          theme: BloomTheme.theme,
          locale: const Locale('tr'),
          supportedLocales: BloomLocales.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const AdventureScreen(),
        ),
      ),
    );
    Future<void> navigate(Finder item) async {
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pump();
    }

    await navigate(find.text('1'));
    expect(find.byType(AdventurePlayScreen), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsNothing);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
    await tester.tapAt(const Offset(28, 350));
    await tester.pump(const Duration(milliseconds: 50));
    await navigate(find.byIcon(Icons.map_rounded));
    expect(find.byIcon(Icons.gamepad_rounded), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, 500));
    await tester.pump(const Duration(seconds: 1));
    await navigate(find.byType(MoonEntry));
    expect(find.byType(MoonScreen), findsOneWidget);
    // A single tap per obstacle is enough to win. Stop to check pause/replay
    // timing and keep pumping after the result, which must be saved only once.
    const taps = {0, 59, 124, 196, 251, 294, 389, 494, 536, 613};
    for (var i = 0; i < 680; i++) {
      if (taps.contains(i)) await tester.tapAt(const Offset(25, 380));
      if (i == 100) {
        await navigate(find.byIcon(Icons.pause_rounded));
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.byIcon(Icons.play_arrow_rounded));
      }
      await tester.pump(const Duration(milliseconds: 40));
    }
    expect(find.text('Göl aydınlandı!'), findsOneWidget);
    final progress = repository.loadProgress();
    expect(progress['moonBest'], greaterThanOrEqualTo(18));
    expect(progress['quests']['counts']['adventureLevels'], 1);
    await navigate(find.byIcon(Icons.close_rounded));
    expect(
      tester.widget<MoonEntry>(find.byType(MoonEntry)).best,
      progress['moonBest'],
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
