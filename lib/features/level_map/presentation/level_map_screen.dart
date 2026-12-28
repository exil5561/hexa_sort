import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart';
import '../../../app/theme/bloom_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/graphics/gloom_painter.dart';
import '../../../shared/widgets/bloom_button.dart';
import '../../../shared/widgets/bloom_ui.dart';
import '../../../shared/widgets/dynamic_world_background.dart';
import '../../../shared/widgets/pip_mascot.dart';
import '../../gameplay/data/level_catalog.dart';
import '../../gameplay/domain/level_definition.dart';
import '../../gameplay/presentation/game_hud.dart';
import '../../gameplay/presentation/game_screen.dart';
import '../../progression/application/progress_controller.dart';
import '../../settings/application/settings_controller.dart';
import '../../worlds/domain/world_definition.dart';
import 'generation_timeline.dart';

const _phase6QaUnlock = bool.fromEnvironment('PHASE6_QA_UNLOCK');

const _segmentHeight = 134.0;
const _gateHeight = 250.0;
const _listPadding = 60.0;

bool _hasGate(int level) => level > 1 && (level - 1) % 25 == 0;
double _extentOf(int level) =>
    _segmentHeight + (_hasGate(level) ? _gateHeight : 0);

/// Horizontal position of the path, -1 to 1, for any point of the journey.
double _pathX(double level) =>
    math.sin(level * 1.05) * .52 + math.sin(level * .43 + 1) * .16;

class LevelMapScreen extends ConsumerStatefulWidget {
  const LevelMapScreen({required this.catalog, super.key});
  static const routeName = '/map';
  final LevelCatalog catalog;

  @override
  ConsumerState<LevelMapScreen> createState() => _LevelMapScreenState();
}

class _LevelMapScreenState extends ConsumerState<LevelMapScreen> {
  final ScrollController _scroll = ScrollController();
  late WorldDefinition _visibleWorld = widget.catalog.worldForLevel(
    ref.read(progressProvider).currentLevel,
  );

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    widget.catalog.addListener(_catalogChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusCurrentLevel());
  }

  @override
  void dispose() {
    widget.catalog.removeListener(_catalogChanged);
    _scroll.dispose();
    super.dispose();
  }

  void _catalogChanged() {
    if (mounted) setState(() {});
  }

  void _focusCurrentLevel() {
    if (!_scroll.hasClients) return;
    final current = ref.read(progressProvider).currentLevel;
    var offset = 0.0;
    var total = _listPadding * 2;
    for (
      var level = 1;
      level <= widget.catalog.highestGeneratedLevel;
      level++
    ) {
      if (level < current) offset += _extentOf(level);
      total += _extentOf(level);
    }
    // The list only estimates its length until the end has been on screen, so
    // maxScrollExtent is too short for a jump past several gates.
    final viewport = _scroll.position.viewportDimension;
    _scroll.jumpTo(
      (offset - viewport * .38).clamp(0.0, math.max(0.0, total - viewport)),
    );
  }

  void _onScroll() {
    final position = _scroll.position;
    // Follow the level in the middle of the screen with the scenery.
    var remaining = position.pixels + position.viewportDimension * .45;
    var level = 1;
    while (remaining > _extentOf(level) &&
        level < widget.catalog.highestGeneratedLevel) {
      remaining -= _extentOf(level);
      level++;
    }
    final world = widget.catalog.worldForLevel(level);
    if (world.id != _visibleWorld.id) setState(() => _visibleWorld = world);

    // The story ships complete; only the endless part grows on demand.
    final ahead =
        widget.catalog.highestGeneratedLevel -
        ref.read(progressProvider).currentLevel;
    if (ahead > 12 ||
        widget.catalog.isGenerating ||
        position.pixels < position.maxScrollExtent - 650) {
      return;
    }
    widget.catalog.ensureGeneratedThrough(
      widget.catalog.highestGeneratedLevel + 10,
      history: ref.read(saveGameRepositoryProvider).loadExperience(),
    );
  }

  Future<void> _openLevel(LevelDefinition level, int stars) async {
    ref.read(audioManagerProvider).sfx('tap');
    final play = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _LevelSheet(level: level, stars: stars),
    );
    if (play != true || !mounted) return;
    await Navigator.pushNamed(
      context,
      GameScreen.routeName,
      arguments: level.number,
    );
    if (mounted) ref.read(audioManagerProvider).playMusic('home');
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final settings = ref.watch(settingsProvider);
    final totalStars = progress.stars.values.fold(
      0,
      (sum, value) => sum + value,
    );
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 700),
            child: DynamicWorldBackground(
              key: ValueKey(_visibleWorld.id),
              world: _visibleWorld,
              seed: _visibleWorld.firstLevel * 101,
              reducedMotion: settings.reducedMotion,
              progressionStage: 1,
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _MapHeader(
                  worldName: context.l10n.worldName(_visibleWorld.id),
                  stars: totalStars,
                  currency: progress.currency,
                  onBack: () => Navigator.pop(context),
                  onTimeline: kDebugMode ? _showGenerationTimeline : null,
                ),
                Expanded(
                  child: ListView.builder(
                    controller: _scroll,
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: _listPadding),
                    itemCount: widget.catalog.highestGeneratedLevel,
                    // Exact extents keep the jump to the current level right.
                    itemExtentBuilder: (index, _) => _extentOf(index + 1),
                    itemBuilder: (context, index) {
                      final number = index + 1;
                      final level = widget.catalog.byNumber(number);
                      final unlocked =
                          number <= progress.currentLevel ||
                          progress.completedLevels.contains(number) ||
                          _phase6QaUnlock;
                      final stars = progress.stars[number] ?? 0;
                      return _RouteSegment(
                        level: level,
                        world: widget.catalog.worldForLevel(number),
                        unlocked: unlocked,
                        current: number == progress.currentLevel,
                        completed: progress.completedLevels.contains(number),
                        stars: stars,
                        reducedMotion: settings.reducedMotion,
                        progressLevel: progress.currentLevel,
                        onTap: unlocked ? () => _openLevel(level, stars) : null,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showGenerationTimeline() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GenerationTimeline(catalog: widget.catalog),
    );
  }
}

class _MapHeader extends StatelessWidget {
  const _MapHeader({
    required this.worldName,
    required this.stars,
    required this.currency,
    required this.onBack,
    required this.onTimeline,
  });

  final String worldName;
  final int stars;
  final int currency;
  final VoidCallback onBack;
  final VoidCallback? onTimeline;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
    child: Row(
      children: [
        BloomIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: context.l10n.backToHome,
          onPressed: onBack,
        ),
        Expanded(
          child: GestureDetector(
            onLongPress: onTimeline,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: BloomTitle(worldName, size: 25),
            ),
          ),
        ),
        GlassPanel(
          radius: 24,
          padding: const EdgeInsetsDirectional.fromSTEB(8, 7, 13, 7),
          child: Row(
            children: [
              const StarIcon(size: 26),
              const SizedBox(width: 5),
              Text(
                context.formatGameNumber(stars),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _RouteSegment extends StatelessWidget {
  const _RouteSegment({
    required this.level,
    required this.world,
    required this.unlocked,
    required this.current,
    required this.completed,
    required this.stars,
    required this.reducedMotion,
    required this.progressLevel,
    required this.onTap,
  });

  final LevelDefinition level;
  final WorldDefinition world;
  final bool unlocked;
  final bool current;
  final bool completed;
  final int stars;
  final bool reducedMotion;
  final int progressLevel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final number = level.number;
    final gate = _hasGate(number);
    final x = _pathX(number.toDouble());
    // The list runs upwards, so a gate sits below the first level it opens.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: _extentOf(number),
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            CustomPaint(
              painter: _PathPainter(
                level: number,
                walked: progressLevel,
                accent: world.lighting.accent,
              ),
            ),
            if (gate)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _gateHeight,
                child: LayoutBuilder(
                  builder: (context, constraints) => Transform.translate(
                    // The road runs through the arch.
                    offset: Offset(
                      _pathX(number - .3) *
                          (constraints.maxWidth - _nodeWidth) /
                          2,
                      0,
                    ),
                    child: _WorldGate(
                      chapter: (number - 1) ~/ 25 + 1,
                      name: context.l10n.worldName(world.id),
                      open: progressLevel >= number,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: _segmentHeight,
              child: Align(
                alignment: Alignment(x, 0),
                child: _LevelNode(
                  level: level,
                  islandAsset: world.farIslandSet.first,
                  unlocked: unlocked,
                  current: current,
                  completed: completed,
                  stars: stars,
                  reducedMotion: reducedMotion,
                  onTap: onTap,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _nodeWidth = 132.0;

/// One stretch of a single continuous road through every level.
class _PathPainter extends CustomPainter {
  const _PathPainter({
    required this.level,
    required this.walked,
    required this.accent,
  });

  final int level;
  final int walked;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    const nodeY = _segmentHeight / 2;
    Offset at(double t) {
      // t runs from -.5 at the lower edge to .5 at the upper edge.
      final y = t >= 0
          ? nodeY * (1 - t * 2)
          : nodeY + (size.height - nodeY) * (-t * 2);
      final x =
          size.width / 2 + _pathX(level + t) * (size.width - _nodeWidth) / 2;
      return Offset(x, y);
    }

    Path stretch(double from, double to) {
      final path = Path();
      const steps = 14;
      for (var i = 0; i <= steps; i++) {
        final point = at(from + (to - from) * i / steps);
        i == 0
            ? path.moveTo(point.dx, point.dy)
            : path.lineTo(point.dx, point.dy);
      }
      return path;
    }

    void draw(double from, double to, bool open) {
      final path = stretch(from, to);
      Paint line(double width, Color color) => Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.butt
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width
        ..color = color;
      canvas
        ..drawPath(
          path.shift(const Offset(0, 5)),
          line(28, const Color(0x33203468)),
        )
        ..drawPath(
          path,
          line(28, open ? const Color(0xFFFFFFFF) : const Color(0xB8E6E9F5)),
        )
        ..drawPath(
          path,
          line(20, open ? const Color(0xFFFFD98A) : const Color(0xB8C2C9DE)),
        );
      final metric = path.computeMetrics().first;
      final dot = Paint()
        ..color = open ? const Color(0xFFFFF6DA) : const Color(0x99F4F6FF);
      const gap = 17.0;
      for (var d = gap / 2; d < metric.length; d += gap) {
        final tangent = metric.getTangentForOffset(d)!;
        canvas
          ..save()
          ..translate(tangent.position.dx, tangent.position.dy)
          ..rotate(-tangent.angle)
          ..drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(-4.5, -2.2, 9, 4.4),
              const Radius.circular(3),
            ),
            dot,
          )
          ..restore();
      }
    }

    draw(-.5, 0, level <= walked);
    draw(0, .5, level < walked);
  }

  @override
  bool shouldRepaint(_PathPainter oldDelegate) =>
      oldDelegate.walked != walked || oldDelegate.level != level;
}

class _LevelNode extends StatefulWidget {
  const _LevelNode({
    required this.level,
    required this.islandAsset,
    required this.unlocked,
    required this.current,
    required this.completed,
    required this.stars,
    required this.reducedMotion,
    required this.onTap,
  });

  final LevelDefinition level;
  final String islandAsset;
  final bool unlocked;
  final bool current;
  final bool completed;
  final int stars;
  final bool reducedMotion;
  final VoidCallback? onTap;

  @override
  State<_LevelNode> createState() => _LevelNodeState();
}

class _LevelNodeState extends State<_LevelNode> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final level = widget.level;
    final boss = level.isBoss;
    final x = _pathX(level.number.toDouble());
    final gift = !boss && level.number % 5 == 0;
    final color = !widget.unlocked
        ? const Color(0xFF99A3C0)
        : boss
        ? const Color(0xFF8250D8)
        : widget.completed
        ? const Color(0xFFFFB432)
        : BloomColors.coral;
    final size = boss ? 92.0 : 76.0;
    final tag = widget.completed
        ? null
        : LevelTag.forLevel(context, boss: boss, hard: level.isHard);
    return Semantics(
      button: widget.unlocked,
      label:
          '${context.l10n.level(context.formatGameNumber(level.number))}'
          '${widget.completed ? ', ${widget.stars}/3' : ''}',
      excludeSemantics: true,
      onTap: widget.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: SizedBox(
          width: _nodeWidth,
          height: _segmentHeight,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 50,
                child: Opacity(
                  opacity: widget.unlocked ? 1 : .55,
                  child: Image.asset(widget.islandAsset, width: 124),
                ),
              ),
              if (boss && !widget.completed)
                Positioned(
                  top: 4,
                  left: x > 0 ? null : -44,
                  right: x > 0 ? -44 : null,
                  child: SizedBox.square(
                    dimension: 84,
                    child: CustomPaint(
                      painter: GloomPainter(
                        AlwaysStoppedAnimation(1),
                        scale: .36,
                      ),
                    ),
                  ),
                ),
              SizedBox.square(
                dimension: size,
                child: CustomPaint(
                  painter: HexButtonPainter(color: color, pressed: _pressed),
                  child: Center(
                    child: widget.unlocked
                        ? Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: BloomTitle(
                              context.formatGameNumber(level.number),
                              size: boss ? 33 : 27,
                              colors: const [Colors.white, Colors.white],
                              outline: Color.lerp(
                                color,
                                const Color(0xFF3A236E),
                                .62,
                              )!,
                            ),
                          )
                        : const Icon(
                            Icons.lock_rounded,
                            color: Colors.white,
                            size: 27,
                          ),
                  ),
                ),
              ),
              if (widget.completed)
                Positioned(
                  bottom: 14,
                  child: StarRow(earned: widget.stars, size: 23),
                )
              else if (tag != null)
                Positioned(bottom: 16, child: tag),
              if (gift && !widget.completed)
                Positioned(
                  right: -4,
                  top: 14,
                  child: Image.asset(
                    'assets/images/props/chest.webp',
                    width: 48,
                  ),
                ),
              if (widget.current)
                Positioned(
                  // Beside the node, on the side with more room, so the next
                  // stretch of road never covers Pip.
                  top: 14,
                  left: x > 0 ? -40 : null,
                  right: x > 0 ? null : -40,
                  child: PipMascot(
                    size: 82,
                    reducedMotion: widget.reducedMotion,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorldGate extends StatelessWidget {
  const _WorldGate({
    required this.chapter,
    required this.name,
    required this.open,
  });
  final int chapter;
  final String name;
  final bool open;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.topCenter,
    children: [
      Opacity(
        opacity: open ? 1 : .72,
        child: Image.asset(
          'assets/images/worlds/common/world_gate.png',
          height: 172,
        ),
      ),
      Positioned(
        bottom: 66,
        child: GlassPanel(
          radius: 18,
          tint: const Color(0xEBFFFFFF),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
          child: Column(
            children: [
              Text(
                context.l10n.chapter(context.formatGameNumber(chapter)),
                style: const TextStyle(
                  color: Color(0xFF7D6CB8),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                name,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge!.copyWith(fontSize: 18, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

/// Goals and best result before a level is started from the map.
class _LevelSheet extends StatelessWidget {
  const _LevelSheet({required this.level, required this.stars});
  final LevelDefinition level;
  final int stars;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tag = LevelTag.forLevel(
      context,
      boss: level.isBoss,
      hard: level.isHard,
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
        child: BloomCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.level(context.formatGameNumber(level.number)),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  if (tag != null) ...[const SizedBox(width: 9), tag],
                ],
              ),
              const SizedBox(height: 8),
              StarRow(earned: stars, size: 42),
              const SizedBox(height: 14),
              for (final objective in level.objectives)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      GoalIcon(objective: objective, size: 40),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          goalLabel(context, objective),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                      Text(
                        context.formatGameNumber(objective.target),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: BloomButton(
                  label: l10n.play,
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => Navigator.pop(context, true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
