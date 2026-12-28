import 'adventure.dart';

/// Pieces that levels are put together from. The last line is the ground,
/// two cells deep; see [AdventureMap.parse] for the letters.
const _pieces = <String, List<String>>{
  'start': [
    '................', //
    '....P....o.o.o..',
    '################',
  ],
  'goal': ['..oo..........', '........F.....', '##############'],
  'check': [
    '...C....', //
    '########',
  ],
  'bricks': [
    '.......*......',
    '..............',
    '......b?b..?..',
    '..............',
    '..##..........',
    '..##.......g..',
    '##############',
  ],
  'gap': [
    '......o.......',
    '.....o.o......',
    '..............',
    '#####...######',
  ],
  'hill': [
    '.......*.......',
    '...............',
    '...............',
    '......###......',
    '....#######.o..',
    '....#######.o..',
    '..#########.g..',
    '###############',
  ],
  'hops': [
    '.......*........',
    '................',
    '......===.......',
    '..........oo....',
    '..===.....===...',
    '................',
    '##...........###',
  ],
  'thorns': [
    '.....?b?......',
    '..............',
    '....o.....o...',
    '...^^....^^...',
    '##############',
  ],
  'spring': [
    '.........*....',
    '..............',
    '........oo....',
    '.......=====..',
    '..............',
    '..............',
    '....o.........',
    '....o.........',
    '....o.........',
    '....S.........',
    '##############',
  ],
  'ferry': [
    '......*.......',
    '..............',
    '...o..o..o....',
    '..............',
    '###h.===..####',
  ],
  'lift': [
    '..........*...',
    '..............',
    '...o..=======.',
    '..............',
    '...o..........',
    '....====......',
    '...o..........',
    '..............',
    '###v..########',
  ],
  'patrol': [
    '...?..b?b.....',
    '..............',
    '..............',
    '......g....g..',
    '##############',
  ],
  'flyers': [
    '.....o.....o..',
    '..............',
    '.....f.....f..',
    '..............',
    '####...###...#',
  ],
  'tower': [
    '...........*...',
    '...............',
    '..........===..',
    '...............',
    '......===......',
    '...............',
    '..===..........',
    '...............',
    '......^^^......',
    '###############',
  ],
  'stones': [
    '......o...o.......',
    '..................',
    '..................',
    '###..##..##..#####',
  ],
  'ridge': [
    '......oooo.....',
    '...............',
    '...###..###....',
    '...###..###.g..',
    '######..#######',
  ],
  // The den of the Gloom; as wide as AdventureBoss.arena plus the gate.
  'den': [
    '...............G',
    '...............G',
    '...............G',
    '...............G',
    '...*.......*...G',
    '...............G',
    '...............G',
    '..===.....===..G',
    '...............G',
    '...........B...G',
    '################',
  ],
  'garden': [
    '....ooo.....',
    '....===.....',
    '............',
    '..=.....=...',
    '......g.....',
    '############',
  ],
};

class AdventureLevel {
  const AdventureLevel(this.number, this._sequence);

  final int number;
  final String _sequence;

  /// Which of the four gardens the level looks like.
  int get world => (number - 1) ~/ AdventureLevels.perWorld;

  /// The last level of every garden belongs to the Gloom.
  bool get boss => number % AdventureLevels.perWorld == 0;

  AdventureMap build() {
    final names = _sequence.split(' ');
    var height = 0;
    final pieces = <List<String>>[];
    for (final name in ['start', ...names, 'goal']) {
      // A dash leaves out the star of a piece.
      final plain = name.endsWith('-');
      final piece = _pieces[plain ? name.substring(0, name.length - 1) : name]!;
      pieces.add([
        for (final row in piece) plain ? row.replaceAll('*', 'o') : row,
        piece.last.replaceAll(RegExp('[^#]'), '.'),
      ]);
      if (pieces.last.length > height) height = pieces.last.length;
    }
    height += 2;
    return AdventureMap.parse([
      for (var row = 0; row < height; row++)
        [
          for (final piece in pieces)
            row < height - piece.length
                ? '.' * piece.first.length
                : piece[row - (height - piece.length)],
        ].join(),
    ], power: world);
  }
}

abstract final class AdventureLevels {
  static const perWorld = 4;

  /// Every level holds exactly three stars.
  static const all = [
    // Seed Garden: running, jumping and the first Gloomlings.
    AdventureLevel(1, 'bricks gap hill check garden hops'),
    AdventureLevel(2, 'patrol gap bricks thorns check hill spring'),
    AdventureLevel(3, 'garden hops thorns spring check stones bricks patrol'),
    AdventureLevel(4, 'garden bricks check den'),
    // Butterfly Meadow: lifts over wide gaps.
    AdventureLevel(5, 'ridge ferry garden hill check thorns spring gap'),
    AdventureLevel(6, 'patrol lift stones bricks check ferry ridge garden'),
    AdventureLevel(7, 'thorns ferry spring- check patrol lift hops- hill'),
    AdventureLevel(8, 'patrol ferry check den'),
    // Crystal Lake: flying Gloomlings and high towers.
    AdventureLevel(9, 'flyers tower gap ferry check ridge spring patrol'),
    AdventureLevel(10, 'stones lift flyers check tower hops- thorns bricks'),
    AdventureLevel(11, 'hops flyers ferry- patrol check stones tower lift'),
    AdventureLevel(12, 'flyers tower check den'),
    // Bloom Forest: everything at once.
    AdventureLevel(13, 'ridge tower- flyers lift check ferry stones spring'),
    AdventureLevel(14, 'flyers ferry- hops check patrol lift- tower hill'),
    AdventureLevel(
      15,
      'thorns lift stones flyers check tower ferry- ridge spring- hops patrol',
    ),
    AdventureLevel(16, 'thorns lift flyers check den'),
  ];
}
