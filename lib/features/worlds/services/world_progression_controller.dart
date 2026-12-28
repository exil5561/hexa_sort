import '../domain/world_definition.dart';

class WorldProgressionController {
  const WorldProgressionController(this.worlds);

  final List<WorldDefinition> worlds;

  WorldDefinition worldForLevel(int level) {
    for (final world in worlds) {
      if (world.containsLevel(level)) return world;
    }
    if (worlds.isEmpty) throw StateError('At least one world is required.');
    if (level < worlds.first.firstLevel) return worlds.first;
    // After the story the gardens come around again.
    final index = (level - worlds.last.lastLevel - 1) ~/ 25;
    return worlds[index % worlds.length];
  }

  Set<String> unlockedWorldIds(int highestUnlockedLevel) => {
    for (final world in worlds)
      if (highestUnlockedLevel >= world.firstLevel) world.id,
  };
}
