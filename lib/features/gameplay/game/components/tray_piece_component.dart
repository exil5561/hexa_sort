import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

import '../../domain/stack_model.dart';
import '../hexa_bloom_game.dart';
import '../rendering/tile_art.dart';

class TrayPieceComponent extends PositionComponent
    with DragCallbacks, HasGameReference<HexaBloomGame> {
  TrayPieceComponent({
    required this.piece,
    required Vector2 home,
    this.entranceDelay,
  }) : home = home.clone(),
       super(
         position: home,
         size: Vector2(104, 124),
         anchor: const Anchor(.5, .72),
         priority: 10,
       );

  /// Lifts the stack above the finger so the target bed stays visible.
  static const fingerLift = 62.0;
  static const radius = 36.0;

  final TrayPieceModel piece;
  final Vector2 home;

  /// Set for a freshly dealt stack; it drops in after this delay.
  final double? entranceDelay;
  bool _acceptedDrag = false;
  bool _settling = false;
  Vector2 _finger = Vector2.zero();
  double _age = 0;

  double get _boardScale => game.board.tileRadius / radius;

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (!game.canDrag || _settling) return;
    _acceptedDrag = true;
    _finger = event.canvasPosition.clone();
    priority = 40;
    add(
      ScaleEffect.to(
        Vector2.all(math.max(1, _boardScale)),
        EffectController(duration: .12, curve: Curves.easeOut),
      ),
    );
    game.beginDrag(this);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (!_acceptedDrag) return;
    _finger = event.canvasEndPosition.clone();
    game.updateDrag(this, _target);
  }

  Vector2 get _target => _finger - Vector2(0, fingerLift);

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    if (!_acceptedDrag) return;
    _acceptedDrag = false;
    game.dropPiece(this);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    if (!_acceptedDrag) return;
    _acceptedDrag = false;
    game.cancelDrag(this);
  }

  Future<void> snapTo(Vector2 target, {double duration = .18}) async {
    _settling = true;
    final completer = Completer<void>();
    add(
      MoveEffect.to(
        target,
        EffectController(duration: duration, curve: Curves.easeInCubic),
        onComplete: completer.complete,
      ),
    );
    add(
      ScaleEffect.to(
        Vector2.all(_boardScale),
        EffectController(duration: duration),
      ),
    );
    await completer.future;
  }

  Future<void> returnHome() async {
    _settling = true;
    priority = 10;
    final completer = Completer<void>();
    add(
      MoveEffect.to(
        home,
        EffectController(duration: .3, curve: Curves.easeOutBack),
        onComplete: () {
          _settling = false;
          completer.complete();
        },
      ),
    );
    add(ScaleEffect.to(Vector2.all(1), EffectController(duration: .2)));
    await completer.future;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _age += math.min(dt, .05);
    if (_acceptedDrag) {
      // A short chase keeps the drag fluid without feeling laggy.
      position.lerp(_target, 1 - math.pow(.0000001, dt).toDouble());
    }
  }

  @override
  void render(Canvas canvas) {
    final art = game.art;
    final delay = entranceDelay;
    var lift = 0.0;
    var opacity = 1.0;
    if (delay != null && !game.effectiveReducedMotion) {
      final t = ((_age - delay) / .42).clamp(0.0, 1.0);
      if (t < 1) {
        lift = -(1 - Curves.easeOutBack.transform(t)) * 70;
        opacity = (t * 3).clamp(0, 1);
      }
    }
    final idle = _acceptedDrag || _settling || game.effectiveReducedMotion
        ? 0.0
        : math.sin(_age * 2.1 + home.x) * 1.4;
    final base = Offset(size.x * .5, size.y * .72);
    if (opacity >= 1) {
      art.drawShadow(canvas, base.translate(0, _acceptedDrag ? 16 : 2), radius);
    }
    final tiles = piece.stack.tiles;
    const layer = radius * TileArt.layerHeight;
    for (var index = 0; index < tiles.length; index++) {
      art.draw(
        canvas,
        tiles[index].color,
        base.translate(0, -(index + 1) * layer + lift + idle),
        radius,
        symbol: index == tiles.length - 1,
        opacity: opacity,
      );
    }
  }
}
