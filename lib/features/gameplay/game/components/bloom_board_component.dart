import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import '../../domain/board_state.dart';
import '../../domain/hex_coordinate.dart';
import '../../domain/merge_operation.dart';
import '../../domain/stack_model.dart';
import '../../domain/tile_model.dart';
import '../rendering/nature_symbol_renderer.dart';

class BloomBoardComponent extends PositionComponent {
  BloomBoardComponent({
    required BoardState initialState,
    required this.reducedMotion,
  }) : _visualState = initialState.copy(),
       super(priority: 0);

  BoardState _visualState;
  final bool reducedMotion;
  final Map<HexCoordinate, Vector2> _centers = {};
  final List<_FlyingHex> _transferPool = [];
  HexCoordinate? hovered;
  bool dragActive = false;
  double cellRadius = 38;

  Vector2 centerOf(HexCoordinate coordinate) => _centers[coordinate]!.clone();

  void layoutFor(Vector2 gameSize) {
    size = gameSize;
    if (_visualState.activeCells.isEmpty) return;
    final unitPoints = {
      for (final coordinate in _visualState.activeCells)
        coordinate: coordinate.toPoint(1),
    };
    final xs = unitPoints.values.map((point) => point.x);
    final ys = unitPoints.values.map((point) => point.y);
    final minX = xs.reduce(math.min);
    final maxX = xs.reduce(math.max);
    final minY = ys.reduce(math.min);
    final maxY = ys.reduce(math.max);
    final availableWidth = math.max(180.0, gameSize.x - 32);
    final top = 118.0;
    final bottom = math.max(top + 180, gameSize.y - 245);
    final availableHeight = bottom - top;
    final radiusByWidth = availableWidth / (maxX - minX + 2.05);
    final radiusByHeight = availableHeight / (maxY - minY + 2.1);
    cellRadius = math.min(radiusByWidth, radiusByHeight).clamp(21.0, 60.0);
    final centerX = gameSize.x / 2;
    final centerY = (top + bottom) / 2;
    final rawCenterX = (minX + maxX) * cellRadius / 2;
    final rawCenterY = (minY + maxY) * cellRadius / 2;
    _centers
      ..clear()
      ..addEntries(
        unitPoints.entries.map(
          (entry) => MapEntry(
            entry.key,
            Vector2(
              entry.value.x * cellRadius + centerX - rawCenterX,
              entry.value.y * cellRadius + centerY - rawCenterY,
            ),
          ),
        ),
      );
  }

  HexCoordinate? coordinateAt(Vector2 gamePosition, BoardState logicalState) {
    HexCoordinate? best;
    var bestDistance = double.infinity;
    for (final entry in _centers.entries) {
      final distance = entry.value.distanceTo(gamePosition);
      if (distance < cellRadius * .92 && distance < bestDistance) {
        best = entry.key;
        bestDistance = distance;
      }
    }
    return best != null && logicalState.isValidPlacement(best) ? best : null;
  }

  void setDrag({required bool active, HexCoordinate? coordinate}) {
    dragActive = active;
    hovered = coordinate;
  }

  void setSnapshot(BoardState state) {
    _visualState = state.copy();
    layoutFor(size);
  }

  Future<void> animateResolution(
    MergeResolution resolution, {
    Future<void> Function(MergeOperation operation)? beforeOperation,
    required Future<void> Function(MergeOperation operation) onOperation,
  }) async {
    for (final operation in resolution.operations) {
      await beforeOperation?.call(operation);
      await onOperation(operation);
      if (operation is TransferOperation) {
        await _animateTransfer(operation);
        _applyTransfer(operation);
      } else if (operation is ClearOperation) {
        await _animateClear(operation);
        _applyClear(operation);
      }
    }
  }

  Future<void> _animateTransfer(TransferOperation operation) async {
    final start = centerOf(operation.source);
    final end = centerOf(operation.destination);
    final tileDuration = reducedMotion ? .04 : .105;
    final movingIds = operation.tileIds.toSet();
    for (final tile
        in _visualState.stackAt(operation.source)?.tiles ??
            const <TileModel>[]) {
      if (movingIds.contains(tile.id)) {
        tile.animationState = TileLayerAnimationState.transferring;
      }
    }
    for (var index = 0; index < operation.tileIds.length; index++) {
      final completer = Completer<void>();
      final chip = _acquireTransferChip(
        color: Color(operation.color.argb),
        radius: cellRadius * .68,
        position: start + Vector2(0, -index * 2.5),
      );
      chip.add(
        MoveEffect.to(
          end + Vector2(0, -(index + 1) * 3.5),
          EffectController(
            duration: tileDuration,
            curve: Curves.easeInOutCubic,
          ),
          onComplete: () {
            chip.isVisible = false;
            if (!completer.isCompleted) completer.complete();
          },
        ),
      );
      await completer.future;
    }
  }

  Future<void> _animateClear(ClearOperation operation) async {
    final clearingIds = operation.tileIds.toSet();
    for (final tile
        in _visualState.stackAt(operation.coordinate)?.tiles ??
            const <TileModel>[]) {
      if (clearingIds.contains(tile.id)) {
        tile.animationState = TileLayerAnimationState.clearing;
      }
    }
    final completer = Completer<void>();
    add(
      _ClearBloom(
        position: centerOf(operation.coordinate),
        color: Color(operation.color.argb),
        radius: cellRadius,
        duration: reducedMotion ? .15 : .58,
        onFinished: completer.complete,
      ),
    );
    await completer.future;
  }

  void _applyTransfer(TransferOperation operation) {
    final source = _visualState.stackAt(operation.source);
    final destination = _visualState.stackAt(operation.destination);
    if (source == null || destination == null) return;
    final moved = source.removeTop(operation.tileIds.length);
    for (final tile in moved) {
      tile.animationState = TileLayerAnimationState.settled;
    }
    destination.addTop(moved);
    if (source.isEmpty) _visualState.stacks.remove(operation.source);
  }

  void _applyClear(ClearOperation operation) {
    final stack = _visualState.stackAt(operation.coordinate);
    if (stack == null) return;
    stack.removeTop(operation.tileIds.length);
    if (stack.isEmpty) _visualState.stacks.remove(operation.coordinate);
  }

  _FlyingHex _acquireTransferChip({
    required Color color,
    required double radius,
    required Vector2 position,
  }) {
    final available = _transferPool
        .where((chip) => !chip.isVisible)
        .firstOrNull;
    if (available != null) {
      available.prepare(color: color, radius: radius, position: position);
      return available;
    }
    final chip = _FlyingHex(color: color, radius: radius, position: position);
    _transferPool.add(chip);
    add(chip);
    return chip;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (_centers.isEmpty) return;
    final boardXs = _centers.values.map((center) => center.x);
    final boardYs = _centers.values.map((center) => center.y);
    final minX = boardXs.reduce(math.min);
    final maxX = boardXs.reduce(math.max);
    final maxY = boardYs.reduce(math.max);
    canvas.drawOval(
      Rect.fromLTRB(
        minX - cellRadius,
        maxY + cellRadius * .7,
        maxX + cellRadius,
        maxY + cellRadius * 1.35,
      ),
      Paint()
        ..color = const Color(0x240D3E66)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    final shelfRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(15, size.y - 205, size.x - 30, 125),
      const Radius.circular(36),
    );
    canvas.drawRRect(
      shelfRect.shift(const Offset(0, 9)),
      Paint()..color = const Color(0x260E4366),
    );
    canvas.drawRRect(shelfRect, Paint()..color = const Color(0xB8FFF9EB));
    canvas.drawRRect(
      shelfRect.deflate(2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xA6FFFFFF),
    );

    final coordinates = _visualState.activeCells.toList()
      ..sort((a, b) => _centers[a]!.y.compareTo(_centers[b]!.y));
    for (final coordinate in coordinates) {
      _drawCell(canvas, coordinate);
    }
    for (final coordinate in coordinates) {
      final stack = _visualState.stackAt(coordinate);
      if (stack != null) {
        _drawStack(canvas, _centers[coordinate]!, stack, cellRadius);
      }
    }
  }

  void _drawCell(Canvas canvas, HexCoordinate coordinate) {
    final center = _centers[coordinate]!;
    final blocked = _visualState.blockedCells.contains(coordinate);
    final occupied = _visualState.stacks.containsKey(coordinate);
    final highlighted = hovered == coordinate;
    canvas.drawPath(
      _hexPath(center + Vector2(0, 7), cellRadius * .92),
      Paint()..color = const Color(0x4A174764),
    );
    canvas.drawPath(
      _hexPath(center, cellRadius * .92),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: blocked
                  ? const [Color(0xFF9A9DB5), Color(0xFF71778F)]
                  : const [Color(0xEFFFFFFF), Color(0xD7D9F8F2)],
            ).createShader(
              Rect.fromCircle(center: center.toOffset(), radius: cellRadius),
            ),
    );
    canvas.drawPath(
      _hexPath(center, cellRadius * .82),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = highlighted ? 5 : 2
        ..color = highlighted
            ? const Color(0xFF83F5A7)
            : const Color(0x8AFFFFFF),
    );
    if (blocked) {
      canvas.drawCircle(
        center.toOffset(),
        cellRadius * .23,
        Paint()..color = const Color(0x6AFFFFFF),
      );
      canvas.drawLine(
        center.toOffset().translate(-7, -7),
        center.toOffset().translate(7, 7),
        Paint()
          ..color = const Color(0x99FFFFFF)
          ..strokeWidth = 3,
      );
    } else if (!occupied) {
      canvas.drawCircle(
        center.toOffset(),
        3.5,
        Paint()..color = const Color(0x5A315B73),
      );
    }
    if (dragActive && (blocked || occupied)) {
      canvas.drawPath(
        _hexPath(center, cellRadius * .91),
        Paint()..color = const Color(0x25505B7A),
      );
    }
  }
}

class _FlyingHex extends PositionComponent with HasVisibility {
  _FlyingHex({
    required this.color,
    required this.radius,
    required super.position,
  }) : super(
         size: Vector2.all(radius * 2),
         anchor: Anchor.center,
         priority: 20,
       );
  Color color;
  double radius;

  void prepare({
    required Color color,
    required double radius,
    required Vector2 position,
  }) {
    this.color = color;
    this.radius = radius;
    this.position = position;
    size = Vector2.all(radius * 2);
    scale = Vector2.all(1);
    isVisible = true;
  }

  @override
  void render(Canvas canvas) {
    final center = Offset(radius, radius);
    canvas.drawCircle(
      center.translate(0, 5),
      radius * .66,
      Paint()..color = const Color(0x44000000),
    );
    canvas.drawPath(
      _hexPath(Vector2(radius, radius), radius * .75),
      Paint()..color = color,
    );
    canvas.drawPath(
      _hexPath(Vector2(radius, radius - 2), radius * .63),
      Paint()..color = Color.lerp(color, Colors.white, .26)!,
    );
  }
}

class _ClearBloom extends PositionComponent {
  _ClearBloom({
    required super.position,
    required this.color,
    required this.radius,
    required this.duration,
    required this.onFinished,
  }) : super(
         size: Vector2.all(radius * 4),
         anchor: Anchor.center,
         priority: 30,
       );
  final Color color;
  final double radius;
  final double duration;
  final VoidCallback onFinished;
  double _age = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_age >= duration) {
      onFinished();
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_age / duration).clamp(0.0, 1.0);
    final center = Offset(size.x / 2, size.y / 2);
    canvas.drawCircle(
      center,
      radius * (.35 + t * 1.25),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 * (1 - t)
        ..color = color.withValues(alpha: 1 - t),
    );
    for (var i = 0; i < 12; i++) {
      final angle = i / 12 * math.pi * 2 + t * 2.4;
      final distance = radius * (.2 + t * 1.25);
      final point =
          center + Offset(math.cos(angle), math.sin(angle)) * distance;
      final petal = radius * .11 * (1 - t * .5);
      canvas.drawOval(
        Rect.fromCenter(center: point, width: petal * 1.4, height: petal * 2.2),
        Paint()
          ..color = (i.isEven ? color : const Color(0xFFFFF4A7)).withValues(
            alpha: 1 - t,
          ),
      );
    }
  }
}

void _drawStack(
  Canvas canvas,
  Vector2 center,
  StackModel stack,
  double cellRadius,
) {
  final visibleStart = math.max(0, stack.tiles.length - 14);
  final layerOffset = math.min(5.0, cellRadius * .12);
  canvas.drawOval(
    Rect.fromCenter(
      center: center.toOffset().translate(0, cellRadius * .43),
      width: cellRadius * 1.28,
      height: cellRadius * .42,
    ),
    Paint()
      ..color = const Color(0x480D2C4A)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
  );
  for (var index = visibleStart; index < stack.tiles.length; index++) {
    final tile = stack.tiles[index];
    final visualIndex = index - visibleStart;
    final tileCenter = center + Vector2(0, -visualIndex * layerOffset);
    final color = Color(tile.color.argb);
    canvas.drawPath(
      _hexPath(tileCenter + Vector2(0, layerOffset * .82), cellRadius * .74),
      Paint()..color = Color.lerp(color, const Color(0xFF182947), .38)!,
    );
    canvas.drawPath(
      _hexPath(tileCenter + Vector2(0, layerOffset * .28), cellRadius * .735),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..color = const Color(0x4A10233C),
    );
    canvas.drawPath(
      _hexPath(tileCenter, cellRadius * .735),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(color, Colors.white, .38)!,
                color,
                Color.lerp(color, const Color(0xFF28415D), .14)!,
              ],
            ).createShader(
              Rect.fromCircle(
                center: tileCenter.toOffset(),
                radius: cellRadius,
              ),
            ),
    );
    canvas.drawPath(
      _hexPath(tileCenter - Vector2(0, 1.5), cellRadius * .63),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = index == stack.tiles.length - 1 ? 2.1 : 1.15
        ..color = Colors.white.withValues(
          alpha: index == stack.tiles.length - 1 ? .48 : .2,
        ),
    );
  }
  final top = stack.tiles.last;
  final topCenter =
      center +
      Vector2(0, -(stack.tiles.length - visibleStart - 1) * layerOffset);
  drawNatureSymbol(
    canvas,
    center: topCenter.toOffset(),
    size: cellRadius * .48,
    type: top.color,
  );
}

final Map<int, Path> _hexGeometryCache = {};

Path _hexPath(Vector2 center, double radius) {
  final cacheKey = (radius * 100).round();
  final geometry = _hexGeometryCache.putIfAbsent(cacheKey, () {
    final cachedRadius = cacheKey / 100;
    final path = Path();
    for (var index = 0; index < 6; index++) {
      final angle = -math.pi / 2 + math.pi / 3 * index;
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
