import 'package:flutter/services.dart';

class HapticManager {
  const HapticManager({required this.enabled});

  final bool enabled;

  Future<void> selection() async {
    if (enabled) await HapticFeedback.selectionClick();
  }

  Future<void> placement() async {
    if (enabled) await HapticFeedback.lightImpact();
  }

  Future<void> clear() async {
    if (enabled) await HapticFeedback.mediumImpact();
  }

  Future<void> invalid() async {
    if (enabled) await HapticFeedback.vibrate();
  }

  Future<void> victory() async {
    if (!enabled) return;
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 90));
    await HapticFeedback.lightImpact();
  }
}
