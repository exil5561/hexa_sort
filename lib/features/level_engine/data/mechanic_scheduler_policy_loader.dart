import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/mechanic_schedule.dart';

abstract final class MechanicSchedulerPolicyLoader {
  static const assetPath = 'assets/level_engine/mechanic_scheduler_policy.json';

  static Future<MechanicSchedulerPolicy> load({AssetBundle? bundle}) async {
    final raw = await (bundle ?? rootBundle).loadString(assetPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    if (json['schemaVersion'] != 1) {
      throw FormatException(
        'Unsupported MECHANIC_SCHEDULER schema: ${json['schemaVersion']}',
      );
    }
    return MechanicSchedulerPolicy.fromJson(json);
  }
}
