import 'hex_coordinate.dart';
import 'stack_model.dart';
import 'tile_model.dart';

enum LevelObjectiveType {
  clearLayers,
  clearColor,
  createBlooms,
  completeChains,
}

class LevelObjective {
  const LevelObjective({
    required this.id,
    required this.type,
    required this.target,
    this.color,
  });

  final String id;
  final LevelObjectiveType type;
  final int target;
  final TileColorType? color;

  factory LevelObjective.fromJson(Map<String, dynamic> json, int index) =>
      LevelObjective(
        id: json['id'] as String? ?? 'objective-$index',
        type: LevelObjectiveType.values.byName(json['type'] as String),
        target: json['target'] as int,
        color: json['color'] == null
            ? null
            : TileColorType.fromKey(json['color'] as String),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'target': target,
    if (color != null) 'color': color!.key,
  };
}

class TrayGenerationPolicy {
  const TrayGenerationPolicy({
    this.traySize = 3,
    this.authoredStackLimit,
    this.minimumLayers = 4,
    this.maximumLayers = 9,
    this.maximumColors = 3,
    this.rescueOccupancyThreshold = .62,
    this.extraRescueSlotThreshold = .78,
    this.refillAfterResolution = true,
    this.allowRescue = true,
    this.roleCycle = const [
      TrayStackRole.complementary,
      TrayStackRole.setup,
      TrayStackRole.risky,
    ],
  });

  final int traySize;
  final int? authoredStackLimit;
  final int minimumLayers;
  final int maximumLayers;
  final int maximumColors;
  final double rescueOccupancyThreshold;
  final double extraRescueSlotThreshold;
  final bool refillAfterResolution;
  final bool allowRescue;
  final List<TrayStackRole> roleCycle;

  factory TrayGenerationPolicy.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const TrayGenerationPolicy();
    final rawRoles = (json['roleCycle'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .map(TrayStackRole.values.byName)
        .toList(growable: false);
    return TrayGenerationPolicy(
      traySize: json['traySize'] as int? ?? 3,
      authoredStackLimit: json['authoredStackLimit'] as int?,
      minimumLayers: json['minimumLayers'] as int? ?? 4,
      maximumLayers: json['maximumLayers'] as int? ?? 9,
      maximumColors: json['maximumColors'] as int? ?? 3,
      rescueOccupancyThreshold:
          (json['rescueOccupancyThreshold'] as num?)?.toDouble() ?? .62,
      extraRescueSlotThreshold:
          (json['extraRescueSlotThreshold'] as num?)?.toDouble() ?? .78,
      refillAfterResolution: json['refillAfterResolution'] as bool? ?? true,
      allowRescue: json['allowRescue'] as bool? ?? true,
      roleCycle: rawRoles.isEmpty
          ? const [
              TrayStackRole.complementary,
              TrayStackRole.setup,
              TrayStackRole.risky,
            ]
          : rawRoles,
    );
  }

  Map<String, dynamic> toJson() => {
    'traySize': traySize,
    if (authoredStackLimit != null) 'authoredStackLimit': authoredStackLimit,
    'minimumLayers': minimumLayers,
    'maximumLayers': maximumLayers,
    'maximumColors': maximumColors,
    'rescueOccupancyThreshold': rescueOccupancyThreshold,
    'extraRescueSlotThreshold': extraRescueSlotThreshold,
    'refillAfterResolution': refillAfterResolution,
    'allowRescue': allowRescue,
    'roleCycle': roleCycle.map((role) => role.name).toList(growable: false),
  };
}

class LevelDefinition {
  const LevelDefinition({
    required this.number,
    required this.name,
    required this.seed,
    required this.activeCells,
    required this.blockedCells,
    required this.initialStacks,
    required this.traySequence,
    required this.availableColors,
    required this.clearThreshold,
    required this.objectives,
    required this.tutorialMessages,
    required this.minimumExpectedPlacements,
    required this.maximumExpectedPlacements,
    this.trayPolicy = const TrayGenerationPolicy(),
    this.moveLimit,
    this.theme = 'skyGarden',
    this.boardShape = 'custom',
    this.difficulty = 1,
    this.generated = false,
    this.debugMetadata = const {},
    this.stoneDurability = 0,
    this.gloomInterval,
  });

  final int number;
  final String name;
  final int seed;
  final Set<HexCoordinate> activeCells;
  final Set<HexCoordinate> blockedCells;
  final Map<HexCoordinate, StackModel> initialStacks;
  final List<TrayStackDefinition> traySequence;
  final TrayGenerationPolicy trayPolicy;
  final List<TileColorType> availableColors;
  final int clearThreshold;
  final List<LevelObjective> objectives;
  final List<String> tutorialMessages;
  final int minimumExpectedPlacements;
  final int maximumExpectedPlacements;
  final int? moveLimit;
  final String theme;
  final String boardShape;
  final int difficulty;
  final bool generated;
  final Map<String, dynamic> debugMetadata;

  /// Adjacent blooms needed to break a stone. Zero keeps stones permanent.
  final int stoneDurability;

  /// Placements without a bloom before the Gloom takes an empty bed.
  final int? gloomInterval;

  bool get isBoss => debugMetadata['isBoss'] == true || number % 25 == 0;

  /// The fourth level of every group is the deliberate difficulty spike.
  bool get isHard => !isBoss && number > 5 && number % 5 == 4;

  /// Reuses a recipe under another level number (calibration tooling).
  LevelDefinition withNumber(int number) => copyWith(number: number);

  LevelDefinition copyWith({
    int? number,
    int? seed,
    Set<HexCoordinate>? activeCells,
    Set<HexCoordinate>? blockedCells,
    Map<HexCoordinate, StackModel>? initialStacks,
    List<TrayStackDefinition>? traySequence,
    TrayGenerationPolicy? trayPolicy,
    List<TileColorType>? availableColors,
    List<LevelObjective>? objectives,
    int? minimumExpectedPlacements,
    int? maximumExpectedPlacements,
    String? boardShape,
    Map<String, dynamic>? debugMetadata,
    int? stoneDurability,
    int? gloomInterval,
  }) => LevelDefinition(
    number: number ?? this.number,
    name: name,
    seed: seed ?? this.seed,
    activeCells: activeCells ?? this.activeCells,
    blockedCells: blockedCells ?? this.blockedCells,
    initialStacks: initialStacks ?? this.initialStacks,
    traySequence: traySequence ?? this.traySequence,
    trayPolicy: trayPolicy ?? this.trayPolicy,
    availableColors: availableColors ?? this.availableColors,
    clearThreshold: clearThreshold,
    objectives: objectives ?? this.objectives,
    tutorialMessages: tutorialMessages,
    minimumExpectedPlacements:
        minimumExpectedPlacements ?? this.minimumExpectedPlacements,
    maximumExpectedPlacements:
        maximumExpectedPlacements ?? this.maximumExpectedPlacements,
    moveLimit: moveLimit,
    theme: theme,
    boardShape: boardShape ?? this.boardShape,
    difficulty: difficulty,
    generated: generated,
    debugMetadata: debugMetadata ?? this.debugMetadata,
    stoneDurability: stoneDurability ?? this.stoneDurability,
    gloomInterval: gloomInterval ?? this.gloomInterval,
  );

  LevelObjective get primaryObjective => objectives.first;

  Map<String, dynamic> toJson() => {
    'schemaVersion': 2,
    'number': number,
    'name': name,
    'seed': seed,
    'active': activeCells.map((cell) => cell.toJson()).toList(growable: false),
    'blocked': blockedCells
        .map((cell) => cell.toJson())
        .toList(growable: false),
    'initialStacks': [
      for (final entry in initialStacks.entries)
        {
          'coordinate': entry.key.toJson(),
          'tiles': entry.value.colorsBottomToTop
              .map((color) => color.key)
              .toList(growable: false),
        },
    ],
    'tray': [
      for (final definition in traySequence)
        {
          'role': definition.role.name,
          'layers': definition.layersBottomToTop
              .map((color) => color.key)
              .toList(growable: false),
        },
    ],
    'trayPolicy': trayPolicy.toJson(),
    'colors': availableColors.map((color) => color.key).toList(growable: false),
    'clearThreshold': clearThreshold,
    'objectives': objectives
        .map((objective) => objective.toJson())
        .toList(growable: false),
    'tutorial': tutorialMessages,
    'minimumExpectedPlacements': minimumExpectedPlacements,
    'maximumExpectedPlacements': maximumExpectedPlacements,
    if (moveLimit != null) 'moveLimit': moveLimit,
    'theme': theme,
    'boardShape': boardShape,
    'difficulty': difficulty,
    'generated': generated,
    'debugMetadata': debugMetadata,
    if (stoneDurability > 0) 'stoneDurability': stoneDurability,
    if (gloomInterval != null) 'gloomInterval': gloomInterval,
  };

  factory LevelDefinition.fromJson(Map<String, dynamic> json) {
    final number = json['number'] as int;
    final initial = <HexCoordinate, StackModel>{};
    for (final raw in (json['initialStacks'] as List<dynamic>? ?? const [])) {
      final value = raw as Map<String, dynamic>;
      final coordinate = HexCoordinate.fromJson(
        value['coordinate'] as List<dynamic>,
      );
      final colors = (value['tiles'] as List<dynamic>)
          .cast<String>()
          .map(TileColorType.fromKey)
          .toList();
      initial[coordinate] = StackModel([
        for (var i = 0; i < colors.length; i++)
          TileModel(
            id: 'level-$number-${coordinate.q}-${coordinate.r}-$i',
            color: colors[i],
          ),
      ]);
    }
    final rawObjectives = json['objectives'] as List<dynamic>?;
    final objectives = rawObjectives == null
        ? [
            LevelObjective(
              id: 'clear-layers',
              type: LevelObjectiveType.clearLayers,
              target: json['targetTiles'] as int,
            ),
          ]
        : [
            for (var i = 0; i < rawObjectives.length; i++)
              LevelObjective.fromJson(
                rawObjectives[i] as Map<String, dynamic>,
                i,
              ),
          ];
    return LevelDefinition(
      number: number,
      name: json['name'] as String,
      seed: json['seed'] as int,
      activeCells: (json['active'] as List<dynamic>)
          .map((value) => HexCoordinate.fromJson(value as List<dynamic>))
          .toSet(),
      blockedCells: (json['blocked'] as List<dynamic>? ?? const [])
          .map((value) => HexCoordinate.fromJson(value as List<dynamic>))
          .toSet(),
      initialStacks: initial,
      traySequence: (json['tray'] as List<dynamic>)
          .map(_trayDefinitionFromJson)
          .toList(growable: false),
      trayPolicy: TrayGenerationPolicy.fromJson(
        json['trayPolicy'] as Map<String, dynamic>?,
      ),
      availableColors: (json['colors'] as List<dynamic>)
          .cast<String>()
          .map(TileColorType.fromKey)
          .toList(),
      clearThreshold: json['clearThreshold'] as int,
      objectives: objectives,
      tutorialMessages: (json['tutorial'] as List<dynamic>? ?? const [])
          .cast<String>(),
      minimumExpectedPlacements: json['minimumExpectedPlacements'] as int? ?? 1,
      maximumExpectedPlacements:
          json['maximumExpectedPlacements'] as int? ?? 999,
      moveLimit: json['moveLimit'] as int?,
      theme: json['theme'] as String? ?? 'skyGarden',
      boardShape: json['boardShape'] as String? ?? 'custom',
      difficulty: json['difficulty'] as int? ?? number,
      generated: json['generated'] as bool? ?? false,
      debugMetadata: json['debugMetadata'] as Map<String, dynamic>? ?? const {},
      stoneDurability: json['stoneDurability'] as int? ?? 0,
      gloomInterval: json['gloomInterval'] as int?,
    );
  }
}

TrayStackDefinition _trayDefinitionFromJson(dynamic raw) {
  if (raw is List<dynamic>) {
    return TrayStackDefinition(
      layersBottomToTop: raw
          .cast<String>()
          .map(TileColorType.fromKey)
          .toList(growable: false),
    );
  }
  final value = raw as Map<String, dynamic>;
  return TrayStackDefinition(
    layersBottomToTop: (value['layers'] as List<dynamic>)
        .cast<String>()
        .map(TileColorType.fromKey)
        .toList(growable: false),
    role: TrayStackRole.values.byName(
      value['role'] as String? ?? TrayStackRole.singleColor.name,
    ),
  );
}
