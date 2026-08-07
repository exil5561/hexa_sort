import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart';
import '../../../app/theme/bloom_theme.dart';
import '../../../core/ads/ad_mob_interstitial_service.dart';
import '../../../core/haptics/haptic_manager.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/bloom_button.dart';
import '../../../shared/widgets/dynamic_world_background.dart';
import '../../../shared/widgets/pip_mascot.dart';
import '../../progression/application/progress_controller.dart';
import '../../level_engine/domain/experience_models.dart';
import '../../level_engine/services/level_validator.dart';
import '../../level_engine/services/player_experience_tracker.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/presentation/settings_sheet.dart';
import '../data/level_catalog.dart';
import '../domain/level_definition.dart';
import '../game/hexa_bloom_game.dart';
import '../services/balance_simulator.dart';
import '../services/game_session_controller.dart';

const _phase6QaMode = bool.fromEnvironment('PHASE6_QA_UNLOCK');

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({required this.level, required this.catalog, super.key});
  static const routeName = '/game';
  final LevelDefinition level;
  final LevelCatalog catalog;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late final GameSessionController _session;
  late final HexaBloomGame _game;
  bool _paused = false;
  bool _progressSaved = false;
  bool _experienceSaved = false;
  bool _isAdvancing = false;

  @override
  void initState() {
    super.initState();
    final priorFailures = ref
        .read(saveGameRepositoryProvider)
        .loadExperience()
        .records
        .reversed
        .takeWhile((record) => record.levelNumber == widget.level.number)
        .where((record) => !record.won)
        .length;
    _session = GameSessionController(
      widget.level,
      generationSeed: widget.level.seed + priorFailures * 104729,
    )..addListener(_onSessionChanged);
    final settings = ref.read(settingsProvider);
    _game = HexaBloomGame(
      session: _session,
      audio: ref.read(audioManagerProvider),
      haptics: HapticManager(enabled: settings.vibrationEnabled),
      reducedMotion: settings.reducedMotion,
      onSessionSettled: _onSessionChanged,
    );
    if (InterstitialAdSchedule.shouldShowAfterLevel(widget.level.number)) {
      ref.read(adMobInterstitialServiceProvider).loadInterstitial();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioManagerProvider).playMusic('gameplay');
    });
  }

  void _onSessionChanged() {
    if (!mounted) return;
    if (_session.status == GameSessionStatus.won && !_progressSaved) {
      _progressSaved = true;
      ref
          .read(progressProvider.notifier)
          .completeLevel(
            widget.level.number,
            mechanics:
                (widget.level.debugMetadata['mechanics'] as List<dynamic>? ??
                        const [])
                    .whereType<String>(),
          );
    }
    if (_session.status != GameSessionStatus.playing && !_experienceSaved) {
      _experienceSaved = true;
      _recordExperience();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      body: DynamicWorldBackground(
        world: widget.catalog.worldForLevel(widget.level.number),
        seed: widget.level.seed,
        reducedMotion: settings.reducedMotion,
        progressionStage: ref.watch(progressProvider).homeGardenStage,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              ignoring: _paused || _session.status != GameSessionStatus.playing,
              child: GameWidget(game: _game),
            ),
            SafeArea(
              child: _GameHud(
                session: _session,
                onPause: _pause,
                onDebug:
                    kDebugMode &&
                        (_phase6QaMode ||
                            _session.status == GameSessionStatus.failed)
                    ? _showDebugPanel
                    : null,
              ),
            ),
            if (widget.level.number == 1 &&
                _session.placements < 2 &&
                _session.status == GameSessionStatus.playing)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 86,
                left: 24,
                right: 24,
                child: _TutorialNudge(
                  message: _session.placements == 0
                      ? l10n.tutorialDrag
                      : l10n.tutorialMatch,
                  reducedMotion: settings.reducedMotion,
                ),
              ),
            if (_paused)
              _PauseOverlay(
                onResume: _resume,
                onRestart: _restart,
                onHome: _home,
                onSettings: () => showSettingsSheet(context),
              ),
            if (_session.status != GameSessionStatus.playing)
              _OutcomeOverlay(
                won: _session.status == GameSessionStatus.won,
                level: widget.level.number,
                score: _session.score,
                reducedMotion: settings.reducedMotion,
                onPrimary: _session.status == GameSessionStatus.won
                    ? _next
                    : _restart,
                onSecondary: _session.status == GameSessionStatus.won
                    ? _restart
                    : _home,
                onDebug: kDebugMode ? _showDebugPanel : null,
                finalLevel: false,
              ),
          ],
        ),
      ),
    );
  }

  void _pause() {
    _game.pauseEngine();
    ref.read(audioManagerProvider).pauseAll();
    setState(() => _paused = true);
  }

  void _resume() {
    _game.resumeEngine();
    ref.read(audioManagerProvider).resumeAll();
    setState(() => _paused = false);
  }

  void _restart() => Navigator.pushReplacementNamed(
    context,
    GameScreen.routeName,
    arguments: widget.level.number,
  );

  void _home() => Navigator.popUntil(context, (route) => route.isFirst);

  Future<void> _next() async {
    if (_isAdvancing) return;
    _isAdvancing = true;
    final repository = ref.read(saveGameRepositoryProvider);
    await widget.catalog.ensureGeneratedThrough(
      widget.level.number + 12,
      history: repository.loadExperience(),
    );
    if (!mounted) return;

    void openNextLevel() {
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        GameScreen.routeName,
        arguments: widget.level.number + 1,
      );
    }

    if (InterstitialAdSchedule.shouldShowAfterLevel(widget.level.number)) {
      ref
          .read(adMobInterstitialServiceProvider)
          .showInterstitial(onComplete: openNextLevel);
      return;
    }
    openNextLevel();
  }

  Future<void> _recordExperience() async {
    final repository = ref.read(saveGameRepositoryProvider);
    final tracker = PlayerExperienceTracker(
      history: repository.loadExperience(),
    );
    final sessionId =
        tracker.history.activeSessionId ??
        'session-${_session.startedAt.microsecondsSinceEpoch}';
    if (tracker.history.activeSessionId == null) {
      tracker.startSession(sessionId: sessionId, startedAt: _session.startedAt);
    }
    final metadata = widget.level.debugMetadata;
    final purpose = ExperiencePurpose.values.firstWhere(
      (value) => value.name == metadata['purpose'],
      orElse: () => switch (widget.level.number) {
        1 => ExperiencePurpose.teach,
        2 => ExperiencePurpose.introduce,
        3 => ExperiencePurpose.practice,
        4 => ExperiencePurpose.challenge,
        _ => ExperiencePurpose.master,
      },
    );
    final difficulty = DifficultyBand.values.firstWhere(
      (value) => value.name == metadata['difficulty'],
      orElse: () => widget.level.difficulty <= 2
          ? DifficultyBand.easy
          : widget.level.difficulty >= 5
          ? DifficultyBand.hard
          : DifficultyBand.medium,
    );
    tracker.record(
      LevelExperienceRecord(
        levelId: 'level-${widget.level.number}',
        levelNumber: widget.level.number,
        sessionId: sessionId,
        completedAt: DateTime.now(),
        completionTime: _session.elapsed,
        won: _session.status == GameSessionStatus.won,
        retries: tracker.history.records.reversed
            .takeWhile((record) => record.levelNumber == widget.level.number)
            .where((record) => !record.won)
            .length,
        comboCount: _session.chainReactions,
        movesUsed: _session.placements,
        moveLimit: widget.level.moveLimit,
        purpose: purpose,
        difficulty: difficulty,
        mechanicIds:
            (metadata['mechanics'] as List<dynamic>? ??
                    const ['mixed_stacks', 'top_segment_transfer'])
                .whereType<String>()
                .toSet(),
        objectiveIds: widget.level.objectives
            .map(
              (objective) => switch (objective.type) {
                LevelObjectiveType.clearLayers ||
                LevelObjectiveType.createBlooms => 'clear_layers',
                LevelObjectiveType.clearColor => 'clear_color',
                LevelObjectiveType.completeChains => 'complete_chains',
              },
            )
            .toSet(),
        obstacleIds: widget.level.blockedCells.isEmpty
            ? const {}
            : const {'garden_stone'},
        introducedContentId:
            metadata['introducedContentId'] as String? ??
            (widget.level.number <= 4
                ? const [
                    'mixed_stacks',
                    'top_segment_transfer',
                    'chain_bloom',
                    'rescue_stack',
                  ][widget.level.number - 1]
                : null),
        isBoss: metadata['isBoss'] as bool? ?? false,
        isRewardLevel: metadata['isRewardLevel'] as bool? ?? false,
        surpriseId: metadata['surpriseId'] as String?,
        trayBatches: _session.trayBatches,
        maximumBoardOccupancy: _session.maximumBoardOccupancy,
        immediateMergePlacements: _session.immediateMergePlacements,
        rescueStacksGenerated: _session.rescueStacksGenerated,
        totalStacksGenerated: _session.totalStacksGenerated,
        failureReason: _session.failureReason?.name,
        objectiveCompletion: _session.objectiveProgress,
        facets: {
          if (purpose == ExperiencePurpose.teach ||
              purpose == ExperiencePurpose.introduce)
            ExperienceFacet.learning,
          if (purpose == ExperiencePurpose.challenge ||
              purpose == ExperiencePurpose.master)
            ExperienceFacet.challenge,
          ExperienceFacet.success,
          ExperienceFacet.curiosity,
        },
      ),
    );
    await repository.saveExperience(tracker.history);
    await widget.catalog.ensureGeneratedThrough(
      widget.level.number + 12,
      history: tracker.history,
    );
  }

  void _showDebugPanel() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _GameplayDebugPanel(
        session: _session,
        game: _game,
        catalog: widget.catalog,
      ),
    );
  }
}

class _GameHud extends StatelessWidget {
  const _GameHud({required this.session, required this.onPause, this.onDebug});
  final GameSessionController session;
  final VoidCallback onPause;
  final VoidCallback? onDebug;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BloomIconButton(
              icon: Icons.pause_rounded,
              tooltip: context.l10n.pauseGame,
              onPressed: onPause,
            ),
            if (onDebug != null) ...[
              const SizedBox(width: 6),
              BloomIconButton(
                icon: Icons.bug_report_rounded,
                tooltip: 'Gameplay debug tools',
                onPressed: onDebug!,
              ),
            ],
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: 65,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .87),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x220E486B),
                      blurRadius: 13,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.l10n.level(
                              context.formatGameNumber(session.level.number),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.fade,
                            style: const TextStyle(
                              color: BloomColors.ink,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.local_florist_rounded,
                          color: BloomColors.coral,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${context.formatGameNumber(session.objectiveValue(session.activeObjective))}/'
                              '${context.formatGameNumber(session.activeObjective.target)}',
                              style: const TextStyle(
                                color: BloomColors.ink,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: session.objectiveProgress),
                        duration: const Duration(milliseconds: 350),
                        builder: (context, value, child) =>
                            LinearProgressIndicator(
                              value: value,
                              minHeight: 9,
                              backgroundColor: const Color(0xFFE2E8EE),
                              valueColor: const AlwaysStoppedAnimation(
                                BloomColors.mint,
                              ),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              height: 65,
              constraints: const BoxConstraints(minWidth: 58),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: BloomColors.ink.withValues(alpha: .88),
                borderRadius: BorderRadius.circular(21),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    kDebugMode ? 'MOVES' : context.l10n.score,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    context.formatGameNumber(
                      kDebugMode ? session.placements : session.score,
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (session.combo >= 2)
          Padding(
            padding: const EdgeInsets.only(top: 9),
            child: _ComboLabel(combo: session.combo),
          ),
      ],
    ),
  );
}

class _GameplayDebugPanel extends StatefulWidget {
  const _GameplayDebugPanel({
    required this.session,
    required this.game,
    required this.catalog,
  });

  final GameSessionController session;
  final HexaBloomGame game;
  final LevelCatalog catalog;

  @override
  State<_GameplayDebugPanel> createState() => _GameplayDebugPanelState();
}

class _GameplayDebugPanelState extends State<_GameplayDebugPanel> {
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

class _ComboLabel extends StatelessWidget {
  const _ComboLabel({required this.combo});
  final int combo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = switch (combo) {
      2 => l10n.comboNice,
      3 => l10n.comboGreat,
      4 => l10n.comboAmazing,
      _ => l10n.comboBloomBlast,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: BloomColors.coral,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8)],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
        child: Text(
          l10n.combo(label, context.formatGameNumber(combo)),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _TutorialNudge extends StatefulWidget {
  const _TutorialNudge({required this.message, required this.reducedMotion});
  final String message;
  final bool reducedMotion;

  @override
  State<_TutorialNudge> createState() => _TutorialNudgeState();
}

class _TutorialNudgeState extends State<_TutorialNudge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: BloomColors.cream.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x220F3152),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => Transform.translate(
              offset: Offset(
                0,
                widget.reducedMotion ? 0 : -5 * _controller.value,
              ),
              child: child,
            ),
            child: const Icon(
              Icons.touch_app_rounded,
              color: BloomColors.coral,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              widget.message,
              style: const TextStyle(
                color: BloomColors.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({
    required this.onResume,
    required this.onRestart,
    required this.onHome,
    required this.onSettings,
  });
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onHome;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0x881B2851),
    child: Center(
      child: Container(
        width: 310,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: BloomColors.cream,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 30,
              offset: Offset(0, 14),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.gardenPaused,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 22),
            BloomButton(
              label: context.l10n.resume,
              icon: Icons.play_arrow_rounded,
              onPressed: onResume,
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BloomIconButton(
                  icon: Icons.refresh_rounded,
                  tooltip: context.l10n.restartLevel,
                  onPressed: onRestart,
                ),
                const SizedBox(width: 14),
                BloomIconButton(
                  icon: Icons.settings_rounded,
                  tooltip: context.l10n.audioAccessibilitySettings,
                  onPressed: onSettings,
                ),
                const SizedBox(width: 14),
                BloomIconButton(
                  icon: Icons.home_rounded,
                  tooltip: context.l10n.returnHome,
                  onPressed: onHome,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _OutcomeOverlay extends StatelessWidget {
  const _OutcomeOverlay({
    required this.won,
    required this.level,
    required this.score,
    required this.reducedMotion,
    required this.onPrimary,
    required this.onSecondary,
    this.onDebug,
    required this.finalLevel,
  });
  final bool won;
  final int level;
  final int score;
  final bool reducedMotion;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;
  final VoidCallback? onDebug;
  final bool finalLevel;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: won ? const Color(0x8A5B72D9) : const Color(0x99606B88),
    child: Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reducedMotion ? 1 : .72, end: 1),
        duration: Duration(milliseconds: reducedMotion ? 1 : 520),
        curve: Curves.elasticOut,
        builder: (context, value, child) =>
            Transform.scale(scale: value, child: child),
        child: Container(
          width: 330,
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFFDF2), Color(0xFFFFF1CE)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(36),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x550F3152),
                blurRadius: 35,
                offset: Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PipMascot(
                size: 135,
                mood: won ? PipMood.happy : PipMood.worried,
                reducedMotion: reducedMotion,
              ),
              Text(
                won ? context.l10n.gardenInBloom : context.l10n.almostThere,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 5),
              Text(
                won
                    ? context.l10n.levelComplete(
                        context.formatGameNumber(level),
                      )
                    : context.l10n.gardenFilled,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 11),
              if (won)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    3,
                    (index) => TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(
                        milliseconds: reducedMotion ? 1 : 350 + index * 130,
                      ),
                      builder: (context, value, child) =>
                          Transform.scale(scale: value, child: child),
                      child: const Icon(
                        Icons.star_rounded,
                        color: BloomColors.lemon,
                        size: 39,
                      ),
                    ),
                  ),
                ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 14),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .72),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  context.l10n.scoreValue(context.formatGameNumber(score)),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              BloomButton(
                label: won
                    ? (finalLevel
                          ? context.l10n.backToGarden
                          : context.l10n.nextLevel)
                    : context.l10n.tryAgain,
                icon: won ? Icons.arrow_forward_rounded : Icons.refresh_rounded,
                onPressed: onPrimary,
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: onSecondary,
                child: Text(
                  won ? context.l10n.replayLevel : context.l10n.returnHome,
                  style: const TextStyle(
                    color: BloomColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (onDebug != null)
                TextButton.icon(
                  onPressed: onDebug,
                  icon: const Icon(Icons.bug_report_rounded),
                  label: const Text('Open board-lock inspector'),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
