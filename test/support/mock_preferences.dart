import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> mockPreferences([
  Map<String, Object> values = const {},
]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}
