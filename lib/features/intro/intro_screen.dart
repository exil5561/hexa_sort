import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../app/app.dart';
import '../../app/boot_screen.dart';
import '../../l10n/app_localizations.dart';
import '../progression/application/progress_controller.dart';
import '../settings/application/settings_controller.dart';

/// Plays the opening film once for every player, then shows [child].
class IntroGate extends ConsumerStatefulWidget {
  const IntroGate({required this.child, required this.onDone, super.key});

  static const storyId = 'intro';

  final Widget child;

  /// Called once when [child] takes over, with or without a film before it.
  final VoidCallback onDone;

  @override
  ConsumerState<IntroGate> createState() => _IntroGateState();
}

class _IntroGateState extends ConsumerState<IntroGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cover;
  late bool _playing = !ref
      .read(progressProvider)
      .seenStories
      .contains(IntroGate.storyId);
  late bool _covered = _playing;

  @override
  void initState() {
    super.initState();
    _cover = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
      value: 1,
    );
    if (!_playing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone());
    }
  }

  @override
  void dispose() {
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
    await _cover.reverse().orCancel.catchError((Object _) {});
    if (!mounted) return;
    setState(() => _covered = false);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (!_playing) KeyedSubtree(key: const ValueKey(0), child: widget.child),
      if (_covered)
        IgnorePointer(
          key: const ValueKey(1),
          ignoring: !_playing,
          child: FadeTransition(
            opacity: _cover,
            child: IntroScreen(
              onStarted: () => ref
                  .read(progressProvider.notifier)
                  .markStorySeen(const [IntroGate.storyId]),
              onFinished: _finish,
            ),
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
  const IntroScreen({required this.onFinished, this.onStarted, super.key});

  static const asset = 'assets/video/intro.mp4';

  final VoidCallback? onStarted;
  final VoidCallback onFinished;

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  final VideoPlayerController _video = VideoPlayerController.asset(
    IntroScreen.asset,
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
      await _video.play();
    } on Object catch (error) {
      debugPrint('The intro could not be played: $error');
      _finish();
      return;
    }
    if (!mounted) return;
    widget.onStarted?.call();
    setState(() => _ready = true);
    // Taps count only once the hint is there, so that an impatient tap on the
    // loading screen does not cost the player the film.
    _hintTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _hint = true);
    });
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
              const BootScreen(),
              AnimatedOpacity(
                opacity: _ready ? 1 : 0,
                duration: const Duration(milliseconds: 350),
                child: _ready
                    ? ClipRect(
                        child: FittedBox(
                          fit: BoxFit.cover,
                          // Wide tablets lose more of the empty lower sky.
                          alignment: const Alignment(0, -.5),
                          child: SizedBox.fromSize(
                            size: _video.value.size,
                            child: VideoPlayer(_video),
                          ),
                        ),
                      )
                    : const SizedBox.expand(),
              ),
              SafeArea(
                minimum: const EdgeInsets.all(20),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedOpacity(
                    opacity: _hint ? 1 : 0,
                    duration: const Duration(milliseconds: 400),
                    child: _SkipHint(skip),
                  ),
                ),
              ),
            ],
          ),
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
