import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app.dart';
import '../../app/theme/bloom_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/bloom_button.dart';
import '../../shared/widgets/bloom_ui.dart';
import '../gameplay/services/game_session_controller.dart';
import '../progression/application/progress_controller.dart';
import 'booster_style.dart';

/// [onDecorate] adds a way to the garden, where petals buy decorations.
Future<void> showShopSheet(BuildContext context, {VoidCallback? onDecorate}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ShopSheet(onDecorate: onDecorate),
    );

/// Boosters for petals. There is nothing to buy with real money.
class ShopSheet extends ConsumerWidget {
  const ShopSheet({super.key, this.onDecorate});

  final VoidCallback? onDecorate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final progress = ref.watch(progressProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 40, 12, 14),
        child: BloomCard(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          l10n.shop,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                    ),
                    PetalPill(value: progress.currency),
                  ],
                ),
                const SizedBox(height: 14),
                for (final type in BoosterType.values)
                  _BoosterRow(
                    type: type,
                    count: progress.boosterCount(type),
                    unlocked: progress.currentLevel >= type.unlockLevel,
                    affordable: progress.currency >= type.price,
                    onBuy: () {
                      final bought = ref
                          .read(progressProvider.notifier)
                          .buyBooster(type);
                      if (bought) ref.read(audioManagerProvider).sfx('reward');
                    },
                  ),
                if (onDecorate case final decorate?) ...[
                  const SizedBox(height: 14),
                  BloomButton(
                    label: l10n.decorate,
                    icon: Icons.yard_rounded,
                    color: BloomColors.lavender,
                    compact: true,
                    onPressed: () {
                      Navigator.pop(context);
                      decorate();
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BoosterRow extends StatelessWidget {
  const _BoosterRow({
    required this.type,
    required this.count,
    required this.unlocked,
    required this.affordable,
    required this.onBuy,
  });

  final BoosterType type;
  final int count;
  final bool unlocked;
  final bool affordable;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .8),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 62,
            child: CustomPaint(
              painter: HexButtonPainter(
                color: unlocked ? type.color : const Color(0xFFA9B0C6),
              ),
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    unlocked ? type.icon : Icons.lock_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                  PositionedDirectional(
                    end: -2,
                    bottom: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: BloomColors.ink,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Text(
                        context.formatGameNumber(count),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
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
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    l10n.boosterName(type.saveKey),
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge!.copyWith(fontSize: 17),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unlocked
                      ? l10n.boosterHint(type.saveKey)
                      : l10n.unlocksAt(
                          context.formatGameNumber(type.unlockLevel),
                        ),
                  style: const TextStyle(
                    color: Color(0xFF5D658C),
                    fontSize: 13,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          BloomButton(
            compact: true,
            label: context.formatGameNumber(type.price),
            color: BloomColors.mint,
            onPressed: unlocked && affordable ? onBuy : null,
            trailing: const PetalIcon(size: 20),
          ),
        ],
      ),
    );
  }
}
