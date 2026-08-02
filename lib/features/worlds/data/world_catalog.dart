import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/world_definition.dart';

class WorldCatalog {
  const WorldCatalog(this.worlds);

  final List<WorldDefinition> worlds;

  static Future<WorldCatalog> load({AssetBundle? bundle}) async {
    final raw = await (bundle ?? rootBundle).loadString(
      'assets/worlds/worlds.json',
    );
    final json = jsonDecode(raw) as Map<String, dynamic>;
    if (json['schemaVersion'] != 1) {
      throw FormatException(
        'Unsupported world schema: ${json['schemaVersion']}',
      );
    }
    return WorldCatalog(
      (json['worlds'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(WorldDefinition.fromJson)
          .toList(growable: false),
    );
  }
}
