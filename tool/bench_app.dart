// Plays the real app by itself on a phone and prints frame statistics:
//   flutter build apk --profile -t tool/bench_app.dart
//   adb logcat -s flutter | grep BENCH
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hexa_bloom/app/app.dart';
import 'package:hexa_bloom/features/adventure/adventure.dart';
import 'package:hexa_bloom/features/adventure/adventure_levels.dart';
import 'package:hexa_bloom/features/adventure/adventure_scene.dart';
import 'package:hexa_bloom/features/adventure/adventure_screen.dart';
import 'package:hexa_bloom/features/color_tower/color_tower_view.dart';
import 'package:hexa_bloom/features/color_tower/tower_levels.dart';
import 'package:hexa_bloom/main.dart' as app;
import 'package:hexa_bloom/shared/graphics3d/material_atlas.dart';

final List<ui.FrameTiming> _timings = [];

void main() {
  app.main();
  unawaited(_run());
}

Future<void> _wait(num seconds) =>
    Future<void>.delayed(Duration(milliseconds: (seconds * 1000).round()));

NavigatorState _navigator() {
  NavigatorState? found;
  void visit(Element element) {
    if (found != null) return;
    if (element is StatefulElement && element.state is NavigatorState) {
      found = element.state as NavigatorState;
      return;
    }
    element.visitChildren(visit);
  }

  WidgetsBinding.instance.rootElement!.visitChildren(visit);
  return found!;
}

Future<void> _run() async {
  await _wait(9);
  WidgetsBinding.instance.addTimingsCallback(_timings.addAll);
  await _measure('home', () => _wait(6));
  final navigator = _navigator();
  if (!navigator.mounted) return;
  final audio = ProviderScope.containerOf(
    navigator.context,
    listen: false,
  ).read(audioManagerProvider);
  for (final (level, sound) in const [
    (1, true),
    (1, false),
    (5, true),
    (13, true),
  ]) {
    // Not saved, so the player's settings stay as they are.
    await audio.configure(music: sound, sfx: sound);
    unawaited(
      _navigator().push(
        MaterialPageRoute<void>(builder: (_) => AdventurePlayScreen(level)),
      ),
    );
    await _wait(1.2);
    await _measure('adventure $level ${sound ? 'sound' : 'silent'}', _walk);
    _navigator().popUntil((route) => route.isFirst);
    await _wait(1);
  }
  unawaited(
    _navigator().push(
      MaterialPageRoute<void>(builder: (_) => const _BossFight()),
    ),
  );
  await _measure('boss 16', () => _wait(8));
  _navigator().popUntil((route) => route.isFirst);
  await _wait(1);
  unawaited(
    _navigator().push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: ColorTowerView(
            level: _tower,
            tower: _tower.build(),
            demo: true,
            labels: const ColorTowerLabels(
              title: '',
              goal: 'Solgun',
              howTo: '',
              start: '',
              won: '',
              timeUp: '',
              again: '',
              next: '',
              leave: '',
            ),
            onDone: (_) {},
          ),
        ),
      ),
    ),
  );
  await _wait(1.5);
  await _measure('tower', _pop);
  _navigator().popUntil((route) => route.isFirst);
  debugPrint('BENCH done');
}

/// A late tower with stones, clocks, all powers and a throwing Gloom.
const _tower = TowerLevel(10);

/// The den of the last garden with a Pip that cannot be hurt.
class _BossFight extends StatefulWidget {
  const _BossFight();

  @override
  State<_BossFight> createState() => _BossFightState();
}

class _BossFightState extends State<_BossFight>
    with SingleTickerProviderStateMixin {
  final _frame = ValueNotifier(0);
  late final _run = Adventure(AdventureLevels.all.last.build())
    ..x = 70
    ..y = 2;
  late final _scene = AdventureScene(
    _run,
    world: 3,
    atlas: MaterialAtlas.ready!,
  );
  Duration _last = Duration.zero;
  late final _ticker = createTicker((now) {
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, .05);
    _last = now;
    _run.safe = 5;
    final seconds = now.inMilliseconds / 1000;
    _scene.update(
      dt,
      move: (seconds / 1.3).floor().isEven ? 1 : -1,
      jump: seconds % .9 < .5,
    );
    _frame.value++;
  })..start();

  @override
  void initState() {
    super.initState();
    _ticker.isActive;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scene.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _BossPainter(_scene, _frame), size: Size.infinite);
}

class _BossPainter extends CustomPainter {
  _BossPainter(this.scene, Listenable frame) : super(repaint: frame);
  final AdventureScene scene;

  @override
  void paint(Canvas canvas, Size size) => scene.paint(canvas, size);

  @override
  bool shouldRepaint(_BossPainter oldDelegate) => true;
}

/// Starts the round, then pops tiles all over the tower.
Future<void> _pop() async {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final size = view.physicalSize / view.devicePixelRatio;
  var pointer = 2000;
  Future<void> tap(double x, double y) async {
    final at = Offset(size.width * x, size.height * y);
    GestureBinding.instance.handlePointerEvent(
      PointerDownEvent(pointer: pointer, position: at),
    );
    await _wait(.04);
    GestureBinding.instance.handlePointerEvent(
      PointerUpEvent(pointer: pointer++, position: at),
    );
    await _wait(.12);
  }

  for (var y = .5; y < .75; y += .03) {
    await tap(.5, y);
  }
  for (var i = 0; i < 40; i++) {
    await tap(.3 + i * .37 % .4, .4 + i * .29 % .35);
  }
}

/// Holds the right arrow and jumps again and again.
Future<void> _walk() async {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final size = view.physicalSize / view.devicePixelRatio;
  void send(PointerEvent event) =>
      GestureBinding.instance.handlePointerEvent(event);
  final walk = Offset(size.width * .37, size.height * .85);
  final jump = Offset(size.width * .75, size.height * .85);
  send(PointerDownEvent(pointer: 900, position: walk));
  for (var i = 0; i < 7; i++) {
    send(PointerDownEvent(pointer: 901 + i, position: jump));
    await _wait(.45);
    send(PointerUpEvent(pointer: 901 + i, position: jump));
    await _wait(.45);
  }
  send(PointerUpEvent(pointer: 900, position: walk));
}

Future<void> _measure(String name, Future<void> Function() play) async {
  // Timings arrive in batches of up to a second.
  await _wait(1.1);
  _timings.clear();
  await play();
  await _wait(1.1);
  final frames = List.of(_timings);
  if (frames.length < 10) return debugPrint('BENCH $name: no frames');
  String spread(Duration Function(ui.FrameTiming) of) {
    final ms = [for (final f in frames) of(f).inMicroseconds / 1000]..sort();
    String at(double p) => ms[((ms.length - 1) * p).round()].toStringAsFixed(1);
    return 'p50 ${at(.5)} p90 ${at(.9)} p99 ${at(.99)}';
  }

  final starts = [
    for (final f in frames) f.timestampInMicroseconds(ui.FramePhase.vsyncStart),
  ];
  final fps = (frames.length - 1) * 1e6 / (starts.last - starts.first);
  var slow = 0;
  final causes = <String>[];
  for (var i = 1; i < starts.length; i++) {
    if (starts[i] - starts[i - 1] <= 25000) continue;
    slow++;
    String ms(Duration d) => (d.inMicroseconds / 1000).toStringAsFixed(0);
    // The frame before the gap: wait for the thread, build, raster, total.
    final f = frames[i - 1];
    causes.add(
      '${ms(f.vsyncOverhead)}/${ms(f.buildDuration)}/'
      '${ms(f.rasterDuration)}/${ms(f.totalSpan)}',
    );
  }
  debugPrint(
    'BENCH $name: ${fps.toStringAsFixed(1)} fps, '
    '${(100 * slow / frames.length).toStringAsFixed(1)}% late | '
    'build ${spread((f) => f.buildDuration)} | '
    'raster ${spread((f) => f.rasterDuration)}',
  );
  debugPrint('BENCH   late: ${causes.take(14).join(' ')}');
}
