import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';

void main() {
  test('locale selection survives settings serialization', () {
    const settings = GameSettings(
      musicEnabled: false,
      reducedMotion: true,
      localeTag: 'zh-Hant',
    );

    final restored = GameSettings.fromJson(settings.toJson());

    expect(restored.localeTag, 'zh-Hant');
    expect(restored.musicEnabled, isFalse);
    expect(restored.reducedMotion, isTrue);
  });

  test('older settings default to the system locale', () {
    final restored = GameSettings.fromJson(const <String, dynamic>{});
    expect(restored.localeTag, 'system');
  });
}
