# Hexa Bloom — Animation Bible

**Phase:** 2 — Visual Production Preparation  
**Status:** Production timeline specification; no implementation authorized  
**Time unit:** milliseconds unless stated otherwise

## 1. Motion language

Hexa Bloom motion behaves like a premium soft toy: it has anticipation, weight, short deformation, one controlled overshoot, and a calm rest. Motion is never used to hide state changes. Gameplay animations follow real logical operations and lock input only for the minimum readable duration.

### 1.1 Curve tokens

| Token | Definition | Use |
|---|---|---|
| `outSoft` | cubic `(0.16, 1.00, 0.30, 1.00)` | Most entrances and releases |
| `inSoft` | cubic `(0.55, 0.00, 0.85, 0.25)` | Exits |
| `inOutRead` | cubic `(0.65, 0.00, 0.35, 1.00)` | Tile travel and shared-axis routes |
| `springToy` | response 0.42 s, damping 0.72 | Buttons, panels, reward seating |
| `springFirm` | response 0.32 s, damping 0.84 | HUD, cells, compact UI |
| `linearAmbient` | linear with phase/noise overlay | Clouds/parallax only |
| `hold` | no interpolation | Read/rest frames |

### 1.2 Motion amplitude limits

- Normal camera displacement: ≤2.2% viewport; failure ≤1%; victory ≤4% only for noninteractive celebration.
- Standard UI rotation: ≤4°; hero reward/star ≤18°; no arbitrary spinning panels.
- Standard elastic overshoot: 102–105%; never above 108% for UI.
- Tile drag scale: 105–108%; press scale: 94–97%.
- Ambient island motion: `0.5–1.2u`; background object tilt ≤1.2°.

## 2. Boot and global navigation timelines

| ID / animation | Duration / delay | Curve | Scale | Opacity | Rotation | Position | Particles | Sound trigger | Haptic trigger |
|---|---:|---|---|---|---|---|---:|---|---|
| `M-001 Splash cloud reveal` | 760; 0 | `inOutRead` | clouds 1.04→1 | 1 | ±1° | left/right clouds move 52% viewport outward | 8 pollen | `SFX-UI-014` at 35% | none |
| `M-002 Logo petal seat` | 520; 80 stagger | `springToy` | .72→1.04→1 | 0→1 by 45% | alternate ±6°→0 | each petal from `2u` radial offset | 6 glow seeds | `SFX-UI-015` each low-volume, chord resolves last | light impact on last only |
| `M-003 Pip splash arrival` | 620; 180 | `outSoft` | .88→1.02→1 | 0→1 | −2°→0 | `5u` down→0 | 6 pollen | `SFX-MASCOT-001` at 62% | none |
| `M-004 Loading seed loop` | 980 + 280 hold; 0 | frame/ease mix | .86→1.08→1 | 1 | 0→30° petals | center fixed | 4 seeds recycled | none per loop | none |
| `M-005 Garden push route` | 460; 0 | `inOutRead` | old 1→.97, new 1.03→1 | cross at 40–70% | none | logical end→0 by 4% viewport | ambient retained | `SFX-UI-011` at 15% | none |
| `M-006 Garden pop route` | 360; 0 | `outSoft` | child 1→.98, parent .98→1 | child 1→0 | none | child toward logical end 3% | ambient retained | `SFX-UI-012` at 10% | none |
| `M-007 World pan` | 560–680; 0 | `inOutRead` | 1 | 1 | camera ≤.8° | normalized path, depth planes 0.08–1× | unchanged | `SFX-WORLD-001` at 0 | none |
| `M-008 Panel bloom` | 420; backdrop 0, panel 50, content 170 | `springToy` | panel .78→1.03→1 | backdrop 0→.55; panel 0→1 | −1.5°→0 | `4u` down→0 | 0–6 optional | `SFX-UI-006` at panel bottom-out | light impact at bottom-out |
| `M-009 Panel fold` | 220; 0 | `inSoft` | 1→.96 | panel 1→0; backdrop 1→0 | 0→.5° | `2u` down | none | `SFX-UI-007` at 0 | none |
| `M-010 Legal fade` | 260; 0 | `outSoft` | .99→1 | 0→1 | 0 | logical end `1u`→0 | none | `SFX-UI-011` very low | none |

## 3. Home and ambient world

| ID / animation | Duration / delay | Curve | Scale | Opacity | Rotation | Position | Particles | Sound trigger | Haptic trigger |
|---|---:|---|---|---|---|---|---:|---|---|
| `M-011 Home world settle` | 720; 0 | `outSoft` | camera 1.025→1 | haze .7→1 | none | P1/P2 descend `2u/1u` | 12–20 ambient | ambience fades in over 900 | none |
| `M-012 Home logo arrival` | 360; 100 | `springFirm` | .88→1.025→1 | 0→1 | −2°→0 | `2u` up→0 | 4 pollen | `SFX-UI-015` at 65% | none |
| `M-013 Home Pip idle float` | 2400–3800 loop + random rest | sine/noise | 1→1.012→1 | 1 | ±.8° | ±`0.7u` Y | tail 1–3 motes | no loop sound | none |
| `M-014 Pip blink` | 220; random 3–7 s | keyed frames | 1 | 1 | 0 | fixed | none | none | none |
| `M-015 Play button invite` | 520 once after 2.2 s idle | `springToy` | 1→1.035→1 | glow .1→.28→.1 | 0 | shadow expands `0.3u` | 4 glow seeds | `SFX-UI-016` at peak, −22 dB | none |
| `M-016 Cloud drift near` | 14–22 s loop | `linearAmbient` | 1 | .35–.75 | ±.3° | 115% viewport travel + `0.5u` noise | none | ambience only | none |
| `M-017 Cloud drift far` | 28–50 s loop | `linearAmbient` | .9–1.05 by depth | .18–.45 | 0 | 108% travel | none | ambience only | none |
| `M-018 Island bob` | 5–11 s loop | sine/noise | 1 | 1 | ±1.2° | ±`0.5–1.2u` Y | local 0–3 | ambience only | none |
| `M-019 Butterfly wander` | 3–9 s path; random 1–4 s rest | Bézier + noise | .96–1.04 | .8–1 | heading ±18° | avoid UI targets by `6u` | none | `SFX-WORLD-006` max once/20 s | none |
| `M-020 Balloon drift` | 18–34 s loop | sine/linear | .95–1.02 | .4–.7 | ±2° | `1–2u` vertical + slow horizontal | none | none | none |
| `M-021 Ambient pollen` | 4–12 s particle life | wind/noise | .7–1.2 | 0→.8→0 | random | 8–24 particles, upward/wind | 8–24 | sparse `SFX-WORLD-007`, max 1/8 s | none |

## 4. Buttons, controls, and panels

| ID / animation | Duration / delay | Curve | Scale | Opacity | Rotation | Position | Particles | Sound trigger | Haptic trigger |
|---|---:|---|---|---|---|---|---:|---|---|
| `M-022 Primary press` | 90; 0 | `inSoft` | 1→.94 | 1 | 0 | face down `0.9u`; shadow shortens | 0 | `SFX-UI-001` at 85% | selection/light at 85% |
| `M-023 Primary release` | 210; 0 | `springToy` | .94→1.025→1 | highlight sweeps .2→.45→.2 | 0 | face returns | 0–2 selected glow seeds | route sound only if navigation | none |
| `M-024 Secondary press/release` | 80 + 180 | `springFirm` | 1→.95→1.018→1 | 1 | 0 | face `0.7u` down→0 | 0 | `SFX-UI-002` at bottom | selection |
| `M-025 Icon button press` | 80 + 160 | `springFirm` | shell 1→.95→1; icon 1→.92→1 | 1 | function-specific ≤8° | depth compress | 0 | `SFX-UI-002` | selection |
| `M-026 Toggle change` | 220; 0 | `springFirm` | thumb 1→1.06→1 | track tint crossfade | 0 | thumb logical start↔end | 2 micro motes on enable | `SFX-UI-003` at 55% | selection at 55% |
| `M-027 Tab selection` | 260; 0 | `springFirm` | selected 1→1.025→1 | old/new label .65↔1 | 0 | under-cushion glides | 0 | `SFX-UI-004` at 40% | selection |
| `M-028 Tooltip open` | 150; 0 | `outSoft` | .82→1 | 0→1 | 0 | origin target→final `0.5u` | 0 | `SFX-UI-008` low | none |
| `M-029 Banner enter/exit` | 360 in / 220 out | `outSoft` / `inSoft` | .98→1 / 1→.98 | 0→1 / 1→0 | 0 | safe top −height→`2u` / reverse | 0–4 | `SFX-UI-009` at seat | none |
| `M-030 Counter update` | 240; 0 | `springFirm` | 1→1.06→1 | number crossfade/roll | 0 | digit roll ≤`1u` | 0–4 token motes | currency/score sound on arrival | selection/light by value only |

## 5. Map and meta timelines

| ID / animation | Duration / delay | Curve | Scale | Opacity | Rotation | Position | Particles | Sound trigger | Haptic trigger |
|---|---:|---|---|---|---|---|---:|---|---|
| `M-031 Map current-node landing` | 480; after camera 70% | `springToy` | .8→1.08→1 | 0→1 | ±4°→0 | `2u` down→0 | 6 pollen | `SFX-MAP-002` at seat | light impact |
| `M-032 Map node press` | 90 + 190 | `springFirm` | 1→.94→1.02→1 | 1 | 0 | pedestal depth `0.7u` | 0 | `SFX-MAP-001` | selection |
| `M-033 Locked node denial` | 340; 0 | damped keyframes | 1 | 1 | −2°→2°→−1°→0 | ±`0.5u` logical X | 0 | `SFX-UI-005` | warning/selection, one pulse |
| `M-034 Chest open` | 780; 0 | `springToy` | .96→1.04→1 | inner glow 0→1 | lid −78° | lid pivot + item `3u` up | 18 petals/seeds | latch at 10%, open at 48%, reward at 70% | medium at 48% |
| `M-035 Achievement bud claim` | 640; 0 | `outSoft` | .7→1.1→1 | 0→1 | petals ±24° | petals radial `2u` | 12 petals | `SFX-REWARD-004` at 55% | light impact |
| `M-036 Collection select` | 360; 0 | `springFirm` | card 1→1.025; item .9→1 | selected halo 0→.25 | ±2°→0 | card `1u` up; item to pedestal shared path | 4 motes | `SFX-META-003` | selection |
| `M-037 Theme change` | 900; 0 | `inOutRead` | preview .96→1 | palette crossfade | pedestal ±3° | clouds cover/reveal | theme particles 12–20 | `SFX-META-004` at 50%, ambience crossfade | medium at reveal |
| `M-038 Shop card stagger` | 300 each; 60 stagger | `outSoft` | .92→1 | 0→1 | 0 | `2u` down→0 | 0 | no per-card sound; one group cue | none |
| `M-039 Daily pod claim` | 960; 0 | `springToy` | pod .95→1.04→1 | reward 0→1 | leaves ±32° | reward `4u` up→hover | 24 petals | pod at 25%, reveal 55%, flight 80% | medium at reveal |

## 6. Gameplay board and tile timelines

| ID / animation | Duration / delay | Curve | Scale | Opacity | Rotation | Position | Particles | Sound trigger | Haptic trigger |
|---|---:|---|---|---|---|---|---:|---|---|
| `M-040 Board entrance` | 760; 0 | `springToy` | pedestal .9→1.02→1 | 0→1 | −1.5°→0 | `5u` down→0 | 8 dust/pollen | `SFX-GAME-001` at 62% | light at seat |
| `M-041 Cells wake` | 280 each; 24 radial stagger | `outSoft` | .82→1.03→1 | .3→1 | 0 | `0.5u` down→0 | 1 micro glow/cell max | `SFX-GAME-002` group, not per cell | none |
| `M-042 Tray entrance` | 340 each; 140 stagger | `springToy` | .86→1.08→1 | 0→1 | alternate ±3°→0 | `5u` down→0 | 2 dust/stack | `SFX-GAME-003` each low | none |
| `M-043 Tile pickup` | 130; 0 | `outSoft` | 1→1.06 | 1 | ≤1° toward motion | stack offset `2–3u` above touch; shadow separates `1u` | 2 dust | `SFX-GAME-004` at 35% | light impact |
| `M-044 Valid-cell enter` | 120; 0 | `springFirm` | rim 1→1.04→1 | glow .1→.45 | 0 | rim `0.3u` up | 2 pollen | `SFX-GAME-005` once per new cell | selection, rate-limited |
| `M-045 Invalid-cell pass` | 120; 0 | `outSoft` | 1→.98 | veil 0→.2 | 0 | 0 | 0 | none during pass | none |
| `M-046 Valid tile drop` | 220; 0 | `springToy` | 1.06→.92→1.04→1 | 1 | motion angle→0 | dragged pos→cell, final `0.4u` seat | 6–10 dust/pollen | `SFX-GAME-006` at seat 62% | light at seat |
| `M-047 Invalid return` | 280; 0 | `outSoft` + damped | 1.06→1 | 1 | ±2° wobble | current→tray home on lifted arc | 2 soft dust at tray | `SFX-GAME-007` at 10% | warning/selection once |
| `M-048 Single tile transfer` | 100–150/tile; 18–35 stagger | `inOutRead` | 1→1.04→.98→1 | trail 0→.35→0 | tangent ±3° | lifted Bézier source→destination | 1 trail + 1 seed/tile | `SFX-GAME-008` at destination | selection only first/last by chain tier |
| `M-049 Group merge compression` | 260; after final tile | `springFirm` | destination 1→.94→1.035→1 | aura .1→.42→.1 | 0 | `0.4u` down→0 | 4–8 pollen | `SFX-GAME-009` at 38% | light impact |
| `M-050 Chain merge escalation` | per operation + 120 read gap | inherits | amplitude +5% per tier cap | aura +8% cap .65 | label ±4° | camera pulse ≤2.2% | +20% particles/tier cap | harmonic layer `SFX-GAME-010` each tier | medium only tier 3+ and rate-limited |
| `M-051 Clear anticipation` | 170; 0 | `inSoft` | stack 1→.88 | glow .15→.7 | 0 | stack down `0.5u` | 6 inward seeds | `SFX-GAME-011` begins 30% | light at 65% |
| `M-052 Clear bloom` | 620; after anticipation | `outSoft` | ring .3→1.6; tiles .88→1.08→0 | tiles 1→0 by 78% | petals spiral 120–260° | tiles `3–8u` up then outward | 20–28 normal, 40 chain cap | `SFX-GAME-012` at 18%, sparkle at 60% | medium at 18% |
| `M-053 Score float` | 680; clear +120 | `outSoft` | .8→1.08→1 | 0→1→0 last 28% | −2°→0 | `4u` upward | 0 | score tick optional | none |
| `M-054 Combo label` | 620; chain confirmation | `springToy` | .68→1.12→1 | 0→1→0 last 22% | ±6°→0 | `2u` up→0 then `1u` up exit | 6–18 by tier | combo phrase at seat | light tier2, medium tier4+, rate-limited |
| `M-055 Objective progress` | 360; after clear visual 50% | `outSoft` | icon 1→1.06→1 | leading glow 0→.5→0 | 0 | fill value interpolation | 0–6 if completed | `SFX-GAME-013` on completion | light on completion |
| `M-056 Board idle breath` | 5–8 s + rest | sine | shadow/underglow ±3%; no cell movement | underglow ±.05 | 0 | 0 | 0 | ambience only | none |
| `M-057 Camera local pulse` | 180–260 | `springFirm` | 1→1.012–1.022→1 | 1 | ≤.3° | ≤1% Y | 0 | synchronized with merge/clear | none separate |

## 7. Booster timelines

| ID / animation | Duration / delay | Curve | Scale | Opacity | Rotation | Position | Particles | Sound trigger | Haptic trigger |
|---|---:|---|---|---|---|---|---:|---|---|
| `M-058 Booster select/preview` | 320; 0 | `springFirm` | icon 1→1.08→1.03 | legal glow 0→.35 | ±4°→0 | icon `0.8u` up | 4 booster motes | `SFX-BOOST-001` | selection |
| `M-059 Hammer use` | 620; after confirm 80 | keyframe + `springFirm` | mallet .85→1.05→.96→1 | impact ring 0→1→0 | −22°→12°→0 | arc to target, rebound `2u` | 12 petals/dust, no debris | swing 28%, impact 55% | medium at 55% |
| `M-060 Shuffle use` | 880; 0 | `inOutRead` | stacks 1→.9→1 | old 1→0, new 0→1 | pinwheel 140° | stacks orbit `4–7u`, return tray | 16 color seeds | `SFX-BOOST-002` start + settle | medium at settle |
| `M-061 Extra-slot unfold` | 760; 0 | `springToy` | cell .72→1.08→1 | stone veil 1→0 | six petals ±35° | petals radial `2u`; cell rises `0.6u` | 18 mint/gold | `SFX-BOOST-003` at 52% | medium at unlock |
| `M-062 Magic-brush use` | 720; 0 | `inOutRead` | brush 1→1.04→1 | color trail 0→.65→0 | brush −18°→12°→0 | spline across top tile | 14 color beads | `SFX-BOOST-004` during swipe + recolor seat | light at recolor |

## 8. Result and reward timelines

| ID / animation | Duration / delay | Curve | Scale | Opacity | Rotation | Position | Particles | Sound trigger | Haptic trigger |
|---|---:|---|---|---|---|---|---:|---|---|
| `M-063 Victory board wave` | 740; chains complete +120 | radial `outSoft` | cells 1→1.025→1 | underglow .1→.5→.15 | ±.5° local | cells `0.3u` up radial stagger | 18 petals | victory cue starts at 0 | medium at center wave |
| `M-064 Victory butterflies` | 1400; +220 | Bézier | .8→1 | 0→1 | heading path | center→upper edges | 4–8 butterflies | wing/air layer at 10% | none |
| `M-065 Victory panel/Pip` | 680; +520 | `springToy` | panel .72→1.04→1; Pip .8→1.08→1 | 0→1 | Pip ±5°→0 | panel `5u` down; Pip `4u` up arc | 20 petals | panel seat at 62% | light at seat |
| `M-066 Star award` | 450 each; 130 stagger | `springToy` | 0→1.18→1 | 0→1 | 18°→0 | `3u` arc to well | 5/star | `SFX-REWARD-002` each chord tone | light each, third medium optional |
| `M-067 Failure board exhale` | 760; objective unresolved +180 | `outSoft` | board 1→.985→1 | environment saturation/light crossfade | ≤.3° | board `0.4u` down→0 | 4–8 leaves | failure cue starts 20% | soft warning once |
| `M-068 Pip worried-to-hopeful` | 920; +280 | damped + `outSoft` | 1→.98→1.02→1 | seed glow 0→.5 | ±2.5° shake→0 | ±`0.5u` X then `0.4u` up | 4 glow seeds | mascot worry at 20%, hope chime 72% | none |
| `M-069 Reward hero emerge` | 720; panel seated +100 | `springToy` | .42→1.12→1 | 0→1 | −12°→8°→0 | `5u` up→hover | 12–24 | `SFX-REWARD-001` at 55% | medium at 55% |
| `M-070 Reward handoff` | 650–1100; after 450 hold | `inOutRead` | hero 1→.78 then counter bump | 1→.85→0 at target | path rotation ≤12° | curved path to actual counter | 8–12 visible tokens max | per-token ticks, final counter seat | light final only |

## 9. Audio/haptic synchronization rules

- Sounds trigger at physical/contact meaning, not animation start, unless the sound is anticipation/air.
- Haptics align with bottom-out, merge arrival, clear release, unlock, or reward seat.
- Repeated hover/merge haptics are rate-limited; no more than one haptic per 80 ms and no sustained buzz.
- Audio latency compensation is determined per platform during implementation; visual events remain the source timeline.
- Disabled/rejected controls do not play success sounds.

## 10. Reduced-motion mapping

| Motion class | Default | Reduced motion |
|---|---|---|
| Route camera pan | Position + parallax | 180–260 ms crossfade + light shift |
| Continuous bob/drift | Transform loops | Static position; optional low-amplitude opacity |
| Tile transfer | Lifted arc | Short direct path, still visible and ordered |
| Clear spiral | Large spiral + camera pulse | Compact fade/up + ring, no camera displacement |
| Result elastic panel | Large spring | 160–240 ms opacity + .97→1 scale |
| Reward flight | Curved multi-object | One representative item fade/translate to counter |
| Butterfly/ambient | Continuous | Reduced count or static decorative layer |

## 11. Motion QA release blockers

- Animation implies a logical state change that did not happen.
- Input unlocks before visuals and logic synchronize.
- Camera motion obscures the target or causes motion sickness.
- Repeated loops synchronize visibly or never rest.
- Text layout shifts after an entry animation begins.
- RTL transition or tutorial direction is wrong.
- Reduced-motion flow loses essential state feedback.
- Sound/haptic triggers lead or lag the visible contact noticeably.
- Particle count exceeds its budget or covers gameplay/HUD.
