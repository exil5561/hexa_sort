import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/core/audio/audio_manager.dart';
import 'package:hexa_bloom/features/color_tower/color_tower.dart';
import 'package:hexa_bloom/features/color_tower/color_tower_view.dart';
import 'package:hexa_bloom/features/gameplay/domain/tile_model.dart';

class _Music extends Fake implements AudioPlayer {
  final played = <String>[];
  @override
  PlayerState state = PlayerState.stopped;
  @override
  double volume = 1;

  @override
  Future<void> setReleaseMode(ReleaseMode releaseMode) async {
    expect(releaseMode, ReleaseMode.loop);
  }

  @override
  Future<void> setVolume(double volume) async => this.volume = volume;

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    played.add((source as AssetSource).path);
    state = PlayerState.playing;
  }

  @override
  Future<void> pause() async => state = PlayerState.paused;

  @override
  Future<void> resume() async => state = PlayerState.playing;

  @override
  Future<void> dispose() async {}
}

void main() {
  test(
    'the preload list covers the entire effect bank and all themes exist',
    () {
      final names = Directory('assets/audio/sfx')
          .listSync()
          .map((file) => file.uri.pathSegments.last)
          .where((name) => name.endsWith('.wav'));
      expect(
        names,
        unorderedEquals(DeviceAudioManager.sounds.map((n) => '$n.wav')),
      );
      for (final name in DeviceAudioManager.tracks.values) {
        expect(
          File('assets/audio/music/$name.mp3').lengthSync(),
          greaterThan(0),
        );
      }
    },
  );

  testWidgets('muting, pausing and switching modes keep the intended music', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    const channel = MethodChannel('hexa_bloom/sounds');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return null;
    });
    final music = _Music();
    final audio = DeviceAudioManager(musicPlayer: music);
    await audio.playMusic('home');
    await audio.configure(music: false, sfx: true);
    await audio.playMusic('tower');
    expect(music.state, PlayerState.paused);
    await audio.configure(music: true, sfx: true);
    expect(music.played.last, 'audio/music/2_gameplay.mp3');
    await audio.pauseAll();
    await audio.sfx('tap');
    await audio.playMusic('adventure');
    expect(music.state, PlayerState.paused);
    await audio.resumeAll();
    expect(music.played.last, 'audio/music/3_gameplay.mp3');
    await audio.playMusic('adventure');
    expect(music.played, hasLength(3));
    final volume = music.volume;
    await audio.sfx('win');
    expect(music.volume, lessThan(volume));
    await tester.pump(const Duration(seconds: 2));
    expect(music.volume, volume);
    await audio.configure(music: true, sfx: false);
    await audio.sfx('bomb');
    expect(calls.where((c) => c.method == 'play'), hasLength(1));
    expect(calls.where((c) => c.method == 'stopAll'), hasLength(2));
    expect(music.state, PlayerState.playing);
    await audio.dispose();
  });

  test('tower plays one distinct cue for ice, stone, a bomb and a chain', () {
    const cell = (column: 0, row: 0);
    final piece = TowerPiece(0, TileColorType.coral);
    final bomb = TowerPiece(1, TileColorType.aqua)..power = TowerPower.bomb;
    final hit = (cell, piece);
    final power = (cell, bomb);
    expect(towerSound(null), 'invalid');
    expect(
      towerSound(
        TowerBlast(
          popped: [hit],
          fired: [],
          freed: [(cell, piece, TowerCover.ice)],
        ),
      ),
      'ice',
    );
    piece.cover = TowerCover.stone;
    expect(towerSound(TowerBlast(popped: [hit], fired: [])), 'break');
    expect(towerSound(TowerBlast(popped: [hit], fired: [power])), 'bomb');
    expect(
      towerSound(TowerBlast(popped: [hit], fired: [power, power])),
      'chain',
    );
  });
}
