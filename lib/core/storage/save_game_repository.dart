import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../app/configuration/app_config.dart';
import '../../features/level_engine/domain/experience_models.dart';

class SaveGameRepository {
  SaveGameRepository(this._preferences);

  final SharedPreferences _preferences;

  static const _settingsKey = 'hexa_bloom.settings.v1';
  static const _progressKey = 'hexa_bloom.progress.v1';
  static const _experienceKey = 'hexa_bloom.experience.v1';
  static const _generatedLevelsKey = 'hexa_bloom.generated-levels.v2';
  static const _generationLogKey = 'hexa_bloom.generation-log.v1';

  Map<String, dynamic> loadSettings() => _safeMap(_settingsKey);
  Map<String, dynamic> loadProgress() => _safeMap(_progressKey);
  PlayerExperienceHistory loadExperience() {
    final value = _safeMap(_experienceKey);
    return value.isEmpty
        ? PlayerExperienceHistory()
        : PlayerExperienceHistory.fromJson(value);
  }

  Map<String, dynamic> loadGeneratedLevels() => _safeMap(_generatedLevelsKey);

  List<Map<String, dynamic>> loadGenerationLog() =>
      (_safeMap(_generationLogKey)['entries'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();

  Future<void> saveSettings(Map<String, dynamic> value) =>
      _preferences.setString(
        _settingsKey,
        jsonEncode({'version': AppConfig.saveVersion, ...value}),
      );

  Future<void> saveProgress(Map<String, dynamic> value) =>
      _preferences.setString(
        _progressKey,
        jsonEncode({'version': AppConfig.saveVersion, ...value}),
      );

  Future<void> saveExperience(PlayerExperienceHistory value) =>
      _preferences.setString(
        _experienceKey,
        jsonEncode({'version': AppConfig.saveVersion, ...value.toJson()}),
      );

  Future<void> saveGeneratedLevels(Map<String, dynamic> value) =>
      _preferences.setString(
        _generatedLevelsKey,
        jsonEncode({'version': AppConfig.saveVersion, ...value}),
      );

  Future<void> saveGenerationLog(List<Map<String, dynamic>> entries) =>
      _preferences.setString(
        _generationLogKey,
        jsonEncode({
          'version': AppConfig.saveVersion,
          'entries': entries.take(300).toList(growable: false),
        }),
      );

  Map<String, dynamic> _safeMap(String key) {
    try {
      final raw = _preferences.getString(key);
      if (raw == null) return {};
      final value = jsonDecode(raw);
      if (value is! Map<String, dynamic>) return {};
      if ((value['version'] as int? ?? 0) > AppConfig.saveVersion) return {};
      return value;
    } on FormatException {
      return {};
    }
  }

  Future<void> reset() async {
    await _preferences.remove(_settingsKey);
    await _preferences.remove(_progressKey);
    await _preferences.remove(_experienceKey);
    await _preferences.remove(_generatedLevelsKey);
    await _preferences.remove(_generationLogKey);
  }
}
