import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

import '../../../core/audio/audio_manager.dart';
import '../../../core/haptics/haptic_manager.dart';
import '../domain/board_state.dart';
import '../domain/hex_coordinate.dart';
import '../domain/merge_operation.dart';
import '../domain/tile_model.dart';
import '../services/balance_simulator.dart';
import '../services/game_session_controller.dart';
import 'components/bloom_board_component.dart';
import 'components/gloom_boss_component.dart';
import 'components/koi_pond_component.dart';
import 'components/tray_piece_component.dart';
import 'rendering/board_skin.dart';
import 'rendering/tile_art.dart';

const _phase6QaMode = bool.fromEnvironment('PHASE6_QA_UNLOCK');

class HexaBloomGame extends FlameGame {
  HexaBloomGame({
    required this.session,
    required this.audio,
    required this.haptics,
    required this.reducedMotion,
    required this.onSessionSettled,
    required this.onBoosterUsed,
    required BoardInsets insets,
    this.worldId = 'seed_garden',
    this.highContrast = false,
    double pixelRatio = 2,
  }) : _insets = insets,
       art = TileArt(
         pixelRatio: pixelRatio.clamp(1.5, 3),
         highContrast: highContrast,
       );

  final GameSessionController session;
  final AudioManager audio;
  final HapticManager haptics;
  final bool reducedMotion;
  final bool highContrast;
  final String worldId;
  final TileArt art;
  final VoidCallback onSessionSettled;

  /// Reports a booster only once it has really been spent on the board.
  final void Function(BoosterType type) onBoosterUsed;

  /// The booster that is waiting for the player to pick a target.
  final ValueNotifier<BoosterType?> targeting = ValueNotifier(null);
  (int, HexCoordinate?)? _targetPress;

  /// How much colour the Gloom currently drains from the sky, 0 to 1.
  final ValueNotifier<double> gloom = ValueNotifier(0);

  BoardInsets _insets;
  late final BloomBoardComponent board;
  KoiPondComponent? pond;
  bool get hasPond => session.level.number == 2 || worldId == 'crystal_lake';
  GloomBossComponent? _boss;
  HexCoordinate? _hovered;
  bool _resolving = false;
  bool debugPauseChains = false;
  Completer<void>? _debugStepCompleter;

  /// Tray slot of every visible stack, so the others stay put after a drop.
  Map<String, int> _slots = {};

  bool get effectiveReducedMotion => reducedMotion || _phase6QaMode;

  bool get canDrag =>
      !_resolving &&
      targeting.value == null &&
      !session.inputLocked &&
      session.status == GameSessionStatus.playing;

  set insets(BoardInsets value) {
    _insets = value;
    if (isLoaded) _relayout();
  }

  @override
  ui.Color backgroundColor() => const ui.Color(0x00000000);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    board = BloomBoardComponent(
      initialState: session.board,
      reducedMotion: effectiveReducedMotion,
      art: art,
      skin: BoardSkin.forWorld(hasPond ? 'crystal_lake' : worldId),
      colors: session.level.availableColors,
      insets: () => _insets,
      goalPoint: _goalPoint,
    );
    if (hasPond) {
      add(
        pond = KoiPondComponent(
          board: board,
          level: session.level.number,
          reducedMotion: effectiveReducedMotion,
          gloom: gloom,
        ),
      );
    }
    add(board);
    if (session.level.isBoss) {
      add(_boss = GloomBossComponent(reducedMotion: effectiveReducedMotion));
    }
    _relayout();
    _updateGloom();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) _relayout();
  }

  @override
  void onRemove() {
    art.dispose();
    super.onRemove();
  }

  void _relayout() {
    if (size.x <= 0 || size.y <= 0) return;
    art.prepare(session.level.availableColors, TrayPieceComponent.radius);
    board.layoutFor(size);
    pond?.layoutFor(size);
    _boss?.position = Vector2(size.x / 2, _insets.top + _insets.boss * .52);
    _layoutTray();
  }

  ui.Offset _goalPoint() =>
      _boss?.position.toOffset() ?? ui.Offset(size.x / 2, _insets.top - 26);

  void _updateGloom() {
    final cells = session.board.gloomCells.length;
    final boss = session.level.isBoss
        ? .2 + .5 * (1 - session.objectiveProgress)
        : 0.0;
    gloom.value = session.status == GameSessionStatus.won
        ? 0
        : math.min(.8, boss + cells * .07);
  }

  void beginDrag(TrayPieceComponent component) {
    board.setDrag(active: true, stack: component.piece.stack);
    audio.sfx('pickup', volume: .48);
  }

  void updateDrag(TrayPieceComponent component, Vector2 position) {
    final next = board.coordinateAt(position, session.board);
    if (next != _hovered && next != null) {
      haptics.selection();
      audio.sfx('hover', volume: .2);
    }
    _hovered = next;
    board.setDrag(active: true, coordinate: next, stack: component.piece.stack);
  }

  Future<void> dropPiece(TrayPieceComponent component) async {
    final coordinate = _hovered;
    board.setDrag(active: false);
    _hovered = null;
    if (coordinate == null ||
        !session.canPlacePiece(component.piece, coordinate)) {
      unawaited(audio.sfx('invalid', volume: .45));
      unawaited(haptics.invalid());
      await component.returnHome();
      return;
    }
    final outcome = session.place(component.piece.id, coordinate);
    if (!outcome.accepted) {
      await component.returnHome();
      return;
    }
    _resolving = true;
    await component.snapTo(
      board.centerOf(coordinate),
      duration: effectiveReducedMotion ? .05 : .11,
    );
    component.removeFromParent();
    unawaited(audio.sfx('place'));
    unawaited(haptics.placement());
    board
      ..setSnapshot(outcome.placedSnapshot!)
      ..pulse(coordinate);
    await _resolve(outcome);
  }

  /// Plays an outcome, then hands the settled board back to the session.
  Future<void> _resolve(PlacementOutcome outcome) async {
    _resolving = true;
    var merges = 0;
    await board.animateResolution(
      outcome.resolution!,
      events: outcome.events,
      beforeOperation: _waitForDebugStep,
      onOperation: (operation, bloomIndex) async {
        if (operation is TransferOperation) {
          merges = math.min(merges + 1, 6);
          await audio.sfx('merge_$merges', volume: .5);
        } else if (operation is ClearOperation && !effectiveReducedMotion) {
          await audio.sfx('merge', volume: .36);
        }
      },
      onBurst: (bloomIndex) {
        unawaited(audio.sfx(bloomIndex > 1 ? 'chain' : 'clear', volume: .75));
        unawaited(haptics.clear());
        _strikeBoss(outcome, bloomIndex);
      },
      onEvent: (event) {
        switch (event.type) {
          case BoardEventType.stoneBroken:
            unawaited(audio.sfx('break', volume: .62));
          case BoardEventType.stoneCracked:
            unawaited(audio.sfx('crack', volume: .6));
          case BoardEventType.gloomSpread:
            unawaited(audio.sfx('gloom', volume: .6));
            unawaited(haptics.placement());
          case BoardEventType.gloomCleared:
            unawaited(audio.sfx('reward', volume: .45));
        }
      },
    );
    board.setSnapshot(outcome.finalSnapshot!);
    session.completeResolution(outcome);
    if (session.combo >= 3) pond?.celebrate();
    _boss?.health = 1 - session.objectiveProgress;
    _updateGloom();
    _layoutTray();
    _resolving = false;
    if (session.status == GameSessionStatus.won) {
      unawaited(audio.sfx('win'));
      unawaited(haptics.victory());
      _celebrate();
      await Future<void>.delayed(
        Duration(milliseconds: effectiveReducedMotion ? 80 : 900),
      );
    } else if (session.status == GameSessionStatus.failed) {
      unawaited(audio.sfx('fail'));
      await Future<void>.delayed(const Duration(milliseconds: 450));
    }
    onSessionSettled();
  }

  void _strikeBoss(PlacementOutcome outcome, int bloomIndex) {
    final boss = _boss;
    if (boss == null) return;
    final target = session.level.primaryObjective.target;
    final cleared =
        session.clearedTiles + bloomIndex * session.level.clearThreshold;
    boss.strike(1 - cleared / target);
  }

  void _celebrate() {
    final colors = session.level.availableColors;
    for (var i = 0; i < 9; i++) {
      board.effects.puff(
        ui.Offset(size.x * (i + 1) / 10, size.y * (.3 + (i % 3) * .1)),
        ui.Color(colors[i % colors.length].argb),
        34,
        count: 12,
      );
    }
  }

  /// Finger path of a good move, for the first-level demonstration.
  (ui.Offset, ui.Offset)? suggestedMove() {
    if (!isLoaded || _resolving) return null;
    final move = const BalanceSimulator().chooseMove(
      session,
      BalancePlayStyle.strategic,
      decisionSeed: session.generationSeed,
      playerSkill: 1,
    );
    if (move == null) return null;
    final pieces = children.whereType<TrayPieceComponent>().where(
      (component) => component.piece.id == move.pieceId,
    );
    if (pieces.isEmpty) return null;
    return (
      pieces.first.home.toOffset(),
      // Where the finger ends up: the stack floats above it.
      board.centerOf(move.coordinate).toOffset() +
          const ui.Offset(0, TrayPieceComponent.fingerLift),
    );
  }

  void cancelDrag(TrayPieceComponent component) {
    board.setDrag(active: false);
    _hovered = null;
    component.returnHome();
  }

  /// Arms a targeted booster, or puts it away when it is already armed.
  void toggleTargeting(BoosterType type) {
    if (targeting.value == type) return cancelTargeting();
    if (!isLoaded || _resolving || session.inputLocked || board.dragActive) {
      return;
    }
    _targetPress = null;
    targeting.value = type;
    board.targetFilter = type == BoosterType.brush
        ? session.canBrush
        : session.canHammer;
    unawaited(audio.sfx('pickup', volume: .5));
  }

  void cancelTargeting() {
    _targetPress = null;
    targeting.value = null;
    if (isLoaded) board.targetFilter = null;
  }

  // A finger can travel past the tap recognizer's limit on a single rock.
  // Commit only if the same finger lifts on the cell it pressed.
  void beginTargetPress(PointerDownEvent event) {
    if (targeting.value == null || event.buttons != kPrimaryButton) return;
    _targetPress ??= (event.pointer, board.targetAt(event.localPosition));
  }

  void cancelTargetPress(PointerCancelEvent event) {
    if (_targetPress?.$1 == event.pointer) _targetPress = null;
  }

  void endTargetPress(PointerUpEvent event) {
    final press = _targetPress;
    if (press == null || press.$1 != event.pointer) return;
    _targetPress = null;
    final cell = board.targetAt(event.localPosition);
    if (cell == press.$2) unawaited(_targetCell(cell));
  }

  Future<void> _targetCell(HexCoordinate? coordinate) async {
    final type = targeting.value;
    if (type == null) return;
    if (coordinate == null ||
        !(board.targetFilter?.call(coordinate) ?? false)) {
      unawaited(audio.sfx('invalid', volume: .45));
      unawaited(haptics.invalid());
      return;
    }
    if (type == BoosterType.hammer) {
      if (!session.useHammer(coordinate)) return;
      cancelTargeting();
      onBoosterUsed(type);
      final center = board.centerOf(coordinate).toOffset();
      board
        ..setSnapshot(session.board)
        ..effects.burst(
          center,
          const ui.Color(0xFFFFE08A),
          board.cellRadius * 2,
        )
        ..effects.puff(
          center,
          const ui.Color(0xFFFFC86B),
          board.cellRadius,
          count: 18,
        );
      _updateGloom();
      unawaited(audio.sfx('hammer'));
      unawaited(haptics.clear());
      return;
    }
    final outcome = session.useBrush(coordinate);
    if (!outcome.accepted) return;
    cancelTargeting();
    onBoosterUsed(type);
    unawaited(audio.sfx('brush', volume: .6));
    board
      ..setSnapshot(outcome.placedSnapshot!)
      ..pulse(coordinate);
    await _resolve(outcome);
  }

  bool useShuffle() {
    if (!canDrag || !session.useShuffle()) return false;
    onBoosterUsed(BoosterType.shuffle);
    unawaited(audio.sfx('shuffle', volume: .6));
    _layoutTray();
    return true;
  }

  /// Spends the second chance after a full board.
  bool continueRun() {
    if (!session.continueAfterFailure()) return false;
    board.setSnapshot(session.board);
    unawaited(audio.sfx('reward'));
    _updateGloom();
    _layoutTray();
    return true;
  }

  void setDebugPauseChains(bool value) {
    debugPauseChains = value;
    if (!value) debugStep();
  }

  void debugStep() {
    final completer = _debugStepCompleter;
    if (completer != null && !completer.isCompleted) completer.complete();
    _debugStepCompleter = null;
  }

  void debugRegenerateTray() {
    session.regenerateTrayFromSeed();
    _layoutTray();
  }

  void debugRefreshFromSession() {
    board.setSnapshot(session.board);
    _layoutTray();
  }

  void debugRefreshTray() => _layoutTray();

  void debugForceMixedStack() {
    session.forceTrayStack([
      TileColorType.coral,
      TileColorType.coral,
      TileColorType.coral,
      TileColorType.aqua,
      TileColorType.aqua,
      TileColorType.aqua,
    ]);
    _layoutTray();
  }

  Future<void> debugAutoplay(BalancePlayStyle style) async {
    if (_resolving || session.status != GameSessionStatus.playing) return;
    const simulator = BalanceSimulator();
    while (session.status == GameSessionStatus.playing &&
        session.placements < simulator.safetyPlacementLimit) {
      final move = simulator.chooseMove(
        session,
        style,
        decisionSeed: session.generationSeed + session.placements * 7919,
        playerSkill: style == BalancePlayStyle.strategic ? 1 : 0,
      );
      if (move == null) break;
      final component = children.whereType<TrayPieceComponent>().firstWhere(
        (candidate) => candidate.piece.id == move.pieceId,
      );
      _hovered = move.coordinate;
      await dropPiece(component);
      if (!effectiveReducedMotion) {
        await Future<void>.delayed(const Duration(milliseconds: 90));
      }
    }
  }

  Future<void> _waitForDebugStep(MergeOperation operation) async {
    if (!debugPauseChains) return;
    _debugStepCompleter = Completer<void>();
    await _debugStepCompleter!.future;
  }

  void _layoutTray() {
    if (size.x <= 0 || size.y <= 0) return;
    for (final component in children.whereType<TrayPieceComponent>().toList()) {
      component.removeFromParent();
    }
    final rect = board.trayRect(size);
    final known = _slots;
    _slots = {
      for (final piece in session.tray)
        if (known.containsKey(piece.id)) piece.id: known[piece.id]!,
    };
    for (final piece in session.tray) {
      final fresh = !_slots.containsKey(piece.id);
      final slot = _slots.putIfAbsent(piece.id, () {
        final taken = _slots.values.toSet();
        return [
          0,
          1,
          2,
        ].firstWhere((slot) => !taken.contains(slot), orElse: () => 2);
      });
      add(
        TrayPieceComponent(
          piece: piece,
          home: Vector2(
            rect.left + rect.width * (slot + .5) / 3,
            rect.bottom - 42,
          ),
          entranceDelay: fresh ? slot * .08 : null,
        ),
      );
    }
  }
}
