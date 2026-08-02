import 'dart:async';
import 'dart:ui';

import 'package:flame/effects.dart';
import 'package:flame/game.dart';

import '../../../core/audio/audio_manager.dart';
import '../../../core/haptics/haptic_manager.dart';
import '../domain/hex_coordinate.dart';
import '../domain/merge_operation.dart';
import '../domain/tile_model.dart';
import '../services/balance_simulator.dart';
import '../services/game_session_controller.dart';
import 'components/bloom_board_component.dart';
import 'components/tray_piece_component.dart';

const _phase6QaMode = bool.fromEnvironment('PHASE6_QA_UNLOCK');

class HexaBloomGame extends FlameGame {
  HexaBloomGame({
    required this.session,
    required this.audio,
    required this.haptics,
    required this.reducedMotion,
    required this.onSessionSettled,
  });

  final GameSessionController session;
  final AudioManager audio;
  final HapticManager haptics;
  final bool reducedMotion;
  final VoidCallback onSessionSettled;
  late final BloomBoardComponent board;
  HexCoordinate? _hovered;
  bool _resolving = false;
  bool debugPauseChains = false;
  Completer<void>? _debugStepCompleter;

  bool get _effectiveReducedMotion => reducedMotion || _phase6QaMode;

  bool get canDrag =>
      !_resolving &&
      !session.inputLocked &&
      session.status == GameSessionStatus.playing;

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    board = BloomBoardComponent(
      initialState: session.board,
      reducedMotion: _effectiveReducedMotion,
    );
    add(board);
    board.layoutFor(size);
    _layoutTray();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) {
      board.layoutFor(size);
      _layoutTray();
    }
  }

  void beginDrag(TrayPieceComponent piece) {
    board.setDrag(active: true);
    audio.sfx('pickup', volume: .48);
  }

  void updateDrag(Vector2 position) {
    final next = board.coordinateAt(position, session.board);
    if (next != _hovered && next != null) {
      haptics.selection();
      audio.sfx('hover', volume: .28);
    }
    _hovered = next;
    board.setDrag(active: true, coordinate: next);
  }

  Future<void> dropPiece(TrayPieceComponent component) async {
    final coordinate = _hovered;
    board.setDrag(active: false);
    _hovered = null;
    if (coordinate == null ||
        !session.canPlacePiece(component.piece, coordinate)) {
      await audio.sfx('invalid', volume: .45);
      await haptics.invalid();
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
      duration: _effectiveReducedMotion ? .06 : .2,
    );
    component.removeFromParent();
    await audio.sfx('place');
    await haptics.placement();
    board.setSnapshot(outcome.placedSnapshot!);
    _layoutTray();
    await board.animateResolution(
      outcome.resolution!,
      beforeOperation: _waitForDebugStep,
      onOperation: (operation) async {
        if (operation is TransferOperation) {
          await audio.sfx('merge', volume: .52);
        } else if (operation is ClearOperation) {
          await audio.sfx('clear');
          await haptics.clear();
          camera.viewfinder.add(
            ScaleEffect.by(
              Vector2.all(1.018),
              EffectController(
                duration: _effectiveReducedMotion ? .04 : .11,
                alternate: true,
              ),
            ),
          );
        }
      },
    );
    board.setSnapshot(outcome.finalSnapshot!);
    session.completeResolution(outcome);
    _layoutTray();
    _resolving = false;
    if (session.status == GameSessionStatus.won) {
      await audio.sfx('win');
      await haptics.victory();
    } else if (session.status == GameSessionStatus.failed) {
      await audio.sfx('fail');
    }
    onSessionSettled();
  }

  void cancelDrag(TrayPieceComponent component) {
    board.setDrag(active: false);
    _hovered = null;
    component.returnHome();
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
      if (!_effectiveReducedMotion) {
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
    final xPositions = [size.x * .25, size.x * .5, size.x * .75];
    final y = size.y - 143;
    for (var index = 0; index < session.tray.length; index++) {
      add(
        TrayPieceComponent(
          piece: session.tray[index],
          home: Vector2(xPositions[index], y),
        ),
      );
    }
  }
}
