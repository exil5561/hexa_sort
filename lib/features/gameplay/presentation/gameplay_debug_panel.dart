import 'package:flutter/material.dart';

import '../../../app/theme/bloom_theme.dart';
import '../../level_engine/services/level_validator.dart';
import '../data/level_catalog.dart';
import '../game/hexa_bloom_game.dart';
import '../services/balance_simulator.dart';
import '../services/game_session_controller.dart';

/// Developer tools. Only reachable in debug builds.
class GameplayDebugPanel extends StatefulWidget {
  const GameplayDebugPanel({
    super.key,
    required this.session,
    required this.game,
    required this.catalog,
  });

  final GameSessionController session;
  final HexaBloomGame game;
  final LevelCatalog catalog;

  @override
  State<GameplayDebugPanel> createState() => _GameplayDebugPanelState();
}

class _GameplayDebugPanelState extends State<GameplayDebugPanel> {
  String? _simulationResult;

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final stacks = session.board.stacks.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final resolution = session.lastResolution;
    final validation = widget.catalog.validationFor(session.level.number);
    return RepaintBoundary(
      key: const Key('gameplay-debug-panel'),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .88,
        ),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        decoration: const BoxDecoration(
          color: Color(0xFFF7F5ED),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: ListView(
          children: [
            Row(
              children: [
                const Icon(Icons.bug_report_rounded, color: BloomColors.ink),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'CORE GAMEPLAY DEBUG',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            _debugText(
              'Level',
              '${session.level.number} ${session.level.name}\n'
                  'seed=${session.level.seed} generated=${session.level.generated}\n'
                  'generationSeed=${session.generationSeed}\n'
                  'shape=${session.level.boardShape} colors=${session.level.availableColors.length}\n'
                  'expected=${session.level.minimumExpectedPlacements}-${session.level.maximumExpectedPlacements} '
                  'actual=${session.placements}',
            ),
            _debugText(
              'Objectives',
              session.level.objectives
                  .map(
                    (objective) =>
                        '${objective.id}: ${session.objectiveValue(objective)}/${objective.target} (${objective.type.name})',
                  )
                  .join('\n'),
            ),
            _debugText(
              'Board pressure / failure',
              'status=${session.status.name}\n'
                  'failureReason=${session.failureReason?.name ?? 'none'}\n'
                  '${session.failureReason?.description ?? 'No terminal board lock.'}\n'
                  'trayBatches=${session.trayBatches} '
                  'trayRemaining=${session.tray.length}\n'
                  'occupancy=${session.board.stacks.length}/${session.usableCellCount} '
                  'maximum=${session.maximumBoardOccupancy} '
                  '(${(session.maximumBoardOccupancyRatio * 100).toStringAsFixed(1)}%)\n'
                  'immediateMerges=${session.immediateMergePlacements}/${session.placements} '
                  '(${(session.immediateMergeRate * 100).toStringAsFixed(1)}%)\n'
                  'rescueStacks=${session.rescueStacksGenerated}/${session.totalStacksGenerated} '
                  '(${(session.rescueStackFrequency * 100).toStringAsFixed(1)}%)',
            ),
            _debugText(
              'Tray — bottom → top',
              session.tray
                  .map(
                    (piece) =>
                        '${piece.id} [${piece.role.name}] '
                        '${piece.stack.colorsBottomToTop.map((color) => color.key).join(' · ')}',
                  )
                  .join('\n'),
            ),
            _debugText(
              'Board stacks — bottom → top',
              stacks.isEmpty
                  ? 'No placed stacks.'
                  : stacks
                        .map(
                          (entry) =>
                              '${entry.key}: '
                              '${entry.value.colorsBottomToTop.map((color) => color.key).join(' · ')} '
                              '| active=${entry.value.topColor?.key}×${entry.value.topRunCount}',
                        )
                        .join('\n'),
            ),
            _debugText(
              'Destination decisions',
              resolution == null || resolution.destinationDecisions.isEmpty
                  ? 'No merge decision yet.'
                  : resolution.destinationDecisions
                        .map(
                          (decision) =>
                              'step ${decision.step}: ${decision.selected} — ${decision.reason}\n'
                              '${decision.candidates.map((candidate) => candidate.summary).join('\n')}',
                        )
                        .join('\n\n'),
            ),
            _debugText('Validator', validation.summary),
            if (session.level.debugMetadata.isNotEmpty)
              _debugText(
                'Scheduler / generation',
                session.level.debugMetadata.entries
                    .map((entry) => '${entry.key}: ${entry.value}')
                    .join('\n'),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pause chain at operation boundary'),
              value: widget.game.debugPauseChains,
              onChanged: (value) {
                widget.game.setDebugPauseChains(value);
                setState(() {});
              },
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: widget.game.debugStep,
                  icon: const Icon(Icons.skip_next_rounded),
                  label: const Text('Step operation'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () {
                    widget.game.debugRegenerateTray();
                    setState(() {});
                  },
                  icon: const Icon(Icons.casino_rounded),
                  label: const Text('Reset seeded tray'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () {
                    widget.game.debugForceMixedStack();
                    setState(() {});
                  },
                  icon: const Icon(Icons.layers_rounded),
                  label: const Text('Force mixed stack'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () {
                    final result = const LevelValidator().simulate(
                      session.level,
                    );
                    setState(
                      () => _simulationResult =
                          '${result.won ? 'WIN' : 'NO WIN'} — '
                          '${result.placements} placements, '
                          '${result.clearedLayers} layers, '
                          '${result.chainReactions} chains',
                    );
                  },
                  icon: const Icon(Icons.play_circle_outline_rounded),
                  label: const Text('Run simulation'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await Future<void>.delayed(
                      const Duration(milliseconds: 250),
                    );
                    await widget.game.debugAutoplay(BalancePlayStyle.normal);
                  },
                  icon: const Icon(Icons.person_rounded),
                  label: const Text('Play visible normal route'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await Future<void>.delayed(
                      const Duration(milliseconds: 250),
                    );
                    await widget.game.debugAutoplay(BalancePlayStyle.casual);
                  },
                  icon: const Icon(Icons.touch_app_rounded),
                  label: const Text('Play visible casual route'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await Future<void>.delayed(
                      const Duration(milliseconds: 250),
                    );
                    await widget.game.debugAutoplay(BalancePlayStyle.strategic);
                  },
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Play strategic route'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await Future<void>.delayed(
                      const Duration(milliseconds: 250),
                    );
                    await widget.game.debugAutoplay(
                      BalancePlayStyle.deliberatePoor,
                    );
                  },
                  icon: const Icon(Icons.warning_amber_rounded),
                  label: const Text('Play deliberate poor route'),
                ),
              ],
            ),
            if (_simulationResult != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _simulationResult!,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _debugText(String title, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            SelectableText(
              value,
              style: const TextStyle(fontFamily: 'NotoSans', fontSize: 12),
            ),
          ],
        ),
      ),
    ),
  );
}
