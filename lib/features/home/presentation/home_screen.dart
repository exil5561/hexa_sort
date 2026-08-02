import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart';
import '../../../app/theme/bloom_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/bloom_button.dart';
import '../../../shared/widgets/dynamic_world_background.dart';
import '../../../shared/widgets/pip_mascot.dart';
import '../../gameplay/data/level_catalog.dart';
import '../../gameplay/presentation/game_screen.dart';
import '../../level_map/presentation/level_map_screen.dart';
import '../../progression/application/progress_controller.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/presentation/settings_sheet.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = ref.watch(progressProvider);
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      body: DynamicWorldBackground(
        world: widget.catalog.worldForLevel(progress.currentLevel),
        seed: 0xB100 + progress.homeGardenStage,
        reducedMotion: settings.reducedMotion,
        progressionStage: progress.homeGardenStage,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 760;
              return Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _CurrencyPill(value: progress.currency),
                            const Spacer(),
                            BloomIconButton(
                              icon: Icons.card_giftcard_rounded,
                              tooltip: l10n.dailyReward,
                              badge: '!',
                              onPressed: () => _showDailyReward(context),
                            ),
                            const SizedBox(width: 8),
                            BloomIconButton(
                              icon: Icons.settings_rounded,
                              tooltip: l10n.settings,
                              onPressed: () => showSettingsSheet(context),
                            ),
                          ],
                        ),
                        SizedBox(height: compact ? 12 : 24),
                        const _BloomLogo(),
                        const SizedBox(height: 8),
                        _GardenEvolutionCard(
                          stage: progress.homeGardenStage,
                          currentLevel: progress.currentLevel,
                        ),
                        const Spacer(),
                        PipMascot(
                          size: compact ? 190 : 250,
                          reducedMotion: settings.reducedMotion,
                        ),
                        const Spacer(),
                        Text(
                          l10n.level(
                            context.formatGameNumber(progress.currentLevel),
                          ),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: 260,
                          child: BloomButton(
                            label: l10n.play,
                            icon: Icons.play_arrow_rounded,
                            onPressed: () {
                              ref.read(audioManagerProvider).sfx('tap');
                              Navigator.pushNamed(
                                context,
                                GameScreen.routeName,
                                arguments: progress.currentLevel,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 17),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            BloomButton(
                              compact: true,
                              label: l10n.map,
                              icon: Icons.map_rounded,
                              color: BloomColors.aqua,
                              onPressed: () => Navigator.pushNamed(
                                context,
                                LevelMapScreen.routeName,
                              ),
                            ),
                            const SizedBox(width: 12),
                            BloomButton(
                              compact: true,
                              label: l10n.themes,
                              icon: Icons.palette_rounded,
                              color: BloomColors.lavender,
                              onPressed: () => _showThemes(context),
                            ),
                          ],
                        ),
                        SizedBox(height: compact ? 12 : 22),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _showDailyReward(BuildContext context) async {
    final l10n = context.l10n;
    var claimed = false;
    await showDialog<void>(
      context: context,
      builder: (context) => _HomeDialog(
        icon: Icons.card_giftcard_rounded,
        title: l10n.dailyRewardTitle,
        message: l10n.dailyRewardMessage(context.formatGameNumber(50)),
        action: l10n.collect,
        color: BloomColors.lemon,
        onAction: () {
          claimed = true;
          Navigator.pop(context);
        },
      ),
    );
    if (claimed) {
      ref.read(progressProvider.notifier).claimDailyReward();
      ref.read(audioManagerProvider).sfx('reward');
    }
  }

  void _showThemes(BuildContext context) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (context) => _HomeDialog(
        icon: Icons.cloud_rounded,
        title: l10n.skyGarden,
        message: l10n.themeMessage,
        action: l10n.lovely,
        color: BloomColors.lavender,
        onAction: () => Navigator.pop(context),
      ),
    );
  }
}

class _GardenEvolutionCard extends StatelessWidget {
  const _GardenEvolutionCard({required this.stage, required this.currentLevel});

  final int stage;
  final int currentLevel;

  @override
  Widget build(BuildContext context) {
    final names = const [
      'Sleeping Seed',
      'First Sprouts',
      'Blooming Paths',
      'Butterfly Haven',
      'Grand Bloom Garden',
    ];
    final nextMilestone = switch (stage) {
      0 => 5,
      1 => 10,
      2 => 15,
      3 => 25,
      _ => null,
    };
    return Container(
      constraints: const BoxConstraints(maxWidth: 310),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .82),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x220E486B),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [BloomColors.mint, BloomColors.aqua],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              stage >= 4
                  ? Icons.local_florist_rounded
                  : stage >= 2
                  ? Icons.park_rounded
                  : Icons.spa_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  names[stage.clamp(0, 4)],
                  style: const TextStyle(
                    color: BloomColors.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  nextMilestone == null
                      ? 'The home garden is fully restored!'
                      : 'Next garden bloom at Level $nextMilestone',
                  style: const TextStyle(
                    color: BloomColors.deepMint,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (nextMilestone != null) ...[
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      minHeight: 5,
                      value: (currentLevel / nextMilestone).clamp(0, 1),
                      backgroundColor: const Color(0xFFDDEDEA),
                      valueColor: const AlwaysStoppedAnimation(
                        BloomColors.mint,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (stage >= 3)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Image.asset(
                'assets/images/worlds/common/butterflies.png',
                width: 36,
                height: 36,
                fit: BoxFit.contain,
              ),
            ),
        ],
      ),
    );
  }
}

class _BloomLogo extends StatelessWidget {
  const _BloomLogo();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          5,
          (index) => Transform.rotate(
            angle: index.isEven ? -.08 : .08,
            child: Container(
              width: 31,
              height: 31,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: [
                  BloomColors.coral,
                  BloomColors.aqua,
                  BloomColors.lemon,
                  BloomColors.mint,
                  BloomColors.lavender,
                ][index],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        context.l10n.appTitle,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.displayLarge,
      ),
      Text(
        context.l10n.tagline,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: BloomColors.deepMint,
          fontSize: 12,
          letterSpacing: 2.6,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}

class _CurrencyPill extends StatelessWidget {
  const _CurrencyPill({required this.value});
  final int value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .84),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white, width: 2),
      boxShadow: const [
        BoxShadow(
          color: Color(0x220F3152),
          blurRadius: 10,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: Row(
      children: [
        const Icon(
          Icons.local_florist_rounded,
          color: BloomColors.coral,
          size: 21,
        ),
        const SizedBox(width: 6),
        Text(
          context.formatGameNumber(value),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    ),
  );
}

class _HomeDialog extends StatelessWidget {
  const _HomeDialog({
    required this.icon,
    required this.title,
    required this.message,
    required this.action,
    required this.color,
    required this.onAction,
  });
  final IconData icon;
  final String title;
  final String message;
  final String action;
  final Color color;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    child: Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: BloomColors.cream,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x440F3152),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: color.withValues(alpha: .24),
            child: Icon(icon, color: color, size: 38),
          ),
          const SizedBox(height: 15),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 9),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 22),
          BloomButton(
            compact: true,
            label: action,
            color: color,
            onPressed: onAction,
          ),
        ],
      ),
    ),
  );
}
