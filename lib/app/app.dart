import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ads/ad_mob_interstitial_service.dart';
import '../core/ads/ad_mob_privacy_service.dart';
import '../core/audio/audio_manager.dart';
import '../features/gameplay/data/level_catalog.dart';
import '../features/gameplay/presentation/game_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/level_map/presentation/level_map_screen.dart';
import '../features/settings/application/settings_controller.dart';
import '../l10n/app_localizations.dart';
import 'theme/bloom_theme.dart';

final audioManagerProvider = Provider<AudioManager>(
  (ref) =>
      throw UnimplementedError('AudioManager must be overridden at startup.'),
);

class HexaBloomApp extends ConsumerStatefulWidget {
  const HexaBloomApp({required this.catalog, super.key});

  final LevelCatalog catalog;

  @override
  ConsumerState<HexaBloomApp> createState() => _HexaBloomAppState();
}

class _HexaBloomAppState extends ConsumerState<HexaBloomApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_prepareAds());
    });
  }

  Future<void> _prepareAds() async {
    final canRequestAds = await ref
        .read(adMobPrivacyServiceProvider)
        .initialize();
    if (!mounted || !canRequestAds) return;

    // Preload only. Ads are never presented at launch; gameplay decides when
    // the natural level-completion break has been reached.
    ref.read(adMobInterstitialServiceProvider).loadInterstitial();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    ref
        .read(audioManagerProvider)
        .configure(music: settings.musicEnabled, sfx: settings.sfxEnabled);
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: BloomTheme.theme,
      locale: BloomLocales.fromTag(settings.localeTag),
      supportedLocales: BloomLocales.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeResolutionCallback: (locale, supportedLocales) =>
          BloomLocales.resolve(locale),
      home: HomeScreen(catalog: widget.catalog),
      onGenerateRoute: (settings) {
        if (settings.name == LevelMapScreen.routeName) {
          return _bloomRoute(LevelMapScreen(catalog: widget.catalog));
        }
        if (settings.name == GameScreen.routeName) {
          final level = settings.arguments as int? ?? 1;
          return _bloomRoute(
            GameScreen(
              level: widget.catalog.byNumber(level),
              catalog: widget.catalog,
            ),
          );
        }
        return null;
      },
    );
  }

  PageRoute<void> _bloomRoute(Widget child) => PageRouteBuilder<void>(
    pageBuilder: (_, animation, secondaryAnimation) => child,
    transitionDuration: const Duration(milliseconds: 420),
    transitionsBuilder: (_, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, .035),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
  );
}
