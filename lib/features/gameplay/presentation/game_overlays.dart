import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/bloom_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/bloom_button.dart';
import '../../../shared/widgets/bloom_ui.dart';
import '../../../shared/widgets/pip_mascot.dart';
import '../../progression/application/progress_controller.dart';
import '../../shop/booster_style.dart';
import '../domain/level_definition.dart';
import '../services/game_session_controller.dart';
import 'game_hud.dart';

/// Shared scrim and entrance of every full-screen message.
class _OverlayFrame extends StatelessWidget {
  const _OverlayFrame({
    required this.child,
    required this.color,
    required this.reducedMotion,
    this.behind,
  });

  final Widget child;
  final Color color;
  final bool reducedMotion;
  final Widget? behind;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: reducedMotion ? 1 : 460),
    builder: (context, t, content) => Opacity(
      opacity: (t * 2).clamp(0, 1),
      child: ColoredBox(
        color: color,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ?behind,
            Transform.scale(
              scale: .8 + .2 * Curves.easeOutBack.transform(t),
              child: content,
            ),
          ],
        ),
      ),
    ),
    child: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 370),
            child: child,
          ),
        ),
      ),
    ),
  );
}

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({
    required this.level,
    required this.onResume,
    required this.onRestart,
    required this.onHome,
    required this.onSettings,
    super.key,
    this.onDebug,
  });

  final LevelDefinition level;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onHome;
  final VoidCallback onSettings;
  final VoidCallback? onDebug;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _OverlayFrame(
      color: const Color(0xA3202B5E),
      reducedMotion: false,
      child: BloomCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.gardenPaused,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.level(context.formatGameNumber(level.number)),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: BloomButton(
                label: l10n.resume,
                icon: Icons.play_arrow_rounded,
                onPressed: onResume,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (icon, label, action) in [
                  (Icons.refresh_rounded, l10n.restartLevel, onRestart),
                  (
                    Icons.settings_rounded,
                    l10n.audioAccessibilitySettings,
                    onSettings,
                  ),
                  (Icons.home_rounded, l10n.returnHome, onHome),
                  if (onDebug != null)
                    (Icons.bug_report_rounded, 'Debug', onDebug!),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: BloomIconButton(
                      icon: icon,
                      tooltip: label,
                      onPressed: action,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class WinOverlay extends StatelessWidget {
  const WinOverlay({
    required this.level,
    required this.score,
    required this.stars,
    required this.reward,
    required this.finalLevel,
    required this.reducedMotion,
    required this.onNext,
    required this.onReplay,
    super.key,
  });

  final int level;
  final int score;
  final int stars;
  final Reward reward;
  final bool finalLevel;
  final bool reducedMotion;
  final VoidCallback onNext;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final short = MediaQuery.sizeOf(context).height < 720;
    return _OverlayFrame(
      color: const Color(0x99355FBF),
      reducedMotion: reducedMotion,
      behind: PetalShower(reducedMotion: reducedMotion),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BloomTitle(l10n.gardenInBloom, size: 38),
          SizedBox(
            height: short ? 104 : 196,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  child: OverflowBox(
                    maxWidth: 380,
                    maxHeight: 380,
                    child: SunRays(size: 380, reducedMotion: reducedMotion),
                  ),
                ),
                PipMascot(
                  size: short ? 110 : 180,
                  reducedMotion: reducedMotion,
                ),
              ],
            ),
          ),
          BloomCard(
            child: Column(
              children: [
                Semantics(
                  label: '$stars/3',
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < 3; i++)
                        _PoppingStar(
                          filled: i < stars,
                          delay: .25 + i * .2,
                          size: i == 1 ? 84 : 66,
                          reducedMotion: reducedMotion,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.levelComplete(context.formatGameNumber(level)),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.scoreValue(context.formatGameNumber(score)),
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: const Color(0xFF6B7299),
                  ),
                ),
                const SizedBox(height: 14),
                RewardRow(reward: reward),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: BloomButton(
                    label: finalLevel ? l10n.backToGarden : l10n.nextLevel,
                    icon: Icons.arrow_forward_rounded,
                    color: BloomColors.mint,
                    onPressed: onNext,
                  ),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: onReplay,
                  child: Text(
                    l10n.replayLevel,
                    style: const TextStyle(
                      color: BloomColors.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Petals and boosters that were just earned.
class RewardRow extends StatelessWidget {
  const RewardRow({required this.reward, super.key});
  final Reward reward;

  @override
  Widget build(BuildContext context) {
    final booster = reward.booster;
    Widget pill(Widget icon, String text) => Container(
      margin: const EdgeInsets.symmetric(horizontal: 5),
      padding: const EdgeInsetsDirectional.fromSTEB(10, 7, 15, 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFE0A6), width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 7),
          Text(text, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (reward.petals > 0)
          pill(
            const PetalIcon(size: 27),
            '+${context.formatGameNumber(reward.petals)}',
          ),
        if (booster != null)
          pill(Icon(booster.icon, color: booster.color, size: 27), '+1'),
      ],
    );
  }
}

class _PoppingStar extends StatelessWidget {
  const _PoppingStar({
    required this.filled,
    required this.delay,
    required this.size,
    required this.reducedMotion,
  });
  final bool filled;
  final double delay;
  final double size;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: reducedMotion ? 1 : 1300),
    builder: (context, t, _) {
      final local = ((t - delay) / .4).clamp(0.0, 1.0);
      return Stack(
        alignment: Alignment.center,
        children: [
          StarIcon(size: size, filled: false),
          if (filled)
            Transform.rotate(
              angle: (1 - local) * -.9,
              child: Transform.scale(
                scale: math.max(0, Curves.easeOutBack.transform(local)),
                child: StarIcon(size: size),
              ),
            ),
        ],
      );
    },
  );
}

class FailOverlay extends StatelessWidget {
  const FailOverlay({
    required this.session,
    required this.petals,
    required this.reducedMotion,
    required this.onContinue,
    required this.onRetry,
    required this.onHome,
    super.key,
  });

  final GameSessionController session;
  final int petals;
  final bool reducedMotion;

  /// Null once the single second chance has been used.
  final VoidCallback? onContinue;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final affordable = petals >= BoosterType.continuePrice;
    final short = MediaQuery.sizeOf(context).height < 720;
    return _OverlayFrame(
      color: const Color(0xB82A2452),
      reducedMotion: reducedMotion,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BloomTitle(
            l10n.almostThere,
            size: 38,
            colors: const [Colors.white, Color(0xFFD9CBFF)],
          ),
          PipMascot(
            size: short ? 96 : 150,
            mood: PipMood.worried,
            reducedMotion: reducedMotion,
          ),
          BloomCard(
            child: Column(
              children: [
                Text(
                  l10n.gardenFilled,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                FittedBox(
                  child: Row(
                    children: [
                      for (final objective in session.level.objectives)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: GoalChip(
                            objective: objective,
                            value: session.objectiveValue(objective),
                          ),
                        ),
                    ],
                  ),
                ),
                if (onContinue != null) ...[
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: BloomButton(
                      label: l10n.continueRun,
                      color: BloomColors.mint,
                      onPressed: affordable ? onContinue : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.formatGameNumber(BoosterType.continuePrice),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(width: 4),
                          const PetalIcon(size: 22),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    affordable ? l10n.continueHint : l10n.notEnough,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF6B7299),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: BloomButton(
                    label: l10n.tryAgain,
                    icon: Icons.refresh_rounded,
                    onPressed: onRetry,
                  ),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: onHome,
                  child: Text(
                    l10n.returnHome,
                    style: const TextStyle(
                      color: BloomColors.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Optional first-use tip. Only the close button intercepts play.
class BoosterLesson extends StatelessWidget {
  const BoosterLesson({
    required this.top,
    required this.message,
    required this.onSkip,
    super.key,
  });

  final double top;
  final String message;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        top: top,
        left: 14,
        right: 14,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Stack(
              alignment: AlignmentDirectional.centerEnd,
              children: [
                IgnorePointer(
                  child: GlassPanel(
                    tint: const Color(0xF2FFFFFF),
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 9, 46, 9),
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: BloomColors.ink,
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: onSkip,
                  icon: const Icon(Icons.close_rounded, color: BloomColors.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

/// Opening help: a sentence and a hand that performs a real move.
class TutorialHint extends StatefulWidget {
  const TutorialHint({
    required this.message,
    required this.top,
    required this.move,
    required this.reducedMotion,
    super.key,
  });

  final String message;
  final double top;
  final (Offset, Offset)? Function() move;
  final bool reducedMotion;

  @override
  State<TutorialHint> createState() => _TutorialHintState();
}

class _TutorialHintState extends State<TutorialHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  )..repeat();
  (Offset, Offset)? _move;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Stack(
      children: [
        Positioned(
          top: widget.top,
          left: 24,
          right: 24,
          child: Center(
            child: GlassPanel(
              radius: 20,
              tint: const Color(0xF2FFFFFF),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                widget.message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // The board may still be loading during the first frames.
            final move = _move ??= widget.move();
            if (move == null) return const SizedBox.shrink();
            final t = widget.reducedMotion ? 1.0 : _controller.value;
            final travel = Curves.easeInOutCubic.transform(
              ((t - .15) / .6).clamp(0, 1),
            );
            final position = Offset.lerp(move.$1, move.$2, travel)!;
            return Positioned(
              left: position.dx - 14,
              top: position.dy - 6,
              child: Opacity(
                opacity: widget.reducedMotion
                    ? 1
                    : (math.min(t, 1 - t) * 8).clamp(0, 1),
                child: child,
              ),
            );
          },
          child: const Icon(
            Icons.touch_app_rounded,
            color: Colors.white,
            size: 58,
            shadows: [
              Shadow(color: Color(0xB3202A5C), blurRadius: 10),
              Shadow(color: Color(0xFF202A5C), blurRadius: 3),
            ],
          ),
        ),
      ],
    ),
  );
}
