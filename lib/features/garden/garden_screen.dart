import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app.dart';
import '../../app/theme/bloom_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/bloom_button.dart';
import '../../shared/widgets/bloom_ui.dart';
import '../../shared/widgets/dynamic_world_background.dart';
import '../gameplay/data/level_catalog.dart';
import '../progression/application/progress_controller.dart';
import '../settings/application/settings_controller.dart';
import 'garden_decor.dart';
import 'garden_view.dart';

/// Where petals become decorations: a shelf below, the island above.
class GardenScreen extends ConsumerWidget {
  const GardenScreen({required this.catalog, super.key});
  static const routeName = '/garden';

  final LevelCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final progress = ref.watch(progressProvider);
    final controller = ref.read(progressProvider.notifier);
    final audio = ref.read(audioManagerProvider);
    final reducedMotion = ref.watch(settingsProvider).reducedMotion;
    final level = math.min(progress.currentLevel, LevelCatalog.maximumLevel);
    final world = catalog.worldForLevel(level);
    return Scaffold(
      body: DynamicWorldBackground(
        world: world,
        seed: 0xB100 + chapterStage(level),
        reducedMotion: reducedMotion,
        progressionStage: chapterStage(level),
        child: SafeArea(
          minimum: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    BloomIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: l10n.backToHome,
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: BloomTitle(l10n.pipsGarden, size: 30)),
                    const SizedBox(width: 10),
                    PetalPill(value: progress.currency),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GardenView(
                    world: world,
                    level: level,
                    storyFinished: progress.completedLevels.contains(100),
                    reducedMotion: reducedMotion,
                    decor: progress.placedDecor,
                    onChanged: (decor, spot) {
                      audio.sfx('place', volume: .5);
                      controller.placeDecor(decor, spot);
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassPanel(
                  blur: 0,
                  radius: 18,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  child: Text(
                    l10n.gardenHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: BloomColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 188,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 0, 6, 8),
                  children: [
                    for (final decor in GardenDecor.values)
                      _DecorCard(
                        decor: decor,
                        owned: progress.ownedDecor.contains(decor),
                        placed: progress.placedDecor.containsKey(decor),
                        affordable: progress.currency >= decor.price,
                        onBuy: () {
                          if (controller.buyDecor(decor)) audio.sfx('reward');
                        },
                        onPlace: () {
                          audio.sfx('place');
                          controller.placeDecor(decor, decor.home);
                        },
                        onPutAway: () {
                          audio.sfx('pickup');
                          controller.placeDecor(decor, null);
                        },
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

class _DecorCard extends StatelessWidget {
  const _DecorCard({
    required this.decor,
    required this.owned,
    required this.placed,
    required this.affordable,
    required this.onBuy,
    required this.onPlace,
    required this.onPutAway,
  });

  final GardenDecor decor;
  final bool owned;
  final bool placed;
  final bool affordable;
  final VoidCallback onBuy;
  final VoidCallback onPlace;
  final VoidCallback onPutAway;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: 132,
      margin: const EdgeInsetsDirectional.only(end: 10),
      padding: const EdgeInsets.fromLTRB(9, 9, 9, 8),
      decoration: BoxDecoration(
        color: placed ? const Color(0xFFE2F9EC) : const Color(0xFFFFFBEF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: placed ? BloomColors.mint : Colors.white,
          width: 3,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Image.asset(
              decor.asset,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l10n.decorName(decor.name),
              style: const TextStyle(
                color: BloomColors.ink,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 5),
          if (!owned)
            BloomButton(
              compact: true,
              label: context.formatGameNumber(decor.price),
              color: BloomColors.mint,
              onPressed: affordable ? onBuy : null,
              trailing: const PetalIcon(size: 20),
            )
          else
            BloomButton(
              compact: true,
              label: placed ? l10n.putAway : l10n.putOut,
              color: placed ? BloomColors.lavender : BloomColors.aqua,
              onPressed: placed ? onPutAway : onPlace,
            ),
        ],
      ),
    );
  }
}
