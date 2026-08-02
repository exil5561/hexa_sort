# Hexa Bloom vertical-slice architecture

## 1. Technical architecture

Flutter owns navigation, responsive HUDs, settings, map, and animated overlays. Flame owns the board, tray gestures, tile rendering, transfer animation, particles, and camera pulse. Rules live in pure Dart domain classes and never depend on Flame. Riverpod owns settings and progression; `SharedPreferences` stores versioned local save data. Audio, haptics, analytics, and future monetization are accessed through small interfaces.

State moves in one direction: a tray drag asks `GameSessionController` for a placement, the controller mutates the deterministic logical board and returns an ordered operation list, Flame animates those exact operations against a visual snapshot, then the controller commits objective/win/fail state. Input is locked during resolution.

## 2. Hex coordinates and neighbors

The board uses pointy-top axial coordinates `(q, r)`. Its six directions are constant integer offsets: `(1,0)`, `(1,-1)`, `(0,-1)`, `(-1,0)`, `(-1,1)`, `(0,1)`. Neighbor lookup is exact and O(1) through a coordinate-keyed map. Rendering converts axial coordinates to world space with:

`x = radius * sqrt(3) * (q + r/2)`

`y = radius * 3/2 * r`

The renderer measures the generated bounds, then scales and centers them inside the safe gameplay rectangle.

## 3. Merge-resolution algorithm

After placement, the resolver builds connected components of adjacent stacks sharing a top color. Components are sorted deterministically: component containing the new placement, ability to clear, total matching tiles, distance, then coordinate. Destination selection uses the requested priority: new placement, clear potential, largest existing top run, shortest axial distance, stable coordinate order.

Each source's full matching top run becomes a `TransferOperation`. Empty source stacks are removed. When the destination reaches the configured threshold, exactly one threshold-sized segment becomes a `ClearOperation`; additional full segments clear in order. The resolver repeats because newly exposed colors may form another component. A state fingerprint plus a strict operation cap prevents cycles. No rule calculation runs in the frame loop.

## 4. Folder structure

```text
lib/
  app/                     app shell, title config, theme
  core/                    audio, haptics, analytics, storage
  features/
    home/                  animated launch screen
    level_map/             reusable winding level path
    settings/              Riverpod settings state
    progression/           Riverpod save/progression state
    gameplay/
      data/                level catalog
      domain/              grid, tiles, stacks, board, levels
      services/            deterministic merge resolver/session
      game/                Flame game and components
      presentation/        Flutter game shell and overlays
  shared/widgets/          Sky Garden, Pip, tactile buttons
assets/
  audio/{sfx,music,ambient}
  images/characters/
  levels/
test/{grid,merge,gameplay}/
```

## 5. Visual assets

- Original Pip mascot transparent render, with transform-driven float/bounce
- Procedural layered Sky Garden gradient, clouds, islands, pollen, butterflies, and balloons
- Procedural beveled hex cells, candy tiles, symbols, shadows, highlights, landing ring, particles
- Flutter-rendered logo and all localized labels
- Future production prompts in `assets/ASSET_GENERATION_PROMPTS.md`

## 6. Audio assets

- UI: tap, popup, reward, invalid
- Gameplay: pickup, hover, place, slide, merge, clear, booster, objective, win, fail
- Music: gentle home and gameplay loops, victory/failure cues
- Ambient: wind/birds/chimes bed

The checked-in placeholder WAV files are synthesized by `tool/generate_audio.dart`, so the slice is audible without third-party content.

## 7. First five levels

1. **First Bloom** — 7-cell flower, coral/aqua, clear 10, guided guaranteed coral merge.
2. **Cloud Pair** — 13-cell honeycomb, aqua/lemon/coral, clear 20 with complementary 4+6 stacks.
3. **Petal Chain** — 13 cells, threshold 8, three colors, clear 24 and introduce a two-stage chain.
4. **Garden Gate** — 18 active cells with two blocked cells, four colors, clear 30.
5. **Sky Festival** — wide 19-cell honeycomb, four colors, clear 40 with higher stack variety.

Full machine-readable definitions live in `assets/levels/starter_levels.json`.

## 8. Implementation sequence

1. Scaffold and pin compatible current packages.
2. Build/test axial grid and pure stack models.
3. Build/test deterministic transfer, clearing, and chain reactions.
4. Load five structured levels and implement session/progression.
5. Render responsive 2.5D board and draggable tray in Flame.
6. Add animated Sky Garden, Pip, HUD, settings, tactile overlays, win/fail flow.
7. Add generated placeholder audio, haptics, save data, and accessibility toggles.
8. Analyze, test, render at target viewports, and iterate.
