# HEXA BLOOM — Game Design Bible & Asset Production Guide

**Document status:** Pre-production visual bible v1.0  
**Authority:** This file is the source of truth for art, UI, motion, audio, and asset delivery.  
**Implementation gate:** No further Flutter or Flame implementation begins until this bible is reviewed and approved.  
**Phase 2 amendment:** Global localization, RTL, script-specific typography, and dynamic layout are now mandatory and are defined canonically in `LOCALIZATION_ARCHITECTURE.md`.

---

## 1. Creative North Star

Hexa Bloom is a premium miniature toy garden in the sky. The player does not manipulate abstract polygons; they arrange small, tactile candy-ceramic objects that awaken a living floating world. Every interaction should communicate softness, weight, optimism, and controlled spectacle.

Quality references define the target level of finish—clear hierarchy, tactile motion, immaculate compositing, instant readability, and strong game feel—but never the exact composition, asset shapes, colors, UI layouts, characters, effects, or branding of another game.

### Five non-negotiable pillars

1. **Toy-tactile:** Every interactive surface has thickness, bevel, light response, contact shadow, and a believable pressed/raised state.
2. **Garden-alive:** Clouds drift, pollen floats, plants breathe, butterflies explore, light shifts, and islands bob at different frequencies.
3. **Candy-controlled:** Colors are joyful and saturated, but neutral cream, sky, and navy surfaces prevent visual fatigue.
4. **Readable in one glance:** Objective, valid placement, top-color identity, danger, rewards, and primary action remain unambiguous on a compact phone.
5. **One crafted universe:** One lighting model, one shape grammar, one icon family, one depth system, one motion rhythm, and one audio material vocabulary across every screen.

### Emotional arc

| Moment | Desired feeling | Visual behavior | Audio behavior |
|---|---|---|---|
| Arrival | Curious calm | Wide sky, slow parallax, soft bloom | Air, birds, celesta fragments |
| Planning | Comfortable focus | Board contrast rises; ambience quiets | Light pulse, restrained music |
| Dragging | Ownership | Tile lifts, shadow separates, valid cells wake | Soft ceramic lift + tonal hover |
| Merge | Anticipation | Pieces flow with a visible arc and arrival squash | Ascending mallet notes |
| Clear | Joyful release | Ring, spiral petals, clean negative space | Rounded pop + glass sparkle |
| Chain | Escalation | More petals/color/light, not more shake | Layered harmony, rising cadence |
| Victory | Celebration | World joins in; butterflies and islands respond | Short orchestral-toy flourish |
| Failure | Encouragement | Light cools gently; Pip remains supportive | Soft descending phrase, no buzzer |

---

## 2. Art Direction

### 2.1 Lighting

- Primary key light comes from upper-left/front at roughly 45°, warm-neutral (`#FFF2C9`) and broad enough to make bevels readable without hard shadows.
- Secondary sky fill comes from upper-right in cool cyan (`#BCEEFF`) at 35–45% of key intensity.
- Important rewards and clear events receive a local golden bounce light (`#FFD86A`) that affects nearby tiles for 240–420 ms.
- Characters use a subtle mint rim, never a white sticker outline.
- Background layers become cooler, lower-contrast, and slightly hazier with distance.
- Bloom is selective: reward cores, clear rings, pollen, and magical seams only. Whole-screen bloom is prohibited.

### 2.2 Materials

| Material | Used for | Roughness/read | Notes |
|---|---|---|---|
| Candy ceramic | Hex tiles, major buttons | Medium gloss, soft clear coat | Broad highlight, never wet plastic |
| Frosted cream resin | Panels, trays, dialogs | High roughness, subsurface warmth | Premium neutral anchor |
| Soft rubber | Button undersides, grips | Matte, colored edge | Communicates press depth |
| Moss felt | Island tops | Fine fibers implied, not noisy | Saturation lowers in distance |
| Rounded stone | Island bases, blockers | Chalky with soft lavender shadows | No sharp geology |
| Brushed toy gold | Coins, locks, reward trim | Anisotropic suggestion | Warm, restrained, never casino chrome |
| Pearlescent magic | Portals, rare rewards | Slow color shift | Reserved for high-value moments |
| Paper-light petals | Clear particles | Soft translucent edge | Large enough to read, light enough to float |

### 2.3 Camera, perspective, and world scale

- Gameplay uses a **pointy-top axial grid** viewed from a slightly elevated 2.5D angle. The logical board is exact; art cheats only in vertical thickness and shadow.
- Gameplay camera equivalent: 35–45 mm, orthographic-like compression, 22–28° downward pitch. No wide-angle distortion.
- Map camera: 28–35° elevated three-quarter view with stronger vertical parallax and deeper atmospheric layers.
- Home camera: eye-level-to-slightly-elevated hero framing; Pip and logo occupy different depth planes.
- One tile represents a palm-sized toy piece. Pip is approximately 2.5 tile widths tall. A small island is 8–14 tile widths.
- Camera motion remains under 2.2% viewport displacement during normal play; victory may reach 4%, reduced-motion mode uses light-only response.

### 2.4 Depth system

| Plane | Typical content | Parallax | Blur/contrast |
|---|---|---:|---|
| P0 far sky | Gradient, haze, sun bloom | 0× | Lowest contrast |
| P1 distant | Balloons, tiny islands | 0.08× | Slight atmospheric blur |
| P2 environment | Clouds, mid islands | 0.18× | Soft contrast |
| P3 stage | Board shadow, nearby garden | 0.35× | Full contrast |
| P4 gameplay | Cells, stacks, effects | 1× | Razor-readable |
| P5 UI | HUD, dialogs, tooltips | Screen space | Crisp, no world blur |
| P6 celebration | Petals, score labels | 1.1× | Selective glow |

### 2.5 Shadows, reflections, glow

- Contact shadow: short, soft, cool navy at 18–28% opacity; its distance increases visibly during drag lift.
- Elevation shadow: broad at 12–20% opacity and never pure black.
- Tiles show a small upper-edge highlight and a dark lower side face; ambient occlusion is strongest between stacked pieces.
- Reflections are broad colored highlights, never mirror reflections.
- Glow radius is proportional to the source: 0.18 tile for hover, 0.45 tile for merge, 1.1 tiles for clear, 1.6 tiles for victory hero effects.
- Disabled elements lose saturation and elevation before they lose opacity, so their silhouette remains readable.

### 2.6 Particles and ambient effects

- Ambient budget: 8–24 pollen motes, 2–5 distant cloud groups, 1–3 butterflies, and at most 2 balloons visible at once.
- Interaction particles use three size bands: dust micro-dots, readable petals/stars, and one dominant ring or arc.
- Particle movement follows soft wind with individual phase offsets. Identical synchronized motion is prohibited.
- Effects use pooling in production; no particle system recalculates board logic.
- No violent explosions, smoke plumes, sparks that resemble fire, or casino confetti walls.

---

## 3. Color System

All colors are tokenized. Art may use lighter/darker material variants derived from these anchors; UI code never invents ad hoc colors.

### 3.1 Foundation palette

| Token | HEX | Role |
|---|---|---|
| `sky.100` | `#DDF6FF` | Highest haze, soft panel reflection |
| `sky.300` | `#A9E7F5` | Main light sky |
| `sky.500` | `#69CEE8` | Sky depth/accent |
| `periwinkle.200` | `#D9D2FF` | Lower-sky transition |
| `periwinkle.500` | `#8D8EE8` | Evening/map accent |
| `cream.050` | `#FFFEF7` | Bright panel face |
| `cream.100` | `#FFF8E6` | Standard surface |
| `cream.300` | `#F3E2BD` | Surface underside |
| `ink.700` | `#46507B` | Secondary copy/icon |
| `ink.900` | `#27305F` | Primary copy, deep face detail |
| `shadow.cool` | `#173F63` | World shadow base |
| `shadow.ui` | `#17254F` | UI elevation shadow base |

### 3.2 Tile identities

| Identity | Base | Highlight | Side | Symbol |
|---|---|---|---|---|
| Coral Star | `#FF7183` | `#FFB4B9` | `#C94E66` | Five-point star |
| Aqua Wave | `#48CBE2` | `#A5EDFA` | `#2394B4` | Double wave |
| Lemon Sun | `#FFD65B` | `#FFF2A5` | `#D9A92D` | Sun disc/rays |
| Lavender Moon | `#A78AF1` | `#D6C8FF` | `#745EC4` | Crescent |
| Mint Leaf | `#58D3A3` | `#A9F0CE` | `#279C76` | Two-leaf sprout |
| Orange Flame | `#FF9A52` | `#FFC49B` | `#D96B30` | Rounded flame |
| Pink Heart | `#FF82BE` | `#FFC1DF` | `#C75491` | Soft heart |

### 3.3 Semantic palette

| Token | HEX | Usage |
|---|---|---|
| `success` | `#47C98B` | Completion, valid placement, positive check |
| `success.glow` | `#A9FFD2` | Success halo |
| `failure` | `#7B86A8` | Supportive fail state; never alarm red |
| `failure.accent` | `#B9C3DE` | Fail card ornament |
| `warning` | `#FFAA55` | Low-space warning, confirmation |
| `danger` | `#F06473` | Destructive confirmation only |
| `coin.face` | `#FFD85E` | Petal currency face |
| `coin.side` | `#D79A2D` | Currency thickness |
| `star` | `#FFE06B` | Level stars |
| `goal` | `#5AD3B0` | Objective progress |
| `button.primary` | `#FF7183` | Main action |
| `button.secondary` | `#48CBE2` | Navigation/secondary |
| `button.meta` | `#A78AF1` | Collection/theme |
| `button.disabled` | `#AAB2C8` | Disabled face |
| `particle.magic` | `#FFF4A7` | Sparkle/pollen |
| `particle.flower` | `#FF9FC6` | Petal accent |

### 3.4 Contrast rules

- Primary text uses `ink.900` on cream or white; white text is reserved for saturated buttons/ink panels.
- Tile symbols target at least 3:1 contrast and are reinforced by shape/pattern.
- Objective and danger states never rely on color alone: icon, motion, and shape must also change.
- Background art beneath the board stays below 45% local contrast.
- Disabled controls retain at least 70% silhouette opacity and receive no glow.

---

## 4. Typography and global-script system

Text is always live UI text; no menu label, price, objective, number, or call-to-action may be baked into an image. This section establishes the visual type hierarchy. `LOCALIZATION_ARCHITECTURE.md` is the source of truth for the 21 launch locales, font fallback, CJK typography, Arabic shaping/RTL, Devanagari metrics, dynamic resizing, and linguistic QA.

### Recommended families

- **Fredoka:** preferred display/title family. Its rounded terminals match the toy materials while remaining cleaner and less childish than novelty bubble fonts.
- **Nunito Sans:** preferred UI/body/numeric family. It offers friendly geometry, excellent small-size clarity, and broad weight coverage.
- **Noto Sans family:** mandatory multilingual baseline with locale-specific JP, SC, TC, KR, Arabic, and Devanagari families as defined in `LOCALIZATION_ARCHITECTURE.md`.

### Type hierarchy

Type sizes are responsive ratios, not fixed pixels. Let `u = shortest viewport side / 100`.

| Style | Size | Line height | Weight | Use |
|---|---:|---:|---:|---|
| Hero | `13u` | 0.92 | 800–900 | Logo-adjacent title only |
| Display | `8u` | 1.0 | 800 | Victory/failure heading |
| H1 | `6.2u` | 1.08 | 800 | Screen title |
| H2 | `5u` | 1.1 | 750 | Card title |
| Body | `4.1u` | 1.3 | 600 | Instructions/body |
| Label | `4u` | 1.0 | 800 | Primary buttons |
| Caption | `3.1u` | 1.2 | 700 | Counters/support |
| Micro | `2.5u` | 1.1 | 800 | HUD eyebrow only |

- Numeric counters use tabular figures.
- Headings may tighten tracking to `-0.02em`; micro labels may expand to `0.08em`.
- Text uses max lines and layout-driven fitting; arbitrary transform scaling is prohibited.

---

## 5. Shape Grammar and Icon System

### 5.1 Shape grammar

- Dominant shapes: rounded hexagon, seed/teardrop, petal oval, cloud capsule, and softened arch.
- Standard panel corners are superelliptic, not generic Material rounded rectangles.
- Every raised control has a face, a 6–12% depth band, a contact shadow, and an upper highlight.
- Strokes use warm white on colorful objects and colored low-contrast strokes on cream surfaces.
- Sharp 90° corners, hairline icons, flat monochrome Material symbols, and mixed outline/fill families are prohibited.

### 5.2 Icon family specification

- Base grid: 24 units; safe content area: 20 units.
- Stroke: 2.2 units with fully rounded caps and joins.
- Filled cores use small inset highlights and a lower-right material shade.
- Perspective: mostly front orthographic. Physical boosters may use the shared upper-left three-quarter view.
- Each interactive icon has idle, pressed, disabled, notification, and selected variants produced from the same master.

| Icon | Core metaphor | Distinguishing detail |
|---|---|---|
| Settings | Six-petal gear | Seed center, six rounded lobes |
| Play | Soft triangular leaf | Tiny highlight on upper edge |
| Pause | Two seed capsules | Same width/rounding as play |
| Retry | Curved sprout arrow | Leaf arrowhead |
| Shop | Garden awning pouch | No generic cart |
| Booster | Radiant seed vial | Three controlled sparkles |
| Coins | Petal token stack | Flower emboss, no currency sign |
| Stars | Puffy five-point bloom star | Rounded concave gaps |
| Energy | Glowing dew drop | Leaf vein lightning motif |
| Home | Floating-island cottage silhouette | Cloud base |
| Map | Folded cloud path | Three flower nodes |
| Back | Curved leaf arrow | Broad tactile shaft |
| Daily reward | Sunrise gift bud | Ribbon becomes leaves |
| Gift | Seed pod box | Leaf bow |
| Objectives | Flower checklist | Three petal checks |
| Hammer | Toy flower mallet | Rounded wooden/ceramic head |
| Shuffle | Two pinwheel arrows | Center seed pivot |
| Magic brush | Leaf-bristle brush | Rainbow paint bead |
| Locked | Rounded seed padlock | Closed leaf shackle |
| Unlocked | Open leaf shackle | Same body as locked |
| Audio | Seed speaker | Two soft wave bands |
| Music | Sprout note | Note head is a seed |
| Vibration | Floating seed with motion leaves | Symmetric pulse marks |
| Cloud save | Cloud holding glowing seed | Up/check variant |

---

## 6. Responsive UI Kit

### 6.1 Layout unit

All component measurements use `u = shortest safe-area side / 100`. On wide desktop layouts, content receives a responsive max-content region while the world art continues full bleed. No major component is positioned with an absolute device pixel coordinate.

Spacing scale: `1u, 1.5u, 2u, 3u, 4u, 6u, 8u, 12u`. Touch targets are at least `11u × 11u` on phone layouts. Major UI remains inside safe insets; background art may bleed.

### 6.2 Component tokens

| Component | Radius | Stroke | Internal padding | Shadow | Motion/state |
|---|---:|---:|---:|---|---|
| Primary button | `6u` | `0.55u` white | `4u × 8u` | `0 1.6u 3.8u / 25%` plus depth band | Press to 94%, face moves down `1u`; release overshoots 102% |
| Secondary button | `5.2u` | `0.45u` white | `3u × 5u` | `0 1.2u 3u / 20%` | Same rhythm, smaller overshoot |
| Icon button | `50%` or `4.5u` squircle | `0.45u` white | `2.5u` | `0 1u 2.5u / 18%` | Icon squashes 96%; selected halo rotates softly |
| HUD capsule | `5u` | `0.4u` white | `2u × 3.5u` | `0 1u 2.2u / 14%` | Counter bumps only when value changes |
| Standard panel | `7u` | `0.7u` white | `5u` | `0 3u 7u / 25%` | Open slide + scale; close settles downward |
| Dialog | `8u` | `0.8u` white | `6u` | `0 4u 9u / 32%` | Background dims and defocuses in 180 ms |
| Card | `5u` | `0.35u` cream highlight | `4u` | `0 1.4u 3u / 16%` | Selected card rises `1u` and glows |
| Tooltip | `3.5u` | `0.3u` white | `2.2u × 3u` | `0 .8u 1.8u / 18%` | Scale from pointer origin, 120 ms |
| Speech bubble | `5u` + seed tail | `0.4u` white | `3.5u` | `0 1u 2.5u / 16%` | Pip bounce sync; tail points without covering target |
| Progress track | `2u` | inset highlight | `0.4u` | Inner AO | Fill eases; leading glow only while moving |
| Objective chip | `4u` | `0.35u` white | `2u × 3u` | `0 .8u 2u / 14%` | Completed icon blooms, chip remains stable |
| Counter | `4u` capsule | `0.35u` white | `1.8u × 3u` | `0 .7u 1.8u / 15%` | Digit roll + icon nudge |
| Tab | `4u` | none/inset selected | `2.5u × 4u` | Selected under-cushion | Indicator glides with spring |
| Banner | `5u` | `0.45u` white | `3u × 4u` | `0 1.5u 3u / 20%` | Slides from safe top, waits, folds away |
| Badge | `50%` | `0.25u` white | `1.2u` | Small contact shadow | New badge breathes twice, then rests |
| Reward window | `8u` | `0.8u` white/gold | `6u` | `0 4u 10u / 32%` | Content reveals in value order, never all at once |

### 6.3 State treatment

- **Pressed:** face travels toward depth band; scale 94–97%; highlight compresses; sound and haptic align with bottom-out.
- **Disabled:** saturation −55%, elevation −65%, glow off, label remains readable; no tap sound.
- **Focused/hovered:** outer mint halo at 20%, 101.5% scale, icon highlight shifts; used for desktop/controller future.
- **Selected:** persistent colored under-cushion and a small check/seed indicator, not color alone.
- **Warning:** warm orange edge pulse twice; continuous flashing is prohibited.

### 6.4 Screen compositions

#### Home

- Top utility cluster floats independently from the hero composition.
- Logo occupies upper-middle; Pip overlaps neither logo nor Play.
- Play is the strongest depth/color/size object.
- Map and Themes are clearly secondary.
- At least three world planes remain visible on every aspect ratio.

#### Gameplay

- HUD owns the safe top band, tray owns the safe bottom band, board scales within the remainder.
- Objective progress is readable without covering any active cell.
- Drag projection is visible even beneath the finger: stack lifts upward relative to touch by a responsive offset.
- During resolution, HUD remains stable while only affected objective values animate.

#### Level map

- The route travels across a continuous vertical world made from reusable island modules, not a list of cards.
- Nodes live on island landmarks; their placement alternates with meaningful scenery and sight lines.
- Clouds cross between foreground and background, never over tappable nodes.
- Milestones change island architecture and lighting, not only node color.

---

## 7. Animation Bible

Motion follows three rhythms: **tactile** (70–180 ms), **readable gameplay** (180–520 ms), and **world ambience** (4–24 s). Default curves use cubic ease-out for arrival, ease-in for departure, and critically damped springs for toy bounce. Repeated ambient loops use mismatched durations and phases.

| Subject | Timing | Motion recipe | Restraint rule |
|---|---:|---|---|
| Button press | 80–110 ms | Scale 1→.94; face down; shadow shortens | No rotation |
| Button release | 180–240 ms | .94→1.025→1; highlight sweeps | One bounce only |
| Popup open | 360–520 ms | Backdrop 0→55%; card .78/`4u` down→1/0; content stagger | Max 4 stagger groups |
| Popup close | 180–240 ms | Card 1→.96 and `2u` down; backdrop fades | No reverse elastic bounce |
| Placement | 180–260 ms | Snap, 92% squash, 104% rebound, dust ring | Board cells do not all react |
| Merge | 100–150 ms/tile | Short lifted arc, slight trail, arrival compression | Source/destination only |
| Big merge | 350–650 ms | Faster tile cadence, destination aura, local camera pulse | No full-screen shake |
| Clear | 520–780 ms | Compress, halo, upward spiral, petals, score float | Preserve board readability |
| Combo | 420–700 ms | Label scale/tilt settle; particle intensity +20% per tier | One label at a time |
| Coin reward | 650–1100 ms | Fan, hover, curved flight to counter, counter bump | Pool visible coins to 8–12 |
| Star reward | 450 ms each | Draw arc, rotate 18°, seat with glow | Stagger one-by-one |
| Victory | 2.2–3.2 s before CTA | Board wave, butterflies, stars, Pip bounce, reward card | CTA appears by 2.5 s |
| Failure | 700–1100 ms | Board exhales, environment dims 12%, Pip worried shake | No punitive slam |
| Camera | 90–240 ms impulse | Scale/offset under 2.2%, return critically damped | Never impair targeting |
| Clouds | 14–32 s | Horizontal drift + tiny vertical noise | No synchronized wrap |
| Islands | 5–11 s | `0.5–1.2u` vertical bob + tiny tilt | Different phase per island |
| Butterflies | 3–9 s path | Bézier wander, wing sprite 8–12 fps | Avoid important UI |
| Mascot idle | 2.2–3.8 s | Float, ear lag, blink every 3–7 s | Rest periods included |
| Board breathing | 5–8 s | Shadow density and underglow ±3%; no cell displacement | Stops during drag/merge |
| Tray entrance | 140 ms stagger | Rise from `5u`, 108%→100%, shadow settles | First frame remains clear |

### Motion accessibility handoff

Reduced-motion implementation is part of production and composes with localized text scale and RTL layout. It removes camera displacement, continuous bobbing, and large parallax while retaining opacity, color, and short scale cues required to understand state.

---

## 8. Audio Bible

Audio is a soft tactile orchestra: ceramic taps, rubbery thumps, wooden mallets, celesta, glass harmonics, breathy flutes, plucked strings, and airy garden ambience. Harsh casino bells, realistic explosions, loud buzzers, and broadband clicks are prohibited.

| Event | Sound design | Pitch/dynamics | Target length |
|---|---|---|---:|
| Tile pickup | Ceramic fingertip tick + soft suction release | Mid, gentle transient | 90–130 ms |
| Valid hover | Tiny glass/wood tone | Color-mapped subtle pitch; low volume | 35–65 ms |
| Placement | Rounded ceramic seat + felt thump | Low-mid, short tail | 140–220 ms |
| Invalid | Soft wooden wobble + muted downstep | Non-alarming | 160–240 ms |
| Merge | Marimba/celesta note + tile slide | Ascends by sequence position | 120–190 ms/tile |
| Big merge | Layered mallet chord + airy shimmer | Wider, still soft | 380–650 ms |
| Clear | Bubble pop body + glass bloom + petal air | Bright resolving interval | 450–750 ms |
| Combo ×2 | Two-note major cell | Light | 300 ms |
| Combo ×3 | Added third/chime | Medium | 420 ms |
| Combo ×4 | Rising four-note phrase | Medium-high | 520 ms |
| Combo ×5+ | Full “Bloom Blast” cadence | Celebratory, not loud | 700 ms |
| Coin collect | Seed-token ticks resolving into counter | Pitch rises, max 8 audible | 60 ms each |
| Star seat | Warm glock + soft impact | One chord tone per star | 320 ms |
| Menu tap | Rubber/ceramic tick | Consistent across UI | 70–100 ms |
| Popup open | Airy whoosh + felt seat | Upward then stable | 240–360 ms |
| Popup close | Short reverse air + cushion | Downward | 160–230 ms |
| Shop open | Small wind chime curtain | Inviting, no sales alarm | 500 ms |
| Daily reward | Seed pod unfurl + celesta flourish | Warm major sixth | 700–950 ms |
| Booster use | Unique material core + common magic tail | Recognizable at low volume | 450–800 ms |
| Objective complete | Petal flourish + soft choir pad | Clear success signature | 650 ms |
| Victory | Toy orchestra cadence: pizzicato, celesta, flute | 96–108 BPM feel | 2.5–4 s |
| Failure | Felt piano/marimba descent + hopeful final note | Supportive | 1.2–1.8 s |
| Ambient wind | Filtered pink air with leaf detail | Slow, non-loop-obvious | 45–90 s loop |
| Birds | Sparse stylized two-note calls | Distant, randomized | 1–2 s events |
| Magic pollen | Very sparse high glass grains | −24 dB under music | Random events |

### Music direction

- **Home:** 92–100 BPM, celesta, pizzicato strings, marimba, airy pads, occasional flute. Curious, weightless, warm.
- **Gameplay:** 88–104 BPM adaptive layers. Base loop stays focused; merge chains add percussion/harmony layers without restarting.
- **Map:** 84–96 BPM with broader flute/harp motifs and environmental transition stems.
- **Victory:** tonal material derived from gameplay motif so success feels native to the world.
- Loops require seamless tails and alternate stems. Music ducks 2–3 dB under clear/victory and 6 dB under spoken tutorial audio if added later.

### Mix rules

- Independent music, SFX, and ambience buses.
- UI taps never exceed gameplay clear loudness.
- Repeated merge sounds use small pitch/velocity variations and a polyphony cap.
- Lifecycle pause fades music/ambience over 120–250 ms; resume fades over 400–700 ms.

---

## 9. Asset Production Pipeline

### 9.1 Delivery strategy

| Asset family | Master format | Runtime form | Animation owner |
|---|---|---|---|
| Logo/icon marks | SVG/vector master | SVG or raster mip set | Flutter transform |
| Complex characters | Layered PSD/PNG master | WebP/PNG sprite sheet or layers | Flutter/Flame transforms |
| Background skies | Layered raster | WebP/PNG depth layers | Flutter/Flame parallax |
| Clouds/islands/decor | Transparent raster | Atlas/WebP | Flame pooled components |
| UI panels/buttons | 9-slice raster or vector | SVG/9-slice + live effects | Flutter |
| Simple icons | SVG | SVG | Flutter |
| Hex cells/tiles | Procedural + texture masks | Flame canvas/shader | Flame |
| Particles | Small raster atlas/procedural | Pooled atlas/procedural | Flame |
| Copy/numbers | None in art | Live text only | Flutter |
| Audio | 48 kHz/24-bit WAV master | Platform-compressed assets | Audio manager |

### 9.2 Naming

`{screen_or_system}_{asset}_{variant}_{state}_{scale}.{ext}`  
Examples: `ui_button_primary_coral_pressed.svg`, `world_island_small_waterfall_03.webp`, `pip_happy_bounce_sheet.webp`, `sfx_merge_ceramic_04.wav`.

### 9.3 Raster delivery rules

- Work in sRGB. Preserve alpha without colored matte fringe.
- Transparent assets require 8–12% internal safe margin unless an atlas contract overrides it.
- No baked shadows when the runtime must change elevation; supply optional shadow as a separate layer.
- Backgrounds are delivered in separable depth layers. A full composite may be supplied only as a visual reference.
- Mobile texture edges prefer power-of-two atlases where packing materially improves memory.
- Final art is inspected at 100%, 50%, and expected runtime size.

### 9.4 Review gates

1. Silhouette/readability thumbnail review.
2. Palette/material/lighting consistency review.
3. Alpha, safe margin, and technical dimension check.
4. In-engine lighting and motion test.
5. Compact phone, tall phone, and tablet composition check.
6. Performance/atlas/memory review.
7. Final naming and source provenance audit.

---

## 10. Complete Asset Register and Animation Plan

The prompt catalog in section 11 is also the production register. Every entry defines its runtime technique: **S** static raster, **L** layered raster, **SS** sprite sheet, **SVG** vector, **P** procedural, **FW** animated Flutter composition, or **FC** Flame component. “Static” means the bitmap itself is static; the runtime may still animate its transform, light, or parallax.

Coverage includes brand, launcher/splash/loading, seven world themes, Sky Garden layers, home, gameplay board, tiles, cells, FX, full icon family, UI kit, level map, rewards, shop, daily reward, boosters, mascot states, particles, and accessibility variants.

---

## 11. Image Generation Prompt Catalog

### Prompt contract

Every numbered prompt below is standalone and production-oriented. Unless an entry explicitly changes it, use: **premium original soft-3D mobile-game toy art; warm broad upper-left key, cool cyan upper-right fill, soft ambient occlusion; clean rounded silhouettes; controlled coral/aqua/lemon/mint/lavender palette; sRGB; no words, letters, numbers, watermark, copyrighted character, copied UI, casino styling, hard black outlines, flat Material symbols, muddy color, or clipped shadow.** Transparent assets use a perfectly uniform removable chroma key during generation and are delivered as alpha PNG/WebP after edge validation.

### 11.1 Brand, startup, and loading

| ID | Dedicated production prompt | Delivery and motion plan |
|---:|---|---|
| 001 | **Logo bloom mark:** Premium original soft-3D toy emblem: six beveled candy-ceramic hex petals around one glowing seed, front orthographic camera, warm upper-left studio key and cyan rim, coral/aqua/lemon/mint/lavender materials, alpha background, 2048×2048 with 15% safe margin. Used beside live title text. Avoid words, thin detail, external border, existing-game silhouettes, and cast-shadow clipping. | SVG-friendly vector redraw + 2K raster reference; FW 3° petal settle and glow pulse on entry, rests afterward. |
| 002 | **Compact logo mark:** Premium rounded candy-ceramic three-hex sprout emblem, front orthographic camera, warm key/cool fill, coral/mint/aqua with cream seed, alpha background, 1024×1024, bold at 32 px. Used in HUD/loading. Avoid text, gradients that disappear small, copied app marks, sharp corners, and loose particles. | SVG; static master, FW opacity/scale entry only. |
| 003 | **Master app icon:** Premium soft-3D toy icon with Pip’s cream seed face centered in a six-hex candy bloom, front camera, warm halo and cyan fill, full-bleed aqua-periwinkle background, 2048×2048, essential content inside 14% safe area. Avoid text, transparency, borders, extra characters, clutter, dark corners, or casino shine. | S; native Android/iOS mip generation, no runtime motion. |
| 004 | **Adaptive foreground icon:** The same original Pip seed face and six-hex bloom, front orthographic, warm key/cool rim, compact ceramic forms within central 60% safe zone, uniform removable chroma background, 2048×2048. Avoid backdrop, text, outer glow beyond safe zone, small leaves, and asymmetry. | S alpha; Android adaptive foreground, static. |
| 005 | **Adaptive background:** Calm premium aqua-to-periwinkle radial sky with a restrained warm center halo and barely visible pollen bokeh, front-flat plane, 2048×2048, full bleed. Avoid subjects, text, hard horizon, clouds near center, noise, and strong contrast. | S opaque; Android adaptive background, static. |
| 006 | **Splash hero:** Pip floating above a tiny six-hex flower board in a bright Sky Garden, premium soft-3D toy illustration, elevated three-quarter camera, warm upper-left sunlight/cyan fill, portrait 2160×3840, quiet lower third and 12% safe edges. Avoid logo text, UI, dense scenery, extra mascots, clipped ears, and motion blur. | L: Pip, board, petals, sky separately; FW float and gentle fade during load. |
| 007 | **Splash sky layer:** Premium airy cyan-to-periwinkle Sky Garden gradient with warm sun haze in upper-right, front environmental plane, portrait 2160×3840, full bleed. Avoid characters, islands, board, text, hard bands, dark values, and baked foreground. | S/L far plane; FW slow color/bloom breathing. |
| 008 | **Loading seed spinner:** Eight-frame original glowing seed opening into a six-petal flower, soft pearlescent resin, front orthographic, warm key/cyan rim, alpha background, 1024×1024 sheet with equal gutters. Avoid letters, numbers, uneven frame scale, hard spark streaks, and shadows touching cells. | SS, 12 fps loop with a short resting hold. |
| 009 | **Loading cloud wipe:** Three plush pearlescent cloud clusters designed to overlap into a screen wipe, front view, warm white key with blue underside, alpha background, 2048×1024. Avoid faces, gray storm tones, text, flat vector style, and clipped softness. | L alpha; FW opposing horizontal slide with parallax. |
| 010 | **Studio brand card ornament:** Small seed-and-petal corner flourish in premium candy-ceramic style, front orthographic, warm key/cool fill, alpha background, 1024×512. Avoid words, logos from other studios, excessive sparkle, and thin vines. | SVG/S alpha; static with one restrained highlight sweep. |

### 11.2 Sky Garden world layers and environment modules

| ID | Dedicated production prompt | Delivery and motion plan |
|---:|---|---|
| 011 | **Far daytime sky:** Premium magical-garden atmospheric background, cyan zenith to pale periwinkle horizon, warm diffused sun bloom, front environmental camera, portrait 2160×3840 full bleed. Avoid objects, text, banding, hard horizon, stars, or high-contrast center. | S far plane; shader color drift over 18–30 s. |
| 012 | **Far sunset sky:** Premium peach-lavender-to-periwinkle sky, gentle golden horizon and cyan upper fill, front environmental camera, portrait 2160×3840. Avoid objects, text, dramatic storm, dark red, hard gradients, and photographic clouds. | S far plane; theme crossfade, no independent motion. |
| 013 | **Distant cloud bank:** Soft layered pearlescent cloud bank with blue-lavender undersides, wide elevated side camera, warm key/cool ambient, alpha background, 3072×1024. Avoid faces, rain, gray grime, text, hard contours, and center-weighted mass. | L alpha; 0.05× parallax, 30–50 s drift. |
| 014 | **Mid cloud family A:** Six plush rounded cloud clusters, soft toy volume, side/front camera, warm white tops/cyan fill, alpha background, 2048×2048 with wide gutters. Avoid identical silhouettes, faces, storm color, flat icons, and clipped blur. | Atlas alpha; FC drift at varied speeds/phases. |
| 015 | **Mid cloud family B:** Six long wispy cotton-candy clouds with soft curled ends, premium 3D painted style, side camera, sunset peach rim/cool underside, alpha background, 2048×2048. Avoid smoke, realistic vapor, faces, text, hard edges, and dark contrast. | Atlas alpha; FC slow stretch/parallax. |
| 016 | **Foreground mist puffs:** Eight translucent cream-cyan mist puffs, soft volumetric toy style, front camera, diffused light, alpha background, 2048×1024. Avoid opaque clouds, smoke, particles smaller than 8 px, and dark fringe. | Atlas alpha; pooled FC crossing wipes, optional blur. |
| 017 | **Small moss island:** Original floating island with mint moss top, rounded cream-lavender stone underside, tiny coral flowers, elevated 28° three-quarter camera, warm key/cyan fill, alpha background, 2048×2048. Avoid buildings, UI, text, sharp cliffs, copied silhouettes, and clipped shadow. | L alpha: top/decor/base/shadow; FC bob and parallax. |
| 018 | **Waterfall island:** Rounded floating garden island with a toy-like aqua waterfall dissolving into glitter mist, 28° three-quarter camera, warm key/cyan fill, felt moss and chalk stone, alpha background, 2048×2048. Avoid realistic water physics, sharp rock, text, people, and dark caves. | L + SS waterfall; FC 10 fps water and slow bob. |
| 019 | **Flower meadow island:** Broad miniature floating meadow with clustered oversized toy flowers and curved stepping path, 28° camera, warm sunlight/cool fill, felt/ceramic materials, alpha background, 3072×2048. Avoid node numbers, UI, buildings, messy grass, and thin stems. | L alpha; flowers procedural sway, island bob. |
| 020 | **Milestone tree island:** Hero floating island supporting one original round-canopy seed tree with hanging glow buds, 28° camera, warm key/cyan rim, felt leaves and cream bark, alpha background, 3072×3072. Avoid fantasy-franchise trees, faces, text, sharp branches, and dense roots. | L tree/island/buds; buds pulse, canopy sway. |
| 021 | **Cloud bridge island pair:** Two small rounded islands linked by a plush cloud bridge, 28° three-quarter camera, bright warm key/cool fill, moss/stone/cloud materials, alpha background, 3072×2048. Avoid characters, text, hard railings, copied map layouts, and unsafe thin bridge. | L alpha; cloud bridge breathes, islands offset bob. |
| 022 | **Reward cave island:** Friendly hollow seed-pod grotto in a rounded island, gold glow from within, 28° camera, warm key/cyan ambient, ceramic stone and felt moss, alpha background, 2048×2048. Avoid dark cave, skulls, threat, text, realistic minerals, and casino gold. | L alpha; inner glow pulse and drifting motes. |
| 023 | **Distant island silhouettes:** Twelve tiny floating island silhouettes with sparse tree/balloon profiles, soft atmospheric blue-lavender material, elevated side camera, alpha background, 2048×1024. Avoid detailed foreground contrast, text, recognizable buildings, and hard black silhouettes. | Atlas; FC very slow 0.08× parallax. |
| 024 | **Toy balloon set:** Eight distant hot-air balloons shaped like seed pods and flower buds, premium soft-3D, side/elevated view, warm key/cyan fill, alpha background, 2048×1024. Avoid logos, text, stripes resembling brands, baskets with people, and thin ropes. | Atlas alpha; FC vertical drift and slight scale parallax. |
| 025 | **Butterfly set:** Twelve magical toy butterflies in coral/aqua/lemon/lavender with simple dot/leaf wing markings, top three-quarter camera, soft translucent ceramic-paper wings, alpha background, 2048×2048. Avoid realistic insect anatomy, text, dark patterns, thin fragile limbs, and duplicates. | Atlas + 4-frame SS variants; FC Bézier wander. |
| 026 | **Firefly set:** Six glow-seed fireflies with mint/gold cores and translucent petal wings, front/three-quarter camera, soft local bloom, alpha background, 1024×1024. Avoid realistic insects, strong lens flare, text, hard white cores, and black bodies. | Atlas/SS; pooled FC wander and brightness noise. |
| 027 | **Pollen particle atlas:** Thirty-two clean pollen dots, tiny petals, soft stars, and leaf flecks, front orthographic, warm/cool studio light, alpha background, 2048×2048 with gutters. Avoid text, sharp shards, smoke, confetti strips, and inconsistent outlines. | Atlas; pooled FC with wind field. |
| 028 | **Garden flower set:** Twenty original toy flowers in coral/lemon/pink/lavender with rounded ceramic petals and mint felt leaves, 28° camera, warm key/cyan fill, alpha background, 3072×2048. Avoid real botanical complexity, text, thin stems, copied flower logos, and black outlines. | Atlas alpha; FC/FW transform sway, no sprite needed. |
| 029 | **Seed tree modular set:** Three rounded canopy tops, three cream trunks, glow buds, and leaf clusters in matching soft-3D toy materials, 28° camera, consistent warm key/cool fill, alpha background, 3072×3072. Avoid sharp branches, faces, text, photoreal bark, and baked island. | Modular atlas; runtime assembly and sway bones/transforms. |
| 030 | **Waterfall mist atlas:** Soft aqua-white foam curls, mist puffs, droplets, and sparkle grains, front/side camera, luminous but controlled, alpha background, 2048×1024. Avoid realistic splashes, hard blue outlines, text, smoke, and clipped glow. | Atlas/SS; pooled FC at island waterfalls. |
| 031 | **Wind ribbon effects:** Ten nearly transparent curved wind ribbons with leaf/pollen accents, front environmental camera, cool-white pearlescence, alpha background, 2048×1024. Avoid tornado shapes, text, opaque strokes, speed lines over UI, and hard ends. | Atlas; FC slow cross-screen ambient events. |
| 032 | **Sky Garden reference composite:** Complete premium miniature floating Sky Garden with layered sky, islands, clouds, butterflies, balloons, and quiet central board space, elevated 28° camera, warm key/cyan fill, portrait 2160×3840. Avoid UI, text, gameplay pieces, copied scenery, static pasted-backdrop intent, and central clutter. | S reference only; never shipped as single gameplay background. |

### 11.3 UI surfaces, controls, and containers

| ID | Dedicated production prompt | Delivery and motion plan |
|---:|---|---|
| 033 | **Primary coral button master:** Premium raised candy-ceramic coral capsule with cream highlight, soft rubber underside, front orthographic camera, warm key/cyan fill, alpha background, 2048×768 with empty center for live text. Avoid words, icons, flat fill, generic Material shape, hard shadow, and clipped depth. | 9-slice/SVG hybrid; FW press depth, scale, highlight sweep. |
| 034 | **Primary mint button master:** Same proprietary raised capsule language in mint ceramic with deep-mint underside, front orthographic, consistent warm key/cool fill, alpha background, 2048×768 and clear text zone. Avoid labels, symbols, flat vector appearance, random radius, and excessive glow. | 9-slice/SVG; FW press/release states. |
| 035 | **Secondary aqua button:** Smaller raised aqua ceramic capsule with cream edge and rubber depth band, front orthographic, warm key/cyan fill, alpha background, 1536×640. Avoid text, icon, Material styling, strong bevel noise, and black shadow. | 9-slice/SVG; FW tactile state. |
| 036 | **Meta lavender button:** Raised lavender toy capsule with pearl highlight and violet underside, front orthographic, warm key/cool fill, alpha background, 1536×640 and empty center. Avoid text, symbols, flatness, neon purple, and mismatched corners. | 9-slice/SVG; FW tactile state plus selected glow. |
| 037 | **Disabled button treatment:** Raised but lowered-saturation blue-gray ceramic capsule with visible cream rim and shallow depth, front orthographic, soft neutral light, alpha background, 1536×640. Avoid hidden silhouette, text, red warning, full transparency, and glow. | Reference/9-slice token; static disabled visual. |
| 038 | **Circular icon button shell:** Cream frosted-resin circular button with subtle mint edge, soft underside and inset icon well, front orthographic, warm key/cyan fill, alpha background, 1024×1024. Avoid icon, text, perfect flat disk, metallic rim, and harsh shadow. | SVG/9-slice; FW compress and focus halo. |
| 039 | **Squircle utility button shell:** Frosted-cream superellipse with aqua underside and top-edge highlight, front orthographic, warm key/cool fill, alpha background, 1024×1024. Avoid icon, text, Material rectangle, hard corner, and deep shadow. | SVG/9-slice; FW press/selected variants. |
| 040 | **Standard cream panel:** Large frosted cream-resin panel with superelliptic corners, subtle inner mint reflection and separate soft shadow, front orthographic, warm key/cyan fill, alpha background, 2048×2048 with clean content area. Avoid text, icons, ornate frame, flat white, and baked scenery. | 9-slice + separate shadow; FW open/close transform. |
| 041 | **Victory reward panel:** Premium cream-gold seed-pod panel with petal crown, shallow ceramic relief and empty live-content field, front orthographic, celebratory warm key/cyan rim, alpha background, 2048×2048. Avoid text, numbers, coins in content area, casino trim, and excessive sparkle. | L/9-slice; FW crown unfold and glow. |
| 042 | **Failure support panel:** Soft cream/periwinkle panel with gently drooping but recovering leaf corners, front orthographic, cool-soft light with warm center, alpha background, 2048×2048. Avoid sad faces, text, cracks, darkness, punishment imagery, and alarm red. | L/9-slice; FW gentle settle and leaf recovery. |
| 043 | **HUD objective capsule:** Frosted cream horizontal capsule with mint progress channel and left icon well, front orthographic, warm key/cool fill, alpha background, 2048×512. Avoid text, numbers, actual objective icon, flat progress fill, and hard stroke. | 9-slice/SVG; FW fill/glow driven live. |
| 044 | **Currency counter capsule:** Compact cream resin capsule with gold petal-token well, front orthographic, warm key/cool fill, alpha background, 1536×512 and empty numeric field. Avoid numbers, text, currency signs, generic coin stack, and dark bezel. | 9-slice + SVG icon slot; FW digit roll/token nudge. |
| 045 | **Objective chip shell:** Small cream/mint rounded seed capsule with icon well and completion-petal notch, front orthographic, warm key/cyan fill, alpha background, 1024×512. Avoid text, objective art, checkmark baked in, flat Material chip, and thin border. | SVG/9-slice; FW completion bloom. |
| 046 | **Tooltip bubble:** Compact cream speech capsule with adjustable seed-tail, warm key/cool underside, front orthographic, alpha background, 1536×768 and empty live-text area. Avoid words, character art, fixed tail direction, hard border, and comic black outline. | SVG/9-slice; FW scale from target. |
| 047 | **Pip speech bubble:** Larger cloud-seed speech panel with soft leaf-tail and subtle aqua interior tint, front orthographic, warm key/cyan fill, alpha background, 2048×1024. Avoid text, mascot, fixed orientation, flat white, and decorative clutter inside. | 9-slice + reversible tail; FW synchronized with Pip. |
| 048 | **Tab bar tray:** Frosted cream toy tray with three to five soft wells and mint movable under-cushion, front orthographic, warm key/cool fill, alpha background, 2048×512. Avoid labels, icons, fixed tab count cues, Material underline, and harsh separators. | 9-slice + procedural wells; FW sliding cushion. |
| 049 | **Notification banner shell:** Cream/mint floating banner with petal tabs and shallow ceramic depth, front orthographic, warm key/cyan fill, alpha background, 2048×640 and empty content area. Avoid text, icons, red alarm styling, flat snackbar, and corner clipping. | 9-slice; FW top slide and fold-away. |
| 050 | **Reward item card:** Small cream resin display pedestal with gold lower edge, rounded hex item well, front orthographic, warm key/cyan rim, alpha background, 1024×1280. Avoid item art, text, price, casino frame, and black interior. | 9-slice/L; FW selected rise and sparkle. |
| 051 | **Shop product card:** Wider seed-pod card with cream face, mint side band, icon well, live text/price zones, front orthographic, warm key/cool fill, alpha background, 1536×2048. Avoid baked products, words, currency signs, sale bursts, copied store layouts, and flat card. | 9-slice/L; FW entrance stagger/selected lift. |
| 052 | **Daily reward calendar shell:** Seven connected flower-petal wells on a cream garden board, front orthographic, warm key/cyan fill, alpha background, 2048×1536 with live day/reward zones. Avoid numbers, words, reward art, grid-table look, casino calendar, and tiny separators. | L + live cells; FW current bud glow and claim unfurl. |

### 11.4 Unified icon family

| ID | Dedicated production prompt | Delivery and motion plan |
|---:|---|---|
| 053 | **Settings icon:** Original six-lobed flower gear with cream ceramic lobes, mint seed center and small upper-left highlight, front orthographic, warm key/cyan fill, alpha background, 512×512. Avoid generic cog teeth, text, thin outline, Material icon proportions, and dark metal. | SVG master; FW 35° turn on open, press squash. |
| 054 | **Play icon:** Broad coral leaf-shaped triangle with candy-ceramic bevel and cream edge glint, front orthographic, warm key/cool fill, alpha background, 512×512. Avoid generic flat triangle, text, sharp point, media-brand resemblance, and dark shadow. | SVG; FW 96% squash and 4% forward nudge. |
| 055 | **Pause icon:** Pair of rounded aqua seed capsules with matching ceramic bevel and cream glint, front orthographic, warm key/cool fill, alpha background, 512×512. Avoid thin bars, text, flat glyph, uneven spacing, and hard corners. | SVG; FW capsules draw together on press. |
| 056 | **Retry icon:** Mint curved sprout arrow ending in one leaf-shaped head, ceramic-rubber material, front orthographic, warm key/cyan fill, alpha background, 512×512. Avoid generic circular arrow, text, thin stroke, sharp arrowhead, and recycle-symbol resemblance. | SVG; FW 80° wind-up then settle. |
| 057 | **Shop icon:** Original cream seed-pouch storefront with coral petal awning and mint clasp, front orthographic, warm key/cyan fill, alpha background, 512×512. Avoid shopping cart, text, price tags, brand awning, and hard building detail. | SVG; FW awning bounce and tiny glow on offer. |
| 058 | **Booster category icon:** Pearlescent seed vial with three controlled gold sparkles and mint stopper, front orthographic, warm key/cyan rim, alpha background, 512×512. Avoid potion-franchise shapes, text, skulls, excessive stars, and glass realism. | SVG/L; FW liquid glow rise, sparkles pooled. |
| 059 | **Petal currency icon:** Thick gold toy token embossed with a six-petal flower, slight upper-left three-quarter camera, warm key/cool fill, alpha background, 512×512. Avoid real currency symbols, text, casino coin, realistic metal scratches, and clipped rim. | SVG + 3D reference; FW 12° flip/counter bump. |
| 060 | **Star icon:** Puffy five-point lemon bloom-star with rounded concave gaps, ceramic face and gold underside, front orthographic, warm key/cyan rim, alpha background, 512×512. Avoid sharp star, text, metallic casino shine, eyes, and black outline. | SVG; FW seat spin and glow pulse. |
| 061 | **Energy icon:** Glowing aqua dew drop containing a mint leaf-vein bolt, front orthographic, pearlescent material, warm key/cyan rim, alpha background, 512×512. Avoid generic lightning circle, text, battery shape, realistic water, and white clipping. | SVG/L; FW internal light sweep. |
| 062 | **Home icon:** Tiny cream seed cottage on a mint floating cloud-island, front three-quarter 15° camera, warm key/cool fill, alpha background, 512×512. Avoid generic house outline, text, chimney smoke, detailed architecture, and copied home icon. | SVG-friendly layered icon; FW island micro-bob. |
| 063 | **Map icon:** Folded aqua cloud path carrying three coral flower nodes, front orthographic, candy-resin material, warm key/cool fill, alpha background, 512×512. Avoid paper map clichés, pins, text, geographic shapes, and thin routes. | SVG; FW path highlight travels once. |
| 064 | **Back icon:** Wide lavender curved leaf-arrow with ceramic bevel and rounded tail, front orthographic, warm key/cool fill, alpha background, 512×512. Avoid generic chevron, text, sharp head, thin line, and browser-icon styling. | SVG; FW 5% left nudge on press. |
| 065 | **Daily reward icon:** Coral seed-pod gift opening into a lemon sunrise and mint leaves, front orthographic, warm celebratory key/cyan rim, alpha background, 512×512. Avoid calendar numbers, text, ribbon clichés, casino rays, and excessive sparkles. | SVG/L; FW bud opens, sun rises on notification. |
| 066 | **Gift icon:** Cream ceramic seed-pod box with coral leaf-bow and gold clasp, slight upper-left three-quarter camera, warm key/cool fill, alpha background, 512×512. Avoid generic square present, text, branded ribbon, hard corners, and metallic clutter. | SVG/L; FW bow bounce on claim. |
| 067 | **Objectives icon:** Cream flower checklist with three petal rows and mint seed checks, front orthographic, warm key/cool fill, alpha background, 512×512. Avoid words, lines suggesting text, clipboard cliché, sharp checkmarks, and flat Material style. | SVG; FW petals check sequentially. |
| 068 | **Hammer booster icon:** Friendly flower mallet with cream ceramic blossom head, mint handle and coral grip, upper-left three-quarter camera, warm key/cyan fill, alpha background, 768×768. Avoid weapon realism, text, metal hammer, damage cracks, and copied booster shapes. | L/SVG hybrid; FW preview tilt and soft impact squash. |
| 069 | **Shuffle booster icon:** Two broad aqua/coral pinwheel arrows around a gold seed pivot, front orthographic, candy ceramic, warm key/cool fill, alpha background, 768×768. Avoid generic crossing arrows, text, thin loops, recycle symbol, and neon trail. | SVG; FW 140° pinwheel spin on use. |
| 070 | **Magic brush booster icon:** Lavender seed-handle brush with mint leaf bristles and one rainbow candy paint bead, upper-left three-quarter camera, warm key/cyan rim, alpha background, 768×768. Avoid realistic brush, text, messy paint, copied magic wand, and thin handle. | L/SVG hybrid; FW arc swipe and color bead sparkle. |
| 071 | **Extra slot booster icon:** Glowing cream hex cell unfolding mint petal hinges, front elevated camera, warm key/cyan rim, alpha background, 768×768. Avoid plus sign as sole meaning, text, portal imagery, generic grid icon, and harsh rays. | SVG/L; FW six hinges unfold and settle. |
| 072 | **Locked icon:** Rounded gold seed padlock with closed mint leaf shackle, front orthographic, warm key/cool fill, alpha background, 512×512. Avoid realistic security lock, text, black keyhole, sharp metal, and dark warning. | SVG; static idle, tiny denied wobble. |
| 073 | **Unlocked icon:** Matching gold seed lock body with mint leaf shackle opened to upper-right, front orthographic, warm key/cool fill, alpha background, 512×512. Avoid different body design, text, flying parts, hard metal, and checkmark dependency. | SVG; FW shackle spring open. |
| 074 | **Audio icon:** Cream seed speaker with coral center and two soft aqua sound petals, front orthographic, warm key/cool fill, alpha background, 512×512. Avoid generic speaker box, text, thin waves, black cone, and Material glyph. | SVG; FW waves breathe when enabled. |
| 075 | **Music icon:** Lavender sprout-shaped musical note with a seed note-head and mint leaf flag, front orthographic, warm key/cool fill, alpha background, 512×512. Avoid stave, text, generic eighth note silhouette, thin stem, and black fill. | SVG; FW 4° rhythmic sway when enabled. |
| 076 | **Vibration icon:** Cream floating seed flanked by two symmetric mint motion leaves, front orthographic, warm key/cyan fill, alpha background, 512×512. Avoid phone silhouette, text, thin vibration lines, alarm marks, and harsh movement. | SVG; FW two short lateral pulses on test. |
| 077 | **Cloud-save icon:** Plush white-aqua cloud cradling one glowing mint seed with a subtle upload sprout, front orthographic, warm key/cyan fill, alpha background, 512×512. Avoid provider logos, text, generic upload arrow, flat cloud, and hard white clipping. | SVG/L; FW seed rises and seats with check state. |
| 078 | **Close icon:** Two crossing coral leaf capsules forming a soft X, front orthographic, warm key/cool fill, alpha background, 512×512. Avoid sharp X, text, thin stroke, red danger semantics, and generic Material close. | SVG; FW compress/rotate 8° on press. |
| 079 | **Info icon:** Aqua dew-drop badge containing a cream seed dot and short rounded stem, front orthographic, warm key/cool fill, alpha background, 512×512. Avoid letterform-like typography, text, generic circle-i, thin line, and dark fill. | SVG; static with focus glow. |
| 080 | **Check icon:** Mint two-leaf sprout bent into a readable check silhouette, front orthographic, ceramic-rubber material, warm key/cool fill, alpha background, 512×512. Avoid generic checkmark, text, thin stroke, sharp angle, and green-only meaning without container. | SVG; FW draws/grows from seed. |

### 11.5 Gameplay board, tiles, cells, and effects

| ID | Dedicated production prompt | Delivery and motion plan |
|---:|---|---|
| 081 | **Board pedestal:** Floating cream-resin garden tray shaped as a broad soft flower/hex platform, elevated 25° camera, warm upper-left key/cyan fill, mint underside and soft detached shadow, alpha background, 3072×2048. Avoid cells baked in, text, rectangular board, hard metallic trim, and copied board silhouettes. | L alpha base/shadow/highlight; FC breathing shadow/light. |
| 082 | **Empty hex cell master:** Inset frosted cream hex socket with mint reflected edge, visible toy depth and central seed dimple, elevated 25° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid tile color, text, icon, flat polygon, honeycomb texture, and black outline. | P preferred with texture reference; FC hover/valid shader. |
| 083 | **Valid landing cell:** Same proprietary cream socket awakened by mint inner glow, soft rotating pollen ring and raised rim, elevated 25° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid checkmark, text, neon ring, thick outline, and obscured center. | P/FC shader + pooled pollen, not a static shipped bitmap. |
| 084 | **Invalid/occupied dim state:** Same cell socket under a soft cool-navy translucent veil with lowered saturation and stable readable rim, elevated 25° camera, neutral light, alpha background, 1024×1024. Avoid red X, text, full opacity, blinking, and black fill. | P/FC material state. |
| 085 | **Blocked stone cell:** Rounded cream-lavender stone plug with shallow leaf-vein crack and moss edge, elevated 25° camera, warm key/cool fill, alpha background, 1024×1024. Avoid skulls, text, dark boulder, sharp cracks, and realistic rock noise. | P + texture mask; FC nearby-clear nudge. |
| 086 | **Locked cell:** Cream socket covered by three gold leaf bands around a central seed lock, elevated 25° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid text, chains, realistic padlock, harsh danger color, and cluttered center. | L/P; FC bands retract when unlocked. |
| 087 | **Ice cell stage one:** Cream hex socket under a translucent aqua candy-ice cap with rounded frost petals and visible cell beneath, elevated 25° camera, warm key/cyan rim, alpha background, 1024×1024. Avoid realistic sharp ice, text, opaque blue, snowstorm, and hard shards. | L/P shader; FC crack-light response on damage. |
| 088 | **Ice cell stage two:** Partially melted aqua candy-ice rim with two broad soft cracks and droplets, same elevated camera/light/material as stage one, alpha background, 1024×1024. Avoid sharp fragments, text, dark cracks, realism, and different cell scale. | L/P; FC dissolve and droplet particles. |
| 089 | **Flower cell dormant:** Cream socket containing a closed coral-mint seed bud, elevated 25° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid text, open flower, detailed botany, flat symbol, and clipped leaves. | L/FC; bud breathing transform. |
| 090 | **Flower cell bloomed:** Same socket with a joyful six-petal coral/lemon toy flower, elevated 25° camera, warm celebratory key/cyan rim, alpha background, 1024×1024. Avoid text, realistic flower, excessive petals, face, and different camera. | L/SS 8-frame bloom or layered transforms. |
| 091 | **Butterfly cell cocoon:** Cream socket holding a pearlescent leaf cocoon with aqua glow seam, elevated 25° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid cage, text, sad face, realistic chrysalis, and dark restraint imagery. | L/FC; seam pulse and release burst. |
| 092 | **Portal cell pair:** Two matching cream sockets with pearlescent lavender-aqua liquid centers, one clockwise and one counter-clockwise petal rim, elevated 25° camera, warm key/cyan fill, alpha background, 2048×1024. Avoid sci-fi machinery, text, black void, harsh neon, and copied portal motifs. | P shader/FC; paired swirl phase, future feature. |
| 093 | **Coral Star tile:** Thick rounded pointy-top hex tile in coral candy ceramic with broad cream highlight, darker coral side, embossed five-point star, elevated 25° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid text, flat polygon, generic gem, black outline, and clipped thickness. | P geometry + material mask; FC stack/drag/merge transforms. |
| 094 | **Aqua Wave tile:** Thick rounded pointy-top hex tile in aqua candy ceramic, broad cream highlight, teal side, embossed double-wave symbol, elevated 25° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid text, flat polygon, water photo texture, black outline, and camera mismatch. | P + mask; FC. |
| 095 | **Lemon Sun tile:** Thick rounded pointy-top lemon ceramic hex with warm highlight, ochre side and embossed sun disc/rays, elevated 25° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid text, warning-sign yellow, sharp rays, black outline, and flat icon. | P + mask; FC. |
| 096 | **Lavender Moon tile:** Thick rounded lavender ceramic hex with pearl highlight, violet side and embossed crescent, elevated 25° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid text, dark night palette, thin crescent, black outline, and neon purple. | P + mask; FC. |
| 097 | **Mint Leaf tile:** Thick rounded mint ceramic hex with soft cream highlight, deep-mint side and embossed two-leaf sprout, elevated 25° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid text, realistic leaf texture, low contrast, black outline, and flatness. | P + mask; FC. |
| 098 | **Orange Flame tile:** Thick rounded orange ceramic hex with peach highlight, burnt-orange side and embossed rounded flame, elevated 25° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid text, realistic fire, danger styling, sharp flame, and black outline. | P + mask; FC. |
| 099 | **Pink Heart tile:** Thick rounded pink ceramic hex with cream highlight, raspberry side and embossed soft heart, elevated 25° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid text, candy-brand marks, thin heart, black outline, and excessive gloss. | P + mask; FC. |
| 100 | **Golden collectible tile:** Thick rounded cream-gold ceramic hex with brushed-toy-gold side and embossed flower seed, elevated 25° camera, warm key/cyan rim, alpha background, 1024×1024. Avoid real currency sign, casino gold, text, mirror metal, and crown. | P + rare-material shader; FC slow glint and collection arc. |
| 101 | **Placement dust atlas:** Sixteen soft cream/mint dust puffs, pollen dots and tiny leaf curls, top/side camera matching board, warm key/cyan fill, alpha background, 2048×1024. Avoid smoke, dirt brown, text, explosive burst, and hard circles. | Atlas; pooled FC, 350 ms max. |
| 102 | **Clear flower particle atlas:** Twenty-four coral/lemon/pink petals, warm stars, mint leaves and soft glow seeds, front/board camera mix, warm key/cyan rim, alpha background, 2048×2048. Avoid confetti strips, text, sharp shards, fireworks, and inconsistent material. | Atlas; pooled FC spiral with color variants. |
| 103 | **Merge trail atlas:** Eight soft pearlescent curved streaks with seed dots and fading mint/aqua edges, board-level three-quarter camera, controlled glow, alpha background, 2048×1024. Avoid laser beams, text, thick opaque ribbons, speed-line clutter, and clipped tails. | Atlas/procedural spline; FC trails tied to real transfers. |

### 11.6 Level map, rewards, collection, shop, and boosters

| ID | Dedicated production prompt | Delivery and motion plan |
|---:|---|---|
| 104 | **Current level node:** Raised coral flower-seed pedestal with cream rim, gold center well and soft cloud shadow, elevated 25° map camera, warm key/cyan fill, alpha background, 1024×1024. Keep center empty for live number. Avoid text, digits, generic circle, copied map node, and hard outline. | L/SVG shell; FW pulse halo and tiny flag-leaf wave. |
| 105 | **Completed level node:** Mint ceramic flower pedestal with cream rim and three separate star seats, elevated 25° map camera, warm key/cyan fill, alpha background, 1024×1024. Avoid stars baked in, text, digits, generic check circle, and casino gold. | L/SVG; live stars seat individually. |
| 106 | **Locked level node:** Lowered blue-gray seed pedestal wrapped by one gold leaf lock band, elevated 25° map camera, soft neutral light, alpha background, 1024×1024. Avoid text, number, chain, red warning, and black lock. | L/SVG; static with denied leaf wobble. |
| 107 | **Boss/milestone node:** Large cream-gold blossom pedestal with six colored petal sockets and a central live-number well, elevated 25° map camera, warm hero key/cyan rim, alpha background, 1536×1536. Avoid crown, text, digits, copied boss nodes, casino rays, and aggressive spikes. | L/SVG; FW petals unfurl when unlocked. |
| 108 | **Map path segment:** Curved chain of rounded cream stepping seeds with mint moss edges, elevated 25° camera, warm key/cool fill, alpha background, 2048×1024. Avoid arrows, text, straight dotted line, flat vector path, and fixed node positions. | Modular atlas; runtime spline placement, subtle highlight travel. |
| 109 | **Map bridge module:** Small cream-stone arch bridge with mint moss and coral flower posts, elevated 28° camera, warm key/cyan fill, alpha background, 2048×1024. Avoid people, text, realistic masonry, thin railings, and clipped shadow. | L alpha; flowers sway, shadow follows island bob. |
| 110 | **Map waterfall gate:** Twin rounded island cliffs with a toy aqua waterfall curtain and gold seed arch, elevated 28° camera, warm key/cyan fill, alpha background, 2048×2048. Avoid dark gate, text, realistic water, sharp rock, and fantasy-franchise motifs. | L + SS water; opens after milestone. |
| 111 | **Map flower arch:** Original arch made from cream seed branches and oversized coral/mint toy blossoms, elevated 28° camera, warm key/cyan fill, alpha background, 1536×1536. Avoid wedding text, realistic thin vines, dense leaves, copied theme-park arch, and black gaps. | L modular; FC flower sway and pollen. |
| 112 | **Map pinwheel decoration:** Six-petal coral/aqua/lemon garden pinwheel on a cream seed post, elevated 28° camera, warm key/cyan fill, alpha background, 1024×1024. Avoid text, sharp blades, real wind turbine, candy branding, and thin pole. | L/SVG; FC slow wind-driven rotation. |
| 113 | **Map lantern buds:** Set of eight mint-stem lantern flowers with warm gold seed lights, elevated 28° camera, dusk key/cyan fill, alpha background, 2048×1024. Avoid text, metal streetlights, flame, dark horror mood, and tiny unreadable forms. | Atlas; FC independent light pulse. |
| 114 | **Reward chest closed:** Original rounded cream ceramic seed chest with mint leaf lid, brushed-toy-gold clasp and coral side petals, elevated 25° camera, warm key/cyan fill, alpha background, 1536×1536. Avoid pirate chest, text, realistic wood, skull, casino jewels, and copied chest proportions. | L parts; FW/FC lid anticipation, clasp glow. |
| 115 | **Reward chest open:** Same seed chest open with warm interior glow, rising petals and empty reward staging area, elevated 25° camera, hero key/cyan rim, alpha background, 1536×1536. Avoid items baked in, text, currency signs, blinding glow, and mismatched chest design. | L + pooled particles; lid spring and reward reveal. |
| 116 | **Petal coin stack:** Five arrangements of thick gold petal tokens with flower emboss, upper-left three-quarter camera, warm key/cyan fill, alpha background, 2048×1024. Avoid currency symbols, text, casino piles, realistic scratches, and identical rotations. | Atlas; FW/FC curved reward flight. |
| 117 | **Star reward set:** Three puffy ceramic bloom stars—unlit cream, earned lemon-gold, perfect pearlescent—with matching front camera/light, alpha background, 1536×512. Avoid text, sharp stars, faces, metallic casino shine, and mixed styles. | SVG/L; FW scale-seat/glow states. |
| 118 | **Daily reward seed pod:** Large cream-and-coral seed pod closed around a gold glow, elevated 20° camera, warm key/cyan rim, alpha background, 1536×1536. Avoid gift-box cliché, text, calendar numbers, realistic fruit, and excessive ribbon. | L parts; FW pod leaves unfold on claim. |
| 119 | **Theme collection pedestal:** Cream floating display island with rotating mint flower platform and soft spotlight well, elevated 20° camera, warm key/cyan fill, alpha background, 2048×1536. Avoid theme item baked in, text, museum realism, hard spotlight cone, and dark base. | L; FW platform rotates 3–5° idle, item injected live. |
| 120 | **Shop seed pouch:** Plump cream fabric-toy pouch filled with gold petal tokens, mint drawstring and coral flower tag without text, upper-left three-quarter camera, warm key/cyan fill, alpha background, 1536×1536. Avoid real money, text, dollar marks, casino sack, and photoreal fabric. | L; FW pouch bounce and token glints. |
| 121 | **Hammer booster illustration:** Hero product render of the flower mallet over a cream hex socket with a soft mint impact ring, elevated 25° camera, warm key/cyan rim, alpha background, 1536×1536. Avoid destruction, cracks, text, weapon energy, debris, and copied booster art. | L + procedural ring; preview tilt, confirmation hold, soft impact. |
| 122 | **Shuffle booster illustration:** Three candy stacks orbiting the coral/aqua pinwheel seed in a clean curved flow, elevated 25° camera, warm key/cyan fill, alpha background, 1536×1536. Avoid arrows with text, motion blur hiding colors, copied booster composition, casino shuffle, and clutter. | L pieces + procedural paths; FW/FC orbit then tray swap. |
| 123 | **Extra-slot booster illustration:** One dormant stone cell blossoming into a glowing cream playable socket via six mint petal hinges, elevated 25° camera, warm key/cyan rim, alpha background, 1536×1536. Avoid plus text, violent break, copied unlock art, harsh rays, and dark before-state. | L before/after + procedural petals; FC unfold. |
| 124 | **Magic-brush booster illustration:** Lavender leaf brush sweeping a soft rainbow bead across the top tile of a stack, elevated 25° camera, warm key/cyan rim, alpha background, 1536×1536. Avoid text, messy paint, obscured symbol, copied magic wand, and neon trail. | L + spline trail; FC swipe and real color-state change. |
| 125 | **Rewarded-continue placeholder card art:** Pip offering one glowing extra-cell seed beside a friendly partially full board, elevated 20° camera, warm hopeful key/cyan fill, alpha background, 2048×1536. Avoid ad logos, play button, text, guilt, sad face, currency, and dark urgency. | L reference/art; FW Pip gesture and seed pulse. |
| 126 | **Starter-pack placeholder art:** Original arrangement of a seed pouch, four boosters, flower chest and petals on a cream floating display island, elevated 20° camera, warm key/cyan rim, alpha background, 2048×1536. Avoid price, text, sale badge, casino pile, copied store composition, and clutter overlap. | L product composition; FW item stagger only. |

### 11.7 Pip mascot and supporting character production

| ID | Dedicated production prompt | Delivery and motion plan |
|---:|---|---|
| 127 | **Pip neutral turnaround:** Original tiny floating seed creature, warm-cream round seed body, two mint-teal leaf ears, teal hands/feet, kind navy eyes and coral cheeks; front, side, back and three-quarter orthographic views; soft-3D clay-toy material; warm key/cyan fill; uniform chroma background; 3072×2048. Avoid text, extra limbs, wings, clothing, franchise resemblance, cast shadows, and scale drift. | Layered reference; rig/layer masters derived, static sheet. |
| 128 | **Pip idle pose:** Same Pip in relaxed floating three-quarter pose, leaf ears gently open, tiny warm pollen tail, soft-3D toy material, warm key/cyan rim, alpha background, 1536×1536. Avoid text, floor, cast shadow, extra props, different proportions, and cropped ears. | L parts; FW/FC float, ear lag, blink. |
| 129 | **Pip blink sheet:** Same Pip head/body locked in place across six frames: open, half, closed, closed hold, half, open; front three-quarter camera, identical studio light/material, chroma background, 3072×1024. Avoid body movement, text, scale drift, eye-shape inconsistency, and changing mouth. | SS 12 fps event, randomized every 3–7 s. |
| 130 | **Pip happy bounce sheet:** Same Pip performing anticipation, upward squash/stretch, peak joy and soft landing across ten evenly spaced frames, front three-quarter camera, warm celebratory key/cyan rim, chroma background, 4096×2048. Avoid text, floor, extra sparkles baked into body frames, proportion drift, and clipped ears. | SS or layered rig; 18–24 fps one-shot. |
| 131 | **Pip worried shake sheet:** Same Pip with supportive worried brows and small side-to-side leaf-ear lag across eight frames, front three-quarter camera, cool-soft fill with warm face light, chroma background, 3072×1536. Avoid tears, fear, text, punishment, extreme distortion, and dark lighting. | SS/layer rig; 16 fps one-shot, low amplitude. |
| 132 | **Pip pointing pose:** Same Pip floating with one teal hand and one leaf ear directing attention toward a target, front three-quarter camera, warm key/cyan fill, alpha background, 1536×1536. Avoid text, arrow prop, extra fingers, changed body, clipped gesture, and cast shadow. | L parts; FW arm/ear gesture can mirror horizontally. |
| 133 | **Pip sleep sheet:** Same Pip curled gently with leaf ears forming a blanket shape, slow breathing and one tiny pollen dream bubble across eight frames, front three-quarter camera, soft dusk key/cyan-lavender fill, chroma background, 3072×1536. Avoid “Z” letters, text, bed, sadness, dark scene, and scale drift. | SS/layer rig; 10 fps loop with long hold. |
| 134 | **Pip victory hero:** Same Pip leaping upward with open joyful pose, three independent petal and pollen layers, front three-quarter camera, warm hero key/cyan-gold rim, alpha background, 2048×2048. Avoid trophy text, crown, copied victory pose, extra limbs, confetti wall, and clipped glow. | L parts + pooled particles; FW/FC victory arc. |
| 135 | **Pip failure support hero:** Same Pip leaning forward with encouraging smile and one offered glowing seed, front three-quarter camera, warm face key/cool fill, alpha background, 2048×2048. Avoid crying, text, blame, dark background, pointing at player, and sad punishment. | L parts; FW small worried settle then hopeful seed pulse. |
| 136 | **Pip tutorial handoff:** Same Pip holding a floating cream hex tile beside a separate clear target-cell gesture space, front three-quarter camera, warm key/cyan fill, alpha background, 2048×1536. Avoid written instructions, hand cursor baked in, copied tutorial composition, wrong tile perspective, and clutter. | L separate Pip/tile; FW points, tile path handled live. |
| 137 | **Pip map explorer:** Same Pip wearing only a small original mint leaf satchel, floating toward a distant island while waving, 28° map camera, warm key/cyan rim, alpha background, 2048×1536. Avoid other clothing, text, franchise explorer cues, compass logo, extra props, and clipped ears. | L parts; FC route-follow and wave event. |
| 138 | **Butterfly friend hero:** One original larger magical butterfly with coral/aqua petal wings, gold seed body and simple friendly motion silhouette, top three-quarter camera, warm key/cyan rim, alpha background, 1536×1536. Avoid human face, text, realistic insect anatomy, mascot franchise resemblance, and thin black legs. | L + 8-frame wing SS; FC release objective. |

### 11.8 Future world-theme key art and modular asset anchors

| ID | Dedicated production prompt | Delivery and motion plan |
|---:|---|---|
| 139 | **Candy Laboratory theme key:** Original miniature soft-futuristic candy lab floating in pastel sky, rounded cream machines, aqua tubes and coral/lemon ingredients, elevated 28° camera, warm key/cyan fill, portrait 2160×3840. Avoid text, scientists, brand candy, sterile white realism, copied match-game labs, and central gameplay clutter. | S reference + future L extraction; animated tubes/bubbles planned. |
| 140 | **Moon Playground theme key:** Original toy moon playground on floating lavender planetoids with cream craters, mint slides and gold star seeds, elevated 28° camera, cool moon key/warm fill, portrait 2160×3840. Avoid space-agency marks, text, astronauts, dark black space, franchise planets, and central clutter. | S reference + future L extraction; orbit/parallax planned. |
| 141 | **Coral World theme key:** Original soft-toy underwater coral garden with rounded coral trees, bubble seeds, aqua light shafts and floating shell islands, elevated 28° camera, warm coral key/cyan water fill, portrait 2160×3840. Avoid realistic fish, text, dark ocean, copied underwater game art, sharp coral, and central clutter. | S reference + future L extraction; bubbles/caustics planned. |
| 142 | **Neon Toy City theme key:** Original friendly miniature night toy city with rounded lavender buildings, mint/coral light windows and cloud roads, elevated 28° camera, soft neon key/cyan fill, portrait 2160×3840. Avoid cyberpunk darkness, text signs, cars/brands, casino neon, hard skyscrapers, and central clutter. | S reference + future L extraction; light-window sequences planned. |
| 143 | **Dinosaur Jungle theme key:** Original playful prehistoric floating jungle with rounded fern trees, giant cream eggs, soft waterfall and distant toy dinosaur silhouettes, elevated 28° camera, warm sun key/cyan fill, portrait 2160×3840. Avoid scary dinosaurs, text, franchise resemblance, realistic violence, muddy green, and central clutter. | S reference + future L extraction; leaves/water/distant silhouettes planned. |
| 144 | **Ice Cream Kingdom theme key:** Original floating dessert garden with cream wafer islands, pastel scoop trees, mint candy paths and soft cloud cream, elevated 28° camera, warm key/cyan fill, portrait 2160×3840. Avoid food brands, text, excessive sticky gloss, copied candy worlds, brown mud, and central clutter. | S reference + future L extraction; scoop bounce/sprinkles planned. |
| 145 | **Theme transition portal:** Pearlescent flower portal opening between two miniature world palettes, rounded seed frame, elevated 28° camera, warm key/cyan rim, alpha background, 2048×2048. Avoid sci-fi gate, text, black void, harsh neon, franchise symbols, and sharp energy. | L + P shader; FC palette crossfade and petal iris. |

The catalog contains **145 dedicated production prompts**. Asset generation is followed by silhouette review, alpha cleanup, color-token correction, in-engine lighting, runtime-size inspection, and animation handoff; generation output is never accepted directly into production without those gates.

---

## 12. Responsive Composition Rules

This section defines spatial responsiveness and is used together with the localization-driven measurement, reflow, and RTL rules in `LOCALIZATION_ARCHITECTURE.md`.

### 12.1 Device classes

| Class | Composition rule |
|---|---|
| Compact portrait phone | Reduce decorative overlap and Pip scale; preserve touch targets and board first. Use two-row secondary actions only when necessary. |
| Standard/tall portrait phone | Canonical composition; add vertical world breathing room rather than enlarging every control. |
| Large phone | Board and tray grow until readability optimum; extra width becomes side scenery/negative space. |
| Portrait tablet | Use a centered gameplay column at 68–78% safe width, richer side islands/parallax, and wider dialogs without oversized text. |
| Landscape tablet/future desktop | World becomes two-column where useful: map/meta panel beside hero area; gameplay board remains centered with side HUD modules. Never stretch portrait UI edge-to-edge. |

### 12.2 Scaling model

- World camera, UI scale, and text scale are independent systems.
- The board computes a bounding box from active axial cells, then chooses the largest radius fitting the gameplay safe rectangle.
- A panel grows its content region before it grows decoration; corner art remains pinned to normalized anchors.
- Decorative density increases with available area; functional density does not.
- Touch/hover targets use normalized minimums and do not shrink to solve overflow.
- Safe-area insets are added to layout regions, not subtracted from individual control sizes.

### 12.3 Target-layout review matrix

Every approved screen receives captures and interaction review at:

- 360 × 800 compact phone
- 390 × 844 standard phone
- 430 × 932 tall/large phone
- 768 × 1024 compact portrait tablet
- 820 × 1180 large portrait tablet
- One future desktop reference at 1440 × 900

Review checks: board visibility, reachable tray, safe insets, hero hierarchy, tap-target separation, modal fit, parallax crop, visual-weight balance, and no decorative obstruction.

---

## 13. Living-Screen UX Rules

“Alive” does not mean every object moves continuously. Each screen uses one dominant motion, one secondary motion, and sparse micro-events. Motion hierarchy prevents visual noise and battery waste.

### 13.1 Global rules

- A screen may never be a flat color plus static card; it needs at least three visual depth planes.
- At least one ambient system runs when the screen is idle, with natural rest periods.
- Interactive controls respond within one frame visually; sound/haptic arrives at bottom-out.
- No transition blanks to an empty screen. Clouds, petals, or shared-world camera motion bridge navigation.
- Background motion slows while a modal is open, focusing attention without freezing the universe.
- Loading communicates ongoing life with Pip, seed bloom, or cloud wipe—not a generic platform spinner.
- Notifications invite; they never flash continuously or cover a primary action.

### 13.2 Home screen direction

The home is a hero diorama, not a menu grid. The sky and mid-clouds establish breadth, the logo and Pip create character, and the large Play control anchors action. Currency/settings/daily reward occupy a light utility band. Map and collection/theme are secondary garden objects. Pip cycles through float, glance, blink, and occasional interaction with a passing butterfly. The Play button may breathe once after the screen settles, then rest.

### 13.3 Level map direction

The map is a continuous magical journey through floating island chapters:

1. Camera follows a loose S-curve through depth, not a straight vertical list.
2. Nodes attach to landmarks such as flower clearings, bridges, tree roots, waterfall ledges, and cloud gates.
3. Every 5 levels introduces a stronger landmark; every 10 levels changes light architecture and island scale.
4. Completed regions become more alive: flowers bloom, lantern buds light, butterflies return, and reward caves open.
5. Locked regions remain visible through cloud layers to create anticipation.
6. Treasure has a clear spatial home and a visible future unlock relationship.
7. Reusable modules rotate, mirror, recolor only within defined lighting/material tokens; repetition must not be obvious in adjacent screens.

### 13.4 Gameplay direction

- The board’s underglow/shadow “breathes” subtly only while idle.
- Tile stacks communicate height through side bands, AO, and top displacement—not through a text count alone.
- Dragging raises the stack above the finger, enlarges it 5–8%, separates its shadow, and wakes valid sockets.
- Hover uses a mint light ring plus a soft haptic/audio tick only when entering a new valid cell.
- Invalid release returns with a gentle wobble and quiet sound; no loss animation.
- Merge animations always reflect real tile transfers. No decorative tile may imply a state change that did not occur.
- Clear resolution completes before victory logic displays.
- Camera impulse is local and proportional; reduced motion keeps light/particle confirmation without displacement.

### 13.5 Popup and reward direction

- Popups are layered garden objects with depth and an environmental dim, never stock system dialogs.
- Content reveals in comprehension order: heading → reward/objective → result → primary action → secondary action.
- Reward objects have a 450–900 ms hero moment, then move to their actual counter or inventory location.
- The close control is always safe-area reachable and visually secondary to the primary action.

---

## 14. Technical Art and Performance Budget

### 14.1 Frame and memory goals

- 60 FPS target on a representative mid-range Android device; frame budget 16.67 ms.
- Rule resolution occurs only on board mutation, never every frame.
- Particle pools have hard per-system caps and graceful reduction tiers.
- Background animation uses transforms/shaders over re-decoding textures.
- Raster masters are never loaded at authoring resolution when a smaller runtime bucket is sufficient.
- UI rebuild regions are isolated from Flame render regions.

### 14.2 Runtime effect budgets

| System | Normal cap | Celebration cap | Fallback |
|---|---:|---:|---|
| Ambient particles | 24 | 24 | Reduce to 12 |
| Transfer trails | 12 | 18 | One trail per group |
| Clear petals | 28 | 48 | Reduce size bands, not core ring |
| Butterflies | 3 | 8 | Lower animation fps at distance |
| Cloud layers | 6 groups | 6 groups | Merge distant clusters |
| Local glows | 4 | 8 | Bake distant glow into particle color |
| Simultaneous SFX voices | 8 | 12 | Collapse repeated merge voices |

### 14.3 Asset optimization

- UI vectors remain vectors where path complexity is modest.
- Complex illustrations use WebP/PNG with platform-tested alpha; avoid JPEG around soft edges.
- Sprite sheets use consistent cell size, extruded atlas borders, and documented pivot points.
- Character parts share a pivot manifest; pose exports never silently shift origin.
- Particle textures are grouped by blend mode to reduce state changes.
- Texture atlases separate world themes so unused themes are not decoded.

### 14.4 Quality fallback tiers

- **Tier A:** full particles, multi-layer clouds, dynamic glow, full mascot secondary motion.
- **Tier B:** 70% ambient/clear particles, simpler blur, same gameplay silhouettes/timing.
- **Tier C:** 45% ambient particles, static distant islands, no continuous board breathing; essential placement/merge/clear feedback remains intact.

---

## 15. Production Order

1. Approve creative pillars, palette, shape grammar, and camera/lighting reference.
2. Produce logo mark, launcher icon, Pip turnaround, one Sky Garden reference composite, one board pedestal, one tile, one primary button, and five icon masters as a **style lock kit**.
3. Review the style lock kit together at runtime scale before bulk generation.
4. Produce layered Sky Garden world modules and Pip core animation set.
5. Produce UI kit masters and complete SVG icon family.
6. Produce gameplay tile/cell materials and effect atlases.
7. Produce map modules, rewards, shop, daily, and booster illustrations.
8. Integrate motion prototypes using production pivots and real state transitions.
9. Complete audio vertical slice and adaptive mix pass.
10. Run compact-phone/tablet visual QA, performance tiers, and accessibility motion review.
11. Validate all major screens through the localization screenshot matrix, including German expansion, CJK, Arabic RTL, Hindi, Russian, and pseudo-locales.
12. Only then continue feature implementation under the locked design tokens.

---

## 16. Approval Checklist / Implementation Gate

The Design Bible is considered ready for implementation only when all answers below are “yes”:

- [ ] Does the style lock kit look like one handcrafted premium game at thumbnail and runtime size?
- [ ] Are lighting direction, material response, shadow color, and camera angle consistent?
- [ ] Are all tile colors distinguishable by both color and symbol?
- [ ] Are buttons, panels, dialogs, tabs, badges, and counters visibly from the same family?
- [ ] Does every included icon follow the 24-unit grid, stroke, bevel, and seed/leaf grammar?
- [ ] Do home, map, gameplay, pause, victory, and failure share the same world and depth model?
- [ ] Are ambient motion, interaction motion, and celebration motion clearly prioritized?
- [ ] Does every animation communicate a real interaction or world behavior?
- [ ] Do sound materials match the visual materials and avoid harsh/casino cues?
- [ ] Does each asset have a source, runtime format, pivot/safe margin, animation owner, and performance tier?
- [ ] Have all generated assets passed silhouette, alpha, palette, in-engine, and provenance reviews?
- [ ] Do all target device classes preserve board visibility, touch access, and visual hierarchy?
- [ ] Has `LOCALIZATION_ARCHITECTURE.md` passed native-script font, RTL, expansion, shaping, and screenshot review?

**Gate state:** Phase 1 visual direction is superseded by the complete Phase 2 production-document set. No implementation is authorized until localization, navigation, screen specifications, components, asset registry, motion, audio, roadmap, and all major-screen mockups are complete and explicitly approved.
