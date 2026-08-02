enum TileColorType {
  coral('coral', 0xFFFF6F7D, 'bloom'),
  aqua('aqua', 0xFF45C9DF, 'dew'),
  lemon('lemon', 0xFFFFD85A, 'sunBloom'),
  lavender('lavender', 0xFFA88AF4, 'magicSeed'),
  mint('mint', 0xFF62D5A8, 'leaf'),
  orange('orange', 0xFFFF9A52, 'butterfly'),
  pink('pink', 0xFFFF82BE, 'flower');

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
