import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bloom_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/dynamic_world_background.dart';
import '../../gameplay/data/level_catalog.dart';
import '../../gameplay/domain/level_definition.dart';
import '../../gameplay/presentation/game_screen.dart';
import '../../progression/application/progress_controller.dart';
import '../../settings/application/settings_controller.dart';
import '../../worlds/domain/world_definition.dart';

const _phase6QaUnlock = bool.fromEnvironment('PHASE6_QA_UNLOCK');

class LevelMapScreen extends ConsumerStatefulWidget {
  const LevelMapScreen({required this.catalog, super.key});
  static const routeName = '/map';
  final LevelCatalog catalog;

  @override
  ConsumerState<LevelMapScreen> createState() => _LevelMapScreenState();
}

class _LevelMapScreenState extends ConsumerState<LevelMapScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    widget.catalog.addListener(_catalogChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusCurrentLevel());
  }

  @override
  void dispose() {
    widget.catalog.removeListener(_catalogChanged);
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _catalogChanged() {
    if (mounted) setState(() {});
  }

  void _focusCurrentLevel() {
    if (!_scrollController.hasClients) return;
    final current = ref.read(progressProvider).currentLevel;
    final offset = ((current - 1) * 146.0).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.jumpTo(offset);
  }

  void _onScroll() {
    if (!_scrollController.hasClients || widget.catalog.isGenerating) return;
    final position = _scrollController.position;
    if (position.userScrollDirection == ScrollDirection.idle) return;
    if (position.pixels < position.maxScrollExtent - 650) return;
    final repository = ref.read(saveGameRepositoryProvider);
    widget.catalog.ensureGeneratedThrough(
      widget.catalog.highestGeneratedLevel + 15,
      history: repository.loadExperience(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final settings = ref.watch(settingsProvider);
    final currentWorld = widget.catalog.worldForLevel(progress.currentLevel);
    return Scaffold(
      body: DynamicWorldBackground(
        world: currentWorld,
        seed: progress.currentLevel * 101,
        reducedMotion: settings.reducedMotion,
        progressionStage: progress.homeGardenStage,
        child: SafeArea(
          child: Column(
            children: [
              _MapHeader(
                worldName: currentWorld.name,
                currency: progress.currency,
                generatedThrough: widget.catalog.highestGeneratedLevel,
                generating: widget.catalog.isGenerating,
                onBack: () => Navigator.pop(context),
                onTimeline: _showGenerationTimeline,
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(18, 72, 18, 118),
                  itemCount: widget.catalog.highestGeneratedLevel,
                  itemBuilder: (context, index) {
                    final number = index + 1;
                    final level = widget.catalog.byNumber(number);
                    final unlocked =
                        number <= progress.currentLevel ||
                        progress.completedLevels.contains(number) ||
                        _phase6QaUnlock;
                    return _RouteSegment(
                      level: level,
                      world: widget.catalog.worldForLevel(number),
                      unlocked: unlocked,
                      current: number == progress.currentLevel,
                      completed: progress.completedLevels.contains(number),
                      stars: progress.stars[number] ?? 0,
                      onTap: unlocked
                          ? () => Navigator.pushNamed(
                              context,
                              GameScreen.routeName,
                              arguments: number,
                            )
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showGenerationTimeline() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _GenerationTimeline(catalog: widget.catalog),
    );
  }
}

class _MapHeader extends StatelessWidget {
  const _MapHeader({
    required this.worldName,
    required this.currency,
    required this.generatedThrough,
    required this.generating,
    required this.onBack,
    required this.onTimeline,
  });

  final String worldName;
  final int currency;
  final int generatedThrough;
  final bool generating;
  final VoidCallback onBack;
  final VoidCallback onTimeline;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 8, 12, 5),
    child: Row(
      children: [
        IconButton.filledTonal(
          tooltip: context.l10n.backToHome,
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(worldName, style: Theme.of(context).textTheme.titleLarge),
              Text(
                generating
                    ? 'Growing the path…'
                    : 'Path ready through Level $generatedThrough',
                style: const TextStyle(
                  color: BloomColors.deepMint,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Experience timeline',
          onPressed: onTimeline,
          icon: const Icon(Icons.timeline_rounded),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.local_florist_rounded, color: BloomColors.coral),
        const SizedBox(width: 4),
        Text('$currency', style: Theme.of(context).textTheme.titleLarge),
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
    required this.onTap,
  });

  final LevelDefinition level;
  final WorldDefinition world;
  final bool unlocked;
  final bool current;
  final bool completed;
  final int stars;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final number = level.number;
    final phase = (number - 1) % 6;
    final horizontal = math.sin(phase / 6 * math.pi * 2) * .66;
    final isBoss = level.debugMetadata['isBoss'] == true || number % 25 == 0;
    final reward = level.debugMetadata['isRewardLevel'] == true;
    final purpose = level.debugMetadata['purpose'] as String? ?? 'story';
    final isWorldGate = number > 1 && (number - 1) % 25 == 0;
    return SizedBox(
      height: isWorldGate ? 196 : 146,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _VinePathPainter(horizontal: horizontal)),
          if (isWorldGate)
            Align(
              alignment: const Alignment(0, -.92),
              child: _WorldGateBanner(
                name: world.name,
                asset: 'assets/images/worlds/common/world_gate.png',
              ),
            ),
          Align(
            alignment: Alignment(horizontal, isWorldGate ? .48 : 0),
            child: _MapIslandNode(
              number: number,
              title: isBoss ? 'Ancient Bloom' : _purposeLabel(purpose),
              islandAsset: world.farIslandSet.first,
              unlocked: unlocked,
              current: current,
              completed: completed,
              stars: stars,
              boss: isBoss,
              reward: reward,
              onTap: onTap,
            ),
          ),
        ],
      ),
    );
  }

  String _purposeLabel(String purpose) => switch (purpose) {
    'introduce' => 'New Bloom',
    'reward' || 'celebrate' => 'Garden Gift',
    'relax' => 'Breezy Bloom',
    'surprise' => 'Secret Garden',
    'challenge' || 'master' => 'Bloom Challenge',
    _ => 'Bloom Path',
  };
}

class _MapIslandNode extends StatelessWidget {
  const _MapIslandNode({
    required this.number,
    required this.title,
    required this.islandAsset,
    required this.unlocked,
    required this.current,
    required this.completed,
    required this.stars,
    required this.boss,
    required this.reward,
    required this.onTap,
  });

  final int number;
  final String title;
  final String islandAsset;
  final bool unlocked;
  final bool current;
  final bool completed;
  final int stars;
  final bool boss;
  final bool reward;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: boss ? 150 : 128,
    height: 132,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 30,
          child: Opacity(
            opacity: unlocked ? 1 : .56,
            child: Image.asset(islandAsset, height: 91, fit: BoxFit.contain),
          ),
        ),
        Positioned(
          top: 5,
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              width: boss ? 92 : 72,
              height: boss ? 78 : 64,
              decoration: BoxDecoration(
                gradient: unlocked
                    ? LinearGradient(
                        colors: boss
                            ? const [Color(0xFFFFD45D), Color(0xFFFF7D72)]
                            : completed
                            ? const [Color(0xFFFFE885), Color(0xFFFFB14D)]
                            : const [BloomColors.coral, Color(0xFFFF91B3)],
                      )
                    : null,
                color: unlocked ? null : const Color(0xFF8F9AB2),
                borderRadius: BorderRadius.circular(boss ? 30 : 24),
                border: Border.all(
                  color: current ? const Color(0xFFFFFFA8) : Colors.white,
                  width: current ? 5 : 4,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x440E486B),
                    blurRadius: 15,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '$number',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: boss ? 30 : 25,
                    fontWeight: FontWeight.w900,
                    shadows: const [
                      Shadow(color: Color(0x33000000), offset: Offset(0, 2)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (!unlocked)
          const Positioned(
            left: 12,
            top: 0,
            child: CircleAvatar(
              radius: 13,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.lock_rounded,
                color: Color(0xFF73809B),
                size: 16,
              ),
            ),
          ),
        if (boss || reward)
          Positioned(
            right: 11,
            top: 0,
            child: CircleAvatar(
              radius: 15,
              backgroundColor: Colors.white,
              child: Icon(
                boss ? Icons.auto_awesome_rounded : Icons.card_giftcard_rounded,
                size: 19,
                color: boss ? BloomColors.coral : BloomColors.deepMint,
              ),
            ),
          ),
        Positioned(
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .88),
              borderRadius: BorderRadius.circular(13),
            ),
            child: completed
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      3,
                      (index) => Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: index < stars
                            ? BloomColors.lemon
                            : const Color(0xFFD7D8DF),
                      ),
                    ),
                  )
                : Text(
                    title,
                    style: const TextStyle(
                      color: BloomColors.ink,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
          ),
        ),
      ],
    ),
  );
}

class _WorldGateBanner extends StatelessWidget {
  const _WorldGateBanner({required this.name, required this.asset});
  final String name;
  final String asset;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 220,
    height: 76,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Image.asset(asset, height: 76, fit: BoxFit.contain),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: BloomColors.ink.withValues(alpha: .84),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white70),
          ),
          child: Text(
            name.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.3,
            ),
          ),
        ),
      ],
    ),
  );
}

class _VinePathPainter extends CustomPainter {
  const _VinePathPainter({required this.horizontal});
  final double horizontal;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4FAE7D).withValues(alpha: .58)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final center = size.width / 2 + horizontal * size.width / 2;
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..cubicTo(
        center,
        size.height * .72,
        center,
        size.height * .28,
        center,
        0,
      );
    canvas.drawPath(path, paint);
    final highlight = Paint()
      ..color = Colors.white.withValues(alpha: .35)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, highlight);
  }

  @override
  bool shouldRepaint(_VinePathPainter oldDelegate) =>
      oldDelegate.horizontal != horizontal;
}

class _GenerationTimeline extends StatelessWidget {
  const _GenerationTimeline({required this.catalog});
  final LevelCatalog catalog;

  @override
  Widget build(BuildContext context) => Container(
    height: MediaQuery.sizeOf(context).height * .88,
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
    decoration: const BoxDecoration(
      color: Color(0xFFF7F5ED),
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    child: Column(
      children: [
        Container(
          width: 44,
          height: 5,
          decoration: BoxDecoration(
            color: Colors.black12,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.timeline_rounded, color: BloomColors.deepMint),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'PLAYER EXPERIENCE TIMELINE',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Scheduler → recipe → generator → validator → persistent cache',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            children: [
              for (final level in catalog.levels.where(
                (level) => level.number >= 6 && level.number <= 30,
              ))
                _TimelineLevel(level: level),
              const Divider(height: 28),
              Text(
                'LATEST PIPELINE EVENTS',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final entry in catalog.generationLog.take(20))
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: entry['status'] == 'validated'
                        ? BloomColors.mint.withValues(alpha: .22)
                        : BloomColors.lemon.withValues(alpha: .3),
                    child: Text('${entry['level']}'),
                  ),
                  title: Text('${entry['step']} • ${entry['status']}'),
                  subtitle: Text(
                    'seed ${entry['seed'] ?? 'cached'} • ${entry['world'] ?? ''}',
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _TimelineLevel extends StatelessWidget {
  const _TimelineLevel({required this.level});
  final LevelDefinition level;

  @override
  Widget build(BuildContext context) {
    final validation = level.debugMetadata['validatorResult'] as String? ?? '';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: BloomColors.coral,
          child: Text(
            '${level.number}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        title: Text(
          '${level.debugMetadata['purpose']} • ${level.debugMetadata['difficulty']}',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: Text(
          '${level.theme} • ${level.minimumExpectedPlacements}–${level.maximumExpectedPlacements} moves\n$validation',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Icon(
          validation.startsWith('PASS')
              ? Icons.verified_rounded
              : Icons.warning_rounded,
          color: validation.startsWith('PASS')
              ? BloomColors.deepMint
              : BloomColors.coral,
        ),
      ),
    );
  }
}
