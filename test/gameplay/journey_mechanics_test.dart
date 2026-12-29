import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/domain/board_state.dart';
import 'package:hexa_bloom/features/gameplay/domain/hex_coordinate.dart';
import 'package:hexa_bloom/features/gameplay/domain/level_definition.dart';
import 'package:hexa_bloom/features/gameplay/domain/stack_model.dart';
import 'package:hexa_bloom/features/gameplay/domain/star_rating.dart';
import 'package:hexa_bloom/features/gameplay/domain/tile_model.dart';
import 'package:hexa_bloom/features/gameplay/services/game_session_controller.dart';
import 'package:hexa_bloom/features/level_engine/domain/board_shapes.dart';
import 'package:hexa_bloom/features/story/story_beats.dart';

const _center = HexCoordinate(0, 0);
const _stone = HexCoordinate(1, 0);

void main() {
  group('stones', () {
    test('two neighbouring blooms break a stone and open its bed', () {
      final session = _session(blocked: {_stone}, durability: 2);
      expect(_bloomAt(session, _center), [BoardEventType.stoneCracked]);
      expect(session.board.isValidPlacement(_stone), isFalse);
      expect(_bloomAt(session, _center), [BoardEventType.stoneBroken]);
      expect(session.board.isValidPlacement(_stone), isTrue);
    });

    for (final durability in [0, 1, 2]) {
      test(
        'one hammer breaks only the selected rock at durability $durability',
        () {
          const other = HexCoordinate(0, 1);
          final session = _session(
            blocked: {_stone, other},
            durability: durability,
          );
          if (durability == 0) expect(_bloomAt(session, _center), isEmpty);
          expect(session.useHammer(_stone), isTrue);
          expect(session.board.isValidPlacement(_stone), isTrue);
          expect(session.board.blockedCells, {other});
          expect(
            session.board.stoneHealth[other],
            durability == 0 ? null : durability,
          );
          expect(session.useHammer(_stone), isFalse);
          expect(session.boostersUsed, 1);
        },
      );
    }
  });

  group('gloom', () {
    test('takes one bed after the interval without a bloom', () {
      final session = _session(gloom: 2);
      _place(session, [TileColorType.coral], const HexCoordinate(-2, 0));
      expect(session.board.gloomCells, isEmpty);
      expect(session.placementsUntilGloom, 1);
      _place(session, [TileColorType.aqua], const HexCoordinate(2, 0));
      expect(session.board.gloomCells, hasLength(1));
      expect(session.placementsUntilGloom, 2);
    });

    test('a bloom resets the countdown', () {
      final session = _session(gloom: 2);
      _place(session, [TileColorType.coral], const HexCoordinate(-2, 0));
      _bloomAt(session, _center);
      expect(session.board.gloomCells, isEmpty);
      expect(session.placementsUntilGloom, 2);
    });

    test('never takes one of the last three beds', () {
      final session = _session(gloom: 1, radius: 1);
      // Seven beds and seven colours: nothing can merge.
      for (var i = 0; i < 2; i++) {
        _place(session, [
          TileColorType.values[i],
        ], session.board.openCells.first);
      }
      expect(session.board.openCells, hasLength(3));
      expect(session.board.gloomCells, hasLength(2));
      _place(session, [TileColorType.values[2]], session.board.openCells.first);
      expect(session.board.openCells, hasLength(2));
      expect(session.board.gloomCells, hasLength(2));
    });
  });

  group('boosters', () {
    test('hammer removes a stack, a stone and the Gloom', () {
      final session = _session(blocked: {_stone}, durability: 2);
      session.board.stacks[_center] = _stack([TileColorType.coral]);
      session.board.spreadGloom(const HexCoordinate(0, 1));
      for (final cell in [_center, _stone, const HexCoordinate(0, 1)]) {
        expect(session.useHammer(cell), isTrue);
        expect(session.board.isValidPlacement(cell), isTrue);
      }
      expect(session.useHammer(_center), isFalse);
      expect(session.boostersUsed, 3);
    });

    test('shuffle keeps the number of remaining stacks', () {
      final session = _session();
      _place(session, [TileColorType.coral], _center);
      final before = session.tray.map((piece) => piece.id).toSet();
      expect(before, hasLength(2));
      expect(session.useShuffle(), isTrue);
      expect(session.tray, hasLength(2));
      expect(
        session.tray.map((piece) => piece.id).toSet().intersection(before),
        isEmpty,
      );
    });

    test('brush paints a stack in its top colour and can make it bloom', () {
      final session = _session();
      session.board.stacks[_center] = _stack([
        for (var i = 0; i < 6; i++) TileColorType.coral,
        for (var i = 0; i < 6; i++) TileColorType.aqua,
      ]);
      final outcome = session.useBrush(_center);
      session.completeResolution(outcome);
      expect(session.clearedByColor, {TileColorType.aqua: 10});
      expect(session.placements, 0);
      expect(session.board.stackAt(_center)?.height, 2);
      expect(session.canBrush(_center), isFalse);
    });
  });

  test('a run continues once and keeps its progress', () {
    final session = _session(radius: 1);
    session.clearedTiles = 7;
    // Seven beds and seven colours: nothing can merge.
    void fill() {
      final used = {
        for (final stack in session.board.stacks.values) stack.topColor,
      };
      final free = TileColorType.values.where((c) => !used.contains(c));
      for (final color in free.toList()) {
        _place(session, [color], session.board.openCells.first);
      }
    }

    fill();
    expect(session.status, GameSessionStatus.failed);
    expect(session.continueAfterFailure(), isTrue);
    expect(session.status, GameSessionStatus.playing);
    expect(session.board.openCells, hasLength(3));
    expect(session.clearedTiles, 7);
    fill();
    expect(session.status, GameSessionStatus.failed);
    expect(session.continueAfterFailure(), isFalse);
  });

  test('stars follow the planner route', () {
    const rating = StarRating(par: 20);
    expect(rating.starsFor(20), 3);
    expect(rating.starsFor(26), 3);
    expect(rating.starsFor(27), 2);
    expect(rating.starsFor(35), 2);
    expect(rating.starsFor(36), 1);
    expect(rating.remainingFor(20), 6);
    expect(rating.remainingFor(36), isNull);
  });

  test('every garden silhouette is one connected board', () {
    for (final name in BoardShapes.names) {
      final cells = BoardShapes.cells(name);
      final reached = {cells.first};
      final queue = [cells.first];
      while (queue.isNotEmpty) {
        for (final next in queue.removeLast().neighbors) {
          if (cells.contains(next) && reached.add(next)) queue.add(next);
        }
      }
      expect(reached, cells, reason: name);
      expect(cells.length, inInclusiveRange(15, 24), reason: name);
    }
  });

  test('story beats appear once and never more than two at a time', () {
    final boss = _level(number: 25, blocked: {_stone}, gloom: 4);
    final first = StoryBeats.before(boss, {});
    expect(first.map((beat) => beat.id), ['wake', 'boss']);
    expect(StoryBeats.before(boss, {'wake', 'boss'}).map((beat) => beat.id), [
      'stone',
    ]);
    expect(StoryBeats.before(boss, {'wake', 'boss', 'stone'}), isEmpty);
    expect(StoryBeats.after(100, {}).single.lines, hasLength(2));
    expect(StoryBeats.after(100, {'win4'}), isEmpty);
    expect(StoryBeats.after(24, {}), isEmpty);
  });
}

StackModel _stack(List<TileColorType> layers) => StackModel([
  for (var i = 0; i < layers.length; i++)
    TileModel(id: 'test-$i-${layers[i].key}', color: layers[i]),
]);

List<BoardEventType> _place(
  GameSessionController session,
  List<TileColorType> layers,
  HexCoordinate cell,
) {
  session.forceTrayStack(layers);
  final outcome = session.place(session.tray.first.id, cell);
  expect(outcome.accepted, isTrue);
  session.completeResolution(outcome);
  return [for (final event in outcome.events) event.type];
}

/// Ten equal layers bloom wherever they land.
List<BoardEventType> _bloomAt(
  GameSessionController session,
  HexCoordinate cell,
) => _place(session, List.filled(10, TileColorType.lemon), cell);

GameSessionController _session({
  Set<HexCoordinate> blocked = const {},
  int durability = 0,
  int? gloom,
  int radius = 2,
}) => GameSessionController(
  _level(
    blocked: blocked,
    durability: durability,
    gloom: gloom,
    radius: radius,
  ),
);

LevelDefinition _level({
  int number = 1,
  Set<HexCoordinate> blocked = const {},
  int durability = 0,
  int? gloom,
  int radius = 2,
}) => LevelDefinition(
  number: number,
  name: 'test',
  seed: 7,
  activeCells: {
    for (var q = -radius; q <= radius; q++)
      for (var r = -radius; r <= radius; r++)
        if ((q + r).abs() <= radius) HexCoordinate(q, r),
  },
  blockedCells: blocked,
  initialStacks: const {},
  traySequence: const [],
  availableColors: TileColorType.values.take(4).toList(),
  clearThreshold: 10,
  objectives: const [
    LevelObjective(id: 'x', type: LevelObjectiveType.clearLayers, target: 900),
  ],
  tutorialMessages: const [],
  minimumExpectedPlacements: 10,
  maximumExpectedPlacements: 20,
  trayPolicy: const TrayGenerationPolicy(allowRescue: false),
  debugMetadata: {'isBoss': number % 25 == 0},
  stoneDurability: durability,
  gloomInterval: gloom,
);
