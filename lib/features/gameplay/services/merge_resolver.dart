import '../domain/board_state.dart';
import '../domain/hex_coordinate.dart';
import '../domain/merge_operation.dart';
import '../domain/tile_model.dart';

class MergeResolver {
  const MergeResolver({required this.clearThreshold, this.maxOperations = 256});

  final int clearThreshold;
  final int maxOperations;

  MergeResolution resolve(
    BoardState state, {
    required HexCoordinate newlyPlaced,
  }) {
    final operations = <MergeOperation>[];
    final clearedByColor = <TileColorType, int>{};
    final decisions = <DestinationSelectionDecision>[];
    final seen = <String>{};
    var clearCount = 0;
    var activeCoordinates = <HexCoordinate>{newlyPlaced};

    void clearCompleted(HexCoordinate coordinate, TileColorType color) {
      while (operations.length < maxOperations &&
          state.stackAt(coordinate)?.topColor == color &&
          state.stackAt(coordinate)!.topRunCount >= clearThreshold) {
        final cleared = state.stackAt(coordinate)!.removeTop(clearThreshold);
        if (state.stackAt(coordinate)!.isEmpty) {
          state.stacks.remove(coordinate);
        }
        operations.add(
          ClearOperation(
            coordinate: coordinate,
            color: color,
            tileIds: cleared.map((tile) => tile.id).toList(growable: false),
          ),
        );
        clearedByColor.update(
          color,
          (value) => value + cleared.length,
          ifAbsent: () => cleared.length,
        );
        clearCount++;
      }
    }

    // Tray stacks are always shorter than the threshold, so this only fires
    // for a stack that the rainbow brush has just completed.
    final startingColor = state.stackAt(newlyPlaced)?.topColor;
    if (startingColor != null) clearCompleted(newlyPlaced, startingColor);

    while (operations.length < maxOperations && seen.add(state.fingerprint)) {
      final candidates = _candidateScores(
        state,
        activeCoordinates: activeCoordinates,
        newlyPlaced: newlyPlaced,
      );
      if (candidates.isEmpty) break;
      candidates.sort(_compareCandidates);
      final winner = candidates.first;
      final destination = winner.coordinate;
      final color = winner.color;
      final sources =
          destination.neighbors
              .where(
                (coordinate) => state.stackAt(coordinate)?.topColor == color,
              )
              .toList(growable: false)
            ..sort();

      decisions.add(
        DestinationSelectionDecision(
          step: decisions.length + 1,
          selected: destination,
          candidates: List.unmodifiable(candidates),
          reason: _selectionReason(winner),
        ),
      );

      var transferred = false;
      final changedCoordinates = <HexCoordinate>{destination};
      for (final source in sources) {
        if (operations.length >= maxOperations) break;
        final sourceStack = state.stackAt(source);
        if (sourceStack == null || sourceStack.topColor != color) continue;
        final moved = sourceStack.removeTopSegment();
        state.stackAt(destination)!.addTop(moved);
        if (sourceStack.isEmpty) {
          state.stacks.remove(source);
        } else {
          changedCoordinates.add(source);
        }
        operations.add(
          TransferOperation(
            source: source,
            destination: destination,
            color: color,
            tileIds: moved.map((tile) => tile.id).toList(growable: false),
          ),
        );
        transferred = true;
      }
      if (!transferred) break;

      clearCompleted(destination, color);
      if (state.stackAt(destination)?.isEmpty ?? true) {
        changedCoordinates.remove(destination);
      }
      activeCoordinates = changedCoordinates;
      if (activeCoordinates.isEmpty) break;
    }

    final totalCleared = clearedByColor.values.fold<int>(
      0,
      (sum, count) => sum + count,
    );
    return MergeResolution(
      operations: operations,
      totalCleared: totalCleared,
      clearedByColor: clearedByColor,
      chainDepth: clearCount,
      destinationDecisions: List.unmodifiable(decisions),
    );
  }

  List<DestinationCandidateScore> _candidateScores(
    BoardState state, {
    required Set<HexCoordinate> activeCoordinates,
    required HexCoordinate newlyPlaced,
  }) {
    final relevant = <HexCoordinate>{};
    for (final active in activeCoordinates) {
      if (state.stackAt(active) != null) relevant.add(active);
      relevant.addAll(
        active.neighbors.where((value) => state.stackAt(value) != null),
      );
    }
    final result = <DestinationCandidateScore>[];
    for (final coordinate in relevant) {
      final stack = state.stackAt(coordinate);
      final color = stack?.topColor;
      if (stack == null || color == null) continue;
      final sources = coordinate.neighbors
          .where((value) => state.stackAt(value)?.topColor == color)
          .toList(growable: false);
      if (sources.isEmpty ||
          !({coordinate, ...sources}.any(activeCoordinates.contains))) {
        continue;
      }
      final matchingTopLayers =
          stack.topRunCount +
          sources.fold<int>(
            0,
            (sum, source) => sum + state.stackAt(source)!.topRunCount,
          );
      result.add(
        DestinationCandidateScore(
          coordinate: coordinate,
          color: color,
          isNewlyPlaced: coordinate == newlyPlaced,
          createsImmediateClear: matchingTopLayers >= clearThreshold,
          matchingTopLayers: matchingTopLayers,
          chainPotential: _chainPotential(
            state,
            destination: coordinate,
            sources: sources,
          ),
          adjacentSources: sources.length,
        ),
      );
    }
    return result;
  }

  int _compareCandidates(
    DestinationCandidateScore a,
    DestinationCandidateScore b,
  ) {
    final byNew = _boolRank(
      b.isNewlyPlaced,
    ).compareTo(_boolRank(a.isNewlyPlaced));
    if (byNew != 0) return byNew;
    final byClear = _boolRank(
      b.createsImmediateClear,
    ).compareTo(_boolRank(a.createsImmediateClear));
    if (byClear != 0) return byClear;
    final byGroup = b.matchingTopLayers.compareTo(a.matchingTopLayers);
    if (byGroup != 0) return byGroup;
    final byChain = b.chainPotential.compareTo(a.chainPotential);
    if (byChain != 0) return byChain;
    return a.coordinate.compareTo(b.coordinate);
  }

  int _chainPotential(
    BoardState state, {
    required HexCoordinate destination,
    required List<HexCoordinate> sources,
  }) {
    final simulation = state.copy();
    final destinationStack = simulation.stackAt(destination)!;
    for (final source in sources) {
      final sourceStack = simulation.stackAt(source);
      if (sourceStack == null) continue;
      destinationStack.addTop(sourceStack.removeTopSegment());
      if (sourceStack.isEmpty) simulation.stacks.remove(source);
    }
    while (destinationStack.topRunCount >= clearThreshold) {
      destinationStack.removeTop(clearThreshold);
    }
    if (destinationStack.isEmpty) simulation.stacks.remove(destination);

    var potential = 0;
    for (final coordinate in {destination, ...sources}) {
      final stack = simulation.stackAt(coordinate);
      final color = stack?.topColor;
      if (stack == null || color == null) continue;
      final matchingNeighbors = coordinate.neighbors.where(
        (neighbor) => simulation.stackAt(neighbor)?.topColor == color,
      );
      if (matchingNeighbors.isNotEmpty) {
        potential += stack.topRunCount;
      }
    }
    return potential;
  }

  String _selectionReason(DestinationCandidateScore winner) =>
      winner.isNewlyPlaced
      ? 'newly placed location'
      : winner.createsImmediateClear
      ? 'creates an immediate clear'
      : winner.matchingTopLayers > 0
      ? 'largest matching top group, then chain potential and coordinate'
      : 'stable coordinate tie-break';

  int _boolRank(bool value) => value ? 1 : 0;
}
