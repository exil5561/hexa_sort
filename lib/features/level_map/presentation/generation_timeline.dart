import 'package:flutter/material.dart';

import '../../../app/theme/bloom_theme.dart';
import '../../gameplay/data/level_catalog.dart';
import '../../gameplay/domain/level_definition.dart';

/// Developer view of the level pipeline. Only reachable in debug builds.
class GenerationTimeline extends StatelessWidget {
  const GenerationTimeline({required this.catalog, super.key});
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
