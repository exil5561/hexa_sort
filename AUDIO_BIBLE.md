# Hexa Bloom — Audio Production Guide

**Phase:** 2 — Visual Production Preparation  
**Status:** Production direction; no audio integration or gameplay implementation authorized

## 1. Sonic identity

Hexa Bloom sounds like a miniature garden made from candy ceramic, felt, soft rubber, pearlescent glass, seeds, leaves, and air. The sound palette is tactile but gentle: rounded transients, short musical tails, controlled sparkle, and natural space. It never uses casino bells, realistic explosions, harsh buzzers, loud UI clicks, horror impacts, or sales-pressure alarms.

### 1.1 Material palette

| Visual material | Sonic material |
|---|---|
| Candy ceramic | Muted ceramic taps, small marimba blocks, porcelain body |
| Frosted resin | Felt-covered knocks, soft rubber compression |
| Toy gold | Warm glockenspiel, restrained coin/token ticks |
| Pearlescent magic | Celesta, glass harmonics, airy granular shimmer |
| Moss/leaf/petal | Brushed fabric, paper-leaf flutter, soft seed rain |
| Clouds/sky | Filtered pink air, breathy flute, distant tonal wind |

### 1.2 Master delivery

- Source masters: 48 kHz, 24-bit WAV, peak-safe, no baked platform loudness normalization.
- Runtime assets: platform-appropriate compressed format; transient-critical SFX retain sufficient bitrate.
- Every loop has sample-accurate loop points and a rendered two-loop proof.
- Variants use consistent naming: `{id}_{event}_{material}_{variant}.wav`.
- Mono for focused UI/gameplay events unless stereo movement materially helps; ambience/music stereo.
- Reverb tails are delivered dry+wet or with enough headroom for bus control.

## 2. Mix architecture

| Bus | Function | Nominal priority | Polyphony/ducking |
|---|---|---:|---|
| Music | Adaptive score and stingers | Medium | Ducks 2–3 dB under clear/reward, 5–6 dB under critical spoken content if added |
| Ambience | Wind, birds, world texture | Low | Ducks 3 dB under modal/result, pauses/fades on lifecycle |
| Gameplay | Placement, merge, clear, booster | High | 12 voices; repeated merge voices collapse harmonically |
| UI | Buttons, tabs, panels, banners | High | 6 voices; no duplicate press+route clutter |
| Reward | Coins, stars, chest, victory | High | 10 voices; token ticks capped to 8–12 representatives |
| Mascot | Pip nonverbal reactions | Medium-high | 2 voices, does not overlap critical result cue excessively |

### 2.1 Loudness hierarchy

1. Victory/clear climax and critical result cue
2. Primary placement/merge/booster confirmation
3. Reward/star/token arrival
4. UI actions
5. Mascot texture
6. Ambient events

UI taps never exceed a normal clear. Repeated sounds get slight pitch/velocity variations and a hard voice cap rather than simple volume stacking.

## 3. UI sound inventory

| ID | Event | Sound recipe | Pitch/dynamics | Length | Variants/layering |
|---|---|---|---|---:|---|
| `SFX-UI-001` | Primary button bottom-out | Soft rubber compression + warm ceramic tick | Mid-low, rounded | 90 ms | 4 velocity variants |
| `SFX-UI-002` | Secondary/icon button | Smaller porcelain/felt tick | Mid, light | 65–85 ms | 4 variants |
| `SFX-UI-003` | Toggle change | Seed glide + tiny glass seat | Up interval on, down on off | 140–190 ms | On/off pair |
| `SFX-UI-004` | Tab change | Felt slide + petal tick | Mid, quiet | 120–160 ms | 3 pitch variants |
| `SFX-UI-005` | Invalid/locked action | Muted wooden wobble + soft downstep | Low-mid, nonalarming | 180–240 ms | 3 variants |
| `SFX-UI-006` | Popup open | Air lift + frosted-resin seat | Up then stable | 260–360 ms | Small/large panel variants |
| `SFX-UI-007` | Popup close | Short reverse air + cushion release | Gentle down | 160–230 ms | Small/large variants |
| `SFX-UI-008` | Tooltip | Tiny air seed | High but soft | 70–110 ms | 2 variants |
| `SFX-UI-009` | Notification banner | Leaf swish + ceramic seat | Mid | 220–300 ms | Info/reward/warning tonal colors |
| `SFX-UI-010` | Confirmation warning | Two-note marimba question | Warm orange, no alarm | 320–420 ms | Valuable/destructive variants |
| `SFX-UI-011` | Forward navigation | Airy cloud sweep | Rising | 260–420 ms | Screen-size variants |
| `SFX-UI-012` | Back navigation | Short reverse cloud sweep | Falling | 220–340 ms | 2 variants |
| `SFX-UI-013` | Loading complete | Seed bloom chord | Warm major | 380–520 ms | One canonical cue |
| `SFX-UI-014` | Cloud reveal | Wide soft air curtain | Neutral | 500–800 ms | 2 layers: near/far |
| `SFX-UI-015` | Logo petal seat | Celesta/ceramic chord tones | Rising pentatonic | 80–150 ms each | 6 tuned notes |
| `SFX-UI-016` | Primary CTA invite | Single distant glow seed | High, −22 dB | 220 ms | One, rate-limited |
| `SFX-UI-017` | Text/action link | Very soft leaf tick | Mid-high | 45–65 ms | 2 variants |
| `SFX-UI-018` | Scroll boundary | Felt elastic nudge | Low, quiet | 90 ms | One |

## 4. Gameplay sound inventory

| ID | Event | Sound recipe | Pitch/dynamics | Length | Variants/layering |
|---|---|---|---|---:|---|
| `SFX-GAME-001` | Board pedestal seat | Felt/cream-resin body + garden air | Low-mid, soft weight | 300–450 ms | 2 size variants |
| `SFX-GAME-002` | Cells wake | Glass-seed arpeggio, grouped not per cell | Ascending, restrained | 420–650 ms | 3 board-size patterns |
| `SFX-GAME-003` | Tray stack entrance | Ceramic pieces settle on felt | Mid, short | 120–180 ms | 5 pitch/height variants |
| `SFX-GAME-004` | Tile pickup | Porcelain tick + soft suction release | Mid | 90–130 ms | 6 material/color-neutral variants |
| `SFX-GAME-005` | Valid cell hover | Tiny glass/wood tone | Color-mapped subtle pitch | 35–65 ms | 7 tile identity tones; rate-limited |
| `SFX-GAME-006` | Valid drop | Ceramic seat + felt thump + dust air | Low-mid | 150–220 ms | 5 stack-height variants |
| `SFX-GAME-007` | Invalid return | Rubber wobble + muted ceramic return | Nonpunitive | 180–260 ms | 4 variants |
| `SFX-GAME-008` | Tile transfer arrival | Small marimba/ceramic note + slide air | Sequence pitch rises | 90–150 ms | 7 color timbres × 4 velocities |
| `SFX-GAME-009` | Merge group seat | Warm mallet chord + tile compression | Mid, satisfying | 220–360 ms | Small/medium/large |
| `SFX-GAME-010` | Chain tier | Added harmonic/celesta layer | Rising by tier | 260–500 ms | Tier 2–5+ stems |
| `SFX-GAME-011` | Clear anticipation | Inward glass suction + tonal rise | Tension without threat | 140–220 ms | 3 intensity tiers |
| `SFX-GAME-012` | Clear bloom | Bubble-pop body + glass bloom + petal air | Bright resolved interval | 450–750 ms | 7 color-top accents, 3 intensity tiers |
| `SFX-GAME-013` | Objective complete | Petal flourish + warm choir-like pad | Clear success signature | 550–750 ms | Standard/final objective |
| `SFX-GAME-014` | Score increment | Muted seed ticks | High-mid, very low | 40–60 ms | 5 randomized variants |
| `SFX-GAME-015` | Combo ×2 | Two-note major cell | Light | 300 ms | One canonical |
| `SFX-GAME-016` | Combo ×3 | Added third + glass fleck | Medium | 420 ms | One canonical |
| `SFX-GAME-017` | Combo ×4 | Rising four-note phrase | Medium-high | 520 ms | One canonical |
| `SFX-GAME-018` | Combo ×5+ | Full Bloom Blast cadence | Celebratory, not loud | 700 ms | 2 variation endings |
| `SFX-GAME-019` | Board nearly full warning | Low warm marimba pulse + leaf hush | Urgent but calm | 420 ms | First warning/repeat softer |
| `SFX-GAME-020` | Move/placement remaining update | Small wooden counter seat | Neutral | 70 ms | 3 variants |

## 5. Booster and obstacle sound inventory

| ID | Event | Sound recipe | Pitch/dynamics | Length | Variants/layering |
|---|---|---|---|---:|---|
| `SFX-BOOST-001` | Booster selected | Unique material preview + common magic tail | Mid | 220–320 ms | 4 booster identities |
| `SFX-BOOST-002` | Shuffle | Pinwheel air, ceramic orbit, tray settle | Rising circular phrase | 700–900 ms | One + stack-height layers |
| `SFX-BOOST-003` | Extra slot | Stone-soft release + six petal tones | Warm unlock chord | 650–820 ms | One canonical |
| `SFX-BOOST-004` | Magic brush | Leaf-bristle sweep + color glass seat | Glissando to target color | 600–760 ms | 7 target-color endings |
| `SFX-BOOST-005` | Hammer swing | Toy wood/air swing | Low-mid | 240 ms | 3 variants |
| `SFX-BOOST-006` | Hammer impact | Flower mallet cushion + tile-group release | Rounded, nonviolent | 300–460 ms | Small/large group |
| `SFX-OBS-001` | Lock denied | Gold leaf band rattle | Soft low-mid | 180 ms | 3 variants |
| `SFX-OBS-002` | Cell unlocked | Leaf bands retract + seed chime | Rising | 480–650 ms | One canonical |
| `SFX-OBS-003` | Ice damage | Candy-ice flex + glass frost tick | High, soft | 260–380 ms | Stage 1/2 |
| `SFX-OBS-004` | Ice removed | Frost dissolve + water-seed sparkle | Resolving | 520–700 ms | One canonical |
| `SFX-OBS-005` | Flower grows | Seed sprout + petal marimba | Rising organic | 480–680 ms | 3 flower variants |
| `SFX-OBS-006` | Butterfly released | Cocoon seam + wing air + high seed tone | Bright/light | 600–900 ms | 4 butterfly colors |
| `SFX-OBS-007` | Portal enter/exit | Pearlescent liquid whoom + paired tone | Directional stereo | 450–650 ms each | Entrance/exit pair |

## 6. Reward, map, and meta sound inventory

| ID | Event | Sound recipe | Pitch/dynamics | Length | Variants/layering |
|---|---|---|---|---:|---|
| `SFX-REWARD-001` | Reward hero emerge | Seed-pod unfurl + celesta flourish | Warm major sixth | 650–900 ms | Small/large reward |
| `SFX-REWARD-002` | Star seat | Warm glock + soft ceramic impact | Chord tone per star | 280–360 ms | Three tuned notes |
| `SFX-REWARD-003` | Petal token flight | Toy-gold tick with air | Pitch rises | 45–70 ms/token | 8 variants, max 12 voices represented |
| `SFX-REWARD-004` | Achievement claim | Bud open + petal shimmer | Bright restrained | 520–720 ms | 3 achievement tiers |
| `SFX-REWARD-005` | Daily reward claim | Pod unfurl + harp/celesta motif | Warm/anticipatory | 800–1100 ms | One canonical + day-7 ending |
| `SFX-REWARD-006` | Chest latch | Gold toy clasp click | Mid-high | 100 ms | 3 variants |
| `SFX-REWARD-007` | Chest open | Ceramic lid, interior air, reward chord | Broad but soft | 650–900 ms | Standard/milestone |
| `SFX-MAP-001` | Level node press | Stone/ceramic flower seat | Mid | 100–140 ms | Current/completed variants |
| `SFX-MAP-002` | Current node landing | Flower pedestal chord | Warm | 320–480 ms | One canonical |
| `SFX-MAP-003` | Locked node | Gold leaf wobble + muted note | Low | 180–240 ms | 3 variants |
| `SFX-MAP-004` | Map chapter arrival | Harp air + flute motif fragment | Theme-keyed | 800–1200 ms | One per theme |
| `SFX-META-001` | Shop open | Small wind-chime curtain + awning flutter | Inviting | 450–650 ms | One canonical |
| `SFX-META-002` | Mock purchase confirm | Seed pouch clasp + reward seed | Positive, ethical | 380–520 ms | One canonical |
| `SFX-META-003` | Collection item select/equip | Display pedestal turn + light seat | Mid-high | 300–500 ms | Select/equip pair |
| `SFX-META-004` | Theme equip | Cloud sweep + theme chord morph | Broad | 850–1200 ms | One transition per destination theme |

## 7. Result and mascot sound inventory

| ID | Event | Sound recipe | Pitch/dynamics | Length | Variants/layering |
|---|---|---|---|---:|---|
| `SFX-RESULT-001` | Victory transition | Toy orchestra cadence: pizzicato, celesta, flute, warm pad | Major, 96–108 BPM feel | 2.5–4 s | 3 star-tier endings |
| `SFX-RESULT-002` | Failure transition | Felt piano/marimba descent + hopeful final seed | Supportive | 1.2–1.8 s | Standard/out-of-moves variants |
| `SFX-RESULT-003` | Continue accepted | Hope seed expands into gameplay motif | Rising | 700–1000 ms | One canonical |
| `SFX-MASCOT-001` | Pip happy | Tiny seed chirp + breath | Warm/high | 180–320 ms | 5 nonverbal variants |
| `SFX-MASCOT-002` | Pip worried | Soft questioning seed hum | Mid, gentle | 280–420 ms | 3 variants |
| `SFX-MASCOT-003` | Pip pointing | Tiny attention chirp | High but quiet | 140–220 ms | 3 variants |
| `SFX-MASCOT-004` | Pip sleep | Soft seed breath/snore texture | Very low | 1.5–2.5 s | 2 sparse variants |
| `SFX-MASCOT-005` | Pip blink/idle foley | Leaf-ear micro flutter | Very low | 60–100 ms | 4 variants, not every blink |

## 8. Ambient inventory

| ID | Ambience | Design | Loop/event length | Randomization/layering |
|---|---|---|---:|---|
| `AMB-SKY-001` | Sky Garden wind bed | Filtered pink air, distant leaf motion, soft tonal center | 60–90 s loop | Two crossfading alternates; subtle day-state EQ |
| `AMB-SKY-002` | Distant birds | Stylized two-note flute/bird calls | 1–2 s events | 6 variants, 8–24 s random gap, spatial depth |
| `AMB-SKY-003` | Magic pollen | Sparse high glass grains | 80–180 ms events | 8 variants, max one every 5–12 s |
| `AMB-SKY-004` | Floating island | Very soft stone/leaf creak + air | 12–20 s loop | Only foreground hero island, −26 dB |
| `AMB-SKY-005` | Waterfall | Toy water ribbon + mist sparkle | 20–35 s loop | Distance-filtered, tied to visible island |
| `AMB-SKY-006` | Butterfly/wing air | Soft paper-petal flutter | 120–300 ms events | Only near pass, max one/12 s |
| `AMB-UI-001` | Modal world duck | Filtered continuation of parent ambience | Dynamic | Low-pass + −3 dB, not a new loop |

## 9. Music production plan

| ID | Cue | BPM / meter | Instrumentation | Mood / form | Layering |
|---|---|---|---|---|---|
| `MUS-001` | Splash/brand sting | Free, resolves around 2.5 s | Celesta petals, pizzicato seed, airy pad, flute breath | Curious reveal, short signature motif | Stems align with logo petals; no hard ending into Loading |
| `MUS-002` | Home loop | 96 BPM, 4/4 with light 6/8 feel | Celesta, marimba, pizzicato strings, breathy flute, soft pad | Weightless, welcoming, 60–90 s | Base, melody, sparkle stems; sparse rest bars |
| `MUS-003` | Level Map loop | 90 BPM, 6/8 | Harp, marimba, flute, leaf shakers, warm strings | Journey/discovery, 75–105 s | Chapter theme stem and landmark flourish layers |
| `MUS-004` | Gameplay base loop | 96 BPM, 4/4 | Muted marimba, pizzicato, soft hand percussion, airy pad | Focused, low cognitive load, 75–110 s | Base rhythm/harmony only |
| `MUS-005` | Gameplay merge layer | Synced 96 BPM | Celesta/glock fragments, extra pizzicato, brush shaker | Builds satisfaction without restarting | Enters by combo tier, exits at bar boundary |
| `MUS-006` | Victory cue | Derived from main motif, 100 BPM feel | Full toy orchestra, flute, celesta, strings | Celebratory, warm, 2.5–4 s | 1/2/3-star ending stems |
| `MUS-007` | Failure cue | Free/88 BPM tail | Felt piano, muted marimba, warm pad | Gentle disappointment with hopeful final note | Can resolve into Retry or Map transition |
| `MUS-008` | Shop loop | 102 BPM, light 4/4 | Marimba, toy accordion breath, plucks, seed shakers | Curious market, not sales pressure, 60–90 s | Category sparkle stems optional |
| `MUS-009` | Collection/Theme loop | 88 BPM, 6/8 | Harp harmonics, flute, celesta, warm pads | Admiration and calm discovery | Theme-color instrument stem crossfades |
| `MUS-010` | Daily/Reward cue | 100 BPM feel, 4–8 s | Harp arpeggio, celesta, pizzicato cadence | Generous ritual | Day-7 extension; hands back to Home loop |

## 10. Adaptive music rules

- Gameplay music never restarts for a merge or modal; compatible stems fade on bar boundaries.
- Combo ×2 adds a light high-percussion stem; ×3 adds celesta response; ×4 adds harmony; ×5+ unlocks the full flourish, then decays over two bars.
- Pause low-passes and ducks the loop rather than stopping abruptly. Lifecycle pause fades 120–250 ms; resume 400–700 ms.
- Victory/failure cues derive from the same motif so result feels part of the world.
- Theme transitions crossfade instrumentation and ambience over 1.5–3 s under the visual cloud reveal.

## 11. Haptic mapping

| Event | Haptic | Rate rule |
|---|---|---|
| Button bottom-out / valid hover | Selection/light | Hover no more than once per 80 ms and only on new valid cell |
| Valid placement | Light impact | Once at seat |
| Merge group | Light impact | First group; chain tier 3+ may use medium once |
| Clear | Medium impact | At release, not anticipation |
| Invalid drop | Soft warning/selection | One, no repeated buzz |
| Booster confirmation/use | Selection then medium at real effect | No haptic for preview-only |
| Reward/star | Light each, medium final optional | Max 3 star impacts |
| Victory | Medium + delayed light | One pattern only |
| Failure | Soft warning/selection | One supportive pulse |

## 12. Audio QA blockers

- Harsh transient, clipping, audible loop seam, or excessive noise floor.
- Repeated merge/coin events create machine-gun loudness or phasing.
- UI sound is louder than gameplay success feedback.
- Sound/haptic fires before the visual contact/state mutation.
- Music masks tile identity/hover/clear cues.
- Lifecycle/background audio continues incorrectly.
- Disabled setting still emits its bus.
- Reduced-motion mode changes audio semantics unexpectedly.
- Any cue resembles casino, slot, copyrighted theme, or existing game signature.
