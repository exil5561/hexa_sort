import 'dart:ui';

/// Colours of the floating bed a world is played on.
class BoardSkin {
  const BoardSkin({
    required this.top,
    required this.topEdge,
    required this.soil,
    required this.soilDark,
    required this.cell,
    required this.cellDeep,
    required this.tray,
    required this.trayDeep,
    this.crystal = false,
  });

  final bool crystal;
  final Color top;
  final Color topEdge;
  final Color soil;
  final Color soilDark;
  final Color cell;
  final Color cellDeep;
  final Color tray;
  final Color trayDeep;

  static BoardSkin forWorld(String worldId) => switch (worldId) {
    'butterfly_meadow' => const BoardSkin(
      top: Color(0xFFFF6AC6),
      topEdge: Color(0xFFE9F7A5),
      soil: Color(0xFFAB36CE),
      soilDark: Color(0xFF6B3F5B),
      cell: Color(0xFFFFEBD9),
      cellDeep: Color(0xFFE3B6A6),
      tray: Color(0xFFFFF3E6),
      trayDeep: Color(0xFFE2AFA0),
    ),
    'crystal_lake' => const BoardSkin(
      crystal: true,
      top: Color(0xFF8160FF),
      topEdge: Color(0xFFBDF6F4),
      soil: Color(0xFF942CFA),
      soilDark: Color(0xFF392491),
      cell: Color(0xFFD2DFFF),
      cellDeep: Color(0xFF7683F5),
      tray: Color(0xFF153596),
      trayDeep: Color(0xFF101B68),
    ),
    'bloom_forest' => const BoardSkin(
      top: Color(0xFF00CA82),
      topEdge: Color(0xFFB6E58A),
      soil: Color(0xFF305294),
      soilDark: Color(0xFF352D3D),
      cell: Color(0xFFE3EBCF),
      cellDeep: Color(0xFF8FA682),
      tray: Color(0xFFF1F2DF),
      trayDeep: Color(0xFF6F8B70),
    ),
    _ => const BoardSkin(
      top: Color(0xFF81DF13),
      topEdge: Color(0xFFD6F79B),
      soil: Color(0xFF7D40DE),
      soilDark: Color(0xFF462092),
      cell: Color(0xFFF7F4E3),
      cellDeep: Color(0xFFBFD0AE),
      tray: Color(0xFFFFFBEF),
      trayDeep: Color(0xFFA9C79A),
    ),
  };
}
