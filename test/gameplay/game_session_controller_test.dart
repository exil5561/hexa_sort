import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/domain/hex_coordinate.dart';
import 'package:hexa_bloom/features/gameplay/domain/level_definition.dart';
import 'package:hexa_bloom/features/gameplay/domain/stack_model.dart';
import 'package:hexa_bloom/features/gameplay/domain/tile_model.dart';
import 'package:hexa_bloom/features/gameplay/services/game_session_controller.dart';

void main() {
  test('tray replenishes only after the complete three-stack batch', () {
    final session = GameSessionController(_level());
    expect(session.trayBatches, 1);
    for (final coordinate in _cells().take(3)) {
      final outcome = session.place(session.tray.first.id, coordinate);
      expect(outcome.accepted, isTrue);
      session.completeResolution(outcome);
      if (session.placements < 3) {
        expect(session.tray, hasLength(3 - session.placements));
      }
    }
    expect(session.tray, hasLength(3));
    expect(session.trayBatches, 2);
    expect(session.placements, 3);
    expect(session.status, GameSessionStatus.playing);
  });

  test(
    'rejects occupied and inactive placements without consuming a piece',
    () {
      final session = GameSessionController(_level());
      final first = session.tray.first;
      final accepted = session.place(first.id, const HexCoordinate(0, 0));
      session.completeResolution(accepted);
      final trayIds = session.tray.map((piece) => piece.id).toList();
      expect(
        session.place(trayIds.first, const HexCoordinate(0, 0)).accepted,
        isFalse,
      );
      expect(
        session.place(trayIds.first, const HexCoordinate(9, 9)).accepted,
        isFalse,
      );
    },
  );

  test('fails only after every tray piece is checked against a full board', () {
    final session = GameSessionController(_level(cells: 1));
    final outcome = session.place(
      session.tray.first.id,
      const HexCoordinate(0, 0),
    );
    session.completeResolution(outcome);
    expect(session.objectivesComplete, isFalse);
    expect(session.hasAnyLegalTrayPlacement, isFalse);
    expect(session.status, GameSessionStatus.failed);
    expect(session.failureReason, GameFailureReason.boardLocked);
    expect(session.failureReason!.description, contains('Board locked'));
  });

  test('tray generation is deterministic for the same seed', () {
    final first = GameSessionController(_level());
    final second = GameSessionController(_level());
    String signature(GameSessionController value) => value.tray
        .map(
          (piece) =>
              '${piece.role.name}:${piece.stack.colorsBottomToTop.map((color) => color.key).join('.')}',
        )
        .join('|');
    expect(signature(first), signature(second));
  });
}

LevelDefinition _level({int cells = 6}) => LevelDefinition(
  number: 99,
  name: 'Test Garden',
  seed: 42,
  activeCells: _cells().take(cells).toSet(),
  blockedCells: const {},
  initialStacks: const {},
  traySequence: const [
    TrayStackDefinition(layersBottomToTop: [TileColorType.coral]),
    TrayStackDefinition(layersBottomToTop: [TileColorType.aqua]),
    TrayStackDefinition(layersBottomToTop: [TileColorType.lemon]),
    TrayStackDefinition(layersBottomToTop: [TileColorType.mint]),
  ],
  availableColors: const [TileColorType.coral, TileColorType.aqua],
  clearThreshold: 10,
  objectives: const [
    LevelObjective(
      id: 'clear',
      type: LevelObjectiveType.clearLayers,
      target: 10,
    ),
  ],
  tutorialMessages: const [],
  minimumExpectedPlacements: 1,
  maximumExpectedPlacements: 20,
);

Set<HexCoordinate> _cells() => {
  const HexCoordinate(0, 0),
  const HexCoordinate(1, 0),
  const HexCoordinate(0, 1),
  const HexCoordinate(-1, 1),
  const HexCoordinate(-1, 0),
  const HexCoordinate(0, -1),
};
