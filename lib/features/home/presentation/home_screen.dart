import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/bloom_button.dart';
import '../../../shared/widgets/bloom_ui.dart';
import '../../../shared/widgets/dynamic_world_background.dart';
import '../../adventure/adventure_levels.dart';
import '../../adventure/adventure_screen.dart';
import '../../color_tower/color_tower_screen.dart';
import '../../garden/garden_screen.dart';
import '../../gameplay/data/level_catalog.dart';
import '../../gameplay/presentation/game_screen.dart';
import '../../level_map/presentation/level_map_screen.dart';
import '../../progression/application/progress_controller.dart';
import '../../quests/daily_quests.dart';
import '../../quests/quests_dialog.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/presentation/settings_sheet.dart';
import '../../shop/shop_sheet.dart';
import 'daily_gift_dialog.dart';
import 'home_island.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({required this.catalog, super.key});
  final LevelCatalog catalog;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioManagerProvider).playMusic('home');
    });
  }

  /// Opens a route and brings the home music back afterwards.
  Future<void> _open(String route, {int? level}) async {
    final audio = ref.read(audioManagerProvider);
    audio.sfx('tap');
    if (level != null) {
      await widget.catalog.ensureGeneratedThrough(
        level,
        history: ref.read(saveGameRepositoryProvider).loadExperience(),
      );
      if (!mounted) return;
    }
    await Navigator.pushNamed(context, route, arguments: level);
    if (mounted) audio.playMusic('home');
  }

  /// The first adventure level that is not finished, or the last one.
  static int _nextAdventure(PlayerProgress progress) {
    for (final level in AdventureLevels.all) {
      if (!progress.adventureStars.containsKey(level.number)) {
        return level.number;
      }
    }
    return AdventureLevels.all.length;
  }

  /// Starts the next level at once; leaving it shows the level choice.
  Future<void> _playAdventure() async {
    final audio = ref.read(audioManagerProvider);
    audio.sfx('tap');
    final navigator = Navigator.of(context);
    final level = _nextAdventure(ref.read(progressProvider));
    final choice = navigator.pushNamed(AdventureScreen.routeName);
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => AdventurePlayScreen(level)),
    );
    await choice;
    if (mounted) audio.playMusic('home');
  }

  void _decorate() => _open(GardenScreen.routeName);

  /// Shows today's quests and starts the game of the one that was picked.
  Future<void> _quests() async {
    final kind = await showDailyQuests(context);
    if (!mounted || kind == null) return;
    switch (kind) {
      case QuestKind.gardenLevels || QuestKind.gardenStars:
        final level = ref.read(progressProvider).currentLevel;
        await _open(
          GameScreen.routeName,
          level: math.min(level, LevelCatalog.maximumLevel),
        );
      case QuestKind.adventureLevels || QuestKind.adventurePetals:
        await _playAdventure();
      case QuestKind.towers:
        await _open(ColorTowerScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = ref.watch(progressProvider);
    final now = ref.read(clockProvider)();
    void shop() => showShopSheet(context, onDecorate: _decorate);
    final settings = ref.watch(settingsProvider);
    final level = math.min(progress.currentLevel, LevelCatalog.maximumLevel);
    final world = widget.catalog.worldForLevel(level);
    final boss = level % 25 == 0;

    final reduced =
        settings.reducedMotion || MediaQuery.disableAnimationsOf(context);
    final tag = LevelTag.forLevel(
      context,
      boss: boss,
      hard: !boss && level > 5 && level % 5 == 4,
    );
    String levelName(int n) => l10n.level(context.formatGameNumber(n));
    final topInset = math.max(10.0, MediaQuery.paddingOf(context).top);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        body: DynamicWorldBackground(
          moonlit: true,
          world: world,
          seed: 0xB100 + chapterStage(level),
          reducedMotion: reduced,
          progressionStage: chapterStage(level),
          child: SafeArea(
            minimum: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: LayoutBuilder(
                  builder: (context, bounds) {
                    final h = bounds.maxHeight;
                    final w = bounds.maxWidth;
                    final buttonHeight = (h * .102).clamp(54.0, 88.0);
                    return Column(
                      children: [
                        SizedBox(
                          height: 48,
                          child: Row(
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: PetalPill(
                                      value: progress.currency,
                                      onTap: shop,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              BloomIconButton(
                                moonlit: true,
                                icon: Icons.checklist_rounded,
                                tooltip: l10n.dailyQuests,
                                badge: progress.questsOn(now).ready
                                    ? '!'
                                    : null,
                                onPressed: _quests,
                              ),
                              const SizedBox(width: 8),
                              BloomIconButton(
                                moonlit: true,
                                icon: Icons.card_giftcard_rounded,
                                tooltip: l10n.dailyReward,
                                badge: progress.canClaimDaily(now) ? '!' : null,
                                onPressed: () => showDailyGift(context),
                              ),
                              const SizedBox(width: 8),
                              BloomIconButton(
                                moonlit: true,
                                icon: Icons.settings_rounded,
                                tooltip: l10n.settings,
                                onPressed: () => showSettingsSheet(
                                  context,
                                  showAbout: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height:
                              (MediaQuery.sizeOf(context).height * .152 -
                                      topInset -
                                      48)
                                  .clamp(5.0, 90.0),
                        ),
                        SizedBox(
                          height: h * .086,
                          width: w * .94,
                          child: Center(
                            child: BloomTitle(
                              l10n.appTitle,
                              size: w * .16,
                              colors: const [Colors.white, Color(0xFFFFD228)],
                              outline: const Color(0xFF490985),
                            ),
                          ),
                        ),
                        SizedBox(height: h * .028),
                        Expanded(
                          child: HomeIsland(
                            farIsland: world.farIslandSet.first,
                            decor: progress.placedDecor,
                            reducedMotion: reduced,
                            onMap: () => _open(LevelMapScreen.routeName),
                          ),
                        ),
                        SizedBox(
                          height: h * .056,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: BloomTitle(
                                  l10n.worldName(world.id),
                                  size: w * .085,
                                  colors: const [
                                    Colors.white,
                                    Color(0xFFFFE38C),
                                  ],
                                  outline: const Color(0xFF480772),
                                ),
                              ),
                              if (tag != null) ...[
                                const SizedBox(width: 8),
                                tag,
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: h * .012),
                        SizedBox(
                          width: w * .77,
                          child: _Breathing(
                            enabled: !reduced,
                            child: _PlayButton(
                              level: level,
                              height: buttonHeight,
                              onPlay: () =>
                                  _open(GameScreen.routeName, level: level),
                            ),
                          ),
                        ),
                        SizedBox(height: h * .027),
                        SizedBox(
                          height: (h * .132).clamp(72.0, 134.0),
                          child: Row(
                            children: [
                              _Shortcut(
                                asset: 'garden',
                                title: l10n.homeGarden,
                                description: l10n.decorate,
                                onTap: _decorate,
                              ),
                              _Shortcut(
                                asset: 'pip',
                                title: l10n.homeAdventure,
                                description:
                                    '${l10n.adventure}, ${levelName(_nextAdventure(progress))}',
                                game: true,
                                onTap: _playAdventure,
                              ),
                              _Shortcut(
                                asset: 'tower',
                                title: l10n.homeTower,
                                description:
                                    '${l10n.tower}, ${levelName(progress.towerWins + 1)}',
                                game: true,
                                onTap: () => _open(ColorTowerScreen.routeName),
                              ),
                              _Shortcut(
                                asset: 'shop',
                                title: l10n.homeShop,
                                description: l10n.shop,
                                onTap: shop,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: h * .049),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Shortcut extends StatefulWidget {
  const _Shortcut({
    required this.asset,
    required this.title,
    required this.description,
    required this.onTap,
    this.game = false,
  });
  final String asset;
  final String title;
  final String description;
  final VoidCallback onTap;
  final bool game;

  @override
  State<_Shortcut> createState() => _ShortcutState();
}

class _ShortcutState extends State<_Shortcut> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      label: widget.description,
      excludeSemantics: true,
      onTap: widget.onTap,
      child: GestureDetector(
        key: ValueKey('home-${widget.asset}'),
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => pressed = true),
        onTapCancel: () => setState(() => pressed = false),
        onTapUp: (_) => setState(() => pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: pressed ? .93 : 1,
          duration: const Duration(milliseconds: 90),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    FractionallySizedBox(
                      heightFactor: widget.game ? 1 : .85,
                      child: Image.asset(
                        'assets/images/home/${widget.asset}.webp',
                        fit: BoxFit.contain,
                      ),
                    ),
                    if (widget.game)
                      PositionedDirectional(
                        end: 1,
                        bottom: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF5825A5),
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                height: 24,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Center(
                    child: BloomTitle(
                      widget.title,
                      size: 18,
                      outline: const Color(0xFF601050),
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

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.level,
    required this.height,
    required this.onPlay,
  });
  final int level;
  final double height;
  final VoidCallback onPlay;
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.play,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPlay,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(48),
            border: Border.all(color: const Color(0xFFFFFBB5), width: 2.4),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFFE95),
                Color(0xFFFFEB14),
                Color(0xFFFFCA00),
                Color(0xFFFFA000),
              ],
              stops: [0, .28, .85, 1],
            ),
            boxShadow: const [
              BoxShadow(color: Color(0xFFFF8A00), offset: Offset(0, 5)),
              BoxShadow(
                color: Color(0xFFFFAD36),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: height * .09,
                top: height * .075,
                child: Transform.rotate(
                  angle: -.48,
                  child: Container(
                    width: height * .23,
                    height: height * .078,
                    decoration: const BoxDecoration(
                      color: Color(0xEFFFFFFF),
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.all(Radius.elliptical(12, 4)),
                    ),
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.play_arrow_rounded,
                      size: 54,
                      color: Color(0xFF530485),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.level(context.formatGameNumber(level)),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF530485),
                      ),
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

/// Gentle pulse that draws the eye to the main action.
class _Breathing extends StatefulWidget {
  const _Breathing({required this.enabled, required this.child});
  final bool enabled;
  final Widget child;

  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    if (widget.enabled) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _Breathing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled == widget.enabled) return;
    if (widget.enabled) {
      _controller.repeat(reverse: true);
    } else {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween(
      begin: 1.0,
      end: 1.035,
    ).animate(_controller.drive(CurveTween(curve: Curves.easeInOut))),
    child: widget.child,
  );
}
