# Hexa Bloom

Hexa Bloom is an original portrait puzzle game built with Flutter and Flame. Drag candy-like tile stacks into a floating Sky Garden, merge matching top colors, trigger chain reactions, and clear complete blooms before the board fills.

## Run

```powershell
flutter pub get
flutter run
```

The project targets Android and iOS in portrait orientation. Launching the app opens the animated home screen; Play starts the currently unlocked level. The five starter levels are now frozen legacy/regression content. Do not add manually authored level 6+ entries.

## iOS / App Store Connect

- App name / description: Hexa Bloom
- Bundle ID: `com.taslaktech.hexabloom`
- CI: GitHub (`exil5561/hexa_sort`) + Codemagic (`codemagic.yaml` → `ios-release`)

### App icon

Master: `assets/images/ui/app_icon_1024.png`  
iOS set: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

### Codemagic (bir kez)

1. Codemagic’e GitHub reposunu ekle
2. Team Integrations → Developer Portal / App Store Connect API key `"Codemagic"` bağla
3. `code_signing` grubunda `CERTIFICATE_PRIVATE_KEY` secret’ını ekle (`liquid_sort/.secrets/cert_key.pem`)
4. App Store Connect’te Bundle ID `com.taslaktech.hexabloom` ile uygulamayı oluştur
5. Application settings’te `codemagic.yaml` kullan → workflow: `ios-release` (TestFlight)

The interface follows the device language by default and can be changed from Settings. It currently supports 21 locales, persists a manual language choice, mirrors layouts for Arabic, and bundles Noto Sans fallbacks for Arabic and Devanagari scripts.

## Quality checks

```powershell
flutter analyze
flutter test
flutter test tool/render_previews_test.dart --update-goldens
flutter build apk --debug
```

The preview command renders the app at 360×800, 390×844, 430×932, 768×1024, and 820×1180 into `artifacts/previews/`, including compact German and Arabic stress cases.

## Architecture

The core board and merge rules are pure Dart and independent of rendering. Flame consumes an ordered list of real transfer and clear operations; Flutter provides the surrounding app UI and animated overlays. Riverpod and SharedPreferences hold versioned settings and progression.

The isolated Level Engine foundation adds a persistent player-experience profile and data-driven `MECHANIC_SCHEDULER`. It selects the purpose, emotional facets, difficulty band, mechanic mix, reward/boss/surprise cadence, and anti-frustration generation guidance for a future level. It is intentionally not wired to the legacy runtime until deterministic generation and validation are complete.

See [docs/TECHNICAL_ARCHITECTURE.md](docs/TECHNICAL_ARCHITECTURE.md) for the grid strategy, deterministic resolver, content definition, asset inventory, and implementation sequence. Production art prompts are in [assets/ASSET_GENERATION_PROMPTS.md](assets/ASSET_GENERATION_PROMPTS.md).

Level Engine specifications: [LEVEL_ENGINE.md](LEVEL_ENGINE.md), [MECHANIC_SCHEDULER.md](MECHANIC_SCHEDULER.md), [LEVEL_GENERATOR.md](LEVEL_GENERATOR.md), [LEVEL_VALIDATOR.md](LEVEL_VALIDATOR.md), [WORLD_DESIGN.md](WORLD_DESIGN.md), [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md), and [CONTENT_PIPELINE.md](CONTENT_PIPELINE.md).

## Art and audio

Pip is an original generated mascot asset. The Sky Garden, board, tile symbols, lighting, particles, logo, and buttons are layered or procedural.

The four instrumental loops in `assets/audio/music` and the effects in `assets/audio/sfx` were created with OpenAI Sound and edited for the game. The menu, puzzle, tower and adventure each have a dedicated loop. The effects are mono 48 kHz PCM16 WAVs. Register new effects and music in `DeviceAudioManager`. The legacy Dart generators write placeholder sounds to `build/placeholder_audio` for comparison.
