import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app.dart';
import '../../app/theme/bloom_theme.dart';
import '../../core/ads/ad_mob_interstitial_service.dart';
import '../../core/analytics/analytics_service.dart';
import '../../core/audio/audio_manager.dart';
import '../../core/haptics/haptic_manager.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/graphics/gloom_painter.dart';
import '../../shared/graphics3d/material_atlas.dart';
import '../../shared/widgets/bloom_button.dart';
import '../../shared/widgets/bloom_ui.dart';
import '../../shared/widgets/pip_mascot.dart';
import '../intro/intro_screen.dart';
import '../progression/application/progress_controller.dart';
import '../settings/application/settings_controller.dart';
import 'adventure.dart';
import 'adventure_levels.dart';
import 'adventure_scene.dart';
import 'moon_screen.dart';

const _worldIds = [
  'seed_garden',
  'butterfly_meadow',
  'crystal_lake',
  'bloom_forest',
];

typedef _Shown = ({int hearts, int stars, int petals, int boss, bool hint});

/// The level choice of Pip's Adventure.
class AdventureScreen extends ConsumerWidget {
  const AdventureScreen({super.key});
  static const routeName = '/adventure';

  static const _colors = [
    BloomColors.mint,
    BloomColors.coral,
    BloomColors.aqua,
    BloomColors.lavender,
  ];

  Future<void> _play(BuildContext context, WidgetRef ref, int number) async {
    final audio = ref.read(audioManagerProvider);
    unawaited(audio.sfx('tap'));
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => AdventurePlayScreen(number)),
    );
  }

  Future<void> _playMoon(BuildContext context, WidgetRef ref) async {
    final audio = ref.read(audioManagerProvider);
    final progress = ref.read(progressProvider.notifier);
    final reduced = ref.read(settingsProvider).reducedMotion;
    unawaited(audio.sfx('tap'));
    unawaited(audio.playMusic('adventure'));
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MoonScreen(
          reduced: reduced,
          onWin: progress.completeMoonRun,
          onSound: (name) =>
              unawaited(audio.sfx(name, volume: name == 'splash' ? .18 : .45)),
          onPause: (paused) =>
              unawaited(paused ? audio.pauseAll() : audio.resumeAll()),
        ),
      ),
    );
    unawaited(audio.playMusic('home'));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final progress = ref.watch(progressProvider);
    final reducedMotion = ref.watch(settingsProvider).reducedMotion;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3FA6FF), Color(0xFFBDEBFF), Color(0xFFFFF1D6)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Row(
                    children: [
                      BloomIconButton(
                        icon: Icons.close_rounded,
                        tooltip: l10n.backToHome,
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: BloomTitle(l10n.adventure, size: 32)),
                      const SizedBox(width: 58),
                    ],
                  ),
                  Center(
                    child: PipMascot(
                      size: 190,
                      interactive: true,
                      reducedMotion: reducedMotion,
                    ),
                  ),
                  MoonEntry(
                    best: progress.moonBest,
                    onTap: () => _playMoon(context, ref),
                  ),
                  for (var world = 0; world < _worldIds.length; world++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassPanel(
                        blur: 0,
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                        child: Column(
                          children: [
                            Text(
                              l10n.worldName(_worldIds[world]),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                for (final level in AdventureLevels.all)
                                  if (level.world == world)
                                    Flexible(
                                      child: _LevelButton(
                                        number: level.number,
                                        color: _colors[world],
                                        boss: level.boss,
                                        stars:
                                            progress.adventureStars[level
                                                .number] ??
                                            0,
                                        open: progress.adventureOpen(
                                          level.number,
                                        ),
                                        onTap: () =>
                                            _play(context, ref, level.number),
                                      ),
                                    ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelButton extends StatelessWidget {
  const _LevelButton({
    required this.number,
    required this.color,
    required this.boss,
    required this.stars,
    required this.open,
    required this.onTap,
  });

  final int number;
  final Color color;
  final bool boss;
  final int stars;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: open,
    label: context.l10n.level(context.formatGameNumber(number)),
    excludeSemantics: true,
    onTap: open ? onTap : null,
    child: GestureDetector(
      onTap: open ? onTap : null,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            SizedBox.square(
              dimension: 78,
              child: CustomPaint(
                painter: HexButtonPainter(
                  color: !open
                      ? const Color(0xFFA9B0C6)
                      : boss
                      ? const Color(0xFFFFC94A)
                      : color,
                ),
                child: Center(
                  child: boss
                      ? Opacity(
                          opacity: open ? 1 : .55,
                          child: const SizedBox.square(
                            dimension: 60,
                            child: CustomPaint(
                              painter: GloomPainter(
                                AlwaysStoppedAnimation(1),
                                scale: .33,
                              ),
                            ),
                          ),
                        )
                      : open
                      ? Text(
                          context.formatGameNumber(number),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        )
                      : const Icon(Icons.lock_rounded, color: Colors.white),
                ),
              ),
            ),
            StarRow(earned: stars, size: 20),
          ],
        ),
      ),
    ),
  );
}

/// Plays one level: the 3D scene, the touch controls and the score.
class AdventurePlayScreen extends ConsumerStatefulWidget {
  const AdventurePlayScreen(this.number, {super.key});

  final int number;

  @override
  ConsumerState<AdventurePlayScreen> createState() =>
      _AdventurePlayScreenState();
}

class _AdventurePlayScreenState extends ConsumerState<AdventurePlayScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<int> _frame = ValueNotifier(0);

  /// What the score shows; only a change rebuilds it, never a frame.
  late final ValueNotifier<_Shown> _shown = ValueNotifier(_nowShown);
  _Shown get _nowShown => (
    hearts: _run.hearts,
    stars: _run.stars,
    petals: _run.petals,
    boss: (_run.boss?.awake ?? false) ? _run.boss!.health : -1,
    hint: _untilHintEnds > 0,
  );
  late final AudioManager _audio = ref.read(audioManagerProvider);
  late final AnalyticsService _analytics = ref.read(analyticsProvider);
  late final HapticManager _haptics = HapticManager(
    enabled: ref.read(settingsProvider).vibrationEnabled,
  );
  late int _number = widget.number;
  bool _started = false;
  double _tapRemaining = 0;
  late Adventure _run;
  AdventureScene? _scene;
  MaterialAtlas? _atlas;
  Duration _last = Duration.zero;
  bool _paused = false;

  /// Seconds since the level ended; the card follows a moment later.
  double _over = 0;
  bool _card = false;
  Reward _reward = const Reward();
  double _untilHintEnds = 0;
  int _streak = 0;
  double _lastPetal = double.negativeInfinity;

  /// Whether the run still has to be counted; see [_closeRun].
  bool _runOpen = false;

  final Set<int> _touches = {};
  bool _spaceHeld = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_onKey);
    unawaited(_audio.playMusic('adventure'));
    // Usually ready since the start of the app.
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
    _atlas = atlas;
    _restart();
    _ticker.start();
  }

  /// Counts what the run brought for the daily quests and reports how it
  /// ended. Runs once, whether the level was finished, restarted or left.
  void _closeRun() {
    if (!_runOpen) return;
    _runOpen = false;
    ref.read(progressProvider.notifier).collectAdventurePetals(_run.petals);
    _analytics.event(AnalyticsEvent.adventureEnd, {
      'level': _number,
      'result': switch (_run.status) {
        AdventureStatus.won => 'won',
        AdventureStatus.lost => 'failed',
        AdventureStatus.playing => 'quit',
      },
      'stars': _run.stars,
      'petals': _run.petals,
      'seconds': _run.time.round(),
    });
  }

  void _nextLevel() {
    if (!_card || _run.status != AdventureStatus.won) return;
    final level = _number;
    ref
        .read(adMobInterstitialServiceProvider)
        .advanceAfterLevel(
          level: level,
          mode: 'adventure',
          onComplete: () {
            if (mounted && _card) setState(() => _restart(level + 1));
          },
        );
  }

  void _restart([int? number]) {
    if (_paused) unawaited(_audio.resumeAll());
    _closeRun();
    _number = number ?? _number;
    ref.read(adMobInterstitialServiceProvider).preloadForLevel(_number);
    final level = AdventureLevels.all[_number - 1];
    _run = Adventure(level.build());
    _lastPetal = double.negativeInfinity;
    _runOpen = true;
    _analytics.event(AnalyticsEvent.adventureStart, {'level': _number});
    _scene?.dispose();
    _scene = AdventureScene(
      _run,
      world: level.world,
      atlas: _atlas!,
      autoRun: true,
      gardenArt: true,
      reducedMotion: ref.read(settingsProvider).reducedMotion,
    );
    _touches.clear();
    _spaceHeld = false;
    _started = false;
    _tapRemaining = 0;
    _paused = _card = false;
    _over = 0;
    _untilHintEnds = 3;
    _shown.value = _nowShown;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || _card || _scene == null) return;
    _pause();
  }

  void _pause() {
    if (_paused) return;
    _spaceHeld = false;
    _touches.clear();
    _tapRemaining = 0;
    unawaited(_audio.pauseAll());
    setState(() => _paused = true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _ticker.dispose();
    _scene?.dispose();
    _frame.dispose();
    _shown.dispose();
    unawaited(_audio.playMusic('home'));
    if (_paused) unawaited(_audio.resumeAll());
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.space || _paused || _card) return false;
    if (event is KeyDownEvent) _press();
    _spaceHeld = event is! KeyUpEvent;
    return true;
  }

  bool get _jump => _spaceHeld || _tapRemaining > 0 || _touches.isNotEmpty;

  void _press() {
    if (_paused || _card) return;
    _started = true;
    // Even a tap shorter than one display frame must reach the physics loop.
    _tapRemaining = .095;
  }

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, .05);
    _last = elapsed;
    if (_paused) return;
    final events = _scene!.update(dt, running: _started, jump: _jump);
    _tapRemaining = math.max(0, _tapRemaining - dt);
    events.forEach(_hear);
    if (_untilHintEnds > 0 && _started) _untilHintEnds -= dt;
    if (_run.status != AdventureStatus.playing && !_card) {
      _over += dt;
      if (_over > (_run.status == AdventureStatus.won ? 1.7 : .9)) _finish();
    }
    _shown.value = _nowShown;
    _frame.value++;
  }

  void _finish() {
    _closeRun();
    if (_run.status == AdventureStatus.won) {
      _reward = ref
          .read(progressProvider.notifier)
          .completeAdventure(_number, stars: _run.stars, petals: _run.petals);
    }
    setState(() => _card = true);
  }

  void _hear(AdventureEvent event) {
    void play(String name, [double volume = .5]) =>
        unawaited(_audio.sfx(name, volume: volume));
    switch (event.kind) {
      case AdventureEventKind.jump:
        play('jump', .36);
      case AdventureEventKind.petal:
        // Petals picked in a row climb the scale.
        _streak = _run.time - _lastPetal < .9 ? _streak + 1 : 0;
        _lastPetal = _run.time;
        play('merge_${1 + math.min(_streak, 5)}', .35);
      case AdventureEventKind.star:
        play('reward', .7);
        unawaited(_haptics.clear());
      case AdventureEventKind.stomp:
        play('place', .7);
        unawaited(_haptics.placement());
      case AdventureEventKind.bump:
        play('tap');
      case AdventureEventKind.smash:
        play('break');
        unawaited(_haptics.placement());
      case AdventureEventKind.spring:
        play('spring');
      case AdventureEventKind.checkpoint:
        play('checkpoint', .65);
      case AdventureEventKind.hurt:
        play('gloom', .7);
        unawaited(_haptics.invalid());
      case AdventureEventKind.fall:
        play('invalid', .7);
        unawaited(_haptics.invalid());
      case AdventureEventKind.won:
        play('win', .7);
        unawaited(_haptics.victory());
      case AdventureEventKind.lost:
        play('fail', .7);
      case AdventureEventKind.bossWake:
        play('gloom', .9);
        unawaited(_haptics.invalid());
        // Time to explain how to beat it.
        _untilHintEnds = 5;
      case AdventureEventKind.bossLeap:
        play('jump');
      case AdventureEventKind.bossSlam:
        play('slam', .8);
        unawaited(_haptics.placement());
      case AdventureEventKind.bossHit:
        play('crack', .9);
        unawaited(_haptics.clear());
      case AdventureEventKind.bossDown:
        play('bomb', .75);
        unawaited(_haptics.victory());
      case AdventureEventKind.land:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    if (scene == null) {
      return const Scaffold(backgroundColor: Color(0xFF6CC8FF));
    }
    final l10n = context.l10n;
    final playing = !_paused && !_card;
    return PopScope(
      canPop: _paused || _card,
      onPopInvokedWithResult: (popped, _) {
        popped ? _closeRun() : _pause();
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (scene.garden)
              Image.asset(
                'assets/images/worlds/seed_garden/windmill.png',
                fit: BoxFit.cover,
                alignment: const Alignment(.56, 0),
              ),
            Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) {
                _press();
                _touches.add(event.pointer);
              },
              onPointerUp: (event) => _touches.remove(event.pointer),
              onPointerCancel: (event) => _touches.remove(event.pointer),
              child: RepaintBoundary(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _ScenePainter(scene, _frame),
                ),
              ),
            ),
            if (playing) ...[
              RepaintBoundary(
                child: ValueListenableBuilder(
                  valueListenable: _shown,
                  builder: (context, _, _) => _overlay(l10n),
                ),
              ),
            ],
            if (_paused) _pauseCard(l10n),
            if (_card) _endCard(l10n),
          ],
        ),
      ),
    );
  }

  Widget _hintCard(String text) => IgnorePointer(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: GlassPanel(
        radius: 20,
        tint: const Color(0xF2FFFFFF),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    ),
  );

  Widget _overlay(AppLocalizations l10n) => Stack(
    fit: StackFit.expand,
    children: [
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Column(
            children: [
              _score(),
              if (_run.boss case final boss? when boss.awake && !boss.beaten)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: _BossHearts(boss),
                ),
              if (_untilHintEnds > 0 && (_run.boss?.awake ?? false))
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _hintCard(l10n.adventureBoss),
                ),
            ],
          ),
        ),
      ),
      if (_untilHintEnds > 0 && !(_run.boss?.awake ?? false))
        Align(
          alignment: const Alignment(0, .84),
          child: _hintCard(l10n.runHint),
        ),
    ],
  );

  Widget _score() => Row(
    children: [
      BloomIconButton(
        icon: Icons.pause_rounded,
        tooltip: context.l10n.pauseGame,
        onPressed: _pause,
      ),
      if (Navigator.canPop(context) && _run.status == AdventureStatus.playing)
        BloomIconButton(
          icon: Icons.map_rounded,
          tooltip: context.l10n.map,
          onPressed: () => Navigator.pop(context),
        ),
      const SizedBox(width: 4),
      Expanded(
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: GlassPanel(
              blur: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < Adventure.maximumHearts; i++)
                    Icon(
                      Icons.favorite_rounded,
                      size: 22,
                      color: i < _run.hearts
                          ? const Color(0xFFFF4D6D)
                          : const Color(0x3327305F),
                    ),
                  const SizedBox(width: 10),
                  StarRow(earned: _run.stars, size: 22),
                  const SizedBox(width: 10),
                  const PetalIcon(size: 22),
                  const SizedBox(width: 4),
                  Text(
                    context.formatGameNumber(_run.petals),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _pauseCard(AppLocalizations l10n) => _Card(
    children: [
      Text(
        l10n.gardenPaused,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 18),
      BloomButton(
        label: l10n.resume,
        icon: Icons.play_arrow_rounded,
        onPressed: () => setState(() {
          _touches.clear();
          unawaited(_audio.resumeAll());
          _paused = false;
        }),
      ),
      const SizedBox(height: 12),
      BloomButton(
        label: l10n.restartLevel,
        icon: Icons.refresh_rounded,
        color: BloomColors.aqua,
        compact: true,
        onPressed: () => setState(_restart),
      ),
      _leave(l10n),
    ],
  );

  Widget _endCard(AppLocalizations l10n) {
    final won = _run.status == AdventureStatus.won;
    final last = _number == AdventureLevels.all.length;
    final card = _Card(
      above: PipMascot(
        size: 150,
        mood: won ? PipMood.happy : PipMood.worried,
        reducedMotion: ref.read(settingsProvider).reducedMotion,
      ),
      children: [
        Text(
          won
              ? l10n.levelComplete(context.formatGameNumber(_number))
              : l10n.almostThere,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 10),
        if (won) ...[
          StarRow(earned: _run.stars, size: 48),
          const SizedBox(height: 8),
          if (_reward.petals > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '+${context.formatGameNumber(_reward.petals)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(width: 6),
                const PetalIcon(size: 26),
              ],
            ),
          const SizedBox(height: 14),
        ],
        if (won && !last) ...[
          BloomButton(
            label: l10n.nextLevel,
            icon: Icons.play_arrow_rounded,
            onPressed: _nextLevel,
          ),
          const SizedBox(height: 12),
        ],
        BloomButton(
          label: won ? l10n.replayLevel : l10n.tryAgain,
          icon: Icons.refresh_rounded,
          color: won ? BloomColors.aqua : BloomColors.coral,
          compact: won,
          onPressed: () => setState(_restart),
        ),
        _leave(l10n),
      ],
    );
    return beforeResult(won: won, finale: last, child: card);
  }

  Widget _leave(AppLocalizations l10n) => TextButton(
    onPressed: () => Navigator.pop(context),
    child: Text(
      l10n.map,
      style: const TextStyle(
        color: BloomColors.ink,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

/// The strength the Gloom has left.
class _BossHearts extends StatelessWidget {
  const _BossHearts(this.boss);

  final AdventureBoss boss;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(6, 3, 14, 3),
    decoration: BoxDecoration(
      color: const Color(0xF03B2167),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white, width: 2),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox.square(
          dimension: 40,
          child: CustomPaint(
            painter: GloomPainter(AlwaysStoppedAnimation(1), scale: .34),
          ),
        ),
        const SizedBox(width: 6),
        for (var i = 0; i < boss.maximumHealth; i++)
          Icon(
            Icons.favorite_rounded,
            size: 24,
            color: i < boss.health
                ? const Color(0xFFC77DFF)
                : const Color(0x40FFFFFF),
          ),
      ],
    ),
  );
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.scene, Listenable frame) : super(repaint: frame);

  final AdventureScene scene;

  @override
  void paint(Canvas canvas, Size size) => scene.paint(canvas, size);

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => oldDelegate.scene != scene;
}

class _Card extends StatelessWidget {
  const _Card({required this.children, this.above});

  final List<Widget> children;
  final Widget? above;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0x8A202B5E),
    child: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ?above,
                BloomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final child in children)
                        child is StarRow ? Center(child: child) : child,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
