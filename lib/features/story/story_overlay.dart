import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/graphics/gloom_painter.dart';
import '../../shared/widgets/bloom_ui.dart';
import '../../shared/widgets/pip_mascot.dart';
import '../progression/application/progress_controller.dart';
import '../settings/application/settings_controller.dart';
import 'story_beats.dart';

/// Plays [beats] and remembers them, so each one appears only once.
Future<void> showStory(
  BuildContext context,
  WidgetRef ref,
  List<StoryBeat> beats,
) async {
  if (beats.isEmpty) return;
  ref
      .read(progressProvider.notifier)
      .markStorySeen(beats.map((beat) => beat.id));
  await Navigator.push(
    context,
    PageRouteBuilder<void>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, _, _) => StoryOverlay(
        beats: beats,
        reducedMotion: ref.read(settingsProvider).reducedMotion,
      ),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class StoryOverlay extends ConsumerStatefulWidget {
  const StoryOverlay({
    required this.beats,
    required this.reducedMotion,
    super.key,
  });

  final List<StoryBeat> beats;
  final bool reducedMotion;

  @override
  ConsumerState<StoryOverlay> createState() => _StoryOverlayState();
}

class _StoryOverlayState extends ConsumerState<StoryOverlay>
    with SingleTickerProviderStateMixin {
  late final List<(StoryBeat, String)> _lines = [
    for (final beat in widget.beats)
      for (final line in beat.lines) (beat, line),
  ];
  late final AnimationController _reveal = AnimationController(vsync: this);
  int _index = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _play();
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  void _play() {
    final length = context.l10n.storyLine(_lines[_index].$2).characters.length;
    _reveal.duration = Duration(milliseconds: 22 * length);
    widget.reducedMotion ? _reveal.value = 1 : _reveal.forward(from: 0);
  }

  void _advance() {
    // The first tap completes the sentence, the next one moves on.
    if (_reveal.isAnimating) {
      _reveal.value = 1;
      return;
    }
    ref.read(audioManagerProvider).sfx('tap', volume: .4);
    if (_index + 1 >= _lines.length) {
      Navigator.pop(context);
      return;
    }
    setState(() => _index++);
    _play();
  }

  @override
  Widget build(BuildContext context) {
    final (beat, key) = _lines[_index];
    final text = context.l10n.storyLine(key);
    return Semantics(
      button: true,
      label: text,
      excludeSemantics: true,
      onTap: _advance,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _advance,
        child: Material(
          type: MaterialType.transparency,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x4D141B45), Color(0xD9141B45)],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    children: [
                      Expanded(
                        child: beat.gloom
                            ? _FloatingGloom(
                                reducedMotion: widget.reducedMotion,
                              )
                            : const SizedBox.shrink(),
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(start: 18),
                          child: PipMascot(
                            size: 150,
                            mood: beat.gloom ? PipMood.worried : PipMood.happy,
                            reducedMotion: widget.reducedMotion,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 30),
                        child: BloomCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AnimatedBuilder(
                                animation: _reveal,
                                builder: (context, _) =>
                                    _Typed(text: text, progress: _reveal.value),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                context.l10n.tapToContinue,
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  color: Color(0xFF7D6CB8),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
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
        ),
      ),
    );
  }
}

/// Reveals the text letter by letter while reserving its final size, so the
/// bubble never changes height.
class _Typed extends StatelessWidget {
  const _Typed({required this.text, required this.progress});
  final String text;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.bodyLarge!.copyWith(fontSize: 19, height: 1.35);
    final letters = text.characters;
    final visible = (letters.length * progress).round();
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: letters.take(visible).string),
          TextSpan(
            text: letters.skip(visible).string,
            style: const TextStyle(color: Colors.transparent),
          ),
        ],
      ),
    );
  }
}

class _FloatingGloom extends StatefulWidget {
  const _FloatingGloom({required this.reducedMotion});
  final bool reducedMotion;

  @override
  State<_FloatingGloom> createState() => _FloatingGloomState();
}

class _FloatingGloomState extends State<_FloatingGloom>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reducedMotion) {
      _controller.animateTo(600, duration: const Duration(minutes: 10));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: GloomPainter(_controller, scale: .22),
    size: Size.infinite,
  );
}
