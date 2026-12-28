/// Something the player can buy with petals and put on Pip's island.
///
/// A new one needs its picture in `assets/images/props`, a line here and its
/// name in `daily_translations.dart`.
enum GardenDecor {
  mushrooms(60, .15, GardenSpot(.2, .85)),
  daisies(90, .17, GardenSpot(.82, .9)),
  crystals(140, .18, GardenSpot(.08, .5)),
  butterflyTeal(160, .12, GardenSpot(.24, .5), file: 'butterfly_teal'),
  column(220, .24, GardenSpot(.92, .4)),
  birdCoral(260, .13, GardenSpot(.96, .6), file: 'bird_coral'),
  bridge(320, .2, GardenSpot(.76, .6)),
  chest(420, .17, GardenSpot(.95, .75)),
  birdViolet(500, .15, GardenSpot(.3, .15), file: 'bird_violet'),
  pond(650, .24, GardenSpot(.16, .7)),
  gate(900, .32, GardenSpot(.85, .1));

  const GardenDecor(this.price, this.size, this.home, {String? file})
    : _file = file;

  /// Petals.
  final int price;

  /// Height as a share of the garden's height.
  final double size;

  /// Where it goes first.
  final GardenSpot home;
  final String? _file;

  String get asset => 'assets/images/props/${_file ?? name}.webp';

  /// Flies above the island instead of standing on it.
  bool get flies =>
      this == butterflyTeal || this == birdCoral || this == birdViolet;

  bool get flaps => this == butterflyTeal;

  static GardenDecor? named(String name) {
    for (final decor in values) {
      if (decor.name == name) return decor;
    }
    return null;
  }
}

/// A place in the garden. [x] runs from the left edge of the ground to the
/// right one and [y] from the back to the front, both 0 to 1, so that it means
/// the same on every world's island. For what flies it is a place in the sky.
class GardenSpot {
  const GardenSpot(this.x, this.y, {this.flipped = false});

  final double x;
  final double y;
  final bool flipped;

  GardenSpot moved(double dx, double dy) => GardenSpot(
    (x + dx).clamp(0.0, 1.0),
    (y + dy).clamp(0.0, 1.0),
    flipped: flipped,
  );

  GardenSpot get turned => GardenSpot(x, y, flipped: !flipped);

  List<Object> toJson() => [
    (x * 1000).round() / 1000,
    (y * 1000).round() / 1000,
    flipped,
  ];

  static GardenSpot? fromJson(Object? json) => switch (json) {
    [final num x, final num y, final bool flipped] => GardenSpot(
      x.toDouble().clamp(0.0, 1.0),
      y.toDouble().clamp(0.0, 1.0),
      flipped: flipped,
    ),
    _ => null,
  };
}
