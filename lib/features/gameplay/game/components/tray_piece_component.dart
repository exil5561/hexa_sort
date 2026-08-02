import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

import '../../domain/stack_model.dart';
import '../hexa_bloom_game.dart';
import '../rendering/nature_symbol_renderer.dart';

class TrayPieceComponent extends PositionComponent
    with DragCallbacks, HasGameReference<HexaBloomGame> {
  TrayPieceComponent({required this.piece, required Vector2 home})
    : home = home.clone(),
      super(
        position: home,
        size: Vector2.all(88),
        anchor: Anchor.center,
        priority: 10,
      );

  final TrayPieceModel piece;
  final Vector2 home;
  bool _acceptedDrag = false;

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (!game.canDrag) return;
    _acceptedDrag = true;
    scale = Vector2.all(1.07);
    position.y -= 20;
    priority = 40;
    game.beginDrag(this);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (!_acceptedDrag) return;
    position.add(event.localDelta);
    game.updateDrag(position);
  }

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
    final completer = Completer<void>();
    add(
      MoveEffect.to(
        target,
        EffectController(duration: duration, curve: Curves.easeOutBack),
        onComplete: completer.complete,
      ),
    );
    add(ScaleEffect.to(Vector2.all(.88), EffectController(duration: duration)));
    await completer.future;
  }

  Future<void> returnHome() async {
    priority = 10;
    final completer = Completer<void>();
    add(
      MoveEffect.to(
        home,
        EffectController(duration: .26, curve: Curves.easeOutBack),
        onComplete: completer.complete,
      ),
    );
    add(ScaleEffect.to(Vector2.all(1), EffectController(duration: .18)));
    await completer.future;
  }

  @override
  void render(Canvas canvas) {
    final center = Vector2(size.x / 2, size.y / 2 + 5);
    final radius = size.x * .32;
    final visibleStart = math.max(0, piece.stack.tiles.length - 12);
    const layerOffset = 5.0;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.x, center.y + 22),
        width: radius * 2.2,
        height: radius * .65,
      ),
      Paint()
        ..color = const Color(0x330D3F60)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    for (var index = visibleStart; index < piece.stack.tiles.length; index++) {
      final tile = piece.stack.tiles[index];
      final localIndex = index - visibleStart;
      final tileCenter = center + Vector2(0, -localIndex * layerOffset);
      final color = Color(tile.color.argb);
      canvas.drawPath(
        _hex(tileCenter + Vector2(0, 4.2), radius),
        Paint()..color = Color.lerp(color, const Color(0xFF182947), .38)!,
      );
      canvas.drawPath(
        _hex(tileCenter, radius),
        Paint()
          ..shader =
              LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(color, Colors.white, .4)!,
                  color,
                  Color.lerp(color, const Color(0xFF28415D), .12)!,
                ],
              ).createShader(
                Rect.fromCircle(center: tileCenter.toOffset(), radius: radius),
              ),
      );
      canvas.drawPath(
        _hex(tileCenter, radius * .88),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = index == piece.stack.tiles.length - 1 ? 1.9 : 1.0
          ..color = Colors.white.withValues(
            alpha: index == piece.stack.tiles.length - 1 ? .5 : .2,
          ),
      );
    }
    final top = piece.stack.tiles.last;
    final topCenter =
        center +
        Vector2(
          0,
          -(piece.stack.tiles.length - visibleStart - 1) * layerOffset,
        );
    drawNatureSymbol(
      canvas,
      center: topCenter.toOffset(),
      size: 19,
      type: top.color,
    );
  }
}

final Map<int, Path> _trayHexGeometryCache = {};

Path _hex(Vector2 center, double radius) {
  final cacheKey = (radius * 100).round();
  final geometry = _trayHexGeometryCache.putIfAbsent(cacheKey, () {
    final cachedRadius = cacheKey / 100;
    final path = Path();
    for (var index = 0; index < 6; index++) {
      final angle = -math.pi / 2 + index * math.pi / 3;
      final point = Offset(
        math.cos(angle) * cachedRadius,
        math.sin(angle) * cachedRadius,
      );
      if (index == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  });
  return geometry.shift(center.toOffset());
}
