import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/app/app.dart';
import 'package:hexa_bloom/core/audio/audio_manager.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/intro/intro_screen.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

class _FakeVideo extends VideoPlayerPlatform {
  _FakeVideo({this.broken = false});

  final bool broken;
  final events = StreamController<VideoEvent>.broadcast();
  bool playing = false;
  double volume = -1;

  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    if (broken) throw StateError('no decoder');
    return 1;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) async* {
    yield VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(seconds: 12),
      size: const Size(720, 1280),
    );
    yield* events.stream;
  }

  @override
  Future<void> play(int playerId) async => playing = true;
  @override
  Future<void> pause(int playerId) async => playing = false;
  @override
  Future<void> setVolume(int playerId, double value) async => volume = value;
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
  @override
  Future<void> seekTo(int playerId, Duration position) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Future<void> dispose(int playerId) async {}
  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();
}

class _Audio implements AudioManager {
  final calls = <Symbol>[];
  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation.memberName);
    return Future<void>.value();
  }
}

void main() {
  late SaveGameRepository repository;
  late _Audio audio;
  late int done;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repository = SaveGameRepository(await SharedPreferences.getInstance());
    audio = _Audio();
    done = 0;
  });

  Future<void> settle(WidgetTester tester, [int frames = 14]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          saveGameRepositoryProvider.overrideWithValue(repository),
          audioManagerProvider.overrideWithValue(audio),
        ],
        child: MaterialApp(
          locale: const Locale('tr'),
          supportedLocales: BloomLocales.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: IntroGate(
            onDone: () => done++,
            child: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => replayIntro(context, ref),
                child: const Text('home'),
              ),
            ),
          ),
        ),
      ),
    );
    await settle(tester, 5);
  }

  testWidgets('plays once, ignores early taps and is skipped by a later one', (
    tester,
  ) async {
    final video = _FakeVideo();
    VideoPlayerPlatform.instance = video;
    await open(tester);
    expect(video.playing, isTrue);
    expect(video.volume, 1);
    expect(done, 0);

    await tester.tapAt(const Offset(200, 300));
    await settle(tester, 2);
    expect(find.byType(IntroScreen), findsOneWidget);

    await settle(tester, 12);
    expect(find.text('Geçmek için dokun'), findsOneWidget);
    await tester.tapAt(const Offset(200, 300));
    await settle(tester);
    expect(find.byType(IntroScreen), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(done, 1);

    await open(tester);
    expect(find.byType(IntroScreen), findsNothing);
    expect(done, 2);
  });

  testWidgets('moves on when the film ends', (tester) async {
    final video = _FakeVideo();
    VideoPlayerPlatform.instance = video;
    await open(tester);
    video.events.add(VideoEvent(eventType: VideoEventType.completed));
    await settle(tester, 2);
    // The last picture hides the home screen while that is drawn first.
    expect(find.text('home'), findsOneWidget);
    final cover = find.ancestor(
      of: find.byType(IntroScreen),
      matching: find.byType(FadeTransition),
    );
    expect(tester.widget<FadeTransition>(cover.first).opacity.value, 1);
    await settle(tester);
    expect(find.byType(IntroScreen), findsNothing);
    expect(done, 1);
  });

  testWidgets('a film that cannot play never blocks the game', (tester) async {
    VideoPlayerPlatform.instance = _FakeVideo(broken: true);
    await open(tester);
    await settle(tester);
    expect(find.byType(IntroScreen), findsNothing);
    expect(done, 1);
    expect(repository.loadProgress()['seenStories'] ?? [], isEmpty);
  });

  testWidgets('a replay silences the music and brings it back', (tester) async {
    VideoPlayerPlatform.instance = _FakeVideo();
    await open(tester);
    await settle(tester, 15);
    await tester.tapAt(const Offset(200, 300));
    await settle(tester);
    audio.calls.clear();

    await tester.tap(find.text('home'));
    await settle(tester, 20);
    expect(find.byType(IntroScreen), findsOneWidget);
    expect(audio.calls, [#pauseAll]);
    await tester.tapAt(const Offset(200, 300));
    await settle(tester);
    expect(find.byType(IntroScreen), findsNothing);
    expect(audio.calls, [#pauseAll, #resumeAll]);
  });
}
