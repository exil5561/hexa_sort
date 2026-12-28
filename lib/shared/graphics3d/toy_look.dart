import 'dart:ui' as ui;

import 'material_atlas.dart';

/// Colours of one garden.
class ToyLook {
  const ToyLook({
    required this.sky,
    required this.hills,
    required this.grass,
    required this.soil,
    this.soilMaterial = Material3.soil,
    required this.leaves,
    required this.flowers,
  });

  final List<ui.Color> sky;
  final int hills;
  final int grass;
  final int soil;
  final Material3 soilMaterial;
  final int leaves;
  final List<Material3> flowers;

  static const all = [
    ToyLook(
      sky: [
        ui.Color(0xFF1B0C75),
        ui.Color(0xFF243EE8),
        ui.Color(0xFF00B9FF),
        ui.Color(0xFF65FFDA),
      ],
      hills: 0xFF3079DE,
      grass: 0xFFFFFFFF,
      soil: 0xFFFFFFFF,
      leaves: 0xFFFFFFFF,
      flowers: [Material3.coral, Material3.white, Material3.lemon],
    ),
    ToyLook(
      sky: [
        ui.Color(0xFF4D0CC0),
        ui.Color(0xFF9840FF),
        ui.Color(0xFFFF78C0),
        ui.Color(0xFFFFCD7C),
      ],
      hills: 0xFFE3BDEB,
      grass: 0xFFFFF4B8,
      soil: 0xFFFFC9D8,
      leaves: 0xFFFFE0A8,
      flowers: [Material3.pink, Material3.lavender, Material3.lemon],
    ),
    ToyLook(
      sky: [
        ui.Color(0xFF061661),
        ui.Color(0xFF005AF0),
        ui.Color(0xFF00D7E7),
        ui.Color(0xFF63FECD),
      ],
      hills: 0xFF9ADCE8,
      grass: 0xFFA8F4FF,
      soil: 0xFFE4F2FF,
      soilMaterial: Material3.stone,
      leaves: 0xFFB8FFFF,
      flowers: [Material3.aqua, Material3.white, Material3.lavender],
    ),
    ToyLook(
      sky: [
        ui.Color(0xFF220B6B),
        ui.Color(0xFF6621D1),
        ui.Color(0xFFFF586E),
        ui.Color(0xFFFFBF49),
      ],
      hills: 0xFF9C72C4,
      grass: 0xFFD8E0A8,
      soil: 0xFFD8B4D8,
      leaves: 0xFFE0D0B0,
      flowers: [Material3.orange, Material3.coral, Material3.glow],
    ),
  ];
}
