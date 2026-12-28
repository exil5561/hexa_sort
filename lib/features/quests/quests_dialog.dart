import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app.dart';
import '../../app/theme/bloom_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/bloom_button.dart';
import '../../shared/widgets/bloom_ui.dart';
import '../progression/application/progress_controller.dart';
import '../shop/booster_style.dart';
import 'daily_quests.dart';

/// Shows today's quests. Returns the kind of the quest the player wants to
/// play, or null.
Future<QuestKind?> showDailyQuests(BuildContext context) =>
    showDialog<QuestKind>(
      context: context,
      builder: (_) => const QuestsDialog(),
    );

/// Three small quests, one per game, and the chest they open together.
class QuestsDialog extends ConsumerWidget {
  const QuestsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final daily = ref
        .watch(progressProvider)
        .questsOn(ref.read(clockProvider)());
    final next = daily.quests.where((quest) => !daily.done(quest)).firstOrNull;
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
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    l10n.dailyQuests,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  daily.claimed
                      ? l10n.comeBackTomorrow
                      : daily.ready
                      ? l10n.questsReady
                      : l10n.questsHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 6),
                for (final quest in daily.quests)
                  _QuestRow(
                    quest: quest,
                    count: daily.count(quest),
                    onPlay: () => Navigator.pop(context, quest.kind),
                  ),
                const SizedBox(height: 14),
                FittedBox(fit: BoxFit.scaleDown, child: _Chest(daily)),
                const SizedBox(height: 14),
                BloomButton(
                  label: daily.ready
                      ? l10n.collect
                      : next == null
                      ? l10n.lovely
                      : l10n.play,
                  color: next == null ? BloomColors.mint : BloomColors.coral,
                  onPressed: () {
                    if (next != null) return Navigator.pop(context, next.kind);
                    final reward = ref
                        .read(progressProvider.notifier)
                        .openQuestChest();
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

/// What is inside the chest.
class _Chest extends StatelessWidget {
  const _Chest(this.daily);
  final DailyQuests daily;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: daily.claimed ? .45 : 1,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/props/chest.webp',
          height: 62,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: 14),
        const PetalIcon(size: 26),
        const SizedBox(width: 5),
        Text(
          context.formatGameNumber(DailyQuests.chestPetals),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(width: 12),
        Icon(
          daily.booster.icon,
          color: daily.booster.color,
          size: 28,
          semanticLabel: context.l10n.boosterName(daily.booster.saveKey),
        ),
        const SizedBox(width: 3),
        Text('+1', style: Theme.of(context).textTheme.titleLarge),
      ],
    ),
  );
}

class _QuestRow extends StatelessWidget {
  const _QuestRow({
    required this.quest,
    required this.count,
    required this.onPlay,
  });

  final Quest quest;
  final int count;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = count == quest.target;
    final (icon, color, game) = switch (quest.kind) {
      QuestKind.gardenLevels || QuestKind.gardenStars => (
        Icons.local_florist_rounded,
        BloomColors.coral,
        l10n.appTitle,
      ),
      QuestKind.adventureLevels || QuestKind.adventurePetals => (
        Icons.directions_run_rounded,
        BloomColors.mint,
        l10n.adventure,
      ),
      QuestKind.towers => (
        Icons.layers_rounded,
        BloomColors.lavender,
        l10n.tower,
      ),
    };
    return Container(
      margin: const EdgeInsets.only(top: 9),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: done ? const Color(0xFFCDF3DF) : Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 48,
            child: CustomPaint(
              painter: HexButtonPainter(color: color),
              child: Icon(icon, color: Colors.white, size: 23),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Color(0xFF5D658C),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                // Long words shrink; they are never split.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    l10n.questName(quest.kind.name),
                    style: const TextStyle(
                      color: BloomColors.ink,
                      fontSize: 15,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: count / quest.target,
                          minHeight: 9,
                          color: done ? BloomColors.deepMint : color,
                          backgroundColor: const Color(0x2427305F),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${context.formatGameNumber(count)}/'
                      '${context.formatGameNumber(quest.target)}',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: BloomColors.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          if (done)
            const SizedBox.square(
              dimension: 48,
              child: Icon(
                Icons.check_circle_rounded,
                color: BloomColors.deepMint,
                size: 32,
              ),
            )
          else
            IconButton(
              tooltip: '$game, ${l10n.play}',
              onPressed: onPlay,
              icon: Icon(Icons.play_circle_rounded, color: color, size: 34),
            ),
        ],
      ),
    );
  }
}
