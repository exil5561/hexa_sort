import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart';
import '../../../core/ads/ad_mob_interstitial_service.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/haptics/haptic_manager.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/dynamic_world_background.dart';
import '../../intro/intro_screen.dart';
import '../../level_engine/domain/experience_models.dart';
import '../../level_engine/services/journey_tuner.dart';
import '../../level_engine/services/player_experience_tracker.dart';
import '../../progression/application/progress_controller.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/presentation/settings_sheet.dart';
import '../../shop/shop_sheet.dart';
import '../../story/story_beats.dart';
import '../../story/story_overlay.dart';
import '../data/level_catalog.dart';
import '../domain/level_definition.dart';
import '../domain/star_rating.dart';
import '../game/hexa_bloom_game.dart';
import '../services/game_session_controller.dart';
import 'game_hud.dart';
import 'game_overlays.dart';
import 'gameplay_debug_panel.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({required this.level, required this.catalog, super.key});
  static const routeName = '/game';
  final LevelDefinition level;
  final LevelCatalog catalog;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with WidgetsBindingObserver {
  late final GameSessionController _session;
  late final StarRating _rating;
  HexaBloomGame? _createdGame;
  bool _paused = false;
  bool _outcomeVisible = false;
  bool _experienceSaved = false;
  bool _isAdvancing = false;
  Reward? _reward;
  int _earnedStars = 0;
  int _attempt = 1;
  bool _endReported = false;
  bool _lessonDismissed = false;

  HexaBloomGame get _game => _createdGame!;
  bool get _won => _session.status == GameSessionStatus.won;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final priorFailures = ref
        .read(saveGameRepositoryProvider)
        .loadExperience()
        .records
        .reversed
        .takeWhile((record) => record.levelNumber == widget.level.number)
        .where((record) => !record.won)
        .length;
    _attempt = priorFailures + 1;
    _report(AnalyticsEvent.levelStart, {'attempt': _attempt});
    _session = GameSessionController(
      const JourneyTuner().assist(widget.level, priorFailures),
      generationSeed: widget.level.seed + priorFailures * 104729,
    )..addListener(_onSessionChanged);
    _rating = StarRating.forLevel(
      widget.level,
      simulated: widget.level.generated
          ? null
          : widget.catalog
                .validationFor(widget.level.number)
                .simulation
                .placements,
    );
    ref
        .read(adMobInterstitialServiceProvider)
        .preloadForLevel(widget.level.number);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      unawaited(ref.read(audioManagerProvider).playMusic('gameplay'));
      await showStory(
        context,
        ref,
        StoryBeats.before(widget.level, ref.read(progressProvider).seenStories),
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final insets = GameHud.insetsOf(context, boss: widget.level.isBoss);
    final existing = _createdGame;
    if (existing != null) {
      existing.insets = insets;
      return;
    }
    final settings = ref.read(settingsProvider);
    _createdGame = HexaBloomGame(
      session: _session,
      audio: ref.read(audioManagerProvider),
      haptics: HapticManager(enabled: settings.vibrationEnabled),
      reducedMotion: settings.reducedMotion,
      highContrast: settings.highContrast,
      pixelRatio: MediaQuery.devicePixelRatioOf(context),
      worldId: widget.catalog.worldForLevel(widget.level.number).id,
      insets: insets,
      onSessionSettled: _onSessionSettled,
      onBoosterUsed: (type) {
        ref.read(progressProvider.notifier).useBooster(type);
        _report(AnalyticsEvent.boosterUsed, {'booster': type.name});
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused &&
        !_paused &&
        _session.status == GameSessionStatus.playing) {
      _pause();
    }
  }

  void _report(String event, [Map<String, Object> parameters = const {}]) => ref
      .read(analyticsProvider)
      .event(event, {'level': widget.level.number, ...parameters});

  /// Reports how the level ended, once, with what shows where players stop.
  void _reportEnd() {
    if (_endReported) return;
    _endReported = true;
    _report(AnalyticsEvent.levelEnd, {
      'attempt': _attempt,
      'result': switch (_session.status) {
        GameSessionStatus.won => 'won',
        GameSessionStatus.failed => 'failed',
        GameSessionStatus.playing => 'quit',
      },
      'stars': _earnedStars,
      'moves': _session.placements,
      'seconds': _session.elapsed.inSeconds,
      'continued': _session.continueUsed ? 1 : 0,
      'goal_percent': (_session.objectiveProgress * 100).round(),
    });
  }

  void _onSessionChanged() {
    if (!mounted) return;
    if (_won && _reward == null) {
      // Saved at once: closing the app during the celebration keeps the win.
      _earnedStars = _rating.starsFor(_session.placements);
      _reward = ref
          .read(progressProvider.notifier)
          .completeLevel(
            widget.level.number,
            stars: _earnedStars,
            mechanics:
                (widget.level.debugMetadata['mechanics'] as List<dynamic>? ??
                        const [])
                    .whereType<String>(),
          );
      _saveExperience();
      _reportEnd();
    }
    setState(() {});
  }

  /// Called once the last animation has finished.
  void _onSessionSettled() {
    if (!mounted) return;
    setState(
      () => _outcomeVisible = _session.status != GameSessionStatus.playing,
    );
  }

  void _saveExperience() {
    if (_experienceSaved) return;
    _experienceSaved = true;
    unawaited(_recordExperience());
  }

  /// A loss counts only when the player gives up the second chance.
  void _acceptFailure() {
    if (_session.status == GameSessionStatus.failed) _saveExperience();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _session
      ..removeListener(_onSessionChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    ref.listen(settingsProvider.select((s) => s.reducedMotion), (_, reduced) {
      _game.pond?.reducedMotion = reduced;
    });
    final progress = ref.watch(progressProvider);
    final insets = GameHud.insetsOf(context, boss: widget.level.isBoss);
    final playing = _session.status == GameSessionStatus.playing;
    final lesson = _boosterLesson(progress);
    final teaching =
        widget.level.number <= 2 && playing && !_session.inputLocked;
    final dragSteps = widget.level.number == 1 ? 2 : 1;
    final playHeight =
        MediaQuery.sizeOf(context).height - insets.top - insets.bottom;
    return PopScope(
      canPop: !playing || _paused,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _leave();
        } else {
          _pause();
        }
      },
      child: Scaffold(
        body: _background(
          reducedMotion: settings.reducedMotion,
          child: Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(
                ignoring: _paused || !playing,
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: _game.beginTargetPress,
                  onPointerUp: _game.endTargetPress,
                  onPointerCancel: _game.cancelTargetPress,
                  child: GameWidget(game: _game),
                ),
              ),
              ValueListenableBuilder(
                valueListenable: _game.targeting,
                builder: (context, active, _) {
                  final showTip =
                      teaching &&
                      active == null &&
                      (lesson != null || _session.placements < dragSteps);
                  // On short screens keep the first row of rocks visible.
                  final compact = showTip && playHeight < 500;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      GameHud(
                        session: _session,
                        rating: _rating,
                        onPause: _pause,
                        showGoals: !compact,
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: BoosterBar(
                          targeting: active,
                          session: _session,
                          lesson: lesson,
                          reducedMotion: settings.reducedMotion,
                          progress: progress,
                          onUse: _useBooster,
                          onCancel: _game.cancelTargeting,
                        ),
                      ),
                      if (showTip || (teaching && active != null))
                        _tutorial(
                          active,
                          lesson,
                          insets.top - (compact ? GameHud.goalSpace : 0),
                          settings.reducedMotion,
                        ),
                    ],
                  );
                },
              ),
              if (_session.combo >= 2 && playing)
                Positioned(
                  top: insets.top + insets.boss,
                  left: 24,
                  right: 24,
                  child: IgnorePointer(
                    child: ComboLabel(
                      key: ValueKey(_session.placements),
                      combo: _session.combo,
                      reducedMotion: settings.reducedMotion,
                    ),
                  ),
                ),
              if (_paused)
                PauseOverlay(
                  level: widget.level,
                  onResume: _resume,
                  onRestart: _restart,
                  onHome: _home,
                  onSettings: () => showSettingsSheet(context),
                  onDebug: kDebugMode ? _showDebugPanel : null,
                ),
              if (_outcomeVisible && !playing)
                beforeResult(
                  won: _won,
                  finale: widget.level.number == 25,
                  child: _won
                      ? WinOverlay(
                          level: widget.level.number,
                          score: _session.score,
                          stars: _earnedStars,
                          reward: _reward ?? const Reward(),
                          finalLevel:
                              widget.level.number >= LevelCatalog.maximumLevel,
                          reducedMotion: settings.reducedMotion,
                          onNext: _next,
                          onReplay: _restart,
                        )
                      : FailOverlay(
                          session: _session,
                          petals: progress.currency,
                          reducedMotion: settings.reducedMotion,
                          onContinue: _session.continueUsed
                              ? null
                              : _continueRun,
                          onRetry: _restart,
                          onHome: _home,
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  BoosterType? _boosterLesson(PlayerProgress progress) {
    if (_lessonDismissed || _session.inputLocked) return null;
    if (widget.level.number == 1 &&
        _session.placements == 0 &&
        _session.board.stones.isNotEmpty &&
        progress.boosterCount(BoosterType.hammer) > 0) {
      return BoosterType.hammer;
    }
    if (widget.level.number == 2 &&
        _session.placements == 1 &&
        _session.board.stacks.keys.any(_session.canBrush) &&
        progress.boosterCount(BoosterType.brush) > 0) {
      return BoosterType.brush;
    }
    return null;
  }

  Widget _tutorial(
    BoosterType? active,
    BoosterType? lesson,
    double top,
    bool reducedMotion,
  ) {
    if (active != null) {
      final board = _session.board;
      final target = active == BoosterType.hammer
          ? board.stones.firstOrNull ?? board.stacks.keys.firstOrNull
          : board.stacks.keys.where(_session.canBrush).firstOrNull;
      if (target == null) return const SizedBox.shrink();
      final point = _game.board.targetPoint(target);
      return Stack(
        children: [
          Positioned(
            left: point.dx - 18,
            top: point.dy - 8,
            child: TapHand(reducedMotion: reducedMotion),
          ),
        ],
      );
    }
    final l10n = context.l10n;
    if (lesson != null) {
      return BoosterLesson(
        top: top,
        message: lesson == BoosterType.hammer
            ? l10n.teachHammer
            : l10n.teachBrush,
        onSkip: () => setState(() => _lessonDismissed = true),
      );
    }
    final first = widget.level.number == 1;
    return TutorialHint(
      key: ValueKey('hint-${_session.placements}'),
      message: !first
          ? l10n.placeMixedStack
          : _session.placements == 0
          ? l10n.tutorialDrag
          : l10n.tutorialMatch,
      top: top + 6,
      move: _game.suggestedMove,
      reducedMotion: reducedMotion,
    );
  }

  Widget _background({required bool reducedMotion, required Widget child}) {
    if (_game.hasPond) {
      return DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xFF073A9E),
          image: DecorationImage(
            image: AssetImage('assets/images/worlds/common/moonpond.png'),
            fit: BoxFit.fill,
          ),
        ),
        child: child,
      );
    }
    return DynamicWorldBackground(
      moonlit: _game.worldId == 'seed_garden',
      moonlitImage: 'assets/images/worlds/common/moonfalls.png',
      smallFireflies: false,
      world: widget.catalog.worldForLevel(widget.level.number),
      seed: widget.level.seed,
      reducedMotion: reducedMotion,
      progressionStage: chapterStage(widget.level.number),
      gloom: _game.gloom,
      child: child,
    );
  }

  void _useBooster(BoosterType type) {
    final progress = ref.read(progressProvider);
    if (progress.currentLevel < type.unlockLevel) return;
    if (progress.boosterCount(type) == 0) {
      showShopSheet(context);
      return;
    }
    if (type == BoosterType.shuffle) {
      _game.cancelTargeting();
      _game.useShuffle();
    } else {
      _game.toggleTargeting(type);
      if (_game.targeting.value == type && type == _boosterLesson(progress)) {
        setState(() => _lessonDismissed = true);
      }
    }
  }

  void _continueRun() {
    if (ref.read(progressProvider).currency < BoosterType.continuePrice) return;
    if (!_game.continueRun()) return;
    ref.read(progressProvider.notifier).spend(BoosterType.continuePrice);
    _report(AnalyticsEvent.continueUsed);
    setState(() => _outcomeVisible = false);
  }

  void _pause() {
    if (_paused || _session.status != GameSessionStatus.playing) return;
    _game.cancelTargeting();
    _game.pauseEngine();
    ref.read(audioManagerProvider).pauseAll();
    setState(() => _paused = true);
  }

  void _resume() {
    _game.resumeEngine();
    ref.read(audioManagerProvider).resumeAll();
    setState(() => _paused = false);
  }

  void _leave() {
    _acceptFailure();
    _reportEnd();
    // Pausing silences the whole app, not only this screen.
    if (_paused) ref.read(audioManagerProvider).resumeAll();
  }

  void _restart() {
    _leave();
    Navigator.pushReplacementNamed(
      context,
      GameScreen.routeName,
      arguments: widget.level.number,
    );
  }

  void _home() {
    _leave();
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  Future<void> _next() async {
    if (_isAdvancing) return;
    _isAdvancing = true;
    final number = widget.level.number;
    await showStory(
      context,
      ref,
      StoryBeats.after(number, ref.read(progressProvider).seenStories),
    );
    if (!mounted) return;
    if (number >= LevelCatalog.maximumLevel) return _home();
    await widget.catalog.ensureGeneratedThrough(
      number + 1,
      history: ref.read(saveGameRepositoryProvider).loadExperience(),
    );
    if (!mounted) return;

    void openNextLevel() {
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        GameScreen.routeName,
        arguments: number + 1,
      );
    }

    ref
        .read(adMobInterstitialServiceProvider)
        .advanceAfterLevel(
          level: number,
          mode: 'garden',
          onComplete: openNextLevel,
        );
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
      builder: (context) => GameplayDebugPanel(
        session: _session,
        game: _game,
        catalog: widget.catalog,
      ),
    );
  }
}
