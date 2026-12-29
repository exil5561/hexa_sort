import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app.dart';
import '../../core/ads/ad_mob_interstitial_service.dart';
import '../../core/analytics/analytics_service.dart';
import '../../core/audio/audio_manager.dart';
import '../../l10n/app_localizations.dart';
import '../intro/intro_screen.dart';
import '../progression/application/progress_controller.dart';
import 'color_tower_view.dart';
import 'tower_levels.dart';

/// The Colour Tower as one of the three games: every tower that is brought
/// down opens a slightly harder one.
class ColorTowerScreen extends ConsumerStatefulWidget {
  const ColorTowerScreen({super.key});
  static const routeName = '/tower';

  @override
  ConsumerState<ColorTowerScreen> createState() => _ColorTowerScreenState();
}

class _ColorTowerScreenState extends ConsumerState<ColorTowerScreen> {
  late final AudioManager _audio = ref.read(audioManagerProvider);
  late TowerLevel _level = _nextLevel;
  late var _tower = _level.build();
  bool _won = false;

  /// Every tower that is won opens the next one.
  TowerLevel get _nextLevel =>
      TowerLevel(ref.read(progressProvider).towerWins + 1);

  @override
  void initState() {
    super.initState();
    unawaited(_audio.playMusic('tower'));
    ref.read(adMobInterstitialServiceProvider).preloadForLevel(_level.number);
    _report(AnalyticsEvent.towerStart);
  }

  void _report(String event, [Map<String, Object> parameters = const {}]) => ref
      .read(analyticsProvider)
      .event(event, {'tower': _level.number, ...parameters});

  void _onResult({required bool won, required int petals}) {
    _won = won;
    ref.read(progressProvider.notifier).completeTower(won: won, petals: petals);
    _report(AnalyticsEvent.towerEnd, {'result': won ? 'won' : 'failed'});
  }

  void _finishRound(int _) {
    if (!_won) return _startRound();
    ref
        .read(adMobInterstitialServiceProvider)
        .advanceAfterLevel(
          level: _level.number,
          mode: 'tower',
          onComplete: _startRound,
        );
  }

  void _startRound() {
    if (!mounted) return;
    setState(() {
      _won = false;
      _level = _nextLevel;
      _tower = _level.build();
    });
    ref.read(adMobInterstitialServiceProvider).preloadForLevel(_level.number);
    _report(AnalyticsEvent.towerStart);
  }

  @override
  void dispose() {
    unawaited(_audio.playMusic('home'));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: ColorTowerView(
        key: ObjectKey(_tower),
        tower: _tower,
        level: _level,
        labels: ColorTowerLabels(
          title: '${l10n.tower} ${context.formatGameNumber(_level.number)}',
          goal: l10n.towerGoal,
          howTo: l10n.towerHow,
          turn: l10n.towerTurn,
          hurry: l10n.towerHurry,
          start: l10n.play,
          won: l10n.towerWon,
          timeUp: l10n.towerTime,
          again: l10n.tryAgain,
          next: l10n.nextLevel,
          leave: l10n.backToHome,
          boss: _level.boss ? l10n.boss : null,
          news: switch (_level.news) {
            null => null,
            TowerNews.ring => l10n.towerRing,
            TowerNews.stone => l10n.towerStone,
            TowerNews.clock => l10n.towerClock,
            TowerNews.boss => l10n.towerBoss,
            TowerNews.rainbow => l10n.towerRainbow,
            TowerNews.ice => l10n.towerIce,
          },
        ),
        onSound: (name) => unawaited(_audio.sfx(name, volume: .6)),
        onResult: _onResult,
        resultBuilder: (won, result) =>
            beforeResult(won: won, finale: _level.boss, child: result),
        onLeave: () => Navigator.pop(context),
        onDone: _finishRound,
      ),
    );
  }
}
