# Hexa Bloom — Visual Polish Plan

**Document type:** Presentation-only production plan  
**Status:** Awaiting explicit user approval  
**Implementation gate:** Closed — this document does not authorize UI, rendering, asset, animation, audio, haptic, or gameplay code changes  
**Gameplay rule lock:** Board rules, level definitions, merge order, scoring, progression, failure conditions, and input outcomes remain unchanged

## 1. Objective

Turn the current polished prototype into a premium, handcrafted mobile-game presentation comparable in finish—not copied content—to leading puzzle games. The target is a warm Nintendo-like toy world with the clarity and responsiveness of a top-grossing puzzle title.

The player should feel three things immediately:

1. **This is a world, not a menu.** Sky, islands, characters, light, and atmosphere continue living while the player is idle.
2. **Every interactive object has material and weight.** Board, tiles, tray, buttons, panels, and counters react as physical toy objects.
3. **Every successful action has a readable payoff.** Drag, placement, merge, clear, combo, victory, and reward each have a distinct visual/audio/haptic signature.

The finish must remain playful, soft, and premium. It must not become casino-like, noisy, glossy everywhere, or visually competitive with the puzzle board.

## 2. Current-state audit

The prototype already has a useful foundation:

- A coherent coral/aqua/lemon/mint/lavender palette.
- An original Pip mascot and Sky Garden direction.
- A deterministic Flame operation sequence for placement, transfer, and clear.
- Basic depth, gradients, shadows, particles, haptics, and sound hooks.
- Reduced-motion, high-contrast, localization, and responsive-layout foundations.

The main premium-quality gaps are presentation gaps, not gameplay gaps:

- The sky, clouds, islands, board, tray, cells, and tiles are primarily simple painted primitives, so surfaces read as flat illustration instead of authored toy materials.
- Ambient motion is driven by a single repeating timeline, making independent objects feel mechanically synchronized.
- Pip is one static image translated as a whole; there is no blink, eye movement, leaf sway, wave, anticipation, or reactive pose system.
- Main buttons have basic scale and shadow states, while icon buttons, switches, list rows, dialogs, and map nodes still reveal stock Flutter/Material construction.
- The level map is visually a vertical list of nodes rather than a continuous world journey.
- Placement and clear are readable but lack anticipation, compression, light transfer, layered particles, material deformation, and audio escalation.
- Existing audio calls are mostly single one-shot files, without material layers, variation, pitch families, bus ducking, or combo harmonics.

## 3. Estimation system

### Difficulty

| Grade | Meaning | Typical production band |
|---|---|---:|
| S | Isolated polish using an established component or effect | 0.5–2 days |
| M | New reusable component, animation family, or small asset set | 2–5 days |
| L | Cross-system art and engineering work with device QA | 1–2 weeks |
| XL | Signature system requiring art lock, tooling, integration, and repeated profiling | 2–4 weeks |

Production bands are directional estimates for one focused senior implementer with reviewed assets available. Art review, localization review, and device QA can extend them.

### Visual impact

| Score | Meaning |
|---:|---|
| 1/5 | Mostly invisible foundation or cleanup |
| 2/5 | Small refinement noticed during close inspection |
| 3/5 | Clearly improves moment-to-moment quality |
| 4/5 | Major improvement to a screen or interaction |
| 5/5 | Signature change that materially alters first impression |

### Priority

- **P0:** Required for the premium target or required before dependent work.
- **P1:** High-value polish needed for release quality.
- **P2:** Enrichment added after clarity, performance, and core signature systems are stable.

## 4. Non-negotiable art and UX rules

- Preserve all gameplay outcomes and the ordered operation log. Presentation may visualize a mutation but may never invent one.
- The board, dragged stack, valid target, objective, and primary action always win the visual hierarchy.
- Use selective bloom only on magical seams, rewards, placement, merge, and clear. Never bloom the full screen.
- Use broad colored highlights and soft toy reflections, not mirror shine, metallic casino chrome, or lens-flare spam.
- Ambient systems use independent phase, speed, scale, depth, and rest intervals. Repeated synchronized loops are release blockers.
- One dominant motion, one supporting motion, and sparse micro-events per screen. “Alive” does not mean everything moves at equal strength.
- Moving scenery must never cross touch targets, obscure board state, or reduce text contrast.
- No baked text in raster assets. Existing 21-locale and RTL behavior remains intact.
- Every continuous motion has a reduced-motion equivalent and pauses when the app is backgrounded.
- Decorative semantics remain excluded from accessibility focus. Interactive semantics, focus halos, and minimum touch targets remain intact.

## 5. Visual foundation and technical-art systems

| ID | Planned improvement | Why | Difficulty | Impact | Priority |
|---|---|---|---:|---:|---:|
| FOUND-01 | Produce a runtime-scale **style-lock kit**: one sky composite, cloud family, island, Pip pose, board section, cell, tile, tray slot, primary button, panel, and five icons | Bulk polish without a locked material/lighting sample will drift between screens | L | 5/5 | P0 |
| FOUND-02 | Establish shared material tokens for candy ceramic, frosted resin, soft rubber, moss felt, stone, restrained toy gold, and pearlescent magic | Makes independently rendered objects feel manufactured in the same world | M | 4/5 | P0 |
| FOUND-03 | Establish shared lighting tokens: warm upper-left key, cyan sky fill, cool contact shadow, local reward bounce, and mint character rim | Prevents each component from inventing its own light direction | M | 4/5 | P0 |
| FOUND-04 | Replace ad hoc colors, blur radii, strokes, shadows, elevations, glows, and corner radii with visual tokens | Gives consistent depth and makes later tuning global rather than screen-specific | M | 3/5 | P0 |
| FOUND-05 | Build reusable 9-slice/layered renderers for buttons, panels, capsules, tray shells, and node pedestals | Removes the stretched-container/Flutter-widget appearance while preserving responsive live text | L | 5/5 | P0 |
| FOUND-06 | Build a shared motion-token library using the approved soft-toy curves, press depths, overshoot limits, random rests, and reduced-motion mappings | Prevents inconsistent easing and mechanical looping | M | 4/5 | P0 |
| FOUND-07 | Build pooled particle primitives for pollen, petals, dust, sparkles, leaves, mist, trails, and rings | Enables layered effects without allocation spikes or one-off implementations | L | 4/5 | P0 |
| FOUND-08 | Build a deterministic low-cost wind/noise field shared by clouds, pollen, leaves, grass, ribbons, and butterflies | Independent natural motion makes the world feel alive rather than keyframed | L | 4/5 | P1 |
| FOUND-09 | Separate scene planes into far sky, distant silhouettes, mid clouds/islands, stage, gameplay, UI, and foreground celebration | Supplies atmospheric depth and allows controlled parallax and modal slowdown | L | 5/5 | P0 |
| FOUND-10 | Add quality tiers A/B/C selected by profiling, not device branding | Protects 60 FPS while keeping essential gameplay feedback identical | M | 2/5 | P0 |
| FOUND-11 | Add shader/effect warm-up and asset preloading for first-use materials | Prevents a premium effect from stuttering the first time it appears | M | 2/5 | P0 |
| FOUND-12 | Add debug controls for ambient density, bloom, shadow strength, animation speed, quality tier, and safe-area overlays | Speeds art direction and makes subtle tuning measurable | M | 2/5 | P1 |

## 6. Living world and atmospheric background

| ID | Planned improvement | Why | Difficulty | Impact | Priority |
|---|---|---|---:|---:|---:|
| WORLD-01 | Replace the flat sky with a layered gradient, horizon haze, subtle color variation, and restrained upper-right sun bloom | Establishes depth before any foreground element appears | M | 4/5 | P0 |
| WORLD-02 | Create three cloud families: broad distant banks, readable mid-cloud groups, and sparse foreground mist puffs | Different scales and contrast levels sell distance much better than repeated circles | L | 5/5 | P0 |
| WORLD-03 | Give each cloud group independent speed, phase, opacity, scale, vertical noise, and off-screen rest | Removes synchronized procedural motion and obvious looping | M | 4/5 | P0 |
| WORLD-04 | Add very slow depth-aware parallax responding to screen transition/camera movement, never raw device tilt by default | Makes navigation feel like movement through one world without causing motion sickness | L | 4/5 | P1 |
| WORLD-05 | Add broad masked sun rays that vary slowly with cloud coverage | Creates premium living light while remaining behind readable content | M | 4/5 | P1 |
| WORLD-06 | Add animated bloom lighting around magical seams, reward areas, and selected landmarks only | Gives focal objects energy without flattening the whole image in glow | M | 4/5 | P1 |
| WORLD-07 | Replace generic dots with a pooled pollen/firefly system using three sizes, wind, depth blur, fade-in/out, and randomized lifetime | Ambient particles become atmospheric rather than decorative noise | M | 4/5 | P0 |
| WORLD-08 | Add distant bird silhouettes in pairs or trios with rare, short traversal events | Adds scale and life in the far plane at very low visual cost | M | 3/5 | P1 |
| WORLD-09 | Add 1–3 butterflies with authored flap frames, curved paths, landing/rest behavior, and UI avoidance zones | Gives the world charming, unscripted micro-events and a target for Pip reactions | L | 4/5 | P1 |
| WORLD-10 | Add 0–4 drifting leaves/petals with wind arcs, occasional foreground scale changes, and long rest gaps | Communicates breeze and supports failure/result emotion without clutter | M | 3/5 | P1 |
| WORLD-11 | Add modular floating islands with independently phased bob, tiny rotation, underside haze, and height-dependent shadow | Prevents islands from reading as static cutouts | L | 5/5 | P0 |
| WORLD-12 | Add atmospheric depth treatment: cooler distant color, lower contrast, slight blur, haze occlusion, and softer shadows | Produces scale and keeps background decoration subordinate | M | 5/5 | P0 |
| WORLD-13 | Add subtle wind response to grass, flowers, tree canopies, ribbons, waterfall mist, and Pip’s leaves | Connects separate assets into one believable environment | XL | 5/5 | P1 |
| WORLD-14 | Slow ambient motion and lower saturation behind modals; restore smoothly on close | Focuses the player without freezing the world unnaturally | M | 3/5 | P1 |
| WORLD-15 | Pause animation controllers, particle emitters, and ambience on lifecycle pause; resume without timeline jumps | Prevents battery waste and visible discontinuity | M | 2/5 | P0 |
| WORLD-16 | Reduced-motion mode keeps static depth, soft light shifts, and sparse opacity changes while removing drift/parallax/bob | Preserves premium composition without violating accessibility preference | M | 3/5 | P0 |

## 7. Premium board object

| ID | Planned improvement | Why | Difficulty | Impact | Priority |
|---|---|---|---:|---:|---:|
| BOARD-01 | Replace the floating collection of cells with a coherent layered garden pedestal/base | The board must read as the central premium toy, not shapes painted over the sky | XL | 5/5 | P0 |
| BOARD-02 | Add a frosted-glass/resin board surface with controlled translucency, top-to-bottom density, and a subtle sky tint | Supplies material identity while keeping cells readable | L | 5/5 | P0 |
| BOARD-03 | Add rounded bevel geometry with a warm top edge, cool lower edge, and thin internal highlight | Makes board thickness readable at phone scale | L | 5/5 | P0 |
| BOARD-04 | Add ambient occlusion between pedestal, cells, blockers, and stacks | Grounds pieces and makes topology legible without heavy outlines | M | 4/5 | P0 |
| BOARD-05 | Replace the single oval shadow with a soft layered floating shadow: contact core, broad elevation shadow, and faint reflected sky tint | Gives the board believable height and softness | M | 4/5 | P0 |
| BOARD-06 | Add soft internal reflections and a slow, low-opacity highlight movement that never crosses active tiles during play | Prevents the surface from looking flat while protecting board clarity | L | 3/5 | P1 |
| BOARD-07 | Add selective inner glow around the playable boundary and magical seams, not every cell | Gives the board a crafted magical core without neon overload | M | 4/5 | P1 |
| BOARD-08 | Add a board entrance: pedestal rise, shadow settle, then center-out cell wake | Creates a premium session opening and explains board structure | L | 4/5 | P1 |
| BOARD-09 | Add idle breathing only to underglow and shadow at ±3%, followed by randomized rest; cells do not physically move | Keeps the board alive without changing perceived coordinates | M | 3/5 | P1 |
| BOARD-10 | Give valid placement cells a mint ring, light lift, local reflection, and two-particle wake on first entry | Makes hover tactile and unmistakable | M | 5/5 | P0 |
| BOARD-11 | Give invalid/occupied cells a restrained desaturation/veil response rather than flashing red | Communicates denial without hostility or casino/error styling | S | 3/5 | P0 |
| BOARD-12 | Add placement seating: local compression, light ripple through adjacent sockets, dust/pollen puff, and short shadow convergence | Makes drop contact satisfying while leaving logic unchanged | L | 5/5 | P0 |
| BOARD-13 | Add local board-light response to merge/clear and combo tier, capped to avoid screen-wide bloom | Connects action to the premium object and raises payoff | L | 5/5 | P1 |
| BOARD-14 | Profile all blur, saveLayer, and shader use; use cached masks or lower-tier replacements where necessary | Board effects occupy the hottest gameplay render path | L | 2/5 | P0 |

## 8. Collectible hex tiles and stacks

| ID | Planned improvement | Why | Difficulty | Impact | Priority |
|---|---|---|---:|---:|---:|
| TILE-01 | Define one canonical rounded pointy-top hex geometry with a true top face, bevel band, side extrusion, and soft bottom face | A consistent toy silhouette is the foundation of collectible quality | XL | 5/5 | P0 |
| TILE-02 | Upgrade each color to candy ceramic/soft premium plastic with broad key highlight, cyan fill, colored side face, and controlled roughness | Material lighting must replace a simple two-color gradient | L | 5/5 | P0 |
| TILE-03 | Add a subtle clear-coat reflection mask and rare randomized specular glint; never sweep every tile together | Creates a polished collectible surface without constant visual noise | L | 4/5 | P1 |
| TILE-04 | Rebuild symbols as an authored unified icon family, embossed or inset into the top face with highlight and occlusion | Removes the font-glyph/programmer-art appearance and preserves color-blind readability | L | 5/5 | P0 |
| TILE-05 | Add precise soft contact shadow under each tile and deeper AO between stack layers | Makes stack height and transfer count instantly readable | M | 5/5 | P0 |
| TILE-06 | Vary vertical stack compression subtly by height while preserving exact logical count and touch geometry | Gives stacks mass without changing their rules | M | 4/5 | P1 |
| TILE-07 | Add tray-only idle breathing and occasional top-face glint with independent rests; placed tiles remain calmer | Makes selectable pieces inviting without distracting from the board | M | 3/5 | P1 |
| TILE-08 | Add pickup squash-to-lift, 5–8% scale, stronger shadow separation, tiny tilt toward motion, and two dust motes | Communicates grasp and weight immediately | M | 5/5 | P0 |
| TILE-09 | Add velocity-limited drag tilt and light response while keeping the stack above the finger and hit test unchanged | Makes dragging feel tactile and responsive rather than coordinate-following | L | 4/5 | P1 |
| TILE-10 | Add valid hover reflection from the socket onto the lower tile edge | Visually connects the dragged object to its target | M | 4/5 | P1 |
| TILE-11 | Add invalid return on a lifted arc with one damped wobble and tray dust on reseating | Turns rejection into friendly physical feedback | M | 4/5 | P0 |
| TILE-12 | Add merge arrival compression and rebound to the destination stack after the last real transfer lands | Makes merge completion feel weighty and legible | M | 5/5 | P0 |
| TILE-13 | Cap visible stack layers and use a depth-compression treatment for tall stacks while maintaining a precise accessible count | Avoids visual noise and overdraw without hiding state | M | 3/5 | P1 |

## 9. Premium bottom tray

| ID | Planned improvement | Why | Difficulty | Impact | Priority |
|---|---|---|---:|---:|---:|
| TRAY-01 | Replace the painted rounded rectangle with a layered frosted-resin toy container and soft-rubber underside | Removes the generic panel appearance and anchors selectable pieces | L | 5/5 | P0 |
| TRAY-02 | Add a sculpted top rim, inner bevel, side wall, and lower face with the same light direction as the board | Gives the tray readable depth at a glance | L | 5/5 | P0 |
| TRAY-03 | Add three responsive recessed slot wells with contact AO and individual highlight masks | Makes each piece feel intentionally housed rather than floating above a shelf | L | 5/5 | P0 |
| TRAY-04 | Add broad ambient sky reflection and a restrained moving rim highlight during screen settle only | Creates premium material without a distracting continuous sweep | M | 3/5 | P1 |
| TRAY-05 | Add a soft layered tray shadow and underside color bounce from nearby world elements | Integrates the container into the floating scene | M | 4/5 | P1 |
| TRAY-06 | Add an independent 0.5–0.8u hover/breath loop with a long rest; touch targets remain screen-space stable | Keeps the toy alive without making drag selection difficult | M | 3/5 | P1 |
| TRAY-07 | Wake a slot with a local glow when its piece is touched; empty slots exhale and fade after placement | Reinforces selection and consumption states | M | 4/5 | P1 |
| TRAY-08 | Add staggered tray/piece entrance with alternating tiny tilt and low-volume seating sounds | Gives session start rhythm and object weight | M | 4/5 | P1 |
| TRAY-09 | Ensure compact phones, tablets, RTL UI, and gesture insets preserve three large finger-safe selection zones | Visual polish is invalid if it harms input clarity | M | 2/5 | P0 |

## 10. Buttons, HUD, icons, counters, and panels

| ID | Planned improvement | Why | Difficulty | Impact | Priority |
|---|---|---|---:|---:|---:|
| UI-01 | Replace generic gradients with layered button shells: candy/resin face, colored bevel, soft-rubber underside, rim light, and separated shadow | Makes primary controls read as physical toys rather than styled containers | L | 5/5 | P0 |
| UI-02 | Add 90 ms press compression: face travels down, underside compresses, shadow shortens, highlight dims, and scale reaches 94–97% | Communicates instant contact within one frame | M | 5/5 | P0 |
| UI-03 | Add 180–220 ms spring release: controlled 102–103% overshoot, face return, shadow recovery, and short reflection flash | Supplies the expected premium release bounce | M | 5/5 | P0 |
| UI-04 | Add hover/focus response for Chrome, pointer devices, and accessibility: 1–2% lift, soft glow, brighter rim, and visible focus halo | Supports current browser inspection and future tablets without changing touch behavior | M | 3/5 | P1 |
| UI-05 | Use micro-idle invitations only for the current primary CTA: one breath after rest, then stop | Directs attention without creating a screen full of pulsing controls | S | 3/5 | P1 |
| UI-06 | Add disabled state through lower saturation/elevation and locked highlight, not opacity alone | Preserves readable silhouettes and material coherence | S | 3/5 | P1 |
| UI-07 | Replace stock Material icons with the approved custom flower/seed/leaf icon family on a shared optical grid | This is one of the largest steps toward eliminating generic Flutter appearance | L | 5/5 | P0 |
| UI-08 | Replace stock icon-button shells with authored circular/squircle toy controls and the same press-depth system | Makes utilities belong to the same product family as Play | M | 4/5 | P0 |
| UI-09 | Rebuild currency, objective, level, and score capsules with layered resin shells, token wells, and readable live text | Converts functional HUD into premium game UI while preserving information hierarchy | L | 5/5 | P0 |
| UI-10 | Add counter updates with localized digit roll/crossfade, icon bump, and 0–4 arrival sparkles | Gives score and rewards a visible destination and payoff | M | 4/5 | P1 |
| UI-11 | Rebuild dialogs and sheets from reusable cream-resin 9-slice panels with rim, bevel, inset content area, and broad shadow | Removes stock Dialog/BottomSheet appearance | L | 5/5 | P0 |
| UI-12 | Add modal backdrop depth using a navy tint, capped blur, vignette, and slowed world motion | Focuses content while retaining the living-world context | M | 4/5 | P0 |
| UI-13 | Add comprehension-order content reveals: title, hero/objective, result, primary action, then secondary actions | Makes premium animation improve understanding rather than delay it | M | 4/5 | P1 |
| UI-14 | Keep all labels live, two-line capable, RTL-safe, and stable at 1.5× text scale; ornament expands around text | Prevents localization regressions during art replacement | L | 3/5 | P0 |

## 11. Home-screen hero pass

| ID | Planned improvement | Why | Difficulty | Impact | Priority |
|---|---|---|---:|---:|---:|
| HOME-01 | Recompose Home as a layered hero diorama: far sky, distant island silhouettes, cloud stage, Pip plane, foreground islands, and UI plane | The first screen must establish emotion and world scale immediately | XL | 5/5 | P0 |
| HOME-02 | Replace the constructed text logo header with a layered, live-text brand lockup and authored bloom mark/petal crest | The current logo reads as UI composition rather than a premium game identity | L | 5/5 | P0 |
| HOME-03 | Add logo arrival with petal seating, soft shadow settle, selective bloom, and a very slow localized light shimmer | Creates a memorable first impression without a permanent flashy loop | M | 4/5 | P1 |
| HOME-04 | Split Pip into production animation parts or sprite states: body, eyes/lids, mouth, arms, feet, and two leaves with stable pivots | A single translated image cannot deliver character performance | XL | 5/5 | P0 |
| HOME-05 | Add Pip idle state machine: float, random rest, blink, glance, leaf sway, breathing, small wave, butterfly reaction, and no-repeat cooldowns | Makes Pip feel present rather than decorative | XL | 5/5 | P0 |
| HOME-06 | Add a soft Pip grounding shadow, warm face key, mint rim, and subtle bounce light from the seed/glow below | Integrates the character into the scene | M | 4/5 | P0 |
| HOME-07 | Stage Home entrance in layers: world settle → logo → Pip → Play → utilities, with no blank transition | Gives the screen authored rhythm and directs attention | L | 5/5 | P1 |
| HOME-08 | Give Play the strongest depth, shadow, controlled one-time invite breath, and soft seed/pollen response | Makes the correct action emotionally obvious | M | 5/5 | P0 |
| HOME-09 | Turn Map and Theme actions into smaller garden-toy objects with distinct silhouettes, not recolored copies of Play | Improves hierarchy and handcrafted variety | L | 4/5 | P1 |
| HOME-10 | Add a rare butterfly/Pip interaction and distant bird/cloud micro-events with long quiet intervals | Creates subconscious life and replayable idle moments | L | 4/5 | P2 |
| HOME-11 | Give the reward badge a two-pulse notification, coin/petal sparkle, and post-claim hero-to-counter handoff | Makes rewards satisfying without casino urgency | L | 4/5 | P1 |
| HOME-12 | Create compact-phone and tablet compositions separately: reduce ornament first on short phones, enrich side scenery on tablets | Prevents the premium composition from collapsing into vertical spacing hacks | L | 4/5 | P0 |

## 12. Level-map world pass

| ID | Planned improvement | Why | Difficulty | Impact | Priority |
|---|---|---|---:|---:|---:|
| MAP-01 | Replace the vertical widget list with a continuous scrollable Sky Garden world following a loose normalized S-curve | Progression should feel like travel, not list selection | XL | 5/5 | P0 |
| MAP-02 | Build modular island archetypes: flower meadow, seed tree, bridge pair, waterfall ledge, reward cave, cloud gate, and milestone island | Distinct landmarks make levels memorable while allowing reuse | XL | 5/5 | P0 |
| MAP-03 | Give each island unique prop composition using flowers, grass clumps, small trees, stones, mushrooms, ribbons, lantern buds, and seed pods | Prevents adjacent nodes from reading as cloned templates | L | 5/5 | P0 |
| MAP-04 | Add independent island bob, canopy/grass wind, flower sway, and soft underside mist | Makes each landmass feel suspended and alive | L | 4/5 | P1 |
| MAP-05 | Add animated waterfalls with flowing body, foam, droplets, mist, and a low-volume positional ambience layer | Creates a high-value signature landmark | L | 5/5 | P1 |
| MAP-06 | Add bridges/cloud bridges that visually connect route segments while leaving level unlock logic untouched | Makes the progression path spatially believable | L | 4/5 | P1 |
| MAP-07 | Add layered map clouds: distant banks, route-level wisps, and foreground transitions that never cover interactive nodes | Adds depth and enables natural chapter reveals | M | 4/5 | P0 |
| MAP-08 | Add distant birds, butterflies, pollen, leaves, and rare seed balloons with node avoidance | Keeps long map browsing enjoyable | L | 4/5 | P1 |
| MAP-09 | Rebuild current/completed/locked/milestone nodes as sculpted garden pedestals with distinct silhouettes and custom icons | Removes the rounded-box/list-button appearance | L | 5/5 | P0 |
| MAP-10 | Add current-node landing, halo, Pip marker or seed marker, and gentle pulse with rest | Makes the next action immediately discoverable | M | 5/5 | P0 |
| MAP-11 | Add completed-region restoration: flowers bloom, lantern buds light, butterflies return, and grass gains warmth | Makes progression visually meaningful without changing rewards or rules | XL | 5/5 | P1 |
| MAP-12 | Add visible treasure homes—reward cave/chest/pod—with restrained future-unlock relationship and claim animation | Creates anticipation and environmental storytelling, not casino flashing | L | 4/5 | P1 |
| MAP-13 | Add camera arrival that pans to the current node, with normalized phone/tablet framing and reduced-motion crossfade alternative | Gives map entry context and prevents manual searching | L | 4/5 | P0 |
| MAP-14 | Add depth-aware scrolling/parallax and atmospheric occlusion while preserving logical semantic focus order | Makes the map cinematic without harming accessibility | XL | 5/5 | P1 |
| MAP-15 | Add rotation/mirroring/recolor constraints and adjacency checks for reusable modules | Conceals repetition and protects art consistency | M | 3/5 | P1 |

## 13. Settings and utility modal pass

| ID | Planned improvement | Why | Difficulty | Impact | Priority |
|---|---|---|---:|---:|---:|
| SET-01 | Replace the stock bottom-sheet transition with the approved 420 ms panel bloom and 220 ms fold close | Gives open and close equal authored quality | M | 4/5 | P0 |
| SET-02 | Add a custom resin panel shell, deeper broad shadow, white rim, inset content field, and subtle top handle/crest | Preserves the good structure while removing generic sheet styling | L | 5/5 | P0 |
| SET-03 | Rebalance spacing into clear Audio, Feedback, Accessibility, and Language groups with consistent internal rhythm | Improves scanability and makes the panel feel art-directed | M | 4/5 | P0 |
| SET-04 | Replace `SwitchListTile.adaptive` with an authored seed-pod switch: track well, dimensional thumb, on-glow, spring glide, and micro motes | Stock platform switches are a direct source of programmer-UI appearance | L | 5/5 | P0 |
| SET-05 | Replace stock row icons and chevrons with the custom icon family and toy icon wells | Completes the handcrafted visual language | M | 4/5 | P0 |
| SET-06 | Add row press depth and localized background response while preserving the full-row touch target | Makes language and utility rows feel interactive before navigation | M | 3/5 | P1 |
| SET-07 | Add immediate one-shot feedback on toggle: audio sample, haptic sample, motion preview, or contrast preview as appropriate | Confirms setting meaning and makes controls satisfying | M | 4/5 | P1 |
| SET-08 | Rebuild the language picker with the same panel system, selected-row inset, spring checkmark, and smooth locale-safe relayout | Prevents a polished parent sheet from opening a generic child sheet | L | 4/5 | P0 |
| SET-09 | Slow background motion and ambience on open; restore after the closing panel clears | Keeps focus while preserving world continuity | M | 3/5 | P1 |
| SET-10 | Add modal focus trap, Back/escape close, screen-reader state announcements, and reduced-motion transition | Premium polish includes interaction and accessibility correctness | M | 2/5 | P0 |
| SET-11 | Keep destructive developer/reset treatment visually quiet and debug-only | Avoids contaminating the consumer-facing premium hierarchy | S | 2/5 | P0 |

## 14. Gameplay feel and micro-animation pass

| ID | Planned improvement | Why | Difficulty | Impact | Priority |
|---|---|---|---:|---:|---:|
| FEEL-01 | Add pickup anticipation, lift, scale, motion tilt, separated shadow, soft air sound, and light haptic aligned to lift | Makes drag start feel physical and immediate | L | 5/5 | P0 |
| FEEL-02 | Smooth drag presentation with visual interpolation while logical pointer/target sampling remains exact | Removes jitter without changing placement rules | L | 4/5 | P0 |
| FEEL-03 | Add per-new-cell hover tick, mint socket wake, reflected tile edge light, and rate-limited selection haptic | Makes target exploration precise and satisfying | L | 5/5 | P0 |
| FEEL-04 | Add valid-drop anticipation, compression, dust/pollen, light ripple, contact shadow convergence, place layer stack, and light impact | Creates a strong tactile seat moment | L | 5/5 | P0 |
| FEEL-05 | Add invalid return arc, friendly wobble, quiet soft-rubber sound, and one warning haptic | Communicates failure gently without punishment | M | 4/5 | P0 |
| FEEL-06 | Replace straight tile transfers with short lifted Bézier paths, subtle scale arc, colored trail, and one seed arrival particle per real tile | Makes merges readable and magical while staying faithful to the operation log | XL | 5/5 | P0 |
| FEEL-07 | Add destination-stack compression/rebound and local aura after the final transfer of each group | Clearly marks merge completion | M | 5/5 | P0 |
| FEEL-08 | Add chain escalation by tier: harmonic audio layer, slightly stronger aura, bounded particles, label size, and camera pulse | Rewards skill and creates emotional build without altering scoring | XL | 5/5 | P1 |
| FEEL-09 | Add clear anticipation: inward seeds, stack compression, local glow charge, and short audio inhale | Gives the player time to understand what will clear | L | 5/5 | P0 |
| FEEL-10 | Add clear release: flower ring, real-tile fade/lift, 20–28 petals, local light bounce, score float, and medium haptic | Turns clear into the core satisfying payoff | XL | 5/5 | P0 |
| FEEL-11 | Add combo labels with authored live typography, controlled elastic seat, color/particle tiering, and no overlap with board targets | Makes chains celebratory but readable in all locales | L | 4/5 | P1 |
| FEEL-12 | Animate objective progress after the relevant clear reaches 50% visual completion; pulse only the changed icon/value | Connects action to goal progress without stealing focus | M | 4/5 | P1 |
| FEEL-13 | Add proportional local camera pulses: place minimal, merge small, clear medium, chain capped at 2.2%; never move HUD | Adds physical energy without motion sickness or input drift | L | 4/5 | P1 |
| FEEL-14 | Add per-effect particle caps, pooling, spawn zones, and board/HUD exclusion masks | Prevents premium effects from becoming clutter or frame drops | L | 3/5 | P0 |
| FEEL-15 | Add randomized but deterministic micro-variation to pitch, scale, rotation, and particle phase within strict ranges | Repeated actions feel organic while tests/replays remain reproducible | L | 4/5 | P1 |
| FEEL-16 | Keep input locked only for the minimum state-synchronization window; effects may finish visually after safe unlock only if they cannot imply pending logic | Preserves responsiveness and prevents logic/visual desynchronization | L | 3/5 | P0 |
| FEEL-17 | Build full reduced-motion equivalents: direct transfer, compact ring, light-only camera response, lower particle counts, no continuous breathing | Keeps every state cue without uncomfortable displacement | L | 3/5 | P0 |
| FEEL-18 | Add short guided first-use emphasis for pickup/valid placement using light and Pip, not repeated arrows or flashing | Improves tactile discoverability without redesigning the tutorial rules | M | 3/5 | P2 |

## 15. Pause, dialogs, victory, failure, and rewards

| ID | Planned improvement | Why | Difficulty | Impact | Priority |
|---|---|---|---:|---:|---:|
| RESULT-01 | Rebuild Pause as a garden-object panel over a slowed, dimmed, lightly blurred board; no stock dialog surface | Keeps spatial context and premium continuity | L | 5/5 | P0 |
| RESULT-02 | Give Resume the strongest depth and utility actions compact custom toy shells with distinct silhouettes | Restores clear hierarchy inside the modal | M | 4/5 | P0 |
| RESULT-03 | Add victory board wave and localized light spread only after all real resolution operations finish | Makes success emerge from the board instead of appearing as an unrelated popup | L | 5/5 | P0 |
| RESULT-04 | Add Pip victory performance, butterfly release, flower/petal celebration, and a layered result panel entrance | Creates a signature emotional peak | XL | 5/5 | P1 |
| RESULT-05 | Award stars one by one with seating weight, chord tones, sparkles, and haptics; cap hero glow | Gives progression a premium, comprehensible rhythm without casino excess | L | 5/5 | P1 |
| RESULT-06 | Add reward hero emergence, short hover, and curved handoff to the real counter/inventory location | Makes rewards feel owned and avoids fake economy animation | XL | 5/5 | P1 |
| RESULT-07 | Add restrained failure exhale: slight board settle, 12% environment desaturation, 4–8 leaves, cooler fill, and no explosion | Supports the player emotionally and preserves the soft-toy tone | L | 4/5 | P1 |
| RESULT-08 | Add Pip worried-to-hopeful reaction with warm seed pulse before Retry becomes the clear focus | Makes failure encouraging rather than punitive | L | 5/5 | P1 |
| RESULT-09 | Apply the same custom modal system to Daily Reward, Theme preview, confirmation, objectives, and language selection | Prevents isolated stock surfaces from breaking the illusion | L | 5/5 | P0 |
| RESULT-10 | Provide skip/fast-complete behavior for long noninteractive celebrations while always landing in the correct final state | Respects repeat players and accessibility without removing polish | M | 3/5 | P1 |

## 16. Sound, haptics, and tactile layering

| ID | Planned improvement | Why | Difficulty | Impact | Priority |
|---|---|---|---:|---:|---:|
| AUDIO-01 | Replace single generic UI taps with material-aware layers: soft-rubber bottom-out, resin click, air release, and optional magic accent | Sound must reinforce the material seen on screen | L | 5/5 | P0 |
| AUDIO-02 | Create 3–5 low-variance samples or pitch/volume variants for repeated pickup, hover, place, merge, and clear events | Prevents repetition fatigue and machine-gun sameness | L | 4/5 | P0 |
| AUDIO-03 | Add separate buses for music, ambience, UI, gameplay, character, and celebration with voice caps and priority rules | Enables clean layering and protects essential cues | L | 4/5 | P0 |
| AUDIO-04 | Add sky ambience layers: soft wind bed, rare distant birds, leaf movement, and waterfall zone ambience on the map | Makes visual life audible without becoming busy | L | 4/5 | P1 |
| AUDIO-05 | Add combo harmonic escalation with a stable tonal family and capped tier growth | Creates satisfying musical progression without casino fanfare | L | 5/5 | P1 |
| AUDIO-06 | Align every contact sound and haptic to the visible bottom-out/arrival/release frame, with per-platform latency checks | Even small desynchronization destroys tactile quality | L | 5/5 | P0 |
| AUDIO-07 | Rate-limit hover/merge haptics and prohibit sustained vibration; preserve the existing user setting | Keeps feedback precise and comfortable | M | 3/5 | P0 |
| AUDIO-08 | Duck ambience/music subtly under pause, result, and hero reward moments, then restore with short fades | Improves focus and emotional hierarchy | M | 4/5 | P1 |
| AUDIO-09 | Add lifecycle-safe pause/resume and prevent duplicate loop starts or stacked music instances | Avoids immersion-breaking audio bugs | M | 2/5 | P0 |

## 17. Asset production package

No bulk asset generation should begin before `FOUND-01` is approved at runtime scale.

### Required new or upgraded deliverables

- Layered day-sky background, distant haze, masked sun-ray texture, and selective bloom masks.
- Two mid-cloud families, one distant cloud bank, foreground mist puffs, and distant island silhouettes.
- Bird silhouettes/frames, butterfly atlas, leaves/petals, pollen/firefly particles, and wind ribbons.
- Seven modular island archetypes plus flowers, grass, trees, stones, bridges, treasure, waterfalls, foam, and mist.
- Layered Pip production rig or sprite package with stable pivots for body, face, arms, feet, and leaves.
- Board pedestal layers, glass/resin surface masks, cell masks/states, shadow masks, reflection masks, and glow references.
- Canonical rounded tile geometry/material reference, seven symbol masks, extrusion/AO treatment, and specular mask.
- Tray shell, rubber underside, three responsive slot wells, rim/reflection mask, and shadow.
- Primary/secondary/icon button shells; standard/result panel shells; HUD/counter capsules; custom switch; map nodes.
- Complete custom icon family replacing stock Material symbols in player-facing UI.
- Particle atlases for placement dust, merge trails, clear flowers, sparkles, leaves, mist, and reward handoff.
- Material-layered UI/gameplay/result SFX families and loop-safe ambience.

### Production rules

- Concept/generated imagery is reference material until cleaned, separated into logical layers, color-managed, edge-checked, compressed, and reviewed at runtime size.
- Use SVG/procedural masks for simple scalable geometry and icons; use WebP/PNG atlases for complex painted details and soft alpha.
- Keep shadows, glows, text, badges, state color, and live lighting separate whenever they must animate or respond.
- Document every pivot, safe stretch region, optical bound, atlas cell, blend mode, and quality-tier replacement.
- No adjacent map modules may share an obviously identical prop composition.

## 18. Implementation sequence and estimated effort

| Stage | Deliverable | Dependencies | Difficulty | Indicative effort | Exit gate |
|---|---|---|---:|---:|---|
| VP0 | Runtime visual baseline, target references, style-lock kit, material/light tokens | This plan approved | L | 4–7 days | One composite plus board/tile/button/Pip samples approved on a phone-sized viewport |
| VP1 | Layered world renderer, cloud system, wind, particles, quality tiers | VP0 | XL | 7–12 days | Home/game/map backgrounds show independent depth with stable frame pacing |
| VP2 | Board, cell, tile, stack, tray materials and interaction states | VP0–VP1 | XL | 10–18 days | Drag/drop/merge/clear are readable, premium, and logic-faithful |
| VP3 | Button, icon, HUD, counter, panel, modal, and switch system | VP0 | XL | 7–12 days | No player-facing stock Material surface remains |
| VP4 | Home diorama, logo, Pip rig/idles/reactions, reward handoff | VP1–VP3 | XL | 8–15 days | Home creates a premium first impression and remains calm/readable |
| VP5 | Continuous level-map world, island modules, props, nodes, camera, restoration | VP1–VP3 | XL | 12–20 days | Map feels like exploration and all existing level routes remain unchanged |
| VP6 | Gameplay FX, camera feel, result/failure performances, audio/haptic layering | VP2–VP4 | XL | 10–18 days | Core actions have distinct synchronized signatures and no state desync |
| VP7 | Localization, accessibility, device, performance, memory, and final art QA | VP1–VP6 | L | 6–10 days | Release blockers below are all cleared |

**Overall planning estimate:** approximately 9–15 focused production weeks for one senior cross-disciplinary implementer with timely asset reviews. A UI artist/animator and technical artist working in parallel could shorten calendar time, but the VP0 art lock and final integrated QA remain sequential gates.

## 19. Performance and readability budgets

- Target 60 FPS on a representative mid-range Android device with P95 frame time at or below 16.67 ms during normal play.
- Ambient particle cap: 24 normal, 12 Tier B/C. Celebration cap: 48 with bounded lifetime.
- Cloud groups: maximum six visible groups across all depth planes.
- Butterflies: maximum three during normal screens; distant birds are short events, not permanent flocks.
- Local glows: maximum four normal, eight celebration. No full-screen additive glow.
- Camera displacement: normal gameplay at most 2.2% viewport; failure at most 1%; noninteractive victory at most 4%.
- No effect may obscure a valid cell, tile symbol, objective value, score, primary CTA, or accessibility focus halo.
- No continuous animation may allocate per frame, rebuild the full Flutter screen, decode textures repeatedly, or run board-rule scans.
- Particles, clouds, map decoration, and Pip secondary motion reduce by quality tier before essential placement/merge/clear feedback changes.
- Chrome hover/focus polish is supported, but mobile touch behavior and mobile profiling remain the release authority.

## 20. Visual QA matrix

Every completed stage must be captured and reviewed at:

- 360×800 compact phone.
- 390×844 standard phone.
- 430×932 tall phone.
- 768×1024 tablet.
- 820×1180 tablet.
- English, German long-copy stress, Arabic RTL, Hindi/Devanagari, Japanese, Simplified Chinese, and Traditional Chinese spot checks.
- Normal motion, reduced motion, normal contrast, and high contrast.
- Quality tiers A, B, and C where applicable.
- Touch, keyboard focus, and pointer hover for controls available on Chrome.

### Required review modes

- Static composition/readability capture.
- Slow-motion capture of press, drop, merge, clear, modal open/close, victory, and failure.
- Frame-time and raster/GPU profile during worst-case chain clear and map scroll.
- Audio waveform/video review for visible-contact synchronization.
- Long idle review to detect synchronized loops, repetition, overlap, and battery-heavy continuous motion.

## 21. Release blockers

The polish pass is not complete if any of the following remains:

- A player-facing control, switch, dialog, map node, icon, or HUD surface still looks like a stock Flutter/Material widget.
- Board, tiles, or tray lack consistent material depth, light direction, contact shadow, or readable state treatment.
- Ambient layers visibly loop together, cross UI targets, or compete with gameplay.
- Pip only floats as one static image and cannot blink or react.
- A visual animation implies a merge, clear, reward, or progression event that did not occur.
- Press, drop, merge, clear, or reward audio/haptic is visibly out of sync.
- Effects obscure symbols, objectives, score, valid placement, or primary actions.
- German/Arabic/large-text layouts overflow or force art over live text.
- Reduced-motion mode loses essential state confirmation.
- P95 normal-play frame time exceeds the target on the selected mid-range Android reference device.
- First-use shader or asset loading creates visible jank.
- Any celebratory treatment reads as casino-like, punitive, generic, or visually louder than the gameplay state.

## 22. Approval gates

1. **Plan approval:** User approves this document. No implementation before this approval.
2. **Style-lock approval:** Review one runtime-scale world/board/tile/tray/button/Pip composite before bulk asset or system production.
3. **Gameplay-object approval:** Review board, tile, tray, drag, drop, merge, and clear together before moving to meta screens.
4. **UI-system approval:** Review buttons, icons, HUD, panels, switches, and localization stress captures.
5. **Home/map approval:** Review living-world motion and map individuality on phone and tablet.
6. **Final-feel approval:** Review sound, haptics, camera response, victory/failure, reduced motion, and performance evidence.

Until Gate 1 is explicitly approved, the next action is review and revision of this plan only.
