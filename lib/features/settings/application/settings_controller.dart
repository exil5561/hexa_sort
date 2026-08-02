import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/save_game_repository.dart';

class GameSettings {
  const GameSettings({
    this.musicEnabled = true,
    this.sfxEnabled = true,
    this.vibrationEnabled = true,
    this.reducedMotion = false,
    this.highContrast = false,
    this.localeTag = 'system',
  });

  final bool musicEnabled;
  final bool sfxEnabled;
  final bool vibrationEnabled;
  final bool reducedMotion;
  final bool highContrast;
  final String localeTag;

  GameSettings copyWith({
    bool? musicEnabled,
    bool? sfxEnabled,
    bool? vibrationEnabled,
    bool? reducedMotion,
    bool? highContrast,
    String? localeTag,
  }) => GameSettings(
    musicEnabled: musicEnabled ?? this.musicEnabled,
    sfxEnabled: sfxEnabled ?? this.sfxEnabled,
    vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    reducedMotion: reducedMotion ?? this.reducedMotion,
    highContrast: highContrast ?? this.highContrast,
    localeTag: localeTag ?? this.localeTag,
  );

  Map<String, dynamic> toJson() => {
    'musicEnabled': musicEnabled,
    'sfxEnabled': sfxEnabled,
    'vibrationEnabled': vibrationEnabled,
    'reducedMotion': reducedMotion,
    'highContrast': highContrast,
    'localeTag': localeTag,
  };

  factory GameSettings.fromJson(Map<String, dynamic> json) => GameSettings(
    musicEnabled: json['musicEnabled'] as bool? ?? true,
    sfxEnabled: json['sfxEnabled'] as bool? ?? true,
    vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
    reducedMotion: json['reducedMotion'] as bool? ?? false,
    highContrast: json['highContrast'] as bool? ?? false,
    localeTag: json['localeTag'] as String? ?? 'system',
  );
}

final saveGameRepositoryProvider = Provider<SaveGameRepository>(
  (ref) => throw UnimplementedError(
    'SaveGameRepository must be overridden at startup.',
  ),
);

final settingsProvider = NotifierProvider<SettingsController, GameSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<GameSettings> {
  SaveGameRepository get _repository => ref.read(saveGameRepositoryProvider);

  @override
  GameSettings build() => GameSettings.fromJson(_repository.loadSettings());

  void setMusic(bool value) => _update(state.copyWith(musicEnabled: value));
  void setSfx(bool value) => _update(state.copyWith(sfxEnabled: value));
  void setVibration(bool value) =>
      _update(state.copyWith(vibrationEnabled: value));
  void setReducedMotion(bool value) =>
      _update(state.copyWith(reducedMotion: value));
  void setHighContrast(bool value) =>
      _update(state.copyWith(highContrast: value));
  void setLocaleTag(String value) => _update(state.copyWith(localeTag: value));

  void _update(GameSettings value) {
    state = value;
    _repository.saveSettings(value.toJson());
  }
}
