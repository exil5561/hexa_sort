import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const fontAssets = <String>[
    'assets/fonts/NotoSans-Regular.ttf',
    'assets/fonts/NotoSans-Bold.ttf',
    'assets/fonts/NotoSansArabic-Regular.ttf',
    'assets/fonts/NotoSansArabic-Bold.ttf',
    'assets/fonts/NotoSansDevanagari-Variable.ttf',
  ];

  test('bundled localization fonts are valid TrueType assets', () async {
    for (final asset in fontAssets) {
      final bytes = await rootBundle.load(asset);
      expect(bytes.lengthInBytes, greaterThan(100000), reason: asset);
      expect(
        bytes.buffer.asUint8List(bytes.offsetInBytes, 4),
        orderedEquals(const <int>[0, 1, 0, 0]),
        reason: '$asset must start with the TrueType signature',
      );
    }
  });
}
