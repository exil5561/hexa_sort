// A stand-alone preview of the 3D Colour Tower, not part of the shipped game:
//   flutter run --profile -t lib/main_tower.dart
//
// Started with the route /bench it plays by itself and logs frame times:
//   adb shell am start -n <package>/.MainActivity --es route /bench
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'features/color_tower/color_tower.dart';
import 'features/color_tower/color_tower_view.dart';
import 'features/color_tower/tower_levels.dart';
import 'features/gameplay/domain/tile_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _TowerPreview());
  if (ui.PlatformDispatcher.instance.defaultRouteName == '/bench') {
    unawaited(_Bench().run());
  }
}

class _TowerPreview extends StatefulWidget {
  const _TowerPreview();

  @override
  State<_TowerPreview> createState() => _TowerPreviewState();
}

class _TowerPreviewState extends State<_TowerPreview> {
  final _demo = ui.PlatformDispatcher.instance.defaultRouteName == '/bench';
  var _level = const TowerLevel(1);
  bool _won = false;
  late ColorTower _tower = _demo
      ? ColorTower(colors: TileColorType.values.take(5).toList(), seed: 3)
      : _level.build();

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    onGenerateRoute: (_) => null,
    builder: (context, _) => ColorTowerView(
      key: ObjectKey(_tower),
      demo: _demo,
      level: _demo ? null : _level,
      labels: ColorTowerLabels(
        title: 'Renk Kulesi ${_level.number}',
        goal: 'Solgun’u yere indir!',
        howTo: 'Aynı renkte en az 2 taş yan yanaysa birine dokun!',
        turn: 'Kuleyi çevirmek için yana kaydır!',
        hurry: 'Acele et!',
        start: 'Başla',
        won: 'Solgun yere indi!',
        timeUp: 'Süre bitti',
        again: 'Tekrar oyna',
        next: 'Sonraki kule',
        leave: 'Geri',
      ),
      tower: _tower,
      onResult: ({required won, required petals}) => _won = won,
      onDone: (_) => setState(() {
        if (_won) _level = TowerLevel(_level.number + 1);
        _tower = _level.build();
      }),
    ),
  );
}

/// Drives the preview with synthetic touches and prints frame statistics.
class _Bench {
  final List<ui.FrameTiming> _timings = [];
  final math.Random _random = math.Random(5);
  int _pointer = 900;

  Future<void> run() async {
    await Future<void>.delayed(const Duration(seconds: 3));
    WidgetsBinding.instance.addTimingsCallback(_timings.addAll);
    await _phase('turning', 8, () async {
      await _swipe();
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await _phase('popping', 15, () async {
      for (var i = 0; i < 4; i++) {
        await _tap();
        await Future<void>.delayed(const Duration(milliseconds: 160));
      }
      await _swipe();
    });
    await _phase('headbutt', 8, () async {
      final size = _screen;
      for (var y = .14; y < .5; y += .06) {
        await _tap(Offset(size.width / 2, size.height * y));
      }
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    debugPrint('BENCH done');
  }

  ui.Size get _screen {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    return view.physicalSize / view.devicePixelRatio;
  }

  Future<void> _phase(
    String name,
    int seconds,
    Future<void> Function() play,
  ) async {
    _timings.clear();
    final watch = Stopwatch()..start();
    while (watch.elapsed.inSeconds < seconds) {
      await play();
    }
    // Timings arrive in batches of up to a second.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    final frames = List.of(_timings);
    if (frames.length < 2) {
      debugPrint('BENCH $name: no frames');
      return;
    }
    String spread(Duration Function(ui.FrameTiming frame) of) {
      final values = [for (final f in frames) of(f).inMicroseconds / 1000]
        ..sort();
      String at(double p) =>
          values[((values.length - 1) * p).round()].toStringAsFixed(1);
      return 'p50 ${at(.5)} p90 ${at(.9)} p99 ${at(.99)} max ${at(1)}';
    }

    final starts = [
      for (final f in frames)
        f.timestampInMicroseconds(ui.FramePhase.vsyncStart),
    ];
    final fps = (frames.length - 1) * 1e6 / (starts.last - starts.first);
    var slow = 0;
    for (var i = 1; i < starts.length; i++) {
      if (starts[i] - starts[i - 1] > 20000) slow++;
    }
    debugPrint(
      'BENCH $name: ${frames.length} frames, ${fps.toStringAsFixed(1)} fps, '
      '$slow gaps over 20 ms',
    );
    debugPrint('BENCH $name build ms: ${spread((f) => f.buildDuration)}');
    debugPrint('BENCH $name raster ms: ${spread((f) => f.rasterDuration)}');
  }

  void _send(PointerEvent event) =>
      GestureBinding.instance.handlePointerEvent(event);

  Future<void> _tap([Offset? target]) async {
    final size = _screen;
    final at =
        target ??
        Offset(
          size.width * (.3 + _random.nextDouble() * .4),
          size.height * (.35 + _random.nextDouble() * .45),
        );
    final pointer = _pointer++;
    _send(PointerDownEvent(pointer: pointer, position: at));
    await Future<void>.delayed(const Duration(milliseconds: 40));
    _send(PointerUpEvent(pointer: pointer, position: at));
  }

  Future<void> _swipe() async {
    final size = _screen;
    final pointer = _pointer++;
    var at = Offset(size.width * .75, size.height * .6);
    _send(PointerDownEvent(pointer: pointer, position: at));
    for (var i = 0; i < 12; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 16));
      final delta = Offset(-size.width * .035, 0);
      at += delta;
      _send(PointerMoveEvent(pointer: pointer, position: at, delta: delta));
    }
    _send(PointerUpEvent(pointer: pointer, position: at));
  }
}
