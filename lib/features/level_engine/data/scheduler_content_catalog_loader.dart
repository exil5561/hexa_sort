import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/mechanic_schedule.dart';

abstract final class SchedulerContentCatalogLoader {
  static const assetPath = 'assets/level_engine/core_content_catalog.json';

  static Future<SchedulerContentCatalog> load({AssetBundle? bundle}) async {
    final raw = await (bundle ?? rootBundle).loadString(assetPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    if (json['schemaVersion'] != 1) {
      throw FormatException(
        'Unsupported scheduler content schema: ${json['schemaVersion']}',
      );
    }
    return SchedulerContentCatalog.fromJson(json);
  }
}
