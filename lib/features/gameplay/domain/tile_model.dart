enum TileColorType {
  coral('coral', 0xFFFF384D, 'bloom'),
  aqua('aqua', 0xFF00BFFF, 'dew'),
  lemon('lemon', 0xFFFFCA0A, 'sunBloom'),
  lavender('lavender', 0xFF9046FF, 'magicSeed'),
  mint('mint', 0xFF33CC42, 'leaf'),
  orange('orange', 0xFFFF7914, 'butterfly'),
  pink('pink', 0xFFFF38AF, 'flower');

  const TileColorType(this.key, this.argb, this.symbol);
  final String key;
  final int argb;
  final String symbol;

  static TileColorType fromKey(String key) =>
      values.firstWhere((value) => value.key == key);
}

enum TileLayerAnimationState { settled, lifting, transferring, clearing }

class TileModel {
  TileModel({
    required this.id,
    required this.color,
    this.logicalOrder = 0,
    this.visualOrder = 0,
    this.animationState = TileLayerAnimationState.settled,
  });

  final String id;
  final TileColorType color;
  int logicalOrder;
  int visualOrder;
  TileLayerAnimationState animationState;

  TileModel copy() => TileModel(
    id: id,
    color: color,
    logicalOrder: logicalOrder,
    visualOrder: visualOrder,
    animationState: animationState,
  );
}
