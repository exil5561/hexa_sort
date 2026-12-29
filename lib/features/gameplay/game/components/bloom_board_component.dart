import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart' hide Matrix4;
import 'package:flutter/material.dart';

import '../../../../shared/graphics/gloom_painter.dart';
import '../../../../shared/graphics/hex_path.dart';
import '../../domain/board_state.dart';
import '../../domain/hex_coordinate.dart';
import '../../domain/merge_operation.dart';
import '../../domain/stack_model.dart';
import '../../domain/tile_model.dart';
import '../rendering/board_art.dart';
import '../rendering/board_skin.dart';
import '../rendering/tile_art.dart';
import 'board_effects.dart';

/// Space the surrounding interface keeps free of gameplay.
class BoardInsets {
  const BoardInsets({this.top = 118, this.bottom = 86, this.boss = 0});

  final double top;
  final double bottom;
  final double boss;

  static const trayHeight = 128.0;
}

class BloomBoardComponent extends PositionComponent {
  BloomBoardComponent({
    required BoardState initialState,
    required this.reducedMotion,
    required this.art,
    required this.skin,
    required this.colors,
    required this.insets,
    required this.goalPoint,
  }) : _visualState = initialState.copy(),
       effects = BoardEffects(reducedMotion: reducedMotion),
       super(priority: 0);

  BoardState _visualState;
  final bool reducedMotion;
  final TileArt art;
  final BoardSkin skin;
  final List<TileColorType> colors;
  final BoardInsets Function() insets;

  /// Where bloom petals fly to: the goal bar, or the Gloom on boss levels.
  final Offset Function() goalPoint;
  final BoardEffects effects;

  final Map<HexCoordinate, Vector2> _centers = {};
  final Map<HexCoordinate, double> _pulses = {};
  final List<_Flip> _flips = [];
  List<HexCoordinate> _drawOrder = const [];
  HexCoordinate? hovered;
  TileColorType? draggedColor;
  int _draggedRun = 0;
  bool dragActive = false;
  bool Function(HexCoordinate coordinate)? targetFilter;
  double cellRadius = 38;
  double _time = 0;
  double _shake = 0;
  ui.Picture? _bed;

  double get tileRadius => cellRadius * .86;
  double get _layer => tileRadius * TileArt.layerHeight;

  Vector2 centerOf(HexCoordinate coordinate) => _centers[coordinate]!.clone();

  Offset targetPoint(HexCoordinate coordinate) {
    final stack = _visualState.stackAt(coordinate);
    return stack == null
        ? centerOf(coordinate).toOffset()
        : _tileCenter(coordinate, stack.height - 1);
  }

  Offset _tileCenter(HexCoordinate coordinate, int layer) {
    final center = _centers[coordinate]!;
    return Offset(center.x, center.y - (layer + 1) * _layer);
  }

  bool coversWater(Vector2 point) =>
      _nearest(point) != null ||
      _nearest(point - Vector2(0, cellRadius * .52)) != null ||
      stackAt(point) != null;

  double get bedTop => _centers[_drawOrder.first]!.y - cellRadius;
  double get bedBottom => _centers[_drawOrder.last]!.y + cellRadius * 1.46;

  Rect trayRect(Vector2 gameSize) => Rect.fromLTWH(
    14,
    gameSize.y - insets().bottom - BoardInsets.trayHeight,
    gameSize.x - 28,
    BoardInsets.trayHeight,
  );

  void layoutFor(Vector2 gameSize) {
    size = gameSize;
    if (_visualState.activeCells.isEmpty) return;
    final points = {
      for (final coordinate in _visualState.activeCells)
        coordinate: Offset(
          coordinate.toPoint(1).x,
          coordinate.toPoint(1).y * boardTilt,
        ),
    };
    final xs = points.values.map((point) => point.dx);
    final ys = points.values.map((point) => point.dy);
    final minX = xs.reduce(math.min);
    final maxX = xs.reduce(math.max);
    final minY = ys.reduce(math.min);
    final maxY = ys.reduce(math.max);
    final space = insets();
    final top = space.top + space.boss;
    final bottom = math.max(
      top + 150,
      gameSize.y - space.bottom - BoardInsets.trayHeight - 14,
    );
    // Extra head room lets tall stacks rise above the first row.
    const headRoom = 1.9;
    const footRoom = 1.55;
    final byWidth = (gameSize.x - 28) / (maxX - minX + 2.15);
    final byHeight = (bottom - top) / (maxY - minY + headRoom + footRoom);
    cellRadius = math.min(byWidth, byHeight).clamp(19.0, 58.0);
    final used = (maxY - minY + headRoom + footRoom) * cellRadius;
    final startY = top + (bottom - top - used) / 2 + headRoom * cellRadius;
    final startX = gameSize.x / 2 - (minX + maxX) * cellRadius / 2;
    _centers
      ..clear()
      ..addEntries(
        points.entries.map(
          (entry) => MapEntry(
            entry.key,
            Vector2(
              startX + entry.value.dx * cellRadius,
              startY + (entry.value.dy - minY) * cellRadius,
            ),
          ),
        ),
      );
    _drawOrder = _centers.keys.toList()
      ..sort((a, b) => _centers[a]!.y.compareTo(_centers[b]!.y));
    art.prepare(colors, tileRadius);
    _invalidateBed();
  }

  void _invalidateBed() {
    _bed?.dispose();
    _bed = null;
  }

  HexCoordinate? _nearest(Vector2 position) {
    HexCoordinate? best;
    var bestDistance = double.infinity;
    for (final entry in _centers.entries) {
      final dx = entry.value.x - position.x;
      final dy = (entry.value.y - position.y) / boardTilt;
      final distance = math.sqrt(dx * dx + dy * dy);
      if (distance < cellRadius * 1.02 && distance < bestDistance) {
        best = entry.key;
        bestDistance = distance;
      }
    }
    return best;
  }

  HexCoordinate? coordinateAt(Vector2 gamePosition, BoardState logicalState) {
    final best = _nearest(gamePosition);
    return best != null && logicalState.isValidPlacement(best) ? best : null;
  }

  /// Finds the cell whose stack is under a tap, front row first.
  HexCoordinate? stackAt(Vector2 position) {
    for (final coordinate in _drawOrder.reversed) {
      if (!_visualState.stacks.containsKey(coordinate) &&
          !_visualState.blockedCells.contains(coordinate)) {
        continue;
      }
      final center = _centers[coordinate]!;
      final height = (_visualState.stackAt(coordinate)?.height ?? 0) * _layer;
      if ((position.x - center.x).abs() < cellRadius * .8 &&
          position.y > center.y - height - cellRadius * .7 &&
          position.y < center.y + cellRadius * .75) {
        return coordinate;
      }
    }
    return null;
  }

  HexCoordinate? targetAt(Offset position) {
    final point = Vector2(position.dx, position.dy);
    return stackAt(point) ?? _nearest(point);
  }

  void setDrag({
    required bool active,
    HexCoordinate? coordinate,
    StackModel? stack,
  }) {
    dragActive = active;
    hovered = coordinate;
    draggedColor = active ? stack?.topColor ?? draggedColor : null;
    _draggedRun = active ? stack?.topRunCount ?? _draggedRun : 0;
  }

  void setSnapshot(BoardState state) {
    final bedChanged = !_sameCells(
      state.blockedCells,
      _visualState.blockedCells,
    );
    _visualState = state.copy();
    if (_centers.isEmpty) layoutFor(size);
    if (bedChanged) _invalidateBed();
  }

  static bool _sameCells(Set<HexCoordinate> a, Set<HexCoordinate> b) =>
      a.length == b.length && a.containsAll(b);

  void pulse(HexCoordinate coordinate) => _pulses[coordinate] = 0;

  Future<void> animateResolution(
    MergeResolution resolution, {
    List<BoardEvent> events = const [],
    Future<void> Function(MergeOperation operation)? beforeOperation,
    required Future<void> Function(MergeOperation operation, int bloomIndex)
    onOperation,
    void Function(int bloomIndex)? onBurst,
    void Function(BoardEvent event)? onEvent,
  }) async {
    var bloomIndex = 0;
    for (var index = 0; index < resolution.operations.length; index++) {
      final operation = resolution.operations[index];
      await beforeOperation?.call(operation);
      if (operation is TransferOperation) {
        await _animateTransfer(
          operation,
          () => unawaited(onOperation(operation, bloomIndex)),
        );
      } else if (operation is ClearOperation) {
        bloomIndex++;
        unawaited(onOperation(operation, bloomIndex));
        await _animateClear(operation, bloomIndex, onBurst);
        for (final event in events) {
          if (event.operationIndex != index) continue;
          _applyEvent(event);
          onEvent?.call(event);
        }
      }
    }
    for (final event in events.where((event) => event.operationIndex == null)) {
      _applyEvent(event);
      onEvent?.call(event);
      await _wait(reducedMotion ? .05 : .35);
    }
  }

  void _applyEvent(BoardEvent event) {
    final center = centerOf(event.coordinate).toOffset();
    switch (event.type) {
      case BoardEventType.gloomSpread:
        _visualState.spreadGloom(event.coordinate);
        _invalidateBed();
        effects.puff(center, const Color(0xFF7B4FD0), cellRadius, count: 10);
      case BoardEventType.gloomCleared:
        _visualState.damageObstacle(event.coordinate);
        _invalidateBed();
        effects
          ..burst(center, const Color(0xFFC9A2FF), cellRadius * 1.7)
          ..puff(center, const Color(0xFFB58CFF), cellRadius, count: 12);
      case BoardEventType.stoneCracked:
        _visualState.damageObstacle(event.coordinate);
        effects.puff(center, const Color(0xFFB9BCD0), cellRadius, count: 6);
      case BoardEventType.stoneBroken:
        _visualState.damageObstacle(event.coordinate);
        _invalidateBed();
        effects
          ..burst(center, const Color(0xFFFFF1C4), cellRadius * 1.5)
          ..puff(center, const Color(0xFFA6A9C2), cellRadius, count: 14);
    }
    pulse(event.coordinate);
  }

  Future<void> _animateTransfer(
    TransferOperation operation,
    VoidCallback onFirstLanding,
  ) async {
    final source = _visualState.stackAt(operation.source);
    if (source == null) return;
    final count = math.min(operation.tileIds.length, source.height);
    final destinationHeight =
        _visualState.stackAt(operation.destination)?.height ?? 0;
    final done = Completer<void>();
    var landed = 0;
    for (var index = 0; index < count; index++) {
      _flips.add(
        _Flip(
          color: operation.color,
          start: _tileCenter(operation.source, source.height - 1 - index),
          end: _tileCenter(operation.destination, destinationHeight + index),
          delay: reducedMotion ? 0 : index * .036,
          duration: reducedMotion ? .05 : .27,
          onLaunch: () => _takeTop(operation.source),
          onLand: (tile) {
            if (tile != null) {
              _visualState.stacks
                  .putIfAbsent(operation.destination, () => StackModel([]))
                  .addTop([tile]);
            }
            pulse(operation.destination);
            if (landed == 0) onFirstLanding();
            if (++landed == count) done.complete();
          },
        ),
      );
    }
    if (count == 0) return;
    await done.future;
  }

  TileModel? _takeTop(HexCoordinate coordinate) {
    final stack = _visualState.stackAt(coordinate);
    if (stack == null || stack.isEmpty) return null;
    final tile = stack.removeTop(1).single;
    if (stack.isEmpty) _visualState.stacks.remove(coordinate);
    return tile;
  }

  Future<void> _animateClear(
    ClearOperation operation,
    int bloomIndex,
    void Function(int)? onBurst,
  ) async {
    final color = Color(operation.color.argb);
    final step = reducedMotion ? .004 : .022;
    for (var index = 0; index < operation.tileIds.length; index++) {
      final height = _visualState.stackAt(operation.coordinate)?.height ?? 0;
      if (height == 0) break;
      final position = _tileCenter(operation.coordinate, height - 1);
      _takeTop(operation.coordinate);
      effects.puff(position, color, tileRadius, count: 3);
      await _wait(step);
    }
    final center = centerOf(operation.coordinate).toOffset();
    onBurst?.call(bloomIndex);
    effects
      ..burst(center, color, cellRadius * (2.3 + math.min(bloomIndex, 4) * .35))
      ..puff(center, color, tileRadius, count: 14)
      ..stream(center, goalPoint(), color, tileRadius)
      ..label(
        center.translate(0, -cellRadius * .5),
        '+${operation.tileIds.length * 10 * bloomIndex}',
        color,
        22 + math.min(bloomIndex, 5) * 4,
      );
    if (!reducedMotion) _shake = math.min(1, .3 + bloomIndex * .18);
    await _wait(reducedMotion ? .05 : .2);
  }

  final List<(double, Completer<void>)> _waiting = [];

  /// Waits in game time, so pausing the engine also pauses the sequence.
  Future<void> _wait(double seconds) {
    final completer = Completer<void>();
    _waiting.add((_time + seconds, completer));
    return completer.future;
  }

  @override
  void update(double dt) {
    super.update(dt);
    // A long frame must not swallow a whole animation.
    final step = math.min(dt, .05);
    _time += step;
    _shake = math.max(0, _shake - step * 2.6);
    effects.update(step);
    _pulses.updateAll((_, age) => age + step);
    _pulses.removeWhere((_, age) => age > .3);
    for (final flip in _flips.toList()) {
      flip.update(step);
      if (flip.finished) _flips.remove(flip);
    }
    for (final entry in _waiting.toList()) {
      if (_time < entry.$1) continue;
      _waiting.remove(entry);
      entry.$2.complete();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (_centers.isEmpty) return;
    canvas.save();
    if (_shake > 0) {
      canvas.translate(
        math.sin(_time * 71) * _shake * 5,
        math.cos(_time * 83) * _shake * 4,
      );
    }
    canvas.drawPicture(_bed ??= _recordBed());

    final preview = _previewCells();
    for (final coordinate in _drawOrder) {
      _drawCellState(canvas, coordinate, preview);
    }
    for (final coordinate in _drawOrder) {
      final stack = _visualState.stackAt(coordinate);
      if (stack != null) {
        _drawStack(canvas, coordinate, stack, preview.contains(coordinate));
      } else if (_visualState.blockedCells.contains(coordinate)) {
        _drawObstacle(canvas, coordinate);
      }
    }
    for (final flip in _flips) {
      flip.render(canvas, art, tileRadius);
    }
    effects.render(canvas, art.petal);
    canvas.restore();
  }

  /// Stacks that would flow together if the dragged piece were dropped now.
  Set<HexCoordinate> _previewCells() {
    final target = hovered;
    final color = draggedColor;
    if (!dragActive || target == null || color == null) return const {};
    return {
      for (final neighbor in target.neighbors)
        if (_visualState.stackAt(neighbor)?.topColor == color) neighbor,
    };
  }

  ui.Picture _recordBed() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    paintBed(
      canvas,
      [for (final key in _drawOrder) _centers[key]!.toOffset()],
      cellRadius,
      skin,
    );
    paintTray(canvas, trayRect(size), skin);
    return recorder.endRecording();
  }

  void _drawCellState(
    Canvas canvas,
    HexCoordinate coordinate,
    Set<HexCoordinate> preview,
  ) {
    final center = _centers[coordinate]!.toOffset();
    final wave = .5 + .5 * math.sin(_time * 5);
    if (hovered == coordinate && dragActive) {
      final color = draggedColor == null
          ? const Color(0xFF83F5A7)
          : Color(draggedColor!.argb);
      final path = roundedHex(cellRadius * .93, corner: .22).shift(center);
      canvas
        ..drawPath(
          path,
          Paint()..color = color.withValues(alpha: .38 + wave * .16),
        )
        ..drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = cellRadius * .1
            ..color = Colors.white,
        );
    } else if (!_visualState.stacks.containsKey(coordinate) &&
        (targetFilter?.call(coordinate) ?? false)) {
      canvas.drawPath(
        roundedHex(cellRadius * (1 + wave * .04), corner: .22).shift(center),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = cellRadius * .11
          ..color = const Color(0xFFFFE27A).withValues(alpha: .7 + wave * .3),
      );
    }
  }

  void _drawObstacle(Canvas canvas, HexCoordinate coordinate) {
    final center = _centers[coordinate]!.toOffset();
    final age = _pulses[coordinate];
    final kick = age == null ? 0.0 : math.sin(age / .3 * math.pi);
    if (_visualState.gloomCells.contains(coordinate)) {
      paintGloom(
        canvas,
        center: center.translate(0, -cellRadius * .16),
        radius: cellRadius * (.62 + kick * .12),
        time: reducedMotion ? 0 : _time + coordinate.q * 1.3 + coordinate.r,
      );
      return;
    }
    final health = _visualState.stoneHealth[coordinate];
    canvas
      ..save()
      ..translate(center.dx + math.sin(_time * 60) * kick * 3, center.dy);
    _paintRock(canvas, coordinate, health ?? 9);
    canvas.restore();
  }

  void _paintRock(Canvas canvas, HexCoordinate coordinate, int health) {
    final r = cellRadius * .7;
    final random = math.Random(coordinate.hashCode & 0xffff);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(r * .06, r * .42),
        width: r * 2.1,
        height: r * .95,
      ),
      Paint()
        ..color = const Color(0x55202850)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .12),
    );
    final ring = [
      for (var i = 0; i < 8; i++)
        Offset(
          math.cos(i / 8 * math.pi * 2) * r * (.94 + random.nextDouble() * .16),
          math.sin(i / 8 * math.pi * 2) * r * .72 + r * .06,
        ),
    ];
    final crown = [
      for (final point in ring) Offset(point.dx * .62, point.dy * .55 - r * .5),
    ];
    for (var i = 0; i < 8; i++) {
      final next = (i + 1) % 8;
      final facing = math.cos((i + .5) / 8 * math.pi * 2 - math.pi * 1.25);
      canvas.drawPath(
        Path()..addPolygon([ring[i], ring[next], crown[next], crown[i]], true),
        Paint()
          ..color = Color.lerp(
            const Color(0xFF59607F),
            const Color(0xFFC3C8DC),
            (facing + 1) / 2,
          )!,
      );
    }
    canvas.drawPath(
      Path()..addPolygon(crown, true),
      Paint()..color = const Color(0xFFDDE1EE),
    );
    if (health == 1) {
      final crack = Path()
        ..moveTo(-r * .1, -r * .72)
        ..lineTo(r * .08, -r * .36)
        ..lineTo(-r * .12, -r * .06)
        ..lineTo(r * .1, r * .32)
        ..moveTo(r * .08, -r * .36)
        ..lineTo(r * .46, -r * .16);
      canvas.drawPath(
        crack,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .07
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFF363C5C),
      );
    }
  }

  void _drawStack(
    Canvas canvas,
    HexCoordinate coordinate,
    StackModel stack,
    bool highlighted,
  ) {
    final center = _centers[coordinate]!;
    final age = _pulses[coordinate];
    final bounce = age == null || reducedMotion
        ? 0.0
        : math.sin(age / .3 * math.pi) * .07;
    final radius = tileRadius * (1 + bounce);
    art.drawShadow(canvas, center.toOffset(), tileRadius);
    final last = stack.tiles.length - 1;
    for (var index = 0; index <= last; index++) {
      art.draw(
        canvas,
        stack.tiles[index].color,
        _tileCenter(coordinate, index),
        // Only the stock size is cached; the bounce scales the top tile.
        tileRadius,
        symbol: index == last,
      );
    }
    final top = _tileCenter(coordinate, last);
    if (bounce > 0) {
      canvas.drawPath(
        roundedHex(radius).shift(top),
        Paint()
          ..color = Colors.white.withValues(alpha: bounce * 4)
          ..blendMode = BlendMode.plus,
      );
    }
    if (targetFilter?.call(coordinate) ?? false) {
      canvas.drawPath(
        roundedHex(tileRadius * 1.04, corner: .28).shift(top),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = tileRadius * .11
          ..color = const Color(0xFFFFE27A),
      );
    } else if (highlighted) {
      final wave = .5 + .5 * math.sin(_time * 8);
      final completes =
          stack.topRunCount + _draggedRun >= 10 || _previewTotal() >= 10;
      canvas.drawPath(
        roundedHex(tileRadius * 1.03).shift(top),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = tileRadius * (.1 + wave * .06)
          ..color = completes ? const Color(0xFFFFF27D) : Colors.white,
      );
    }
    _drawCount(canvas, top, stack.topRunCount);
  }

  int _previewTotal() =>
      _draggedRun +
      _previewCells().fold(
        0,
        (sum, cell) => sum + _visualState.stackAt(cell)!.topRunCount,
      );

  final Map<int, TextPainter> _countPainters = {};

  /// Shows how many matching layers are on top, so planning a bloom of ten
  /// never means counting thin slices.
  void _drawCount(Canvas canvas, Offset top, int count) {
    if (count < 4) return;
    final key = count * 1000 + tileRadius.round();
    final painter = _countPainters.putIfAbsent(
      key,
      () => TextPainter(
        text: TextSpan(
          text: '$count',
          style: TextStyle(
            fontFamily: 'NotoSans',
            fontSize: tileRadius * .4,
            fontWeight: FontWeight.w700,
            height: 1,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
    );
    final center = top.translate(tileRadius * .56, -tileRadius * .4);
    canvas.drawCircle(
      center,
      tileRadius * .3,
      Paint()..color = const Color(0xE62A2F5E),
    );
    painter.paint(
      canvas,
      center.translate(-painter.width / 2, -painter.height / 2),
    );
  }

  @override
  void onRemove() {
    _invalidateBed();
    effects.dispose();
    for (final painter in _countPainters.values) {
      painter.dispose();
    }
    _countPainters.clear();
    super.onRemove();
  }
}

/// One tile turning over in an arc from one stack to the next.
class _Flip {
  _Flip({
    required this.color,
    required this.start,
    required this.end,
    required this.delay,
    required this.duration,
    required this.onLaunch,
    required this.onLand,
  });

  final TileColorType color;
  final Offset start;
  final Offset end;
  final double delay;
  final double duration;
  final TileModel? Function() onLaunch;
  final void Function(TileModel? tile) onLand;
  double _age = 0;
  bool _launched = false;
  bool finished = false;
  TileModel? _tile;

  void update(double dt) {
    _age += dt;
    if (!_launched && _age >= delay) {
      _launched = true;
      _tile = onLaunch();
    }
    if (_age >= delay + duration) {
      finished = true;
      onLand(_tile);
    }
  }

  void render(Canvas canvas, TileArt art, double radius) {
    if (!_launched || finished) return;
    final t = Curves.easeInOutSine.transform(
      ((_age - delay) / duration).clamp(0.0, 1.0),
    );
    final travel = end - start;
    final position =
        Offset.lerp(start, end, t)! +
        Offset(0, -math.sin(t * math.pi) * radius * 1.15);
    final direction = math.atan2(travel.dy, travel.dx);
    // Rotate about the axis across the travel direction, with perspective.
    // The tile never gets thinner than its own edge.
    final turned = math.acos(math.max(.3, math.cos(t * math.pi).abs()));
    final turn = Matrix4.identity()
      ..translateByDouble(position.dx, position.dy, 0, 1)
      ..rotateZ(direction)
      ..multiply(
        Matrix4.identity()
          ..setEntry(3, 2, .0012)
          ..rotateY(t < .5 ? turned : -turned),
      )
      ..rotateZ(-direction);
    canvas
      ..save()
      ..transform(turn.storage);
    art.draw(canvas, color, Offset.zero, radius);
    canvas.restore();
  }
}
