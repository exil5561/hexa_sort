import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

class HexaBloomApp extends ConsumerWidget {
  const HexaBloomApp({required this.catalog, super.key});

  final LevelCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      home: HomeScreen(catalog: catalog),
      onGenerateRoute: (settings) {
        if (settings.name == LevelMapScreen.routeName) {
          return _bloomRoute(LevelMapScreen(catalog: catalog));
        }
        if (settings.name == GameScreen.routeName) {
          final level = settings.arguments as int? ?? 1;
          return _bloomRoute(
            GameScreen(level: catalog.byNumber(level), catalog: catalog),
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
