import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/bloom_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/graphics/gloom_painter.dart';
import '../../../shared/widgets/bloom_button.dart';
import '../../../shared/widgets/bloom_ui.dart';
import '../../progression/application/progress_controller.dart';
import '../../shop/booster_style.dart';
import '../domain/level_definition.dart';
import '../domain/star_rating.dart';
import '../game/components/bloom_board_component.dart';
import '../game/rendering/nature_symbol_renderer.dart';
import '../services/game_session_controller.dart';

/// Level, star target, Gloom countdown and goals above the board.
class GameHud extends StatelessWidget {
  const GameHud({
    required this.session,
    required this.rating,
    required this.onPause,
    this.showGoals = true,
    super.key,
  });

  final GameSessionController session;
  final StarRating rating;
  final VoidCallback onPause;
  final bool showGoals;

  static const _rowHeight = 60.0;
  static const _goalHeight = 42.0;
  static const goalSpace = _goalHeight + 10;

  /// Space the board leaves free for the HUD and the booster bar.
  static BoardInsets insetsOf(BuildContext context, {required bool boss}) {
    final padding = MediaQuery.paddingOf(context);
    return BoardInsets(
      top: padding.top + 8 + _rowHeight + 8 + goalSpace,
      bottom: math.max(padding.bottom, 10) + BoosterBar.height + 8,
      boss: boss ? 104 : 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final untilGloom = session.placementsUntilGloom;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Column(
            children: [
              SizedBox(
                height: _rowHeight,
                child: Row(
                  children: [
                    BloomIconButton(
                      moonlit: true,
                      icon: Icons.pause_rounded,
                      tooltip: context.l10n.pauseGame,
                      onPressed: onPause,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: _LevelPanel(session: session, rating: rating),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (untilGloom != null)
                      _GloomCountdown(remaining: untilGloom)
                    else
                      const SizedBox(width: 4),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (showGoals)
                SizedBox(
                  height: _goalHeight,
                  child: session.level.isBoss
                      ? _BossHealth(session: session)
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final objective in session.level.objectives)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: GoalChip(
                                    objective: objective,
                                    value: session.objectiveValue(objective),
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
    );
  }
}

class _SapphirePanel extends StatelessWidget {
  const _SapphirePanel({
    required this.padding,
    required this.child,
    this.done = false,
  });
  final EdgeInsetsGeometry padding;
  final Widget child;
  final bool done;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xFF99E8FF), width: 1.6),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0, .1, .67, .88, 1],
        colors: done
            ? const [
                Color(0xFF6EFFBD),
                Color(0xFF11AE86),
                Color(0xFF08785F),
                Color(0xFF00966C),
                Color(0xFF40FEC8),
              ]
            : const [
                Color(0xFF5A98FF),
                Color(0xFF284EB5),
                Color(0xFF10246E),
                Color(0xFF1F409B),
                Color(0xFF4476ED),
              ],
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x8F140984),
          offset: Offset(0, 4),
          blurRadius: 6,
        ),
        BoxShadow(color: Color(0x702FDAFF), blurRadius: 9),
      ],
    ),
    child: child,
  );
}

class _LevelPanel extends StatelessWidget {
  const _LevelPanel({required this.session, required this.rating});
  final GameSessionController session;
  final StarRating rating;

  @override
  Widget build(BuildContext context) {
    final stars = rating.starsFor(session.placements);
    final remaining = rating.remainingFor(session.placements);
    final previous = stars == 3 ? 0 : rating.threeStarLimit;
    final limit = stars == 3 ? rating.threeStarLimit : rating.twoStarLimit;
    final tag = LevelTag.forLevel(
      context,
      boss: session.level.isBoss,
      hard: session.level.isHard,
    );
    return _SapphirePanel(
      padding: const EdgeInsets.fromLTRB(14, 7, 12, 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: [
                          Text(
                            context.l10n.level(
                              context.formatGameNumber(session.level.number),
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              height: 1.2,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (tag != null) ...[const SizedBox(width: 7), tag],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                StarRow(earned: stars, size: 21),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: _Meter(
                  value: remaining == null
                      ? 0
                      : ((remaining + 1) / (limit - previous + 1)).clamp(0, 1),
                  colors: const [Color(0xFFFFF659), Color(0xFFFF9800)],
                ),
              ),
              SizedBox(
                width: 30,
                child: Text(
                  remaining == null ? '–' : context.formatGameNumber(remaining),
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Meter extends StatelessWidget {
  const _Meter({required this.value, required this.colors, this.height = 10});
  final double value;
  final List<Color> colors;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    padding: const EdgeInsets.all(1.5),
    decoration: BoxDecoration(
      color: BloomColors.ink.withValues(alpha: .18),
      borderRadius: BorderRadius.circular(height),
    ),
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, shown, _) => FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: shown.clamp(0.0, 1.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(height),
          ),
        ),
      ),
    ),
  );
}

/// Placements left before the Gloom takes another bed.
class _GloomCountdown extends StatelessWidget {
  const _GloomCountdown({required this.remaining});
  final int remaining;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${context.l10n.storyLine('tipGloom')} $remaining',
    excludeSemantics: true,
    child: TweenAnimationBuilder<double>(
      key: ValueKey(remaining),
      tween: Tween(begin: 1.22, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: SizedBox.square(
        dimension: 58,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned.fill(
              child: CustomPaint(
                painter: GloomPainter(AlwaysStoppedAnimation(1), scale: .46),
              ),
            ),
            PositionedDirectional(
              end: -2,
              bottom: -2,
              child: Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: remaining <= 1
                      ? const Color(0xFFF0543F)
                      : const Color(0xFF5B35A8),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text(
                  context.formatGameNumber(remaining),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _BossHealth extends StatelessWidget {
  const _BossHealth({required this.session});
  final GameSessionController session;

  @override
  Widget build(BuildContext context) {
    final objective = session.level.primaryObjective;
    final left = math.max(
      0,
      objective.target - session.objectiveValue(objective),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: GlassPanel(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: _Meter(
                  value: 1 - session.objectiveProgress,
                  height: 18,
                  colors: const [Color(0xFFB78BFF), Color(0xFF6A3CC4)],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                context.formatGameNumber(left),
                style: const TextStyle(
                  color: BloomColors.ink,
                  fontSize: 16,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String goalLabel(BuildContext context, LevelObjective objective) =>
    switch (objective.type) {
      LevelObjectiveType.clearLayers => context.l10n.goalClear,
      LevelObjectiveType.clearColor => context.l10n.goalColor,
      LevelObjectiveType.createBlooms => context.l10n.goalBlooms,
      LevelObjectiveType.completeChains => context.l10n.goalChain,
    };

class GoalChip extends StatelessWidget {
  const GoalChip({required this.objective, required this.value, super.key});

  final LevelObjective objective;
  final int value;

  @override
  Widget build(BuildContext context) {
    final done = value >= objective.target;
    final left = math.max(0, objective.target - value);
    return Semantics(
      label:
          '${goalLabel(context, objective)} '
          '${math.min(value, objective.target)}/${objective.target}',
      excludeSemantics: true,
      child: _SapphirePanel(
        done: done,
        padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 13, 4),
        child: Row(
          children: [
            GoalIcon(objective: objective, size: 32),
            const SizedBox(width: 5),
            if (done)
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 23,
              )
            else
              TweenAnimationBuilder<double>(
                key: ValueKey(left),
                tween: Tween(begin: 1.35, end: 1),
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Text(
                  context.formatGameNumber(left),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class GoalIcon extends StatelessWidget {
  const GoalIcon({required this.objective, super.key, this.size = 32});

  final LevelObjective objective;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = objective.color;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: HexButtonPainter(
          color: switch (objective.type) {
            LevelObjectiveType.clearColor => Color(color!.argb),
            LevelObjectiveType.clearLayers => const Color(0xFF00DC86),
            LevelObjectiveType.createBlooms => BloomColors.coral,
            LevelObjectiveType.completeChains => const Color(0xFFFFB02E),
          },
        ),
        foregroundPainter: color == null ? null : _SymbolPainter(objective),
        child: color != null
            ? null
            : Icon(
                switch (objective.type) {
                  LevelObjectiveType.completeChains => Icons.bolt_rounded,
                  LevelObjectiveType.createBlooms =>
                    Icons.local_florist_rounded,
                  _ => Icons.layers_rounded,
                },
                color: Colors.white,
                size: size * .52,
              ),
      ),
    );
  }
}

class _SymbolPainter extends CustomPainter {
  const _SymbolPainter(this.objective);
  final LevelObjective objective;

  @override
  void paint(Canvas canvas, Size size) => drawNatureSymbol(
    canvas,
    center: size.center(Offset(0, -size.height * .03)),
    size: size.width * .38,
    type: objective.color!,
  );

  @override
  bool shouldRepaint(_SymbolPainter oldDelegate) =>
      oldDelegate.objective != objective;
}

/// The three boosters, or the hint of the one waiting for a target.
class BoosterBar extends StatelessWidget {
  const BoosterBar({
    required this.targeting,
    required this.session,
    required this.lesson,
    required this.reducedMotion,
    required this.progress,
    required this.onUse,
    required this.onCancel,
    super.key,
  });

  static const height = 72.0;

  final BoosterType? targeting;
  final GameSessionController session;
  final BoosterType? lesson;
  final bool reducedMotion;
  final PlayerProgress progress;
  final void Function(BoosterType type) onUse;
  final VoidCallback onCancel;

  String? _missingTarget(BuildContext context, BoosterType type) {
    if (progress.boosterCount(type) == 0) return null;
    final cells = session.board.activeCells;
    return switch (type) {
      BoosterType.brush when !cells.any(session.canBrush) =>
        context.l10n.placeMixedStack,
      BoosterType.hammer when !cells.any(session.canHammer) =>
        context.l10n.tutorialDrag,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final active = targeting;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 10),
        child: SizedBox(
          height: height,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: active != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: GlassPanel(
                      radius: 24,
                      tint: const Color(0xF2FFFFFF),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Icon(active.icon, color: active.color, size: 30),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              context.l10n.boosterHint(active.saveKey),
                              maxLines: 3,
                              style: const TextStyle(
                                color: BloomColors.ink,
                                fontSize: 15,
                                height: 1.12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).cancelButtonLabel,
                            onPressed: onCancel,
                            icon: const Icon(
                              Icons.close_rounded,
                              color: BloomColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final type in BoosterType.values)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 11),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _BoosterButton(
                                type: type,
                                count: progress.boosterCount(type),
                                unlocked:
                                    progress.currentLevel >= type.unlockLevel,
                                missingTarget: _missingTarget(context, type),
                                onTap: () => onUse(type),
                              ),
                              if (lesson == type)
                                Positioned(
                                  left: height / 2 - 18,
                                  top: height / 2 - 8,
                                  child: TapHand(reducedMotion: reducedMotion),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _BoosterButton extends StatelessWidget {
  const _BoosterButton({
    required this.type,
    required this.count,
    required this.unlocked,
    required this.missingTarget,
    required this.onTap,
  });

  final BoosterType type;
  final int count;
  final bool unlocked;
  final String? missingTarget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enabled = unlocked && missingTarget == null;
    final hint = unlocked
        ? missingTarget ?? l10n.boosterHint(type.saveKey)
        : l10n.unlocksAt(context.formatGameNumber(type.unlockLevel));
    final badge = !unlocked
        ? context.formatGameNumber(type.unlockLevel)
        : count == 0
        ? '+'
        : context.formatGameNumber(count);
    return Semantics(
      button: unlocked,
      label: enabled ? '${l10n.boosterName(type.saveKey)}, $count' : hint,
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: Tooltip(
        message: hint,
        triggerMode: enabled
            ? TooltipTriggerMode.longPress
            : TooltipTriggerMode.tap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? onTap : null,
          child: SizedBox.square(
            dimension: BoosterBar.height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: HexButtonPainter(
                      color: unlocked ? type.color : const Color(0xFF9FA8C4),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Icon(
                        unlocked ? type.icon : Icons.lock_rounded,
                        color: Colors.white,
                        size: unlocked ? 31 : 25,
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: 0,
                  bottom: 2,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 25,
                      minHeight: 25,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: !unlocked
                          ? const Color(0xFF69728F)
                          : count == 0
                          ? BloomColors.deepMint
                          : BloomColors.ink,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The fingertip sits 18 px from the left and 8 px from the top.
class TapHand extends StatelessWidget {
  const TapHand({required this.reducedMotion, super.key});
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    const hand = Icon(
      Icons.touch_app_rounded,
      color: Colors.white,
      size: 44,
      shadows: [
        Shadow(color: Color(0xFF232454), blurRadius: 6),
        Shadow(color: Color(0xFF232454), offset: Offset(0, 3)),
      ],
    );
    return IgnorePointer(
      child: ExcludeSemantics(
        child: reducedMotion ? hand : _TappingMotion(child: hand),
      ),
    );
  }
}

class _TappingMotion extends StatefulWidget {
  const _TappingMotion({required this.child});
  final Widget child;

  @override
  State<_TappingMotion> createState() => _TappingMotionState();
}

class _TappingMotionState extends State<_TappingMotion>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SlideTransition(
    position: Tween(
      begin: Offset.zero,
      end: const Offset(.06, .16),
    ).animate(_controller.drive(CurveTween(curve: Curves.easeInOut))),
    child: widget.child,
  );
}

class ComboLabel extends StatelessWidget {
  const ComboLabel({
    required this.combo,
    required this.reducedMotion,
    super.key,
  });
  final int combo;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = switch (combo) {
      2 => l10n.comboNice,
      3 => l10n.comboGreat,
      4 => l10n.comboAmazing,
      _ => l10n.comboBloomBlast,
    };
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1700),
      builder: (context, t, child) => Opacity(
        opacity: (4 * (1 - t)).clamp(0, 1),
        child: Transform.scale(
          scale: reducedMotion
              ? 1
              : Curves.elasticOut.transform((t * 2.4).clamp(0, 1)),
          child: child,
        ),
      ),
      child: BloomTitle(
        l10n.combo(label, context.formatGameNumber(combo)),
        size: 30 + math.min(combo, 5) * 3,
        colors: const [Color(0xFFFFF4B0), Color(0xFFFFA24D)],
        outline: const Color(0xFF9C2F55),
      ),
    );
  }
}
