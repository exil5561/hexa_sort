import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../app/app.dart';
import '../../app/boot_screen.dart';
import '../../core/audio/audio_manager.dart';
import '../../l10n/app_localizations.dart';
import '../progression/application/progress_controller.dart';
import '../settings/application/settings_controller.dart';

enum GameFilm {
  opening('assets/video/opening.mp4'),
  story('assets/video/intro.mp4'),
  defeat('assets/video/defeat.mp4'),
  finale('assets/video/final.mp4');

  const GameFilm(this.asset);
  final String asset;
}

/// A result is already recorded before its film begins. Ordinary wins go
/// straight to the reward card.
Widget beforeResult({
  required bool won,
  required bool finale,
  required Widget child,
}) {
  if (won && !finale) return child;
  return IntroGate(film: won ? GameFilm.finale : GameFilm.defeat, child: child);
}

/// Mount the next screen only after the film, so the level clock and
/// tutorial cannot start underneath it.
class IntroGate extends ConsumerStatefulWidget {
  const IntroGate({
    required this.child,
    required this.film,
    this.onDone,
    super.key,
  });

  static const storyId = 'intro';

  final Widget child;
  final GameFilm film;

  /// Called once when [child] takes over, with or without a film before it.
  final VoidCallback? onDone;

  @override
  ConsumerState<IntroGate> createState() => _IntroGateState();
}

class _IntroGateState extends ConsumerState<IntroGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cover;
  late bool _playing;
  late bool _covered;
  AudioManager? _pausedAudio;

  @override
  void initState() {
    super.initState();
    final seen =
        widget.film == GameFilm.story &&
        ref.read(progressProvider).seenStories.contains(IntroGate.storyId);
    _playing = !seen && !ref.read(settingsProvider).reducedMotion;
    _covered = _playing;
    _cover = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: widget.film == GameFilm.opening ? 350 : 220,
      ),
      value: 1,
    );
    if (!_playing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onDone?.call();
      });
    } else if (widget.film != GameFilm.opening) {
      _pausedAudio = ref.read(audioManagerProvider);
      unawaited(_pausedAudio!.pauseAll());
    }
  }

  void _resumeAudio() {
    final audio = _pausedAudio;
    _pausedAudio = null;
    if (audio != null) unawaited(audio.resumeAll());
  }

  @override
  void dispose() {
    _resumeAudio();
    _cover.dispose();
    super.dispose();
  }

  /// The last picture of the film stays until the game behind it is drawn,
  /// because the first frames of the home screen take a moment.
  Future<void> _finish() async {
    if (!mounted || !_playing) return;
    setState(() => _playing = false);
    for (var frame = 0; frame < 3; frame++) {
      WidgetsBinding.instance.scheduleFrame();
      await WidgetsBinding.instance.endOfFrame;
    }
    if (!mounted) return;
    _resumeAudio();
    await _cover.reverse().orCancel.catchError((Object _) {});
    if (!mounted) return;
    setState(() => _covered = false);
    widget.onDone?.call();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (!_playing) KeyedSubtree(key: const ValueKey(0), child: widget.child),
      if (_covered)
        FadeTransition(
          key: const ValueKey(1),
          opacity: _cover,
          child: IntroScreen(
            film: widget.film,
            onStarted: widget.film == GameFilm.story
                ? () => ref.read(progressProvider.notifier).markStorySeen(
                    const [IntroGate.storyId, 'wake'],
                  )
                : null,
            onFinished: _finish,
          ),
        ),
    ],
  );
}

/// Shows the film again, with the home music silent meanwhile.
Future<void> replayIntro(BuildContext context, WidgetRef ref) async {
  final audio = ref.read(audioManagerProvider);
  final navigator = Navigator.of(context);
  await audio.pauseAll();
  try {
    await navigator.push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, _, _) => IntroScreen(
          film: GameFilm.story,
          onFinished: () {
            // The back button may already be closing this page.
            if (ModalRoute.of(context)?.isCurrent ?? false) {
              Navigator.of(context).pop();
            }
          },
        ),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  } finally {
    await audio.resumeAll();
  }
}

/// The opening film across the whole screen. A tap skips it, and a film that
/// cannot be played ends at once instead of holding up the game.
class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({
    required this.film,
    required this.onFinished,
    this.onStarted,
    super.key,
  });

  final GameFilm film;
  final VoidCallback? onStarted;
  final VoidCallback onFinished;

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  late final VideoPlayerController _video = VideoPlayerController.asset(
    widget.film.asset,
    videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
  );
  Timer? _hintTimer;
  bool _ready = false;
  bool _hint = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    try {
      await _video.initialize().timeout(const Duration(seconds: 5));
      if (!mounted) return;
      final settings = ref.read(settingsProvider);
      await _video.setVolume(
        settings.musicEnabled || settings.sfxEnabled ? 1 : 0,
      );
      if (!mounted) return;
      _video.addListener(_watch);
      await _video.play().timeout(const Duration(seconds: 4));
    } on Object catch (error) {
      debugPrint('The intro could not be played: $error');
      _finish();
      return;
    }
    if (!mounted || _finished) return;
    widget.onStarted?.call();
    setState(() => _ready = true);
    // Ignore the tap that opened the route. Keep short films free of text.
    _hintTimer = Timer(
      Duration(milliseconds: widget.film == GameFilm.story ? 1200 : 450),
      () {
        if (mounted) setState(() => _hint = true);
      },
    );
  }

  void _watch() {
    if (_video.value.isCompleted || _video.value.hasError) _finish();
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    _hintTimer?.cancel();
    setState(() => _hint = false);
    if (_video.value.isPlaying) unawaited(_video.pause());
    widget.onFinished();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _video
      ..removeListener(_watch)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final skip = context.l10n.tapToSkip;
    return Semantics(
      button: _hint,
      label: _hint ? skip : null,
      excludeSemantics: true,
      onTap: _hint ? _finish : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _hint ? _finish : null,
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (widget.film == GameFilm.opening)
                const BootScreen()
              else if (widget.film == GameFilm.story)
                const ColoredBox(color: Color(0xff151439)),
              AnimatedOpacity(
                opacity: _ready ? 1 : 0,
                // The opening poster is frame zero. Crossfading would leave
                // stationary copies of the tiles over their moving trails.
                duration: widget.film == GameFilm.opening
                    ? Duration.zero
                    : const Duration(milliseconds: 140),
                child: _ready
                    ? FilmFrame(
                        maxRatio: widget.film == GameFilm.finale ? .60 : .72,
                        child: ClipRect(
                          child: FittedBox(
                            fit: BoxFit.cover,
                            alignment: widget.film == GameFilm.story
                                ? const Alignment(0, -.5)
                                : Alignment.center,
                            child: SizedBox.fromSize(
                              size: _video.value.size,
                              child: VideoPlayer(_video),
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.expand(),
              ),
              if (_ready &&
                  !_finished &&
                  (widget.film == GameFilm.story ||
                      widget.film == GameFilm.finale))
                SafeArea(
                  minimum: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (widget.film == GameFilm.story)
                        ValueListenableBuilder(
                          valueListenable: _video,
                          builder: (context, value, _) =>
                              StorySubtitle(value.position),
                        ),
                      const SizedBox(height: 12),
                      AnimatedOpacity(
                        opacity: _hint ? 1 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: _SkipHint(skip),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class StorySubtitle extends StatelessWidget {
  const StorySubtitle(this.position, {super.key});
  final Duration position;

  @override
  Widget build(BuildContext context) {
    final key = switch (position.inMilliseconds) {
      < 200 || >= 12000 => null,
      < 3250 => 'filmSleep',
      < 6400 => 'filmGloom',
      < 9550 => 'filmAwake',
      _ => 'filmFlower',
    };
    if (key == null) return const SizedBox.shrink();
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xc4141638),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        context.l10n.storyLine(key),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontSize: 18,
          height: 1.3,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _SkipHint extends StatelessWidget {
  const _SkipHint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0x80141B45),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}
