import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
  DeviceAudioManager({AudioPlayer? musicPlayer})
    : _music = musicPlayer ?? AudioPlayer(playerId: 'music') {
    WidgetsBinding.instance.addObserver(this);
  }

  static const tracks = {
    'home': '1_home',
    'gameplay': '1_gameplay',
    'tower': '2_gameplay',
    'adventure': '3_gameplay',
  };

  final AudioPlayer _music;
  Future<void> _musicChanges = Future.value();
  Timer? _restoreVolume;
  double get _musicVolume => _musicKey == 'home' ? .4 : .32;

  /// Android plays effects on a background thread of its own, see
  /// SoundEffects.kt. The players below would hold up the thread that draws.
  static const _android = MethodChannel('hexa_bloom/sounds');
  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static String _asset(String name) => 'assets/audio/sfx/$name.wav';

  /// Loaded players of every sound effect on all other platforms.
  final Map<String, Future<List<AudioPlayer>>> _voices = {};
  final Map<String, int> _turns = {};
  static const _voicesPerSound = 2;
  static const sounds = [
    'pickup', 'place', 'tap', 'hover', 'invalid', 'chain', 'clear', 'crack', //
    'merge_1', 'merge_2', 'merge_3', 'merge_4', 'merge_5', 'merge_6',
    'reward', 'gloom', 'win', 'fail',
    'merge', 'break', 'hammer', 'brush', 'shuffle', 'jump', 'spring',
    'checkpoint', 'slam', 'splash', 'ice', 'bomb', 'rainbow',
  ];
  final _clock = Stopwatch()..start();
  final _lastPlayed = <String, int>{};
  bool _warmedUp = false;
  bool musicEnabled = true;
  bool sfxEnabled = true;
  bool _lifecycleSuspended = false;
  bool _manualPaused = false;
  String? _musicKey;
  String? _loadedKey;

  bool get _silenced => _lifecycleSuspended || _manualPaused;

  @override
  Future<void> configure({required bool music, required bool sfx}) async {
    final stopEffects = sfxEnabled && !sfx;
    final changeMusic = musicEnabled != music;
    musicEnabled = music;
    sfxEnabled = sfx;
    await Future.wait([
      if (stopEffects) _stopEffects(),
      if (changeMusic) _syncMusic(),
    ]);
  }

  @override
  Future<void> playMusic(String track) async {
    if (!_warmedUp) {
      _warmedUp = true;
      unawaited(_warmUp());
    }
    _musicKey = track;
    await _syncMusic();
  }

  @override
  Future<void> sfx(String name, {double volume = 0.7}) async {
    if (!sfxEnabled || _silenced) return;
    // Several cells can break on one frame. Stacking identical samples clips.
    final now = _clock.elapsedMilliseconds;
    final previous = _lastPlayed[name];
    if (previous != null && now - previous < (name == 'hover' ? 75 : 40)) {
      return;
    }
    _lastPlayed[name] = now;
    if (name == 'win' || name == 'fail') {
      _duckMusic(name == 'win' ? 1550 : 850);
    }
    if (_isAndroid) {
      await _android.invokeMethod<void>('play', {
        'asset': _asset(name),
        'volume': volume,
      });
      return;
    }
    final voices = await _voicesOf(name);
    if (!sfxEnabled || _silenced) return;
    final turn = _turns[name] = ((_turns[name] ?? -1) + 1) % voices.length;
    final player = voices[turn];
    await player.stop();
    await player.setVolume(volume);
    await player.resume();
  }

  Future<List<AudioPlayer>> _voicesOf(String name) =>
      _voices[name] ??= _load(name);

  Future<List<AudioPlayer>> _load(String name) async {
    final voices = <AudioPlayer>[];
    for (var i = 0; i < _voicesPerSound; i++) {
      final player = AudioPlayer(playerId: 'sfx-$name-$i');
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(AssetSource('audio/sfx/$name.wav'));
      voices.add(player);
    }
    return voices;
  }

  /// Loads the effects one by one, so none of them is late the first time.
  Future<void> _warmUp() async {
    for (final name in sounds) {
      try {
        _isAndroid
            ? await _android.invokeMethod<void>('load', _asset(name))
            : await _voicesOf(name);
      } on Object catch (error) {
        debugPrint('Sound $name failed to load: $error');
        unawaited(_voices.remove(name));
      }
    }
  }

  @override
  Future<void> pauseAll() async {
    _manualPaused = true;
    await Future.wait([_syncMusic(), _stopEffects()]);
  }

  @override
  Future<void> resumeAll() async {
    _manualPaused = false;
    if (!_silenced) {
      await _syncMusic();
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
    await Future.wait([_syncMusic(), _stopEffects()]);
  }

  Future<void> _onLifecycleResume() async {
    if (!_lifecycleSuspended) return;
    _lifecycleSuspended = false;
    if (!_silenced) {
      await _syncMusic();
    }
  }

  Future<void> _stopEffects() async {
    if (_isAndroid) return _android.invokeMethod<void>('stopAll');
    for (final voices in [..._voices.values]) {
      for (final player in await voices) {
        await player.stop();
      }
    }
  }

  void _duckMusic(int milliseconds) {
    if (!musicEnabled || _music.state != PlayerState.playing) return;
    _restoreVolume?.cancel();
    unawaited(_music.setVolume(_musicVolume * .3));
    _restoreVolume = Timer(Duration(milliseconds: milliseconds), () {
      unawaited(_music.setVolume(_musicVolume));
    });
  }

  // A screen can change while paused or while its predecessor is loading.
  Future<void> _syncMusic() {
    return _musicChanges = _musicChanges
        .then((_) async {
          final key = _musicKey;
          if (key == null || !musicEnabled || _silenced) {
            if (_music.state == PlayerState.playing) await _music.pause();
            return;
          }
          if (_loadedKey == key) {
            if (_music.state == PlayerState.playing) return;
            if (_music.state == PlayerState.paused) return _music.resume();
          }
          _restoreVolume?.cancel();
          await _music.setReleaseMode(ReleaseMode.loop);
          await _music.setVolume(_musicVolume);
          await _music.play(
            AssetSource('audio/music/${tracks[key] ?? key}.mp3'),
          );
          _loadedKey = key;
        })
        .catchError((Object error) {
          debugPrint('Music playback failed: $error');
        });
  }

  @override
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    _restoreVolume?.cancel();
    await _musicChanges;
    await _music.dispose();
    for (final voices in _voices.values) {
      for (final player in await voices) {
        await player.dispose();
      }
    }
  }
}
