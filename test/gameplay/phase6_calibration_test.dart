import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/gameplay/data/level_catalog.dart';
import 'package:hexa_bloom/features/gameplay/domain/level_definition.dart';
import 'package:hexa_bloom/features/gameplay/domain/stack_model.dart';
import 'package:hexa_bloom/features/gameplay/domain/tile_model.dart';
import 'package:hexa_bloom/features/gameplay/services/balance_simulator.dart';
import 'package:hexa_bloom/features/gameplay/services/game_session_controller.dart';
import 'package:hexa_bloom/features/level_engine/domain/experience_models.dart';
import 'package:hexa_bloom/features/level_engine/services/phase6_level_calibrator.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Phase 6 calibration is scoped and preserves tutorial levels', () async {
    final catalog = await LevelCatalog.load(
      history: PlayerExperienceHistory(),
      ensureThrough: 6,
    );
    expect(catalog.byNumber(1).debugMetadata['phase6Calibration'], isNull);
    expect(catalog.byNumber(3).debugMetadata['phase6Calibration'], isNull);
    expect(catalog.byNumber(4).debugMetadata['phase6Calibration'], isNull);
    expect(catalog.byNumber(5).debugMetadata['phase6Calibration'], isNotNull);
    expect(catalog.byNumber(6).debugMetadata['phase6Calibration'], isNotNull);
  });

  test('all four player models replay deterministically', () async {
    final catalog = await LevelCatalog.load(
      history: PlayerExperienceHistory(),
      ensureThrough: 12,
    );
    const simulator = BalanceSimulator();
    final level = catalog.byNumber(12);
    for (final style in BalancePlayStyle.values) {
      final first = simulator.run(level, runIndex: 4242, style: style);
      final replay = simulator.run(level, runIndex: 4242, style: style);
      expect(first.won, replay.won);
      expect(first.boardLocked, replay.boardLocked);
      expect(first.placements, replay.placements);
      expect(first.clearedLayers, replay.clearedLayers);
      expect(first.trayBatches, replay.trayBatches);
    }
  });

  test('move choice cannot observe future authored tray pieces', () async {
    final catalog = await LevelCatalog.load(
      history: PlayerExperienceHistory(),
      ensureThrough: 5,
    );
    final level = const Phase6LevelCalibrator().baselineOf(catalog.byNumber(5));
    final alteredFuture = _copyWithFutureTrayChanged(level);
    final originalSession = GameSessionController(level);
    final alteredSession = GameSessionController(alteredFuture);
    const simulator = BalanceSimulator();
    for (final style in BalancePlayStyle.values) {
      final original = simulator.chooseMove(
        originalSession,
        style,
        decisionSeed: 77,
      );
      final altered = simulator.chooseMove(
        alteredSession,
        style,
        decisionSeed: 77,
      );
      expect(original?.pieceIndex, altered?.pieceIndex, reason: style.name);
      expect(original?.coordinate, altered?.coordinate, reason: style.name);
    }
    originalSession.dispose();
    alteredSession.dispose();
  });
}

LevelDefinition _copyWithFutureTrayChanged(LevelDefinition source) {
  final tray = [...source.traySequence];
  for (var index = 3; index < tray.length; index++) {
    tray[index] = const TrayStackDefinition(
      role: TrayStackRole.risky,
      layersBottomToTop: [
        TileColorType.lavender,
        TileColorType.lemon,
        TileColorType.aqua,
        TileColorType.coral,
      ],
    );
  }
  return LevelDefinition(
    number: source.number,
    name: source.name,
    seed: source.seed,
    activeCells: source.activeCells,
    blockedCells: source.blockedCells,
    initialStacks: source.initialStacks.map(
      (coordinate, stack) => MapEntry(coordinate, stack.copy()),
    ),
    traySequence: tray,
    trayPolicy: source.trayPolicy,
    availableColors: source.availableColors,
    clearThreshold: source.clearThreshold,
    objectives: source.objectives,
    tutorialMessages: source.tutorialMessages,
    minimumExpectedPlacements: source.minimumExpectedPlacements,
    maximumExpectedPlacements: source.maximumExpectedPlacements,
    moveLimit: source.moveLimit,
    theme: source.theme,
    boardShape: source.boardShape,
    difficulty: source.difficulty,
    generated: source.generated,
    debugMetadata: source.debugMetadata,
  );
}
