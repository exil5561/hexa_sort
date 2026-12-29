import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../shared/graphics3d/material_atlas.dart';
import '../../shared/widgets/bloom_ui.dart';
import '../gameplay/domain/tile_model.dart';
import 'color_tower.dart';
import 'color_tower_scene.dart';
import 'tower_levels.dart';

/// Texts of the bonus round.
class ColorTowerLabels {
  const ColorTowerLabels({
    required this.title,
    required this.goal,
    required this.howTo,
    required this.start,
    required this.won,
    required this.timeUp,
    required this.again,
    required this.next,
    required this.leave,
    this.turn,
    this.hurry,
    this.news,
    this.boss,
  });

  final String title;
  final String goal;
  final String howTo;
  final String? turn;
  final String? hurry;
  final String start;
  final String won;
  final String timeUp;
  final String again;
  final String next;
  final String leave;

  /// Explains what is new in this tower, instead of [howTo].
  final String? news;

  /// Marks a tower on which the Gloom fights back.
  final String? boss;
}

enum _Phase { intro, tutorial, playing, ending, result }

/// Pick one foreground effect even when a power hits many tiles at once.
String towerSound(TowerBlast? blast) {
  if (blast == null) return 'invalid';
  if (blast.fired.length > 1) return 'chain';
  if (blast.fired.isNotEmpty) {
    return switch (blast.fired.first.$2.power) {
      TowerPower.bomb => 'bomb',
      TowerPower.rainbow => 'rainbow',
      TowerPower.ring || TowerPower.none => 'chain',
    };
  }
  if (blast.popped.any((hit) => hit.$2.cover == TowerCover.stone)) {
    return 'break';
  }
  if (blast.freed.any((hit) => hit.$3 == TowerCover.ice)) return 'ice';
  if (blast.seconds > 0) return 'checkpoint';
  if (blast.created != null) return 'clear';
  return 'merge_${(blast.popped.length - 1).clamp(1, 6)}';
}

/// The Colour Tower bonus round: bring the Gloom down to the ground before the
/// time runs out. Swipe to turn the tower, tap to pop. Losing costs nothing.
class ColorTowerView extends StatefulWidget {
  const ColorTowerView({
    required this.tower,
    required this.labels,
    required this.onDone,
    this.level,
    this.onResult,
    this.resultBuilder,
    this.onLeave,
    this.onSound,
    this.demo = false,
    super.key,
  });

  static const seconds = 45;

  final ColorTower tower;
  final ColorTowerLabels labels;

  /// Which tower of the journey this is, if any.
  final TowerLevel? level;

  /// Called with the earned petals when the player leaves the result.
  final ValueChanged<int> onDone;

  /// Called once, as soon as the round is decided.
  final void Function({required bool won, required int petals})? onResult;

  /// Allows the main app to play a film before the result controls appear.
  final Widget Function(bool won, Widget result)? resultBuilder;

  /// Shows a button that leaves the round at any time.
  final VoidCallback? onLeave;

  /// Plays the named sound effect.
  final ValueChanged<String>? onSound;

  /// Starts at once and moves on by itself, for measuring.
  final bool demo;

  /// Petals for a round: a small gift even when the time runs out.
  static int petalsFor({
    required bool won,
    required double secondsLeft,
    int bonus = 0,
  }) => won ? 20 + bonus + math.min(secondsLeft, seconds.toDouble()) ~/ 2 : 5;

  @override
  State<ColorTowerView> createState() => _ColorTowerViewState();
}

class _ColorTowerViewState extends State<ColorTowerView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<int> _frame = ValueNotifier(0);
  final _clock = ValueNotifier(
    TowerCountdown(ColorTowerView.seconds.toDouble()),
  );
  final ValueNotifier<double> _progress = ValueNotifier(0);
  ColorTowerScene? _scene;
  Duration _last = Duration.zero;
  double _left = ColorTowerView.seconds.toDouble();
  double _endTime = 0;
  bool _won = false;
  bool get _teaching => !widget.demo && widget.level?.number == 1;
  late _Phase _phase = widget.demo
      ? _Phase.playing
      : _teaching
      ? _Phase.tutorial
      : _Phase.intro;
  late final int _initialTiles;
  double _idle = 0;
  bool _turnHint = false;
  bool _turned = false;

  @override
  void initState() {
    super.initState();
    final atlas = MaterialAtlas.ready;
    if (atlas != null) {
      _begin(atlas);
    } else {
      MaterialAtlas.shared().then((atlas) {
        if (mounted) setState(() => _begin(atlas));
      });
    }
  }

  void _begin(MaterialAtlas atlas) {
    _scene =
        ColorTowerScene(widget.tower, atlas, world: widget.level?.world ?? 0)
          ..onSplash = (() => widget.onSound?.call('splash'))
          ..onImpact = () {
            HapticFeedback.heavyImpact();
            widget.onSound?.call('break');
          };
    _initialTiles = widget.tower.tilesAboveLanding;
    if (_teaching) {
      _scene!
        ..angle = 0
        ..suggestMove();
    }
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final scene = _scene!;
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 1 / 20);
    _last = elapsed;
    scene
      ..throwing = _phase == _Phase.playing
      ..update(dt);
    _frame.value++;
    if (_teaching &&
        !scene.dragging &&
        scene.hint.isEmpty &&
        (_phase == _Phase.playing || _phase == _Phase.tutorial)) {
      _idle += dt;
      if (_idle >= 4) {
        _idle = 0;
        scene.suggestMove();
        setState(() => _turnHint = scene.hint.isEmpty);
      }
    }
    switch (_phase) {
      case _Phase.playing:
        final previous = TowerCountdown(_left);
        _left = math.max(0, _left - dt);
        final now = TowerCountdown(_left);
        if (now.urgent || _clock.value.seconds != now.seconds) {
          _clock.value = now;
        }
        scene.countdown = now;
        if (now.urgent && now.beat < previous.beat && !widget.tower.landed) {
          widget.onSound?.call(
            now.left > 5 || now.beat.isEven ? 'tap' : 'hover',
          );
        }
        if (widget.tower.landed) {
          _won = true;
          scene.finish();
          widget.onSound?.call('win');
        }
        if (_won || _left == 0) {
          scene
            ..hint = const {}
            ..countdown = const TowerCountdown(0);
          if (!_won) widget.onSound?.call('fail');
          setState(() => _phase = _Phase.ending);
        }
      case _Phase.ending:
        _endTime += dt;
        if (_endTime > (_won ? 2.4 : .8)) {
          setState(() => _phase = _Phase.result);
          widget.onResult?.call(won: _won, petals: _petals);
          if (widget.demo) widget.onDone(0);
        }
      case _Phase.intro || _Phase.tutorial || _Phase.result:
        break;
    }
  }

  int get _petals => ColorTowerView.petalsFor(
    won: _won,
    secondsLeft: _left,
    bonus: widget.level?.bonus ?? 0,
  );

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    _clock.dispose();
    _progress.dispose();
    _scene?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    if (scene == null) return const ColoredBox(color: Color(0xFF6CC8FF));
    final labels = widget.labels;
    final petals = _petals;
    return DefaultTextStyle(
      style: const TextStyle(
        fontFamily: 'NotoSans',
        fontWeight: FontWeight.w800,
        fontSize: 18,
        color: Color(0xFF3B2A66),
        decoration: TextDecoration.none,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _playField(scene),
          if (_phase == _Phase.playing || _phase == _Phase.tutorial)
            SafeArea(
              child: IgnorePointer(
                child: _Hud(
                  title: labels.title,
                  hurry: labels.hurry,
                  goal: labels.goal,
                  hint: _turnHint
                      ? labels.turn
                      : scene.hint.length >= ColorTower.groupMinimum
                      ? labels.howTo
                      : null,
                  turn: _turnHint,
                  clock: _clock,
                  progress: _progress,
                  // Room for the button that leaves.
                  inset: widget.onLeave == null ? 16 : 70,
                ),
              ),
            ),
          if (_phase == _Phase.intro)
            _Card(
              title: labels.title,
              tag: labels.boss,
              picture: widget.level?.news,
              lines: [
                labels.goal,
                labels.news ?? [labels.howTo, ?labels.turn].join(' '),
              ],
              button: labels.start,
              onPressed: () => setState(() => _phase = _Phase.playing),
            ),
          if (_phase == _Phase.result)
            _result(labels, petals)
          else if (widget.onLeave case final leave?)
            _leaveButton(labels, leave),
        ],
      ),
    );
  }

  Widget _result(ColorTowerLabels labels, int petals) {
    final result = Stack(
      fit: StackFit.expand,
      children: [
        _Card(
          title: _won ? labels.won : labels.timeUp,
          petals: petals,
          button: _won ? labels.next : labels.again,
          onPressed: () => widget.onDone(petals),
        ),
        if (widget.onLeave case final leave?) _leaveButton(labels, leave),
      ],
    );
    return widget.resultBuilder?.call(_won, result) ?? result;
  }

  Widget _leaveButton(ColorTowerLabels labels, VoidCallback leave) => SafeArea(
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: IconButton.filled(
          tooltip: labels.leave,
          onPressed: leave,
          icon: const Icon(Icons.arrow_back_rounded),
          style: IconButton.styleFrom(
            backgroundColor: const Color(0xF2FFFFFF),
            foregroundColor: const Color(0xFF3B2A66),
            minimumSize: const Size.square(50),
          ),
        ),
      ),
    ),
  );

  Widget _playField(ColorTowerScene scene) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      // A swipe across the screen turns the tower about half way.
      final turn = 3.4 / size.width;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) {
          if (_phase != _Phase.playing && _phase != _Phase.tutorial) return;
          final cell = scene.cellAt(details.localPosition, size);
          if (cell != null) {
            final blast = scene.tap(cell);
            if (blast != null) {
              _progress.value =
                  1 -
                  widget.tower.tilesAboveLanding / math.max(1, _initialTiles);
              if (_teaching) {
                setState(() {
                  _turnHint = _phase == _Phase.tutorial && !_turned;
                  _phase = _Phase.playing;
                  _idle = 0;
                });
              }
            } else if (_teaching && !scene.busy && scene.hint.isEmpty) {
              scene.suggestMove();
              setState(() => _turnHint = scene.hint.isEmpty);
            }
            _left += blast?.seconds ?? 0;
            widget.onSound?.call(towerSound(blast));
          } else if (_phase == _Phase.playing &&
              scene.bossAt(details.localPosition, size) &&
              scene.poke()) {
            widget.onSound?.call('gloom');
            HapticFeedback.lightImpact();
          }
        },
        onHorizontalDragStart: (_) {
          scene.dragging = true;
          if (_teaching) {
            setState(() {
              _turned = true;
              _turnHint = false;
              _idle = 0;
              scene.hint = const {};
            });
          }
        },
        onHorizontalDragUpdate: (details) =>
            scene.angle += details.delta.dx * turn,
        onHorizontalDragCancel: () => scene.dragging = false,
        onHorizontalDragEnd: (details) {
          scene.dragging = false;
          if (_phase == _Phase.tutorial) {
            scene.suggestMove();
            setState(() => _turnHint = scene.hint.isEmpty);
          } else {
            scene.spin = (details.primaryVelocity ?? 0) * turn;
          }
        },
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _TowerPainter(scene, _frame),
          ),
        ),
      );
    },
  );
}

class _Hud extends StatelessWidget {
  const _Hud({
    required this.title,
    required this.hurry,
    required this.goal,
    required this.clock,
    required this.progress,
    required this.inset,
    required this.hint,
    required this.turn,
  });

  final double inset;
  final String title;
  final String? hurry;
  final String goal;
  final String? hint;
  final bool turn;
  final ValueNotifier<TowerCountdown> clock;
  final ValueNotifier<double> progress;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Align(
        alignment: Alignment.topCenter,
        child: Container(
          margin: EdgeInsetsDirectional.fromSTEB(inset, 8, 14, 0),
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsetsDirectional.fromSTEB(17, 7, 9, 9),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF482887), Color(0xFF221357)],
            ),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: const Color(0xAAE7DAFF), width: 1.5),
            boxShadow: const [
              BoxShadow(color: Color(0x55311775), offset: Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title.isNotEmpty)
                      ValueListenableBuilder(
                        valueListenable: clock,
                        builder: (context, time, _) => Text(
                          time.urgent ? hurry ?? title : title,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.2,
                            color: time.urgent
                                ? const Color(0xFFFF9D83)
                                : const Color(0xFFFFDC74),
                          ),
                        ),
                      ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        goal,
                        style: const TextStyle(
                          fontSize: 17,
                          height: 1.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    ValueListenableBuilder(
                      valueListenable: progress,
                      builder: (context, value, _) => TweenAnimationBuilder(
                        tween: Tween(end: value),
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                        builder: (context, shown, _) => LinearProgressIndicator(
                          value: shown,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(5),
                          color: const Color(0xFFFFD957),
                          backgroundColor: const Color(0xFF8362BD),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ValueListenableBuilder(
                valueListenable: clock,
                builder: (context, time, _) => Transform.scale(
                  scale: 1 + time.pulse * .15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: time.urgent
                          ? const Color(0xFFDB294F)
                          : const Color(0xFF7141CC),
                      boxShadow: time.urgent
                          ? [
                              BoxShadow(
                                color: const Color(0xAAFF6043),
                                blurRadius: 5 + 9 * time.pulse,
                              ),
                            ]
                          : null,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.timer_rounded,
                          size: 19,
                          color: Color(0xFFFFE384),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${time.seconds}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      if (hint case final message?)
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            constraints: const BoxConstraints(maxWidth: 360),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFA30196B),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFFFDB6F), width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x6633196B),
                  offset: Offset(0, 4),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  turn ? Icons.swipe_rounded : Icons.touch_app_rounded,
                  color: const Color(0xFFFFDE79),
                  size: 30,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.28,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.button,
    required this.onPressed,
    this.lines = const [],
    this.petals,
    this.tag,
    this.picture,
  });

  final String title;
  final List<String> lines;
  final int? petals;
  final String? tag;

  /// The new tile to show, if any.
  final TowerNews? picture;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0x66281A55),
    child: Center(
      child: TweenAnimationBuilder(
        tween: Tween(begin: .7, end: 1.0),
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Container(
          margin: const EdgeInsets.all(28),
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF0),
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [
              BoxShadow(color: Color(0x66402A7A), offset: Offset(0, 8)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 27),
              ),
              if (tag case final tag?)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: LevelTag(label: tag, color: const Color(0xFF7A4BD0)),
                ),
              if ((picture, MaterialAtlas.ready) case (
                final news?,
                final atlas?,
              ))
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: CustomPaint(
                    size: const Size.square(110),
                    painter: _NewsPainter(news, atlas),
                  ),
                ),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    line,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 17, height: 1.35),
                  ),
                ),
              if (petals != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_florist_rounded,
                        color: Color(0xFFFF68B4),
                        size: 38,
                      ),
                      const SizedBox(width: 8),
                      Text('+$petals', style: const TextStyle(fontSize: 34)),
                    ],
                  ),
                ),
              const SizedBox(height: 22),
              FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2FBF7F),
                  minimumSize: const Size(190, 56),
                  textStyle: const TextStyle(
                    fontFamily: 'NotoSans',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: Text(button),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The tile that a tower shows for the first time.
class _NewsPainter extends CustomPainter {
  const _NewsPainter(this.news, this.atlas);

  final TowerNews news;
  final MaterialAtlas atlas;

  @override
  void paint(Canvas canvas, Size size) {
    final piece = TowerPiece(0, switch (news) {
      TowerNews.ring => TileColorType.aqua,
      TowerNews.clock => TileColorType.lavender,
      _ => TileColorType.coral,
    });
    switch (news) {
      case TowerNews.ring:
        piece.power = TowerPower.ring;
      case TowerNews.rainbow:
        piece.power = TowerPower.rainbow;
      case TowerNews.stone:
        piece.cover = TowerCover.stone;
      case TowerNews.ice:
        piece.cover = TowerCover.ice;
      case TowerNews.boss:
        piece.cover = TowerCover.murk;
      case TowerNews.clock:
        piece.clock = true;
    }
    ColorTowerScene.paintAlone(canvas, size, atlas, piece);
  }

  @override
  bool shouldRepaint(_NewsPainter oldDelegate) => oldDelegate.news != news;
}

class _TowerPainter extends CustomPainter {
  _TowerPainter(this.scene, Listenable frame) : super(repaint: frame);

  final ColorTowerScene scene;

  @override
  void paint(Canvas canvas, Size size) => scene.paint(canvas, size);

  @override
  bool shouldRepaint(_TowerPainter oldDelegate) => oldDelegate.scene != scene;
}
