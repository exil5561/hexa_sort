import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';

abstract interface class AudioManager {
  Future<void> configure({required bool music, required bool sfx});
  Future<void> playMusic(String track);
  Future<void> sfx(String name, {double volume = 0.7});
  Future<void> pauseAll();
  Future<void> resumeAll();
  Future<void> dispose();
}

class DeviceAudioManager with WidgetsBindingObserver implements AudioManager {
  DeviceAudioManager({Random? random}) : _random = random ?? Random() {
    WidgetsBinding.instance.addObserver(this);
  }

  static const _homeTrack = '1_home';
  static const _gameplayTracks = ['1_gameplay', '2_gameplay', '3_gameplay'];

  final Random _random;
  final AudioPlayer _music = AudioPlayer(playerId: 'music');
  final List<AudioPlayer> _sfxPool = List.generate(
    4,
    (index) => AudioPlayer(playerId: 'sfx-$index'),
  );
  int _sfxIndex = 0;
  bool musicEnabled = true;
  bool sfxEnabled = true;
  bool _lifecycleSuspended = false;
  bool _manualPaused = false;
  String? _musicKey;
  String? _musicAsset;

  bool get _silenced => _lifecycleSuspended || _manualPaused;

  @override
  Future<void> configure({required bool music, required bool sfx}) async {
    musicEnabled = music;
    sfxEnabled = sfx;
    if (!music) {
      await _music.pause();
    } else if (_musicKey != null && !_silenced) {
      await _ensureMusicPlaying();
    }
  }

  @override
  Future<void> playMusic(String track) async {
    if (_musicKey == track && _musicAsset != null) {
      if (musicEnabled && !_silenced) {
        await _ensureMusicPlaying();
      }
      return;
    }

    _musicKey = track;
    _musicAsset = switch (track) {
      'home' => _homeTrack,
      'gameplay' =>
        _gameplayTracks[_random.nextInt(_gameplayTracks.length)],
      _ => track,
    };

    await _music.setReleaseMode(ReleaseMode.loop);
    await _music.setVolume(0.28);
    if (musicEnabled && !_silenced) {
      await _music.play(AssetSource('audio/music/$_musicAsset.mp3'));
    }
  }

  @override
  Future<void> sfx(String name, {double volume = 0.7}) async {
    if (!sfxEnabled || _silenced) return;
    final player = _sfxPool[_sfxIndex++ % _sfxPool.length];
    await player.stop();
    await player.setVolume(volume);
    await player.play(AssetSource('audio/sfx/$name.wav'));
  }

  @override
  Future<void> pauseAll() async {
    _manualPaused = true;
    await _haltPlayback();
  }

  @override
  Future<void> resumeAll() async {
    _manualPaused = false;
    if (!_silenced) {
      await _ensureMusicPlaying();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _onLifecycleResume();
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _onLifecycleSuspend();
      case AppLifecycleState.inactive:
        break;
    }
  }

  Future<void> _onLifecycleSuspend() async {
    if (_lifecycleSuspended) return;
    _lifecycleSuspended = true;
    await _haltPlayback();
  }

  Future<void> _onLifecycleResume() async {
    if (!_lifecycleSuspended) return;
    _lifecycleSuspended = false;
    if (!_silenced) {
      await _ensureMusicPlaying();
    }
  }

  Future<void> _haltPlayback() async {
    await _music.pause();
    for (final player in _sfxPool) {
      await player.stop();
    }
  }

  Future<void> _ensureMusicPlaying() async {
    if (!musicEnabled || _musicKey == null || _musicAsset == null) return;

    final state = _music.state;
    if (state == PlayerState.paused) {
      await _music.resume();
      return;
    }
    if (state == PlayerState.playing) return;

    await _music.setReleaseMode(ReleaseMode.loop);
    await _music.setVolume(0.28);
    await _music.play(AssetSource('audio/music/$_musicAsset.mp3'));
  }

  @override
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    await _music.dispose();
    for (final player in _sfxPool) {
      await player.dispose();
    }
  }
}
