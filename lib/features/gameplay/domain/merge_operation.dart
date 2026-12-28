import 'board_state.dart';
import 'hex_coordinate.dart';
import 'tile_model.dart';

sealed class MergeOperation {
  const MergeOperation({required this.color, required this.tileIds});

  final TileColorType color;
  final List<String> tileIds;
}

class TransferOperation extends MergeOperation {
  const TransferOperation({
    required this.source,
    required this.destination,
    required super.color,
    required super.tileIds,
  });

  final HexCoordinate source;
  final HexCoordinate destination;
}

class ClearOperation extends MergeOperation {
  const ClearOperation({
    required this.coordinate,
    required super.color,
    required super.tileIds,
  });

  final HexCoordinate coordinate;
}

class DestinationCandidateScore {
  const DestinationCandidateScore({
    required this.coordinate,
    required this.color,
    required this.isNewlyPlaced,
    required this.createsImmediateClear,
    required this.matchingTopLayers,
    required this.chainPotential,
    required this.adjacentSources,
  });

  final HexCoordinate coordinate;
  final TileColorType color;
  final bool isNewlyPlaced;
  final bool createsImmediateClear;
  final int matchingTopLayers;
  final int chainPotential;
  final int adjacentSources;

  String get summary =>
      '$coordinate ${color.key}: '
      'placed=${isNewlyPlaced ? 1 : 0}, '
      'clear=${createsImmediateClear ? 1 : 0}, '
      'top=$matchingTopLayers, chain=$chainPotential, '
      'sources=$adjacentSources';
}

class DestinationSelectionDecision {
  const DestinationSelectionDecision({
    required this.step,
    required this.selected,
    required this.candidates,
    required this.reason,
  });

  final int step;
  final HexCoordinate selected;
  final List<DestinationCandidateScore> candidates;
  final String reason;
}

class MergeResolution {
  const MergeResolution({
    required this.operations,
    required this.totalCleared,
    required this.clearedByColor,
    required this.chainDepth,
    this.destinationDecisions = const [],
  });

  final List<MergeOperation> operations;
  final int totalCleared;
  final Map<TileColorType, int> clearedByColor;
  final int chainDepth;
  final List<DestinationSelectionDecision> destinationDecisions;

  int get clearCount => operations.whereType<ClearOperation>().length;
}

class PlacementOutcome {
  const PlacementOutcome({
    required this.accepted,
    this.placedSnapshot,
    this.finalSnapshot,
    this.resolution,
    this.events = const [],
  });

  final bool accepted;
  final BoardState? placedSnapshot;
  final BoardState? finalSnapshot;
  final MergeResolution? resolution;
  final List<BoardEvent> events;
}
