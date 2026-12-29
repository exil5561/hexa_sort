import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'daily_translations.dart';
import 'journey_translations.dart';

class BloomLocaleOption {
  const BloomLocaleOption(this.tag, this.locale, this.nativeName);

  final String tag;
  final Locale locale;
  final String nativeName;
}

abstract final class BloomLocales {
  static const systemTag = 'system';

  static const options = <BloomLocaleOption>[
    BloomLocaleOption('en', Locale('en'), 'English'),
    BloomLocaleOption('tr', Locale('tr'), 'Türkçe'),
    BloomLocaleOption('de', Locale('de'), 'Deutsch'),
    BloomLocaleOption('fr', Locale('fr'), 'Français'),
    BloomLocaleOption('es', Locale('es'), 'Español'),
    BloomLocaleOption('pt', Locale('pt'), 'Português'),
    BloomLocaleOption('it', Locale('it'), 'Italiano'),
    BloomLocaleOption('nl', Locale('nl'), 'Nederlands'),
    BloomLocaleOption('pl', Locale('pl'), 'Polski'),
    BloomLocaleOption('sv', Locale('sv'), 'Svenska'),
    BloomLocaleOption('nb', Locale('nb'), 'Norsk bokmål'),
    BloomLocaleOption('da', Locale('da'), 'Dansk'),
    BloomLocaleOption('fi', Locale('fi'), 'Suomi'),
    BloomLocaleOption('cs', Locale('cs'), 'Čeština'),
    BloomLocaleOption('ru', Locale('ru'), 'Русский'),
    BloomLocaleOption('ja', Locale('ja'), '日本語'),
    BloomLocaleOption('ko', Locale('ko'), '한국어'),
    BloomLocaleOption(
      'zh-Hans',
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '简体中文',
    ),
    BloomLocaleOption(
      'zh-Hant',
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      '繁體中文',
    ),
    BloomLocaleOption('ar', Locale('ar'), 'العربية'),
    BloomLocaleOption('hi', Locale('hi'), 'हिन्दी'),
  ];

  static List<Locale> get supportedLocales =>
      List.unmodifiable(options.map((option) => option.locale));

  static Locale? fromTag(String tag) {
    if (tag == systemTag) return null;
    for (final option in options) {
      if (option.tag == tag) return option.locale;
    }
    return null;
  }

  static String tagOf(Locale locale) {
    if (locale.languageCode == 'zh') {
      return locale.scriptCode == 'Hant' ? 'zh-Hant' : 'zh-Hans';
    }
    return locale.languageCode;
  }

  static String nativeName(String tag, String systemLabel) {
    if (tag == systemTag) return systemLabel;
    for (final option in options) {
      if (option.tag == tag) return option.nativeName;
    }
    return systemLabel;
  }

  static Locale resolve(Locale? requested) {
    if (requested == null) return const Locale('en');
    final requestedTag = tagOf(requested);
    for (final option in options) {
      if (option.tag == requestedTag) return option.locale;
    }
    for (final option in options) {
      if (option.locale.languageCode == requested.languageCode) {
        return option.locale;
      }
    }
    return const Locale('en');
  }
}

class AppLocalizations {
  AppLocalizations(Locale locale) : locale = BloomLocales.resolve(locale);

  final Locale locale;

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static AppLocalizations of(BuildContext context) {
    final value = Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(value != null, 'AppLocalizations is not available in this context.');
    return value!;
  }

  String get localeTag => BloomLocales.tagOf(locale);

  String _text(String key) {
    final localized = _translations[localeTag];
    assert(localized != null, 'Missing locale table for $localeTag.');
    return localized?[key] ??
        journeyTranslations[localeTag]?[key] ??
        dailyTranslations[localeTag]?[key] ??
        _translations['en']![key] ??
        journeyTranslations['en']![key] ??
        dailyTranslations['en']![key] ??
        key;
  }

  String _replace(String key, Map<String, String> values) {
    var result = _text(key);
    for (final entry in values.entries) {
      result = result.replaceAll('{${entry.key}}', entry.value);
    }
    return result;
  }

  String get appTitle => _text('appTitle');
  String get tagline => _text('tagline');
  String get dailyReward => _text('dailyReward');
  String get settings => _text('settings');
  String get play => _text('play');
  String get map => _text('map');
  String get locked => _text('locked');
  String get themes => _text('themes');
  String get dailyRewardTitle => _text('dailyRewardTitle');
  String dailyRewardMessage(String amount) =>
      _replace('dailyRewardMessage', {'amount': amount});
  String get collect => _text('collect');
  String get skyGarden => _text('skyGarden');
  String get themeMessage => _text('themeMessage');
  String get lovely => _text('lovely');
  String level(String number) => _replace('level', {'number': number});
  String get closeSettings => _text('closeSettings');
  String get music => _text('music');
  String get soundEffects => _text('soundEffects');
  String get vibration => _text('vibration');
  String get reducedMotion => _text('reducedMotion');
  String get highContrast => _text('highContrast');
  String get language => _text('language');
  String get systemLanguage => _text('systemLanguage');
  String get chooseLanguage => _text('chooseLanguage');
  String get privacyChoices => _text('privacyChoices');
  String get privacyPolicy => _text('privacyPolicy');
  String get developerResetProgress => _text('developerResetProgress');
  String get backToHome => _text('backToHome');
  String get pauseGame => _text('pauseGame');
  String get score => _text('score');
  String get comboNice => _text('comboNice');
  String get comboGreat => _text('comboGreat');
  String get comboAmazing => _text('comboAmazing');
  String get comboBloomBlast => _text('comboBloomBlast');
  String combo(String label, String count) =>
      _replace('combo', {'label': label, 'count': count});
  String get tutorialDrag => _text('tutorialDrag');
  String get tutorialMatch => _text('tutorialMatch');
  String get teachHammer => _text('teachHammer');
  String get teachBrush => _text('teachBrush');
  String get placeMixedStack => _text('placeMixedStack');
  String get gardenPaused => _text('gardenPaused');
  String get resume => _text('resume');
  String get restartLevel => _text('restartLevel');
  String get audioAccessibilitySettings => _text('audioAccessibilitySettings');
  String get returnHome => _text('returnHome');
  String get gardenInBloom => _text('gardenInBloom');
  String get almostThere => _text('almostThere');
  String levelComplete(String number) =>
      _replace('levelComplete', {'number': number});
  String get gardenFilled => _text('gardenFilled');
  String scoreValue(String score) => _replace('scoreValue', {'score': score});
  String get backToGarden => _text('backToGarden');
  String get nextLevel => _text('nextLevel');
  String get tryAgain => _text('tryAgain');
  String get replayLevel => _text('replayLevel');
  String get pipSemanticLabel => _text('pipSemanticLabel');

  String get tapToSkip => _text('tapToSkip');
  String get watchIntro => _text('watchIntro');
  String get aboutUs => _text('aboutUs');
  String get aboutStudio => _text('aboutStudio');
  String get otherProducts => _text('otherProducts');
  String get liquidSortDescription => _text('liquidSortDescription');
  String get esimstepDescription => _text('esimstepDescription');
  String get vonuqDescription => _text('vonuqDescription');
  String get icbcDescription => _text('icbcDescription');
  String get sendFastMailDescription => _text('sendFastMailDescription');
  String get adventure => _text('adventure');
  String get runHint => _text('runHint');
  String get moonName => _text('moonName');
  String get moonBonus => _text('moonBonus');
  String moonMission(String n) => _replace('moonMission', {'n': n});
  String get moonJump => _text('moonJump');
  String get moonFriend => _text('moonFriend');
  String get moonCrab => _text('moonCrab');
  String get moonFly => _text('moonFly');
  String get moonAttack => _text('moonAttack');
  String get moonStay => _text('moonStay');
  String get moonFollow => _text('moonFollow');
  String get moonWon => _text('moonWon');
  String get moonRest => _text('moonRest');
  String get moonMore => _text('moonMore');
  String get homeGarden => _text('homeGarden');
  String get homeAdventure => _text('homeAdventure');
  String get homeTower => _text('homeTower');
  String get homeShop => _text('homeShop');
  String get adventureBoss => _text('adventureBoss');
  String get tower => _text('tower');
  String get towerGoal => _text('towerGoal');
  String get towerHow => _text('towerHow');
  String get towerTurn => _text('towerTurn');
  String get towerHurry => _text('towerHurry');
  String get towerWon => _text('towerWon');
  String get towerTime => _text('towerTime');
  String get towerRing => _text('towerRing');
  String get towerStone => _text('towerStone');
  String get towerClock => _text('towerClock');
  String get towerBoss => _text('towerBoss');
  String get towerRainbow => _text('towerRainbow');
  String get towerIce => _text('towerIce');
  String get shop => _text('shop');
  String get dailyQuests => _text('dailyQuests');
  String get questsHint => _text('questsHint');
  String get questsReady => _text('questsReady');
  String questName(String kind) => _text('quest_$kind');
  String get pipsGarden => _text('pipsGarden');
  String get decorate => _text('decorate');
  String get gardenHint => _text('gardenHint');
  String get putOut => _text('putOut');
  String get putAway => _text('putAway');
  String decorName(String decor) => _text('decor_$decor');
  String get continueRun => _text('continueRun');
  String get continueHint => _text('continueHint');
  String get hard => _text('hard');
  String get boss => _text('boss');
  String get goals => _text('goals');
  String get goalClear => _text('goalClear');
  String get goalColor => _text('goalColor');
  String get goalChain => _text('goalChain');
  String get goalBlooms => _text('goalBlooms');

  /// Name of the booster stored under [saveKey] ('colorBrush' reads 'brush').
  String boosterName(String saveKey) => _text(_boosterKey(saveKey));
  String boosterHint(String saveKey) => _text('${_boosterKey(saveKey)}Hint');
  static String _boosterKey(String saveKey) =>
      saveKey == 'colorBrush' ? 'brush' : saveKey;

  String unlocksAt(String number) => _replace('unlocksAt', {'number': number});
  String worldName(String worldId) => _text('world_$worldId');
  String gardenStage(int stage) => _text('stage${stage.clamp(0, 4)}');
  String nextStage(String number) => _replace('nextStage', {'number': number});
  String get gardenComplete => _text('gardenComplete');
  String get comeBackTomorrow => _text('comeBackTomorrow');
  String dayNumber(String number) => _replace('dayN', {'number': number});
  String get notEnough => _text('notEnough');
  String get tapToContinue => _text('tapToContinue');
  String chapter(String number) => _replace('chapter', {'number': number});
  String storyLine(String key) => _text(key);

  String levelName(int levelNumber) => switch (levelNumber) {
    1 => _text('levelName1'),
    2 => _text('levelName2'),
    3 => _text('levelName3'),
    4 => _text('levelName4'),
    5 => _text('levelName5'),
    _ => level(levelNumber.toString()),
  };

  @visibleForTesting
  static List<String> debugMissingKeys(Locale locale) {
    final tag = BloomLocales.tagOf(BloomLocales.resolve(locale));
    final englishKeys = _translations['en']!.keys.toSet();
    final localeKeys = _translations[tag]?.keys.toSet() ?? const <String>{};
    final journeyKeys = journeyTranslations['en']!.keys.toSet().difference(
      journeyTranslations[tag]?.keys.toSet() ?? const <String>{},
    );
    final dailyKeys = dailyTranslations['en']!.keys.toSet().difference(
      dailyTranslations[tag]?.keys.toSet() ?? const <String>{},
    );
    return [...englishKeys.difference(localeKeys), ...journeyKeys, ...dailyKeys]
      ..sort();
  }
}

extension AppLocalizationBuildContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String formatGameNumber(int value) =>
      MaterialLocalizations.of(this).formatDecimal(value);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => BloomLocales.options.any(
    (option) => BloomLocales.tagOf(option.locale) == BloomLocales.tagOf(locale),
  );

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

const _englishTranslations = <String, String>{
  'appTitle': 'Hexa Bloom',
  'tagline': 'SORT • MERGE • BLOOM',
  'dailyReward': 'Daily reward',
  'settings': 'Settings',
  'play': 'PLAY',
  'map': 'Map',
  'locked': 'Locked',
  'themes': 'Themes',
  'dailyRewardTitle': 'A little sunshine!',
  'dailyRewardMessage': 'Collect {amount} petals for today.',
  'collect': 'Collect',
  'skyGarden': 'Sky Garden',
  'themeMessage':
      'Your first magical garden theme is equipped. More gardens bloom as you progress.',
  'lovely': 'Lovely!',
  'level': 'Level {number}',
  'closeSettings': 'Close settings',
  'music': 'Music',
  'soundEffects': 'Sound effects',
  'vibration': 'Vibration',
  'reducedMotion': 'Reduced motion',
  'highContrast': 'High contrast',
  'language': 'Language',
  'systemLanguage': 'System language',
  'chooseLanguage': 'Choose language',
  'privacyChoices': 'Privacy choices',
  'developerResetProgress': 'Developer: reset progress',
  'backToHome': 'Back to home',
  'pauseGame': 'Pause game',
  'score': 'SCORE',
  'comboNice': 'Nice!',
  'comboGreat': 'Great!',
  'comboAmazing': 'Amazing!',
  'comboBloomBlast': 'Bloom Blast!',
  'combo': '{label}  ×{count}',
  'tutorialDrag': 'Drag a stack onto the garden.',
  'tutorialMatch': 'Place its matching color beside it.',
  'gardenPaused': 'Garden paused',
  'resume': 'Resume',
  'restartLevel': 'Restart level',
  'audioAccessibilitySettings': 'Audio and accessibility settings',
  'returnHome': 'Return home',
  'gardenInBloom': 'Garden in bloom!',
  'almostThere': 'Almost there!',
  'levelComplete': 'Level {number} complete',
  'gardenFilled': 'The garden filled up',
  'scoreValue': 'Score  {score}',
  'backToGarden': 'Back to garden',
  'nextLevel': 'Next level',
  'tryAgain': 'Try again',
  'replayLevel': 'Replay level',
  'pipSemanticLabel': 'Pip, the floating seed guide',
  'levelName1': 'First Bloom',
  'levelName2': 'Cloud Pair',
  'levelName3': 'Petal Chain',
  'levelName4': 'Garden Gate',
  'levelName5': 'Sky Festival',
};

final _translations = <String, Map<String, String>>{
  'en': _englishTranslations,
  'tr': {
    ..._englishTranslations,
    'tagline': 'SIRALA • BİRLEŞTİR • ÇİÇEK AÇ',
    'dailyReward': 'Günlük ödül',
    'settings': 'Ayarlar',
    'play': 'OYNA',
    'map': 'Harita',
    'locked': 'Kilitli',
    'themes': 'Temalar',
    'dailyRewardTitle': 'Biraz güneş ışığı!',
    'dailyRewardMessage': 'Bugün için {amount} taç yaprak topla.',
    'collect': 'Topla',
    'skyGarden': 'Gökyüzü Bahçesi',
    'themeMessage':
        'İlk büyülü bahçe teman kuşanıldı. İlerledikçe daha fazla bahçe çiçek açar.',
    'lovely': 'Harika!',
    'level': 'Seviye {number}',
    'closeSettings': 'Ayarları kapat',
    'music': 'Müzik',
    'soundEffects': 'Ses efektleri',
    'vibration': 'Titreşim',
    'reducedMotion': 'Azaltılmış hareket',
    'highContrast': 'Yüksek kontrast',
    'language': 'Dil',
    'systemLanguage': 'Sistem dili',
    'chooseLanguage': 'Dil seç',
    'privacyChoices': 'Gizlilik seçenekleri',
    'developerResetProgress': 'Geliştirici: ilerlemeyi sıfırla',
    'backToHome': 'Ana ekrana dön',
    'pauseGame': 'Oyunu duraklat',
    'score': 'PUAN',
    'comboNice': 'Güzel!',
    'comboGreat': 'Harika!',
    'comboAmazing': 'Muhteşem!',
    'comboBloomBlast': 'Çiçek Patlaması!',
    'tutorialDrag': 'Bir yığını bahçeye sürükle.',
    'tutorialMatch': 'Eşleşen rengi yanına yerleştir.',
    'gardenPaused': 'Bahçe duraklatıldı',
    'resume': 'Devam et',
    'restartLevel': 'Seviyeyi yeniden başlat',
    'audioAccessibilitySettings': 'Ses ve erişilebilirlik ayarları',
    'returnHome': 'Ana ekrana dön',
    'gardenInBloom': 'Bahçe çiçek açtı!',
    'almostThere': 'Neredeyse oldu!',
    'levelComplete': 'Seviye {number} tamamlandı',
    'gardenFilled': 'Bahçe tamamen doldu',
    'scoreValue': 'Puan  {score}',
    'backToGarden': 'Bahçeye dön',
    'nextLevel': 'Sonraki seviye',
    'tryAgain': 'Tekrar dene',
    'replayLevel': 'Seviyeyi tekrar oyna',
    'pipSemanticLabel': 'Uçan tohum rehberi Pip',
    'levelName1': 'İlk Çiçek',
    'levelName2': 'Bulut Çifti',
    'levelName3': 'Taç Yaprak Zinciri',
    'levelName4': 'Bahçe Kapısı',
    'levelName5': 'Gökyüzü Festivali',
  },
  'de': {
    ..._englishTranslations,
    'tagline': 'SORTIEREN • VEREINEN • ERBLÜHEN',
    'dailyReward': 'Tägliche Belohnung',
    'settings': 'Einstellungen',
    'play': 'SPIELEN',
    'map': 'Karte',
    'locked': 'Gesperrt',
    'themes': 'Themen',
    'dailyRewardTitle': 'Ein wenig Sonnenschein!',
    'dailyRewardMessage': 'Sammle heute {amount} Blütenblätter.',
    'collect': 'Einsammeln',
    'skyGarden': 'Himmelsgarten',
    'themeMessage':
        'Dein erstes magisches Gartenthema ist aktiv. Mit deinem Fortschritt erblühen weitere Gärten.',
    'lovely': 'Wunderschön!',
    'level': 'Level {number}',
    'closeSettings': 'Einstellungen schließen',
    'music': 'Musik',
    'soundEffects': 'Soundeffekte',
    'vibration': 'Vibration',
    'reducedMotion': 'Bewegungen reduzieren',
    'highContrast': 'Hoher Kontrast',
    'language': 'Sprache',
    'systemLanguage': 'Systemsprache',
    'chooseLanguage': 'Sprache auswählen',
    'developerResetProgress': 'Entwickler: Fortschritt zurücksetzen',
    'backToHome': 'Zur Startseite',
    'pauseGame': 'Spiel pausieren',
    'score': 'PUNKTE',
    'comboNice': 'Schön!',
    'comboGreat': 'Großartig!',
    'comboAmazing': 'Unglaublich!',
    'comboBloomBlast': 'Blütenexplosion!',
    'tutorialDrag': 'Ziehe einen Stapel in den Garten.',
    'tutorialMatch': 'Lege die passende Farbe daneben.',
    'gardenPaused': 'Garten pausiert',
    'resume': 'Fortsetzen',
    'restartLevel': 'Level neu starten',
    'audioAccessibilitySettings': 'Audio- und Bedienungshilfen',
    'returnHome': 'Zur Startseite',
    'gardenInBloom': 'Der Garten blüht!',
    'almostThere': 'Fast geschafft!',
    'levelComplete': 'Level {number} abgeschlossen',
    'gardenFilled': 'Der Garten ist voll',
    'scoreValue': 'Punkte  {score}',
    'backToGarden': 'Zurück zum Garten',
    'nextLevel': 'Nächstes Level',
    'tryAgain': 'Erneut versuchen',
    'replayLevel': 'Level wiederholen',
    'pipSemanticLabel': 'Pip, der schwebende Samenführer',
    'levelName1': 'Erste Blüte',
    'levelName2': 'Wolkenpaar',
    'levelName3': 'Blütenkette',
    'levelName4': 'Gartentor',
    'levelName5': 'Himmelsfest',
  },
  'fr': {
    ..._englishTranslations,
    'tagline': 'TRIER • FUSIONNER • FLEURIR',
    'dailyReward': 'Récompense quotidienne',
    'settings': 'Paramètres',
    'play': 'JOUER',
    'map': 'Carte',
    'locked': 'Verrouillé',
    'themes': 'Thèmes',
    'dailyRewardTitle': 'Un peu de soleil !',
    'dailyRewardMessage': 'Ramassez {amount} pétales aujourd’hui.',
    'collect': 'Ramasser',
    'skyGarden': 'Jardin céleste',
    'themeMessage':
        'Votre premier jardin magique est équipé. D’autres jardins fleuriront au fil de votre progression.',
    'lovely': 'Adorable !',
    'level': 'Niveau {number}',
    'closeSettings': 'Fermer les paramètres',
    'music': 'Musique',
    'soundEffects': 'Effets sonores',
    'vibration': 'Vibrations',
    'reducedMotion': 'Animations réduites',
    'highContrast': 'Contraste élevé',
    'language': 'Langue',
    'systemLanguage': 'Langue du système',
    'chooseLanguage': 'Choisir la langue',
    'developerResetProgress': 'Développeur : réinitialiser la progression',
    'backToHome': 'Retour à l’accueil',
    'pauseGame': 'Mettre le jeu en pause',
    'score': 'SCORE',
    'comboNice': 'Joli !',
    'comboGreat': 'Super !',
    'comboAmazing': 'Incroyable !',
    'comboBloomBlast': 'Explosion florale !',
    'tutorialDrag': 'Faites glisser une pile dans le jardin.',
    'tutorialMatch': 'Placez la couleur assortie à côté.',
    'gardenPaused': 'Jardin en pause',
    'resume': 'Reprendre',
    'restartLevel': 'Recommencer le niveau',
    'audioAccessibilitySettings': 'Audio et accessibilité',
    'returnHome': 'Retour à l’accueil',
    'gardenInBloom': 'Le jardin est en fleurs !',
    'almostThere': 'Vous y êtes presque !',
    'levelComplete': 'Niveau {number} terminé',
    'gardenFilled': 'Le jardin est plein',
    'scoreValue': 'Score  {score}',
    'backToGarden': 'Retour au jardin',
    'nextLevel': 'Niveau suivant',
    'tryAgain': 'Réessayer',
    'replayLevel': 'Rejouer le niveau',
    'pipSemanticLabel': 'Pip, le guide graine flottant',
    'levelName1': 'Première floraison',
    'levelName2': 'Duo de nuages',
    'levelName3': 'Chaîne de pétales',
    'levelName4': 'Porte du jardin',
    'levelName5': 'Festival céleste',
  },
  'es': {
    ..._englishTranslations,
    'tagline': 'ORDENA • COMBINA • FLORECE',
    'dailyReward': 'Recompensa diaria',
    'settings': 'Ajustes',
    'play': 'JUGAR',
    'map': 'Mapa',
    'locked': 'Bloqueado',
    'themes': 'Temas',
    'dailyRewardTitle': '¡Un poco de sol!',
    'dailyRewardMessage': 'Recoge {amount} pétalos hoy.',
    'collect': 'Recoger',
    'skyGarden': 'Jardín celeste',
    'themeMessage':
        'Tu primer jardín mágico está equipado. Florecerán más jardines a medida que avances.',
    'lovely': '¡Qué bonito!',
    'level': 'Nivel {number}',
    'closeSettings': 'Cerrar ajustes',
    'music': 'Música',
    'soundEffects': 'Efectos de sonido',
    'vibration': 'Vibración',
    'reducedMotion': 'Movimiento reducido',
    'highContrast': 'Contraste alto',
    'language': 'Idioma',
    'systemLanguage': 'Idioma del sistema',
    'chooseLanguage': 'Elegir idioma',
    'developerResetProgress': 'Desarrollador: reiniciar progreso',
    'backToHome': 'Volver al inicio',
    'pauseGame': 'Pausar juego',
    'score': 'PUNTOS',
    'comboNice': '¡Bien!',
    'comboGreat': '¡Genial!',
    'comboAmazing': '¡Increíble!',
    'comboBloomBlast': '¡Explosión floral!',
    'tutorialDrag': 'Arrastra una pila al jardín.',
    'tutorialMatch': 'Coloca el color igual a su lado.',
    'gardenPaused': 'Jardín en pausa',
    'resume': 'Continuar',
    'restartLevel': 'Reiniciar nivel',
    'audioAccessibilitySettings': 'Audio y accesibilidad',
    'returnHome': 'Volver al inicio',
    'gardenInBloom': '¡El jardín floreció!',
    'almostThere': '¡Ya casi está!',
    'levelComplete': 'Nivel {number} completado',
    'gardenFilled': 'El jardín se llenó',
    'scoreValue': 'Puntos  {score}',
    'backToGarden': 'Volver al jardín',
    'nextLevel': 'Siguiente nivel',
    'tryAgain': 'Intentar de nuevo',
    'replayLevel': 'Repetir nivel',
    'pipSemanticLabel': 'Pip, la semilla guía flotante',
    'levelName1': 'Primera flor',
    'levelName2': 'Pareja de nubes',
    'levelName3': 'Cadena de pétalos',
    'levelName4': 'Puerta del jardín',
    'levelName5': 'Festival celeste',
  },
  'pt': {
    ..._englishTranslations,
    'tagline': 'ORDENE • COMBINE • FLORESÇA',
    'dailyReward': 'Recompensa diária',
    'settings': 'Definições',
    'play': 'JOGAR',
    'map': 'Mapa',
    'locked': 'Bloqueado',
    'themes': 'Temas',
    'dailyRewardTitle': 'Um pouco de sol!',
    'dailyRewardMessage': 'Recolha {amount} pétalas hoje.',
    'collect': 'Recolher',
    'skyGarden': 'Jardim Celeste',
    'themeMessage':
        'O seu primeiro jardim mágico está equipado. Mais jardins florescem à medida que avança.',
    'lovely': 'Adorável!',
    'level': 'Nível {number}',
    'closeSettings': 'Fechar definições',
    'music': 'Música',
    'soundEffects': 'Efeitos sonoros',
    'vibration': 'Vibração',
    'reducedMotion': 'Movimento reduzido',
    'highContrast': 'Alto contraste',
    'language': 'Idioma',
    'systemLanguage': 'Idioma do sistema',
    'chooseLanguage': 'Escolher idioma',
    'developerResetProgress': 'Programador: repor progresso',
    'backToHome': 'Voltar ao início',
    'pauseGame': 'Pausar jogo',
    'score': 'PONTOS',
    'comboNice': 'Boa!',
    'comboGreat': 'Excelente!',
    'comboAmazing': 'Incrível!',
    'comboBloomBlast': 'Explosão floral!',
    'tutorialDrag': 'Arraste uma pilha para o jardim.',
    'tutorialMatch': 'Coloque a cor igual ao lado.',
    'gardenPaused': 'Jardim em pausa',
    'resume': 'Continuar',
    'restartLevel': 'Reiniciar nível',
    'audioAccessibilitySettings': 'Áudio e acessibilidade',
    'returnHome': 'Voltar ao início',
    'gardenInBloom': 'O jardim floresceu!',
    'almostThere': 'Quase lá!',
    'levelComplete': 'Nível {number} concluído',
    'gardenFilled': 'O jardim ficou cheio',
    'scoreValue': 'Pontos  {score}',
    'backToGarden': 'Voltar ao jardim',
    'nextLevel': 'Nível seguinte',
    'tryAgain': 'Tentar novamente',
    'replayLevel': 'Repetir nível',
    'pipSemanticLabel': 'Pip, a semente guia flutuante',
    'levelName1': 'Primeira Flor',
    'levelName2': 'Par de Nuvens',
    'levelName3': 'Corrente de Pétalas',
    'levelName4': 'Portão do Jardim',
    'levelName5': 'Festival Celeste',
  },
  'it': {
    ..._englishTranslations,
    'tagline': 'ORDINA • UNISCI • FIORISCI',
    'dailyReward': 'Ricompensa giornaliera',
    'settings': 'Impostazioni',
    'play': 'GIOCA',
    'map': 'Mappa',
    'locked': 'Bloccato',
    'themes': 'Temi',
    'dailyRewardTitle': 'Un po’ di sole!',
    'dailyRewardMessage': 'Raccogli {amount} petali oggi.',
    'collect': 'Raccogli',
    'skyGarden': 'Giardino Celeste',
    'themeMessage':
        'Il tuo primo giardino magico è attivo. Altri giardini fioriranno mentre avanzi.',
    'lovely': 'Che meraviglia!',
    'level': 'Livello {number}',
    'closeSettings': 'Chiudi impostazioni',
    'music': 'Musica',
    'soundEffects': 'Effetti sonori',
    'vibration': 'Vibrazione',
    'reducedMotion': 'Movimento ridotto',
    'highContrast': 'Contrasto elevato',
    'language': 'Lingua',
    'systemLanguage': 'Lingua di sistema',
    'chooseLanguage': 'Scegli la lingua',
    'developerResetProgress': 'Sviluppatore: azzera progressi',
    'backToHome': 'Torna alla home',
    'pauseGame': 'Metti in pausa',
    'score': 'PUNTI',
    'comboNice': 'Bene!',
    'comboGreat': 'Fantastico!',
    'comboAmazing': 'Incredibile!',
    'comboBloomBlast': 'Esplosione floreale!',
    'tutorialDrag': 'Trascina una pila nel giardino.',
    'tutorialMatch': 'Metti accanto il colore corrispondente.',
    'gardenPaused': 'Giardino in pausa',
    'resume': 'Riprendi',
    'restartLevel': 'Ricomincia il livello',
    'audioAccessibilitySettings': 'Audio e accessibilità',
    'returnHome': 'Torna alla home',
    'gardenInBloom': 'Il giardino è in fiore!',
    'almostThere': 'Ci sei quasi!',
    'levelComplete': 'Livello {number} completato',
    'gardenFilled': 'Il giardino è pieno',
    'scoreValue': 'Punti  {score}',
    'backToGarden': 'Torna al giardino',
    'nextLevel': 'Livello successivo',
    'tryAgain': 'Riprova',
    'replayLevel': 'Rigioca il livello',
    'pipSemanticLabel': 'Pip, il seme guida fluttuante',
    'levelName1': 'Prima Fioritura',
    'levelName2': 'Coppia di Nuvole',
    'levelName3': 'Catena di Petali',
    'levelName4': 'Cancello del Giardino',
    'levelName5': 'Festival Celeste',
  },
  'nl': {
    ..._englishTranslations,
    'tagline': 'SORTEER • VOEG SAMEN • BLOEI',
    'dailyReward': 'Dagelijkse beloning',
    'settings': 'Instellingen',
    'play': 'SPELEN',
    'map': 'Kaart',
    'locked': 'Vergrendeld',
    'themes': 'Thema’s',
    'dailyRewardTitle': 'Een beetje zonneschijn!',
    'dailyRewardMessage': 'Verzamel vandaag {amount} bloemblaadjes.',
    'collect': 'Verzamelen',
    'skyGarden': 'Luchttuin',
    'themeMessage':
        'Je eerste magische tuin is actief. Meer tuinen bloeien terwijl je verder speelt.',
    'lovely': 'Prachtig!',
    'level': 'Level {number}',
    'closeSettings': 'Instellingen sluiten',
    'music': 'Muziek',
    'soundEffects': 'Geluidseffecten',
    'vibration': 'Trillen',
    'reducedMotion': 'Minder beweging',
    'highContrast': 'Hoog contrast',
    'language': 'Taal',
    'systemLanguage': 'Systeemtaal',
    'chooseLanguage': 'Taal kiezen',
    'developerResetProgress': 'Ontwikkelaar: voortgang wissen',
    'backToHome': 'Terug naar start',
    'pauseGame': 'Spel pauzeren',
    'score': 'SCORE',
    'comboNice': 'Mooi!',
    'comboGreat': 'Geweldig!',
    'comboAmazing': 'Ongelooflijk!',
    'comboBloomBlast': 'Bloemenknal!',
    'tutorialDrag': 'Sleep een stapel naar de tuin.',
    'tutorialMatch': 'Plaats de passende kleur ernaast.',
    'gardenPaused': 'Tuin gepauzeerd',
    'resume': 'Doorgaan',
    'restartLevel': 'Level opnieuw starten',
    'audioAccessibilitySettings': 'Audio en toegankelijkheid',
    'returnHome': 'Terug naar start',
    'gardenInBloom': 'De tuin staat in bloei!',
    'almostThere': 'Bijna gelukt!',
    'levelComplete': 'Level {number} voltooid',
    'gardenFilled': 'De tuin is vol',
    'scoreValue': 'Score  {score}',
    'backToGarden': 'Terug naar de tuin',
    'nextLevel': 'Volgend level',
    'tryAgain': 'Opnieuw proberen',
    'replayLevel': 'Level opnieuw spelen',
    'pipSemanticLabel': 'Pip, de zwevende zaadgids',
    'levelName1': 'Eerste Bloei',
    'levelName2': 'Wolkenpaar',
    'levelName3': 'Bloemblaadjesketen',
    'levelName4': 'Tuinpoort',
    'levelName5': 'Luchtfestival',
  },
  'pl': {
    ..._englishTranslations,
    'tagline': 'SORTUJ • ŁĄCZ • ROZKWITAJ',
    'dailyReward': 'Codzienna nagroda',
    'settings': 'Ustawienia',
    'play': 'GRAJ',
    'map': 'Mapa',
    'locked': 'Zablokowane',
    'themes': 'Motywy',
    'dailyRewardTitle': 'Trochę słońca!',
    'dailyRewardMessage': 'Zbierz dziś {amount} płatków.',
    'collect': 'Odbierz',
    'skyGarden': 'Podniebny Ogród',
    'themeMessage':
        'Twój pierwszy magiczny ogród jest aktywny. Kolejne ogrody rozkwitną wraz z postępem.',
    'lovely': 'Pięknie!',
    'level': 'Poziom {number}',
    'closeSettings': 'Zamknij ustawienia',
    'music': 'Muzyka',
    'soundEffects': 'Efekty dźwiękowe',
    'vibration': 'Wibracje',
    'reducedMotion': 'Ograniczony ruch',
    'highContrast': 'Wysoki kontrast',
    'language': 'Język',
    'systemLanguage': 'Język systemu',
    'chooseLanguage': 'Wybierz język',
    'developerResetProgress': 'Deweloper: wyzeruj postęp',
    'backToHome': 'Wróć do ekranu głównego',
    'pauseGame': 'Wstrzymaj grę',
    'score': 'WYNIK',
    'comboNice': 'Ładnie!',
    'comboGreat': 'Świetnie!',
    'comboAmazing': 'Niesamowicie!',
    'comboBloomBlast': 'Kwiatowy wybuch!',
    'tutorialDrag': 'Przeciągnij stos do ogrodu.',
    'tutorialMatch': 'Połóż obok pasujący kolor.',
    'gardenPaused': 'Ogród wstrzymany',
    'resume': 'Wznów',
    'restartLevel': 'Uruchom poziom ponownie',
    'audioAccessibilitySettings': 'Dźwięk i ułatwienia dostępu',
    'returnHome': 'Wróć do ekranu głównego',
    'gardenInBloom': 'Ogród rozkwitł!',
    'almostThere': 'Już prawie!',
    'levelComplete': 'Poziom {number} ukończony',
    'gardenFilled': 'Ogród się zapełnił',
    'scoreValue': 'Wynik  {score}',
    'backToGarden': 'Wróć do ogrodu',
    'nextLevel': 'Następny poziom',
    'tryAgain': 'Spróbuj ponownie',
    'replayLevel': 'Powtórz poziom',
    'pipSemanticLabel': 'Pip, unoszący się nasienny przewodnik',
    'levelName1': 'Pierwszy Rozkwit',
    'levelName2': 'Para Chmur',
    'levelName3': 'Łańcuch Płatków',
    'levelName4': 'Brama Ogrodu',
    'levelName5': 'Podniebny Festiwal',
  },
  'sv': {
    ..._englishTranslations,
    'tagline': 'SORTERA • SLÅ IHOP • BLOMMA',
    'dailyReward': 'Daglig belöning',
    'settings': 'Inställningar',
    'play': 'SPELA',
    'map': 'Karta',
    'locked': 'Låst',
    'themes': 'Teman',
    'dailyRewardTitle': 'Lite solsken!',
    'dailyRewardMessage': 'Samla {amount} kronblad i dag.',
    'collect': 'Samla',
    'skyGarden': 'Himmelsträdgården',
    'themeMessage':
        'Ditt första magiska trädgårdstema är aktivt. Fler trädgårdar blommar när du går vidare.',
    'lovely': 'Underbart!',
    'level': 'Nivå {number}',
    'closeSettings': 'Stäng inställningar',
    'music': 'Musik',
    'soundEffects': 'Ljudeffekter',
    'vibration': 'Vibration',
    'reducedMotion': 'Minskad rörelse',
    'highContrast': 'Hög kontrast',
    'language': 'Språk',
    'systemLanguage': 'Systemspråk',
    'chooseLanguage': 'Välj språk',
    'developerResetProgress': 'Utvecklare: nollställ förlopp',
    'backToHome': 'Till startsidan',
    'pauseGame': 'Pausa spelet',
    'score': 'POÄNG',
    'comboNice': 'Snyggt!',
    'comboGreat': 'Toppen!',
    'comboAmazing': 'Fantastiskt!',
    'comboBloomBlast': 'Blomexplosion!',
    'tutorialDrag': 'Dra en stapel till trädgården.',
    'tutorialMatch': 'Placera den matchande färgen bredvid.',
    'gardenPaused': 'Trädgården är pausad',
    'resume': 'Fortsätt',
    'restartLevel': 'Starta om nivån',
    'audioAccessibilitySettings': 'Ljud och tillgänglighet',
    'returnHome': 'Till startsidan',
    'gardenInBloom': 'Trädgården blommar!',
    'almostThere': 'Nästan där!',
    'levelComplete': 'Nivå {number} klar',
    'gardenFilled': 'Trädgården blev full',
    'scoreValue': 'Poäng  {score}',
    'backToGarden': 'Tillbaka till trädgården',
    'nextLevel': 'Nästa nivå',
    'tryAgain': 'Försök igen',
    'replayLevel': 'Spela nivån igen',
    'pipSemanticLabel': 'Pip, den svävande fröguiden',
    'levelName1': 'Första Blomningen',
    'levelName2': 'Molnparet',
    'levelName3': 'Kronbladskedjan',
    'levelName4': 'Trädgårdsporten',
    'levelName5': 'Himmelsfestivalen',
  },
  'nb': {
    ..._englishTranslations,
    'tagline': 'SORTER • SLÅ SAMMEN • BLOMSTRE',
    'dailyReward': 'Daglig belønning',
    'settings': 'Innstillinger',
    'play': 'SPILL',
    'map': 'Kart',
    'locked': 'Låst',
    'themes': 'Temaer',
    'dailyRewardTitle': 'Litt solskinn!',
    'dailyRewardMessage': 'Samle {amount} kronblader i dag.',
    'collect': 'Samle',
    'skyGarden': 'Himmelhagen',
    'themeMessage':
        'Ditt første magiske hagetema er aktivt. Flere hager blomstrer når du går videre.',
    'lovely': 'Nydelig!',
    'level': 'Nivå {number}',
    'closeSettings': 'Lukk innstillinger',
    'music': 'Musikk',
    'soundEffects': 'Lydeffekter',
    'vibration': 'Vibrasjon',
    'reducedMotion': 'Redusert bevegelse',
    'highContrast': 'Høy kontrast',
    'language': 'Språk',
    'systemLanguage': 'Systemspråk',
    'chooseLanguage': 'Velg språk',
    'developerResetProgress': 'Utvikler: nullstill fremgang',
    'backToHome': 'Tilbake til start',
    'pauseGame': 'Sett spillet på pause',
    'score': 'POENG',
    'comboNice': 'Fint!',
    'comboGreat': 'Flott!',
    'comboAmazing': 'Fantastisk!',
    'comboBloomBlast': 'Blomsterbrak!',
    'tutorialDrag': 'Dra en stabel til hagen.',
    'tutorialMatch': 'Legg den matchende fargen ved siden av.',
    'gardenPaused': 'Hagen er satt på pause',
    'resume': 'Fortsett',
    'restartLevel': 'Start nivået på nytt',
    'audioAccessibilitySettings': 'Lyd og tilgjengelighet',
    'returnHome': 'Tilbake til start',
    'gardenInBloom': 'Hagen blomstrer!',
    'almostThere': 'Nesten der!',
    'levelComplete': 'Nivå {number} fullført',
    'gardenFilled': 'Hagen ble full',
    'scoreValue': 'Poeng  {score}',
    'backToGarden': 'Tilbake til hagen',
    'nextLevel': 'Neste nivå',
    'tryAgain': 'Prøv igjen',
    'replayLevel': 'Spill nivået igjen',
    'pipSemanticLabel': 'Pip, den svevende frøguiden',
    'levelName1': 'Første Blomst',
    'levelName2': 'Skypar',
    'levelName3': 'Kronbladkjede',
    'levelName4': 'Hageport',
    'levelName5': 'Himmelfestival',
  },
  'da': {
    ..._englishTranslations,
    'tagline': 'SORTÉR • FLET SAMMEN • BLOMSTR',
    'dailyReward': 'Daglig belønning',
    'settings': 'Indstillinger',
    'play': 'SPIL',
    'map': 'Kort',
    'locked': 'Låst',
    'themes': 'Temaer',
    'dailyRewardTitle': 'Lidt solskin!',
    'dailyRewardMessage': 'Saml {amount} kronblade i dag.',
    'collect': 'Saml',
    'skyGarden': 'Himmelhaven',
    'themeMessage':
        'Dit første magiske havetema er aktivt. Flere haver blomstrer, når du fortsætter.',
    'lovely': 'Dejligt!',
    'level': 'Bane {number}',
    'closeSettings': 'Luk indstillinger',
    'music': 'Musik',
    'soundEffects': 'Lydeffekter',
    'vibration': 'Vibration',
    'reducedMotion': 'Reduceret bevægelse',
    'highContrast': 'Høj kontrast',
    'language': 'Sprog',
    'systemLanguage': 'Systemsprog',
    'chooseLanguage': 'Vælg sprog',
    'developerResetProgress': 'Udvikler: nulstil fremskridt',
    'backToHome': 'Tilbage til start',
    'pauseGame': 'Sæt spillet på pause',
    'score': 'POINT',
    'comboNice': 'Flot!',
    'comboGreat': 'Herligt!',
    'comboAmazing': 'Fantastisk!',
    'comboBloomBlast': 'Blomsterbrag!',
    'tutorialDrag': 'Træk en stak ind i haven.',
    'tutorialMatch': 'Læg den matchende farve ved siden af.',
    'gardenPaused': 'Haven er sat på pause',
    'resume': 'Fortsæt',
    'restartLevel': 'Start banen igen',
    'audioAccessibilitySettings': 'Lyd og tilgængelighed',
    'returnHome': 'Tilbage til start',
    'gardenInBloom': 'Haven blomstrer!',
    'almostThere': 'Næsten færdig!',
    'levelComplete': 'Bane {number} gennemført',
    'gardenFilled': 'Haven blev fyldt',
    'scoreValue': 'Point  {score}',
    'backToGarden': 'Tilbage til haven',
    'nextLevel': 'Næste bane',
    'tryAgain': 'Prøv igen',
    'replayLevel': 'Spil banen igen',
    'pipSemanticLabel': 'Pip, den svævende frøguide',
    'levelName1': 'Første Blomst',
    'levelName2': 'Skypar',
    'levelName3': 'Kronbladskæde',
    'levelName4': 'Haveport',
    'levelName5': 'Himmelfestival',
  },
  'fi': {
    ..._englishTranslations,
    'tagline': 'LAJITTELE • YHDISTÄ • KUKI',
    'dailyReward': 'Päivittäinen palkinto',
    'settings': 'Asetukset',
    'play': 'PELAA',
    'map': 'Kartta',
    'locked': 'Lukittu',
    'themes': 'Teemat',
    'dailyRewardTitle': 'Hieman auringonpaistetta!',
    'dailyRewardMessage': 'Kerää tänään {amount} terälehteä.',
    'collect': 'Kerää',
    'skyGarden': 'Taivaspuutarha',
    'themeMessage':
        'Ensimmäinen taikapuutarhasi on käytössä. Lisää puutarhoja puhkeaa kukkaan edetessäsi.',
    'lovely': 'Ihanaa!',
    'level': 'Taso {number}',
    'closeSettings': 'Sulje asetukset',
    'music': 'Musiikki',
    'soundEffects': 'Äänitehosteet',
    'vibration': 'Värinä',
    'reducedMotion': 'Vähennetty liike',
    'highContrast': 'Suuri kontrasti',
    'language': 'Kieli',
    'systemLanguage': 'Järjestelmän kieli',
    'chooseLanguage': 'Valitse kieli',
    'developerResetProgress': 'Kehittäjä: nollaa edistyminen',
    'backToHome': 'Takaisin alkuun',
    'pauseGame': 'Keskeytä peli',
    'score': 'PISTEET',
    'comboNice': 'Hienoa!',
    'comboGreat': 'Mahtavaa!',
    'comboAmazing': 'Upeaa!',
    'comboBloomBlast': 'Kukkaräjähdys!',
    'tutorialDrag': 'Vedä pino puutarhaan.',
    'tutorialMatch': 'Aseta sama väri sen viereen.',
    'gardenPaused': 'Puutarha on keskeytetty',
    'resume': 'Jatka',
    'restartLevel': 'Aloita taso uudelleen',
    'audioAccessibilitySettings': 'Ääni ja saavutettavuus',
    'returnHome': 'Takaisin alkuun',
    'gardenInBloom': 'Puutarha kukkii!',
    'almostThere': 'Melkein valmista!',
    'levelComplete': 'Taso {number} suoritettu',
    'gardenFilled': 'Puutarha täyttyi',
    'scoreValue': 'Pisteet  {score}',
    'backToGarden': 'Takaisin puutarhaan',
    'nextLevel': 'Seuraava taso',
    'tryAgain': 'Yritä uudelleen',
    'replayLevel': 'Pelaa taso uudelleen',
    'pipSemanticLabel': 'Pip, leijuva siemenopas',
    'levelName1': 'Ensimmäinen Kukka',
    'levelName2': 'Pilvipari',
    'levelName3': 'Terälehtiketju',
    'levelName4': 'Puutarhaportti',
    'levelName5': 'Taivasfestivaali',
  },
  'cs': {
    ..._englishTranslations,
    'tagline': 'TŘIĎ • SPOJUJ • ROZKVÉTEJ',
    'dailyReward': 'Denní odměna',
    'settings': 'Nastavení',
    'play': 'HRÁT',
    'map': 'Mapa',
    'locked': 'Zamčeno',
    'themes': 'Motivy',
    'dailyRewardTitle': 'Trocha slunce!',
    'dailyRewardMessage': 'Dnes nasbírej {amount} okvětních lístků.',
    'collect': 'Vyzvednout',
    'skyGarden': 'Nebeská zahrada',
    'themeMessage':
        'Tvá první kouzelná zahrada je aktivní. S postupem rozkvetou další zahrady.',
    'lovely': 'Nádhera!',
    'level': 'Úroveň {number}',
    'closeSettings': 'Zavřít nastavení',
    'music': 'Hudba',
    'soundEffects': 'Zvukové efekty',
    'vibration': 'Vibrace',
    'reducedMotion': 'Omezený pohyb',
    'highContrast': 'Vysoký kontrast',
    'language': 'Jazyk',
    'systemLanguage': 'Jazyk systému',
    'chooseLanguage': 'Vybrat jazyk',
    'developerResetProgress': 'Vývojář: obnovit postup',
    'backToHome': 'Zpět domů',
    'pauseGame': 'Pozastavit hru',
    'score': 'SKÓRE',
    'comboNice': 'Pěkné!',
    'comboGreat': 'Skvělé!',
    'comboAmazing': 'Úžasné!',
    'comboBloomBlast': 'Květinový výbuch!',
    'tutorialDrag': 'Přetáhni hromádku do zahrady.',
    'tutorialMatch': 'Polož vedle odpovídající barvu.',
    'gardenPaused': 'Zahrada je pozastavena',
    'resume': 'Pokračovat',
    'restartLevel': 'Restartovat úroveň',
    'audioAccessibilitySettings': 'Zvuk a přístupnost',
    'returnHome': 'Zpět domů',
    'gardenInBloom': 'Zahrada kvete!',
    'almostThere': 'Už jen kousek!',
    'levelComplete': 'Úroveň {number} dokončena',
    'gardenFilled': 'Zahrada se zaplnila',
    'scoreValue': 'Skóre  {score}',
    'backToGarden': 'Zpět do zahrady',
    'nextLevel': 'Další úroveň',
    'tryAgain': 'Zkusit znovu',
    'replayLevel': 'Hrát úroveň znovu',
    'pipSemanticLabel': 'Pip, vznášející se semínkový průvodce',
    'levelName1': 'První Květ',
    'levelName2': 'Pár Mraků',
    'levelName3': 'Řetěz Lístků',
    'levelName4': 'Zahradní Brána',
    'levelName5': 'Nebeský Festival',
  },
  'ru': {
    ..._englishTranslations,
    'tagline': 'СОРТИРУЙ • ОБЪЕДИНЯЙ • РАСЦВЕТАЙ',
    'dailyReward': 'Ежедневная награда',
    'settings': 'Настройки',
    'play': 'ИГРАТЬ',
    'map': 'Карта',
    'locked': 'Закрыто',
    'themes': 'Темы',
    'dailyRewardTitle': 'Немного солнца!',
    'dailyRewardMessage': 'Соберите сегодня {amount} лепестков.',
    'collect': 'Забрать',
    'skyGarden': 'Небесный сад',
    'themeMessage':
        'Ваша первая волшебная тема сада выбрана. По мере прохождения расцветут новые сады.',
    'lovely': 'Прелестно!',
    'level': 'Уровень {number}',
    'closeSettings': 'Закрыть настройки',
    'music': 'Музыка',
    'soundEffects': 'Звуковые эффекты',
    'vibration': 'Вибрация',
    'reducedMotion': 'Меньше анимации',
    'highContrast': 'Высокая контрастность',
    'language': 'Язык',
    'systemLanguage': 'Язык системы',
    'chooseLanguage': 'Выбрать язык',
    'developerResetProgress': 'Разработчик: сбросить прогресс',
    'backToHome': 'На главный экран',
    'pauseGame': 'Поставить игру на паузу',
    'score': 'ОЧКИ',
    'comboNice': 'Хорошо!',
    'comboGreat': 'Отлично!',
    'comboAmazing': 'Потрясающе!',
    'comboBloomBlast': 'Цветочный взрыв!',
    'tutorialDrag': 'Перетащите стопку в сад.',
    'tutorialMatch': 'Поставьте рядом совпадающий цвет.',
    'gardenPaused': 'Сад на паузе',
    'resume': 'Продолжить',
    'restartLevel': 'Начать уровень заново',
    'audioAccessibilitySettings': 'Звук и специальные возможности',
    'returnHome': 'На главный экран',
    'gardenInBloom': 'Сад расцвёл!',
    'almostThere': 'Почти получилось!',
    'levelComplete': 'Уровень {number} пройден',
    'gardenFilled': 'Сад заполнился',
    'scoreValue': 'Очки  {score}',
    'backToGarden': 'Вернуться в сад',
    'nextLevel': 'Следующий уровень',
    'tryAgain': 'Попробовать снова',
    'replayLevel': 'Переиграть уровень',
    'pipSemanticLabel': 'Пип, парящий проводник-семечко',
    'levelName1': 'Первый Цветок',
    'levelName2': 'Облачная Пара',
    'levelName3': 'Цепочка Лепестков',
    'levelName4': 'Садовые Ворота',
    'levelName5': 'Небесный Фестиваль',
  },
  'ja': {
    ..._englishTranslations,
    'tagline': 'そろえる • まとめる • 咲かせる',
    'dailyReward': 'デイリー報酬',
    'settings': '設定',
    'play': 'プレイ',
    'map': 'マップ',
    'locked': 'ロック中',
    'themes': 'テーマ',
    'dailyRewardTitle': '小さな陽だまり！',
    'dailyRewardMessage': '今日は花びらを{amount}枚集めよう。',
    'collect': '受け取る',
    'skyGarden': '空の庭',
    'themeMessage': '最初の魔法の庭を選びました。進むほど新しい庭が花開きます。',
    'lovely': 'すてき！',
    'level': 'レベル{number}',
    'closeSettings': '設定を閉じる',
    'music': '音楽',
    'soundEffects': '効果音',
    'vibration': '振動',
    'reducedMotion': '動きを減らす',
    'highContrast': '高コントラスト',
    'language': '言語',
    'systemLanguage': 'システムの言語',
    'chooseLanguage': '言語を選ぶ',
    'developerResetProgress': '開発用：進行状況をリセット',
    'backToHome': 'ホームに戻る',
    'pauseGame': 'ゲームを一時停止',
    'score': 'スコア',
    'comboNice': 'いいね！',
    'comboGreat': 'すごい！',
    'comboAmazing': '最高！',
    'comboBloomBlast': 'フラワーブラスト！',
    'tutorialDrag': 'スタックを庭へドラッグしよう。',
    'tutorialMatch': '同じ色をとなりに置こう。',
    'gardenPaused': '庭を一時停止中',
    'resume': '再開',
    'restartLevel': 'レベルをやり直す',
    'audioAccessibilitySettings': '音声とアクセシビリティ',
    'returnHome': 'ホームに戻る',
    'gardenInBloom': '庭が花開いた！',
    'almostThere': 'あと少し！',
    'levelComplete': 'レベル{number}クリア',
    'gardenFilled': '庭がいっぱいになりました',
    'scoreValue': 'スコア  {score}',
    'backToGarden': '庭に戻る',
    'nextLevel': '次のレベル',
    'tryAgain': 'もう一度',
    'replayLevel': 'レベルをリプレイ',
    'pipSemanticLabel': '空飛ぶ種の案内役ピップ',
    'levelName1': 'はじめての花',
    'levelName2': '雲のペア',
    'levelName3': '花びらチェイン',
    'levelName4': '庭のゲート',
    'levelName5': '空のフェスティバル',
  },
  'ko': {
    ..._englishTranslations,
    'tagline': '정렬 • 합치기 • 꽃피우기',
    'dailyReward': '일일 보상',
    'settings': '설정',
    'play': '플레이',
    'map': '지도',
    'locked': '잠김',
    'themes': '테마',
    'dailyRewardTitle': '작은 햇살 선물!',
    'dailyRewardMessage': '오늘 꽃잎 {amount}개를 모으세요.',
    'collect': '받기',
    'skyGarden': '하늘 정원',
    'themeMessage': '첫 번째 마법 정원을 장착했습니다. 진행할수록 더 많은 정원이 피어납니다.',
    'lovely': '멋져요!',
    'level': '레벨 {number}',
    'closeSettings': '설정 닫기',
    'music': '음악',
    'soundEffects': '효과음',
    'vibration': '진동',
    'reducedMotion': '움직임 줄이기',
    'highContrast': '고대비',
    'language': '언어',
    'systemLanguage': '시스템 언어',
    'chooseLanguage': '언어 선택',
    'developerResetProgress': '개발자: 진행 상황 초기화',
    'backToHome': '홈으로 돌아가기',
    'pauseGame': '게임 일시 정지',
    'score': '점수',
    'comboNice': '좋아요!',
    'comboGreat': '훌륭해요!',
    'comboAmazing': '놀라워요!',
    'comboBloomBlast': '꽃 폭발!',
    'tutorialDrag': '스택을 정원으로 드래그하세요.',
    'tutorialMatch': '같은 색을 옆에 놓으세요.',
    'gardenPaused': '정원 일시 정지',
    'resume': '계속하기',
    'restartLevel': '레벨 다시 시작',
    'audioAccessibilitySettings': '오디오 및 접근성 설정',
    'returnHome': '홈으로 돌아가기',
    'gardenInBloom': '정원이 활짝 피었어요!',
    'almostThere': '거의 다 왔어요!',
    'levelComplete': '레벨 {number} 완료',
    'gardenFilled': '정원이 가득 찼어요',
    'scoreValue': '점수  {score}',
    'backToGarden': '정원으로 돌아가기',
    'nextLevel': '다음 레벨',
    'tryAgain': '다시 시도',
    'replayLevel': '레벨 다시 플레이',
    'pipSemanticLabel': '날아다니는 씨앗 안내자 핍',
    'levelName1': '첫 꽃',
    'levelName2': '구름 한 쌍',
    'levelName3': '꽃잎 체인',
    'levelName4': '정원 문',
    'levelName5': '하늘 축제',
  },
  'zh-Hans': {
    ..._englishTranslations,
    'tagline': '整理 • 合并 • 绽放',
    'dailyReward': '每日奖励',
    'settings': '设置',
    'play': '开始',
    'map': '地图',
    'locked': '未解锁',
    'themes': '主题',
    'dailyRewardTitle': '一点阳光！',
    'dailyRewardMessage': '今天收集{amount}片花瓣。',
    'collect': '领取',
    'skyGarden': '天空花园',
    'themeMessage': '你的第一个魔法花园主题已启用。继续前进，会有更多花园绽放。',
    'lovely': '真美！',
    'level': '第{number}关',
    'closeSettings': '关闭设置',
    'music': '音乐',
    'soundEffects': '音效',
    'vibration': '振动',
    'reducedMotion': '减少动态效果',
    'highContrast': '高对比度',
    'language': '语言',
    'systemLanguage': '系统语言',
    'chooseLanguage': '选择语言',
    'developerResetProgress': '开发者：重置进度',
    'backToHome': '返回主页',
    'pauseGame': '暂停游戏',
    'score': '分数',
    'comboNice': '不错！',
    'comboGreat': '太棒了！',
    'comboAmazing': '精彩！',
    'comboBloomBlast': '花朵爆发！',
    'tutorialDrag': '把一叠方块拖到花园中。',
    'tutorialMatch': '把相同颜色放在旁边。',
    'gardenPaused': '花园已暂停',
    'resume': '继续',
    'restartLevel': '重新开始本关',
    'audioAccessibilitySettings': '音频与无障碍设置',
    'returnHome': '返回主页',
    'gardenInBloom': '花园绽放了！',
    'almostThere': '就差一点！',
    'levelComplete': '第{number}关完成',
    'gardenFilled': '花园已经满了',
    'scoreValue': '分数  {score}',
    'backToGarden': '返回花园',
    'nextLevel': '下一关',
    'tryAgain': '再试一次',
    'replayLevel': '重玩本关',
    'pipSemanticLabel': '漂浮的种子向导皮普',
    'levelName1': '初次绽放',
    'levelName2': '云朵成双',
    'levelName3': '花瓣连锁',
    'levelName4': '花园之门',
    'levelName5': '天空庆典',
  },
  'zh-Hant': {
    ..._englishTranslations,
    'tagline': '整理 • 合併 • 綻放',
    'dailyReward': '每日獎勵',
    'settings': '設定',
    'play': '開始',
    'map': '地圖',
    'locked': '未解鎖',
    'themes': '主題',
    'dailyRewardTitle': '一點陽光！',
    'dailyRewardMessage': '今天收集{amount}片花瓣。',
    'collect': '領取',
    'skyGarden': '天空花園',
    'themeMessage': '你的第一個魔法花園主題已啟用。繼續前進，會有更多花園綻放。',
    'lovely': '真美！',
    'level': '第{number}關',
    'closeSettings': '關閉設定',
    'music': '音樂',
    'soundEffects': '音效',
    'vibration': '震動',
    'reducedMotion': '減少動態效果',
    'highContrast': '高對比度',
    'language': '語言',
    'systemLanguage': '系統語言',
    'chooseLanguage': '選擇語言',
    'developerResetProgress': '開發者：重設進度',
    'backToHome': '返回首頁',
    'pauseGame': '暫停遊戲',
    'score': '分數',
    'comboNice': '不錯！',
    'comboGreat': '太棒了！',
    'comboAmazing': '精彩！',
    'comboBloomBlast': '花朵爆發！',
    'tutorialDrag': '把一疊方塊拖到花園中。',
    'tutorialMatch': '把相同顏色放在旁邊。',
    'gardenPaused': '花園已暫停',
    'resume': '繼續',
    'restartLevel': '重新開始本關',
    'audioAccessibilitySettings': '音訊與輔助使用設定',
    'returnHome': '返回首頁',
    'gardenInBloom': '花園綻放了！',
    'almostThere': '就差一點！',
    'levelComplete': '第{number}關完成',
    'gardenFilled': '花園已經滿了',
    'scoreValue': '分數  {score}',
    'backToGarden': '返回花園',
    'nextLevel': '下一關',
    'tryAgain': '再試一次',
    'replayLevel': '重玩本關',
    'pipSemanticLabel': '漂浮的種子嚮導皮普',
    'levelName1': '初次綻放',
    'levelName2': '雲朵成雙',
    'levelName3': '花瓣連鎖',
    'levelName4': '花園之門',
    'levelName5': '天空慶典',
  },
  'ar': {
    ..._englishTranslations,
    'tagline': 'رتّب • ادمج • أزهِر',
    'dailyReward': 'المكافأة اليومية',
    'settings': 'الإعدادات',
    'play': 'العب',
    'map': 'الخريطة',
    'locked': 'مقفل',
    'themes': 'السمات',
    'dailyRewardTitle': 'قليل من أشعة الشمس!',
    'dailyRewardMessage': 'اجمع {amount} بتلة اليوم.',
    'collect': 'اجمع',
    'skyGarden': 'حديقة السماء',
    'themeMessage': 'تم تفعيل أول حديقة سحرية لك. ستزهر حدائق أخرى مع تقدمك.',
    'lovely': 'رائع!',
    'level': 'المستوى {number}',
    'closeSettings': 'إغلاق الإعدادات',
    'music': 'الموسيقى',
    'soundEffects': 'المؤثرات الصوتية',
    'vibration': 'الاهتزاز',
    'reducedMotion': 'تقليل الحركة',
    'highContrast': 'تباين عالٍ',
    'language': 'اللغة',
    'systemLanguage': 'لغة النظام',
    'chooseLanguage': 'اختر اللغة',
    'developerResetProgress': 'المطور: إعادة ضبط التقدم',
    'backToHome': 'العودة إلى الرئيسية',
    'pauseGame': 'إيقاف اللعبة مؤقتًا',
    'score': 'النتيجة',
    'comboNice': 'جميل!',
    'comboGreat': 'رائع!',
    'comboAmazing': 'مذهل!',
    'comboBloomBlast': 'انفجار الزهور!',
    'tutorialDrag': 'اسحب كومة إلى الحديقة.',
    'tutorialMatch': 'ضع اللون المطابق بجانبها.',
    'gardenPaused': 'الحديقة متوقفة مؤقتًا',
    'resume': 'متابعة',
    'restartLevel': 'إعادة بدء المستوى',
    'audioAccessibilitySettings': 'إعدادات الصوت وإمكانية الوصول',
    'returnHome': 'العودة إلى الرئيسية',
    'gardenInBloom': 'الحديقة مزهرة!',
    'almostThere': 'أوشكت على النجاح!',
    'levelComplete': 'اكتمل المستوى {number}',
    'gardenFilled': 'امتلأت الحديقة',
    'scoreValue': 'النتيجة  {score}',
    'backToGarden': 'العودة إلى الحديقة',
    'nextLevel': 'المستوى التالي',
    'tryAgain': 'حاول مجددًا',
    'replayLevel': 'إعادة لعب المستوى',
    'pipSemanticLabel': 'بيب، دليل البذرة الطائرة',
    'levelName1': 'الزهرة الأولى',
    'levelName2': 'زوج الغيوم',
    'levelName3': 'سلسلة البتلات',
    'levelName4': 'بوابة الحديقة',
    'levelName5': 'مهرجان السماء',
  },
  'hi': {
    ..._englishTranslations,
    'tagline': 'छाँटें • मिलाएँ • खिलाएँ',
    'dailyReward': 'दैनिक इनाम',
    'settings': 'सेटिंग',
    'play': 'खेलें',
    'map': 'मानचित्र',
    'locked': 'लॉक',
    'themes': 'थीम',
    'dailyRewardTitle': 'थोड़ी सी धूप!',
    'dailyRewardMessage': 'आज {amount} पंखुड़ियाँ इकट्ठी करें।',
    'collect': 'प्राप्त करें',
    'skyGarden': 'आकाश उद्यान',
    'themeMessage':
        'आपका पहला जादुई उद्यान सक्रिय है। आगे बढ़ने पर और उद्यान खिलेंगे।',
    'lovely': 'बहुत सुंदर!',
    'level': 'स्तर {number}',
    'closeSettings': 'सेटिंग बंद करें',
    'music': 'संगीत',
    'soundEffects': 'ध्वनि प्रभाव',
    'vibration': 'कंपन',
    'reducedMotion': 'कम गति',
    'highContrast': 'उच्च कंट्रास्ट',
    'language': 'भाषा',
    'systemLanguage': 'सिस्टम की भाषा',
    'chooseLanguage': 'भाषा चुनें',
    'developerResetProgress': 'डेवलपर: प्रगति रीसेट करें',
    'backToHome': 'मुख्य स्क्रीन पर लौटें',
    'pauseGame': 'खेल रोकें',
    'score': 'स्कोर',
    'comboNice': 'अच्छा!',
    'comboGreat': 'बहुत बढ़िया!',
    'comboAmazing': 'कमाल!',
    'comboBloomBlast': 'फूलों का धमाका!',
    'tutorialDrag': 'एक ढेर को उद्यान में खींचें।',
    'tutorialMatch': 'मिलता रंग उसके पास रखें।',
    'gardenPaused': 'उद्यान रुका हुआ है',
    'resume': 'जारी रखें',
    'restartLevel': 'स्तर फिर शुरू करें',
    'audioAccessibilitySettings': 'ऑडियो और सुलभता सेटिंग',
    'returnHome': 'मुख्य स्क्रीन पर लौटें',
    'gardenInBloom': 'उद्यान खिल उठा!',
    'almostThere': 'बस थोड़ा और!',
    'levelComplete': 'स्तर {number} पूरा हुआ',
    'gardenFilled': 'उद्यान भर गया',
    'scoreValue': 'स्कोर  {score}',
    'backToGarden': 'उद्यान पर लौटें',
    'nextLevel': 'अगला स्तर',
    'tryAgain': 'फिर प्रयास करें',
    'replayLevel': 'स्तर फिर खेलें',
    'pipSemanticLabel': 'पिप, उड़ता हुआ बीज मार्गदर्शक',
    'levelName1': 'पहला फूल',
    'levelName2': 'बादलों की जोड़ी',
    'levelName3': 'पंखुड़ी शृंखला',
    'levelName4': 'उद्यान द्वार',
    'levelName5': 'आकाश उत्सव',
  },
};
