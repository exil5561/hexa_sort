import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/graphics3d/material_atlas.dart';
import 'moon_run.dart';
import 'moon_scene.dart';

const _sky = 'assets/images/worlds/common/moon_run.png';
const _gold = Color(0xffffdf71);
const _ink = Color(0xff12184e);
const _shadow = [
  Shadow(color: Color(0xbb170f4a), offset: Offset(0, 2), blurRadius: 5),
];

class MoonEntry extends StatelessWidget {
  const MoonEntry({super.key, required this.onTap, required this.best});
  final VoidCallback onTap;
  final int best;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Material(
      color: _ink,
      borderRadius: BorderRadius.circular(25),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(_sky),
            fit: BoxFit.cover,
            alignment: Alignment(0, -.57),
          ),
          gradient: LinearGradient(colors: [_ink, Colors.transparent]),
        ),
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xe20c1c5c), Color(0x220c1c5c)],
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        best > 0
                            ? '${context.l10n.moonBonus} • ${context.l10n.scoreValue(context.formatGameNumber(best))}'
                            : context.l10n.moonBonus,
                        style: const TextStyle(
                          fontSize: 11,
                          letterSpacing: 1,
                          fontWeight: FontWeight.bold,
                          color: _gold,
                        ),
                      ),
                      Text(
                        context.l10n.moonName,
                        style: const TextStyle(
                          fontSize: 23,
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const CircleAvatar(
                  radius: 23,
                  backgroundColor: _gold,
                  child: Icon(Icons.play_arrow_rounded, color: _ink, size: 36),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class MoonScreen extends StatefulWidget {
  const MoonScreen({
    super.key,
    this.onWin,
    this.reduced = false,
    this.onSound,
    this.onPause,
  });
  final ValueChanged<int>? onWin;
  final bool reduced;
  final ValueChanged<String>? onSound;
  final ValueChanged<bool>? onPause;

  @override
  State<MoonScreen> createState() => _MoonScreenState();
}

class _MoonScreenState extends State<MoonScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker ticker = createTicker(_tick);
  final clock = ValueNotifier(0.0);
  late MoonRun run = MoonRun(onSound: widget.onSound);
  MoonScene? scene;
  bool paused = false;
  Duration? last;
  double after = 0;
  int marker = -1;
  AppLocalizations get l10n => context.l10n;
  bool get ready => run.phase == MoonPhase.ready;
  bool get won => run.phase == MoonPhase.won;
  bool get result => run.ended && after > .96;
  bool get canExit => Navigator.canPop(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_key);
    final atlas = MaterialAtlas.ready;
    if (atlas != null) {
      _begin(atlas);
    } else {
      unawaited(
        MaterialAtlas.shared().then((atlas) {
          if (mounted) setState(() => _begin(atlas));
        }),
      );
    }
  }

  void _begin(MaterialAtlas atlas) {
    scene = MoonScene(run, clock, atlas, reduced: widget.reduced);
    ticker.start();
  }

  void _tick(Duration elapsed) {
    final dt = ((elapsed - (last ?? elapsed)).inMicroseconds / 1e6).clamp(
      0.0,
      .067,
    );
    last = elapsed;
    if (paused || result) return;
    if (run.ended) {
      after += dt;
    } else {
      run.advance(dt);
      if (won) widget.onWin?.call(run.collected.length);
    }
    clock.value += dt;
    final next = (run.time * 12).floor();
    if (marker != next || result || run.ended) {
      marker = next;
      setState(() {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && !ready && !paused && !run.ended) {
      _pause();
    }
    last = null;
  }

  void _pause() {
    if (run.ended || ready) return;
    setState(() => paused = !paused);
    widget.onPause?.call(paused);
  }

  void _tap() {
    if (scene == null || run.ended || paused) return;
    run.tap();
    setState(() {});
  }

  void _reset() {
    if (paused) widget.onPause?.call(false);
    setState(() {
      paused = false;
      after = 0;
      marker = -1;
      run = MoonRun(onSound: widget.onSound);
      scene = MoonScene(
        run,
        clock,
        MaterialAtlas.ready!,
        reduced: widget.reduced,
      );
    });
  }

  bool _key(KeyEvent event) {
    if (ModalRoute.of(context)?.isCurrent != true) return false;
    if (![
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.keyP,
    ].contains(event.logicalKey)) {
      return false;
    }
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.keyP || paused) {
        _pause();
      } else if (result) {
        _reset();
      } else {
        _tap();
      }
    }
    return true;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_key);
    ticker.dispose();
    clock.dispose();
    if (paused) widget.onPause?.call(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff080f2e),
      body: LayoutBuilder(
        builder: (context, c) {
          final width = math.min(c.maxWidth, c.maxHeight * .68);
          final height = c.maxHeight;
          return Center(
            child: SizedBox(
              width: width,
              height: height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(_sky, fit: BoxFit.cover),
                  if (scene == null)
                    const Center(child: CircularProgressIndicator(color: _gold))
                  else ...[
                    Semantics(
                      button: true,
                      label: l10n.moonJump,
                      onTap: _tap,
                      child: Listener(
                        behavior: HitTestBehavior.opaque,
                        onPointerDown: (_) => _tap(),
                        child: RepaintBoundary(
                          child: CustomPaint(painter: scene),
                        ),
                      ),
                    ),
                    if (ready) ...[
                      if (canExit)
                        Positioned(
                          left: 14,
                          top: MediaQuery.paddingOf(context).top + 10,
                          child: _round(
                            Icons.close_rounded,
                            () => Navigator.pop(context),
                            l10n.map,
                          ),
                        ),
                      Positioned(
                        top: math.max(
                          height * .062,
                          MediaQuery.paddingOf(context).top + 6,
                        ),
                        left: canExit ? 60 : 12,
                        right: canExit ? 60 : 12,
                        child: IgnorePointer(
                          child: _heading(
                            l10n.moonName,
                            l10n.adventure,
                            height,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: math.max(
                          height * .048,
                          MediaQuery.paddingOf(context).bottom + 10,
                        ),
                        child: IgnorePointer(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _caption(
                                l10n.moonMission(
                                  context.formatGameNumber(MoonRun.target),
                                ),
                              ),
                              SizedBox(height: height * .014),
                              _action(l10n.moonJump, Icons.touch_app_rounded),
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      Positioned(
                        top: MediaQuery.paddingOf(context).top + 12,
                        left: 14,
                        right: 14,
                        child: _hud(),
                      ),
                      if (!paused && !run.ended && _hint.isNotEmpty)
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: math.max(
                            height * .078,
                            MediaQuery.paddingOf(context).bottom + 6,
                          ),
                          child: IgnorePointer(
                            child: Center(child: _caption(_hint)),
                          ),
                        ),
                    ],
                    if (paused || result) _overlay(),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String get _hint {
    final t = run.time;
    if (t < 1.1) return l10n.moonFriend;
    if (t < 3.25) return l10n.moonCrab;
    if (t < 6.45) {
      return l10n.moonFly;
    }
    if (t >= MoonRun.bossArrival && t < 15.1) return l10n.moonAttack;
    if ((t > 17 && t < 18.35) || (t > 22.5 && t < 23.65)) {
      return l10n.moonStay;
    }
    if (t >= 15.1 && t < 16.6) {
      return l10n.moonFollow;
    }
    return '';
  }

  Widget _hud() => Row(
    children: [
      _round(Icons.pause_rounded, _pause, l10n.pauseGame),
      const SizedBox(width: 7),
      IgnorePointer(
        child: _pill(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Icon(
                  Icons.favorite_rounded,
                  size: 20,
                  color: i < run.hearts
                      ? const Color(0xffff617e)
                      : Colors.white24,
                ),
            ],
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: IgnorePointer(
          child: LinearProgressIndicator(
            value: run.time / MoonRun.duration,
            color: _gold,
            backgroundColor: Colors.white30,
            minHeight: 6,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      const SizedBox(width: 10),
      IgnorePointer(
        child: _pill(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                run.collected.length >= MoonRun.target
                    ? Icons.check_circle_rounded
                    : Icons.auto_awesome_rounded,
                color: _gold,
                size: 21,
              ),
              const SizedBox(width: 5),
              Text(
                run.collected.length >= MoonRun.target
                    ? context.formatGameNumber(run.collected.length)
                    : '${context.formatGameNumber(run.collected.length)}/${context.formatGameNumber(MoonRun.target)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _pill(Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xc4111851),
      border: Border.all(color: Colors.white38, width: 1.4),
      borderRadius: BorderRadius.circular(36),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      child: child,
    ),
  );

  Widget _round(IconData icon, VoidCallback fn, String label) =>
      IconButton.filled(
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xc4111851),
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white38, width: 1.4),
          minimumSize: const Size.square(46),
        ),
        onPressed: fn,
        tooltip: label,
        icon: Icon(icon, size: 26),
      );

  Widget _caption(String text) => Center(
    child: _pill(
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    ),
  );
  Widget _heading(String title, String tag, double h) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Column(
      children: [
        Text(
          tag,
          style: TextStyle(
            color: _gold,
            letterSpacing: 2.1,
            fontSize: math.min(h * .016, 14),
            fontWeight: FontWeight.bold,
            shadows: _shadow,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            height: 1.22,
            fontSize: math.min(h * .047, 39),
            letterSpacing: -1.1,
            color: Colors.white,
            fontWeight: FontWeight.w900,
            shadows: _shadow,
          ),
        ),
      ],
    ),
  );

  Widget _action(String label, IconData icon) => FittedBox(
    fit: BoxFit.scaleDown,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xfffff197), Color(0xffffbd39)],
        ),
        border: Border.all(color: const Color(0xffffecaf), width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0xffc56a3a), offset: Offset(0, 4)),
          BoxShadow(
            color: Color(0x5525053e),
            blurRadius: 17,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 25),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: _ink),
            const SizedBox(width: 9),
            Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: _ink,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _overlay() {
    final title = paused
        ? l10n.gardenPaused
        : won
        ? l10n.moonWon
        : run.hearts == 0
        ? l10n.moonRest
        : l10n.moonMore;
    return ColoredBox(
      color: const Color(0x8d061238),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _heading(
                title,
                l10n.scoreValue(context.formatGameNumber(run.collected.length)),
                800,
              ),
              const SizedBox(height: 22),
              GestureDetector(
                onTap: paused ? _pause : _reset,
                child: _action(
                  paused ? l10n.resume : l10n.replayLevel,
                  paused ? Icons.play_arrow_rounded : Icons.refresh_rounded,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (paused)
                    _round(Icons.refresh_rounded, _reset, l10n.restartLevel),
                  if (canExit) ...[
                    const SizedBox(width: 10),
                    _round(
                      Icons.close_rounded,
                      () => Navigator.pop(context),
                      l10n.map,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
