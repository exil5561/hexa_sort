abstract interface class AnalyticsService {
  void event(String name, [Map<String, Object?> parameters = const {}]);
}

class DebugAnalyticsService implements AnalyticsService {
  const DebugAnalyticsService();

  @override
  void event(String name, [Map<String, Object?> parameters = const {}]) {
    assert(() {
      // Kept local intentionally; swap this implementation at composition root.
      return true;
    }());
  }
}
