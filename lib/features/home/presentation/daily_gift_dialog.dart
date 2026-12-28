import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart';
import '../../../app/theme/bloom_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/bloom_button.dart';
import '../../../shared/widgets/bloom_ui.dart';
import '../../gameplay/services/game_session_controller.dart';
import '../../progression/application/progress_controller.dart';
import '../../shop/booster_style.dart';

Future<void> showDailyGift(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const DailyGiftDialog());

/// Seven-day gift row; one gift per calendar day.
class DailyGiftDialog extends ConsumerWidget {
  const DailyGiftDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final progress = ref.watch(progressProvider);
    final now = DateTime.now();
    final claimable = progress.canClaimDaily(now);
    final index = progress.dailyIndex(now);
    const petals = PlayerProgress.dailyPetals;
    // After the seventh gift the full row stays ticked until tomorrow.
    final done = !claimable && index == 0 ? petals.length : index;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: BloomCard(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/props/chest.webp',
                  height: MediaQuery.sizeOf(context).height < 700 ? 64 : 104,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.dailyRewardTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  claimable
                      ? l10n.dailyRewardMessage(
                          context.formatGameNumber(petals[index]),
                        )
                      : l10n.comeBackTomorrow,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) => Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      for (var day = 0; day < petals.length; day++)
                        _DayTile(
                          day: day + 1,
                          petals: petals[day],
                          claimed: day < done,
                          today: claimable && day == index,
                          booster: day == petals.length - 1
                              ? BoosterType.brush
                              : null,
                          // Four tiles per row; the seventh spans two.
                          width: ((constraints.maxWidth - 21.5) / 4).clamp(
                            50,
                            74,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                BloomButton(
                  label: claimable ? l10n.collect : l10n.lovely,
                  color: BloomColors.mint,
                  onPressed: () {
                    final reward = claimable
                        ? ref.read(progressProvider.notifier).claimDailyReward()
                        : null;
                    if (reward != null) {
                      ref.read(audioManagerProvider).sfx('reward');
                    }
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.petals,
    required this.claimed,
    required this.today,
    required this.booster,
    required this.width,
  });

  final int day;
  final int petals;
  final bool claimed;
  final bool today;
  final BoosterType? booster;
  final double width;

  @override
  Widget build(BuildContext context) => Container(
    width: booster == null ? width : width * 2 + 7,
    padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
    decoration: BoxDecoration(
      color: today
          ? const Color(0xFFFFE28A)
          : claimed
          ? const Color(0xFFCDF3DF)
          : Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(
        color: today ? const Color(0xFFFFA93B) : const Color(0xFFF0E2C4),
        width: 2,
      ),
    ),
    child: Column(
      children: [
        FittedBox(
          child: Text(
            context.l10n.dayNumber(context.formatGameNumber(day)),
            style: const TextStyle(
              color: Color(0xFF6B7299),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 3),
        SizedBox(
          height: 26,
          child: claimed
              ? const Icon(
                  Icons.check_circle_rounded,
                  color: BloomColors.deepMint,
                  size: 26,
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const PetalIcon(size: 24),
                    if (booster != null) ...[
                      const SizedBox(width: 8),
                      Icon(booster!.icon, color: booster!.color, size: 25),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 2),
        Text(
          booster == null
              ? context.formatGameNumber(petals)
              : '${context.formatGameNumber(petals)} +1',
          style: const TextStyle(
            color: BloomColors.ink,
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}
