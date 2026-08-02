import 'tile_model.dart';

class StackModel {
  StackModel(Iterable<TileModel> tiles) : tiles = List<TileModel>.of(tiles) {
    _normalizeLayerOrder();
  }

  final List<TileModel> tiles;

  bool get isEmpty => tiles.isEmpty;
  int get height => tiles.length;
  TileColorType? get topColor => tiles.isEmpty ? null : tiles.last.color;
  List<TileColorType> get colorsBottomToTop =>
      tiles.map((tile) => tile.color).toList(growable: false);

  List<TileModel> get topSegment {
    final count = topRunCount;
    return count == 0
        ? const []
        : List.unmodifiable(tiles.sublist(tiles.length - count));
  }

  int get distinctColorCount => tiles.map((tile) => tile.color).toSet().length;

  int get topRunCount {
    final color = topColor;
    if (color == null) return 0;
    var count = 0;
    for (var index = tiles.length - 1; index >= 0; index--) {
      if (tiles[index].color != color) break;
      count++;
    }
    return count;
  }

  List<TileModel> removeTop(int count) {
    if (count < 0 || count > tiles.length) {
      throw RangeError.range(count, 0, tiles.length, 'count');
    }
    final start = tiles.length - count;
    final removed = tiles.sublist(start);
    tiles.removeRange(start, tiles.length);
    _normalizeLayerOrder();
    return removed;
  }

  List<TileModel> removeTopSegment() => removeTop(topRunCount);

  void addTop(Iterable<TileModel> added) {
    tiles.addAll(added);
    _normalizeLayerOrder();
  }

  List<StackColorSegment> get segmentsBottomToTop {
    if (tiles.isEmpty) return const [];
    final result = <StackColorSegment>[];
    var start = 0;
    var color = tiles.first.color;
    for (var index = 1; index <= tiles.length; index++) {
      if (index < tiles.length && tiles[index].color == color) continue;
      result.add(
        StackColorSegment(
          color: color,
          startIndex: start,
          length: index - start,
        ),
      );
      if (index < tiles.length) {
        start = index;
        color = tiles[index].color;
      }
    }
    return List.unmodifiable(result);
  }

  StackModel copy() => StackModel(tiles.map((tile) => tile.copy()));

  void _normalizeLayerOrder() {
    for (var index = 0; index < tiles.length; index++) {
      tiles[index]
        ..logicalOrder = index
        ..visualOrder = index;
    }
  }
}

class StackColorSegment {
  const StackColorSegment({
    required this.color,
    required this.startIndex,
    required this.length,
  });

  final TileColorType color;
  final int startIndex;
  final int length;
}

enum TrayStackRole { singleColor, complementary, risky, setup, rescue }

class TrayStackDefinition {
  const TrayStackDefinition({
    required this.layersBottomToTop,
    this.role = TrayStackRole.singleColor,
  });

  final List<TileColorType> layersBottomToTop;
  final TrayStackRole role;
}

class TrayPieceModel {
  const TrayPieceModel({
    required this.id,
    required this.stack,
    required this.role,
  });

  final String id;
  final StackModel stack;
  final TrayStackRole role;
}
