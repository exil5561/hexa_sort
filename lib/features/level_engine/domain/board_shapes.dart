import '../../gameplay/domain/hex_coordinate.dart';

/// Hand-drawn garden silhouettes.
///
/// Rows use doubled-width columns: a cell sits where column + row is even, so
/// the drawings below look exactly like the board on screen.
abstract final class BoardShapes {
  static const Map<String, List<String>> _drawings = {
    'bloomRing': ['  X X X', ' X X X X', 'X X X X X', ' X X X X', '  X X X'],
    'heart': [
      '  X   X',
      ' X X X X',
      'X X X X X',
      ' X X X X',
      '  X X X',
      '   X X',
    ],
    'butterfly': ['X X   X X', ' X X X X', '  X X X', ' X X X X', 'X X   X X'],
    'hourglass': ['X X X X X', ' X X X X', '  X X X', ' X X X X', 'X X X X X'],
    'diamond': [
      '    X',
      '   X X',
      '  X X X',
      ' X X X X',
      '  X X X',
      '   X X',
      '    X',
    ],
    'crown': ['X   X   X', ' X X X X', 'X X X X X', ' X X X X', '  X X X'],
    'river': ['X X X', ' X X X', '  X X X', '   X X X', '  X X X', ' X X X'],
    'moon': ['  X X X', ' X X X X', 'X X X', ' X X X X', '  X X X'],
    'lake': ['  X X X', ' X X X X', 'X X   X X', ' X X X X', '  X X X'],
    'bossCrown': [
      'X   X   X',
      ' X X X X',
      'X X X X X',
      ' X X X X',
      'X X X X X',
    ],
  };

  static Iterable<String> get names => _drawings.keys;

  static Set<HexCoordinate> cells(String name) {
    final rows = _drawings[name];
    if (rows == null) throw ArgumentError.value(name, 'name', 'Unknown shape');
    final result = <HexCoordinate>{};
    for (var row = 0; row < rows.length; row++) {
      for (var column = 0; column < rows[row].length; column++) {
        if (rows[row][column] != 'X') continue;
        assert((column + row).isEven, '$name row $row breaks the hex grid.');
        result.add(HexCoordinate((column - row) ~/ 2 - 1, row - 2));
      }
    }
    return result;
  }
}
