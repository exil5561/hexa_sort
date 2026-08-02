# Hexa Bloom — Asset Review V2

**Review date:** 2026-08-01  
**Review target:** App Store launch quality  
**Gameplay status:** **FROZEN**  
**Visual implementation status:** **BLOCKED pending asset approval**  
**Approval threshold:** Every category must score **9/10 or higher** before gameplay implementation continues.

## 1. Executive decision

**Current ship decision: NO-GO.**

The implemented game has a coherent palette, a strong mascot, sensible responsive foundations, and a promising magical-garden concept. It does not yet look like a premium studio puzzle game. Most of the shipped presentation is made from simple Flutter/Flame gradients, rounded containers, stock Material icons, font glyphs, and procedural circles/ovals. These are functional prototype assets, not App Store hero assets.

The aggregate asset score is **4.3/10**. **18 of 19** requested categories are below the 9/10 gate. Pip's visual design is the only category that passes. Pip's current animation implementation does not pass, but Pip must be rigged and animated without redesigning the character.

The Phase 2 mockups show a stronger target composition, but they are flattened concept images with blank live-copy plates and are explicitly marked as non-runtime references. They are not production assets and do not raise the score of the implemented game.

No gameplay, balance, level, scoring, merge-order, progression, or input work is authorized by this review. The next phase is visual style lock and asset production only.

## 2. Evidence reviewed

- Current runtime source in `lib/shared/widgets/`, `lib/features/gameplay/`, `lib/features/home/`, `lib/features/settings/`, and `lib/features/level_map/`.
- Runtime raster masters: `assets/images/characters/pip.png` and `assets/images/ui/app_icon_1024.png`.
- Current preview files in `artifacts/previews/` at phone and tablet sizes.
- All 14 Phase 2 concept mockups and `artifacts/mockups/phase2/phase2_contact_sheet.jpg`.
- `ASSET_MASTER_LIST.md`, `VISUAL_POLISH_PLAN.md`, `ANIMATION_BIBLE.md`, and the visual specification documents.

### Preview QA limitation

The files named `game_*.png`, `map_*.png`, and `settings_*.png` currently show the Home composition rather than their named destinations, and Flutter test text is rendered with block-like test glyphs. They cannot serve as reliable final visual approval evidence. Gameplay-specific scores therefore use the actual render code and the non-runtime mockups as supporting direction. Before final asset sign-off, the preview harness must capture the correct routes with production fonts loaded.

## 3. Benchmark lens

This review compares finish and communication, never copied content.

- [Royal Match](https://apps.apple.com/us/app/royal-match/id1482155847): benchmark for authored material consistency, character integration, state-specific panels, controlled hierarchy, and celebration polish.
- [Block Blast](https://apps.apple.com/us/app/block-blast/id1617391485): benchmark for immediate board readability, high contrast, low-clutter HUD, and strong separation between board and incoming pieces.
- [Hexa Sort](https://apps.apple.com/us/app/hexa-sort/id6463127238): benchmark for legible tile thickness, tactile stack movement, vibrant gradients, and satisfying 3D sorting feedback.

Hexa Bloom should exceed Block Blast in world-building, match Hexa Sort in tactile tile readability, and approach Royal Match in authored UI/material consistency while keeping a distinct gentle-fantasy garden identity.

## 4. Scoring rubric

| Score | Launch interpretation |
|---:|---|
| 1–3 | Placeholder, missing, stock, or structurally unsuitable |
| 4–5 | Functional prototype with a coherent direction |
| 6–7 | Polished indie quality, but visibly below leading mobile studios |
| 8 | Strong near-release asset with one or two material gaps |
| 9 | Premium, distinctive, readable, scalable, and production-ready |
| 10 | Signature-quality asset that could lead App Store featuring art |

## 5. Scorecard

| Category | Current score | Gate | Decision |
|---|---:|---:|---|
| Hex Tiles | 4/10 | 9 | Redesign required |
| Empty Board Cells | 4/10 | 9 | Redesign required |
| Board Materials | 3/10 | 9 | Redesign required |
| Floating Islands | 4/10 | 9 | Redesign required |
| Clouds | 4/10 | 9 | Redesign required |
| Particles | 4/10 | 9 | Redesign required |
| Background | 5/10 | 9 | Redesign required |
| Buttons | 6/10 | 9 | Redesign required |
| HUD | 5/10 | 9 | Redesign required |
| Progress Bar | 4/10 | 9 | Redesign required |
| Bottom Tray | 3/10 | 9 | Redesign required |
| Icons | 2/10 | 9 | Complete replacement required |
| Mascot | 9/10 visual; 4/10 motion readiness | 9 | Keep design; animation upgrade required |
| Logo | 4/10 | 9 | Redesign required |
| Popup Panels | 5/10 | 9 | Redesign required |
| Settings | 4/10 | 9 | Redesign required |
| Victory Screen | 5/10 | 9 | Redesign required |
| Failure Screen | 4/10 | 9 | Redesign required |
| Level Map | 3/10 | 9 | Complete replacement required |

## 6. Detailed asset review and locked redesign direction

### 6.1 Hex Tiles — 4/10 — REDESIGN REQUIRED

**Current premium assessment**

The tiles have a useful base color gradient, a thin white inset line, a darker lower duplicate that suggests some thickness, and a soft shadow. Those choices are better than completely flat polygons. They still read as code-painted hexagons. The side depth is too shallow and uniform, corners are sharp rather than toy-rounded, highlights do not describe a believable material, stack-to-stack ambient occlusion is weak, and the top symbols are font characters rather than authored relief.

**Benchmark comparison**

- **Royal Match:** far behind its consistent, art-directed material response and per-object surface modeling.
- **Block Blast:** more decorative in concept, but Block Blast is clearer because its block faces and grid contrast are extremely disciplined.
- **Hexa Sort:** substantially behind its visible stack thickness, rounded 3D volume, contact shadows, and tactile transfer readability.

**Locked redesign: “Bloom Resin Collectibles”**

- Use one canonical pointy-top rounded hex with a true top face, rounded bevel band, colored side extrusion, and soft lower face.
- Material is clean glossy resin/polished enamel: broad upper-left reflection, cool sky fill at lower-right, restrained center softness, and a very rare local glint.
- Increase visible thickness enough to count stack layers at phone scale. Add precise contact AO between layers and a soft colored bounce onto the tile below.
- Keep surfaces perfectly clean. No scratches, dirt, noise, or distressed texture.
- Emboss the new nature symbol into the top face using the shared relief system in Section 7.
- Drag state lifts the stack, separates the shadow, adds a tiny motion-limited tilt, and strengthens the lower rim. Placed tiles stay calmer.

**9/10 acceptance gate**

- A tile remains recognizable as a thick premium toy at 32 px, 48 px, and 72 px.
- Stack height is readable without outlines or text.
- Top, side, bevel, shadow, and embossed symbol remain distinct in every color.
- No synchronized glint across multiple tiles.
- Silhouette and symbol remain legible in grayscale and common color-vision simulations.

### 6.2 Empty Board Cells — 4/10 — REDESIGN REQUIRED

**Current premium assessment**

The current translucent white-to-mint hex and drop shadow provide basic placement affordance. The tiny center dot feels like a debug marker. Empty cells do not communicate “magical flower bed”; they read as translucent UI hexes placed in space.

**Benchmark comparison**

- **Royal Match:** lacks its authored obstacle sockets, edge treatment, and state-specific environmental detail.
- **Block Blast:** less immediately readable than Block Blast's dark, disciplined empty grid because the pale cells compete with the sky.
- **Hexa Sort:** lacks the recessed socket depth and grounding that makes stack placement obvious.

**Locked redesign: “Frosted Bloom Sockets”**

- Build each cell as a shallow frosted-crystal flower bed seated in an ivory enchanted-stone ring.
- Replace the center dot with a simple dormant five-petal imprint under the glass.
- Use a warm top rim, cool lower rim, inner AO, and soft mint light contained inside the socket.
- Valid target: the dormant flower opens as a restrained mint ring, the cell lifts visually by 2–3 px, and two pollen motes wake.
- Occupied/invalid target: lower saturation and close the inner light; do not flash red.
- Blocked cell: use a distinct smooth garden-stone insert or leaf band, not a generic X.

**9/10 acceptance gate**

- A new player can identify legal placement cells in under one second without tutorial text.
- Empty, valid, occupied, blocked, and tutorial-target states are distinguishable by shape and lighting, not color alone.
- The cell is subordinate to tiles at all times.

### 6.3 Board Materials — 3/10 — REDESIGN REQUIRED

**Current premium assessment**

There is no coherent board object. The implementation draws cells over the sky with a single broad oval shadow. The board therefore has no authored edge, thickness, pedestal, material transition, or believable physical relationship to the world.

**Benchmark comparison**

- **Royal Match:** far below its framed gameplay stages and consistent object grounding.
- **Block Blast:** Block Blast is simpler, but its grid is a deliberate, unified object; Hexa Bloom currently feels more fragmented.
- **Hexa Sort:** far below its platform perspective, cell seating, and 3D board-to-stack relationship.

**Locked redesign: “Garden Reliquary Board”**

- Create a coherent floating garden pedestal under the cells.
- Outer shell: smooth warm ivory enchanted stone with rounded hand-finished edges.
- Inner play surface: lightly translucent frosted glass with a subtle sky tint.
- Seams: sparse mint magic visible only around the active boundary and selected socket.
- Edge detail: minimal moss/leaf accents concentrated at corners, never between active cells.
- Shadow system: tight contact core, broad cool elevation shadow, and faint reflected sky color.
- Perspective must match the tiles and tray. The board may appear magical, but its geometry must remain stable during play.

**9/10 acceptance gate**

- The entire board reads as one collectible playset before individual cells are examined.
- Cell and tile contrast passes in bright and dark portions of the sky.
- Decoration never changes perceived coordinates or hides cell boundaries.

### 6.4 Floating Islands — 4/10 — REDESIGN REQUIRED

**Current premium assessment**

The procedural islands establish a floating-world idea, but each is an oval grass cap over a purple tapered shape. Silhouettes, underside structure, vegetation, lighting, and scale cues are too simple. Repetition is obvious.

**Benchmark comparison**

- **Royal Match:** far below its dense, authored environmental storytelling and prop variation.
- **Block Blast:** richer in concept, but the islands currently add visual space without the same level of deliberate clarity.
- **Hexa Sort:** more thematic, but less resolved than Hexa Sort's calm 3D platforms and scenic set dressing.

**Locked redesign: “Sky Garden Island Family”**

- Produce at least six modular silhouettes: moss pebble, flower meadow, seed-tree ledge, waterfall island, bridge pair, and milestone garden.
- Use layered construction: distant silhouette, stone underside, soil/moss lip, vegetation, hero prop, underside mist, and floating shadow.
- Vary scale, rotation, profile, vegetation density, and prop cluster while preserving one lighting direction.
- Distant islands are cooler, softer, and lower contrast; foreground islands are warmer, sharper, and partially crop the frame.
- Each island has independent slow bob, tiny rotation, and vegetation wind with long rests.

**9/10 acceptance gate**

- No two adjacent islands share the same silhouette or prop arrangement.
- Depth layer is readable from color, blur, scale, and motion—not just vertical position.
- Islands look authored when paused; animation is enrichment, not concealment.

### 6.5 Clouds — 4/10 — REDESIGN REQUIRED

**Current premium assessment**

The clouds create useful softness and motion, but overlapping white circles and ovals read as procedural placeholders. Repeated lobe structure, identical lighting, and a single motion timeline make the sky feel synthetic.

**Benchmark comparison**

- **Royal Match:** far below its illustrated volume, occlusion, and environment-specific lighting.
- **Block Blast:** atmospheric ambition is higher, but Block Blast's simpler background is cleaner and less repetitive.
- **Hexa Sort:** softer and friendlier in direction, but less integrated with scene depth and board framing.

**Locked redesign: “Three-Depth Cloud Library”**

- Distant banks: wide, low-contrast shapes with cool shadow cores and horizon haze.
- Mid clouds: six authored families with asymmetric lobes, warm top light, cool underside, and soft internal occlusion.
- Foreground mist: sparse large cropped puffs with controlled blur and very low opacity.
- Every family receives independent speed, phase, vertical drift, scale, and off-screen rest.
- Clouds must frame the board and UI, never pass behind text in a way that lowers contrast.

**9/10 acceptance gate**

- Repetition is not visible during a 90-second idle capture.
- A still frame communicates at least three depth planes.
- No cloud resembles a cluster of unshaded circles at gameplay scale.

### 6.6 Particles — 4/10 — REDESIGN REQUIRED

**Current premium assessment**

Ambient dots and the clear ring/petal burst show correct intent. They lack sprite variety, depth blur, velocity character, light response, lifecycle variation, and effect-specific identity. Ambient and success particles are not yet meaningfully separated.

**Benchmark comparison**

- **Royal Match:** far behind its layered, timed payoff effects and controlled particle destinations.
- **Block Blast:** behind its crisp cause-and-effect bursts and readable combo feedback.
- **Hexa Sort:** behind its merge trails, stack seating feedback, and satisfying local clears.

**Locked redesign: “Living Garden FX Family”**

- Ambient: three pollen sizes, tiny seed lights, rare petal drift, and depth-blurred foreground motes.
- Placement: soft garden dust, two pollen seeds, one socket light ripple.
- Merge: short color-matched light ribbon that visibly travels with real tiles.
- Clear: flower ring, 20–28 petals, small dew sparkles, local light bounce, and a readable score destination.
- Victory: warm petals, pollen, and seed sparks concentrated around Pip and the result panel.
- Failure: only 4–8 soft leaves/petals with downward arcs; never celebratory confetti.
- Pool all emitters and randomize size, rotation, life, phase, and rest. Cap density by device quality tier.

**9/10 acceptance gate**

- The effect type can be identified from a silent five-second clip.
- No effect obscures symbols, target cells, objective values, or buttons.
- Ambient particles remain subordinate and are visibly distributed across depth planes.

### 6.7 Background — 5/10 — REDESIGN REQUIRED

**Current premium assessment**

The sky gradient, sun haze, clouds, islands, balloon, butterfly, and motes create a cohesive friendly direction. This is the strongest procedural system. It remains sparse, flat, and mechanically synchronized, with limited camera depth and weak scene-specific composition.

**Benchmark comparison**

- **Royal Match:** lacks its scene density, authored focal lighting, and environmental storytelling.
- **Block Blast:** exceeds its thematic ambition but currently sacrifices some of Block Blast's disciplined focus.
- **Hexa Sort:** has a more ownable world concept, but not yet the same stable board framing or polished 3D depth.

**Locked redesign: seven-layer living world**

1. **Sky gradient:** deep cyan top, soft daylight center, lavender horizon, subtle exposure drift.
2. **Very distant clouds:** broad banks moving almost imperceptibly.
3. **Floating islands:** distant and mid-ground island families with independent bob and haze.
4. **Birds:** rare pairs/trios crossing only the far plane.
5. **Butterflies:** one to three curved-path characters with flap, landing, and rest behavior.
6. **Floating pollen:** multi-depth particles driven by a gentle wind field.
7. **Foreground islands/mist:** large cropped forms with tiny parallax that frame, not cover, play.

The layers must not share one loop. Recommended motion bands: distant clouds 80–160 seconds per traverse; islands 6–11 second micro-bob plus independent rests; birds as rare 3–6 second events; butterflies 8–18 second paths plus rests; pollen 6–14 second lifetimes; foreground parallax under 1.5% of viewport.

**9/10 acceptance gate**

- The world feels alive during a 60-second idle without looking busy.
- Motion has independent timing and a complete reduced-motion mapping.
- Board, tray, HUD, and CTA remain the first visual hierarchy.

### 6.8 Buttons — 6/10 — REDESIGN REQUIRED

**Current premium assessment**

Buttons already have a top-to-bottom gradient, white rim, colored glow, lower face, shadow, and press scale. They are pleasant and readable. They still look like styled Flutter containers: the silhouette is generic, the face and underside do not physically compress, secondary buttons are recolored copies, and stock icons break the identity.

**Benchmark comparison**

- **Royal Match:** behind its sculpted shells, state depth, icon integration, and state-specific polish.
- **Block Blast:** more expressive, but Block Blast maintains stricter simplicity and immediate control contrast.
- **Hexa Sort:** comparable in cheerful color, but behind in tactile release and material integration.

**Locked redesign: “Seed-Pod Controls”**

- Primary CTA: coral bloom-pod shell with a pillowy resin face, visible soft-rubber underside, pearl rim, and leaf-tab accent.
- Secondary actions: smaller aqua garden-stone and lavender crystal-petal silhouettes; do not recolor the primary shape.
- Press: face travels down 3–4 px, underside compresses, shadow shortens, and highlight dims in 90 ms.
- Release: controlled 102–103% overshoot with material recovery in 180–220 ms.
- Use custom icons from the nature UI family. Keep all text live, two-line capable, RTL safe, and readable at 1.5× text scale.

**9/10 acceptance gate**

- A silent close-up clearly communicates press depth without relying on whole-widget scale alone.
- Primary, secondary, utility, disabled, focused, and locked roles remain distinct in grayscale.
- No stock Material shell remains visible.

### 6.9 HUD — 5/10 — REDESIGN REQUIRED

**Current premium assessment**

The HUD is functionally organized and compact. Level, objective, score, pause, and progress are easy to locate in source. White rounded containers, a dark score box, and stock icons feel like conventional app UI placed over a game rather than a manufactured part of the world.

**Benchmark comparison**

- **Royal Match:** behind its compact sculpted counters, custom tokens, and unified visual grammar.
- **Block Blast:** carries more information but is less effortlessly scannable than Block Blast's minimal score hierarchy.
- **Hexa Sort:** similar functional zones, but lacks the tactile 3D capsule treatment and booster/objective integration.

**Locked redesign: “Bloomkeeper HUD”**

- Pause: small aqua seed-stone control with custom seed-bar pause icon.
- Level: cream resin capsule with a tiny sprout crest.
- Objective: dominant flower-bed capsule with the exact tile symbol and live count.
- Score: smaller lavender seed counter, visually secondary to objective progress.
- Use layered 9-slice shells, token wells, inner AO, pearl rim highlights, and one consistent warm upper-left light.
- Counters crossfade/roll only when values change; receiving icon performs one short bump with 0–4 arrival motes.

**9/10 acceptance gate**

- Objective state is understood in under one second at 390×844.
- The HUD never visually merges with clouds or board decoration.
- All counters survive the longest supported localization and 1.5× text scaling.

### 6.10 Progress Bar — 4/10 — REDESIGN REQUIRED

**Current premium assessment**

The current clipped `LinearProgressIndicator` is legible but unmistakably stock Flutter. It provides no Hexa Bloom identity and no satisfying relationship to clearing bloom tiles.

**Benchmark comparison**

- **Royal Match:** far below its goal-specific meters and reward-oriented completion feedback.
- **Block Blast:** adds objective clarity, but is less visually integrated than Block Blast's minimal score feedback.
- **Hexa Sort:** behind its dimensional progress capsules and satisfying fill response.

**Locked redesign: “Growing Vine Meter”**

- Track is a shallow ivory planter channel with six subtle dormant bud notches.
- Fill is a mint vine/light ribbon growing from left to right in LTR layouts; semantic direction rules remain explicit for RTL rather than blindly mirroring game progress.
- A small bloom opens at the current leading edge. The objective icon sits in a recessed well at the end.
- Fill updates use a soft 350–500 ms growth, tiny leaf unfurl, and restrained completion bloom. No rainbow sweep.
- Numeric current/target remains live and adjacent.

**9/10 acceptance gate**

- Progress remains accurately estimable without reading the number.
- The meter is recognizable as Hexa Bloom when removed from the screen.
- Fill motion does not imply progress beyond the actual value.

### 6.11 Bottom Tray — 3/10 — REDESIGN REQUIRED

**Current premium assessment**

The tray is a semi-transparent cream rounded rectangle with a white stroke and shadow. Pieces are positioned above it without authored wells. It reads exactly as a floating white panel—the problem identified in the request.

**Benchmark comparison**

- **Royal Match:** far below its integrated booster/control trays and tactile object seating.
- **Block Blast:** less clear than the simple empty space Block Blast uses to isolate incoming pieces.
- **Hexa Sort:** far behind its recessed piece staging and grounded 3D relationship to the board.

**Locked redesign: “Floating Crystal Planter”**

- Build a sculpted ivory garden-stone base with a frosted aqua inner basin and a restrained moss/leaf seam.
- Add three responsive recessed hex wells with dark contact AO, soft mint inner light, and matching perspective.
- Show a distinct top rim, side wall, pearl highlight, soft-rubber lower face, and layered floating shadow.
- Each occupied well visually supports the stack. After pickup, the empty well softly wakes; after placement, it exhales and settles.
- Ornament stays at the outer rim and never competes with the three pieces.

**9/10 acceptance gate**

- Players immediately understand which three objects are draggable.
- Each touch target remains at least 48 logical pixels and survives compact phones/gesture insets.
- Tray and board look like objects from the same manufactured playset.

### 6.12 Icons — 2/10 — COMPLETE REPLACEMENT REQUIRED

**Current premium assessment**

Gameplay tile symbols are generic font glyphs: star, wave/approximately sign, sun, moon, leaf-like mark, diamond, and heart. UI uses stock Material icons. They are readable in isolation but inconsistent in silhouette, origin, optical weight, and rendering style. They create no defensible Hexa Bloom identity. The launcher icon has stronger rendering at approximately **7/10**, but its smiling generic hex-flower cluster does not express the new nature symbol family or Pip's seed-and-leaf identity strongly enough for the 9/10 gate.

**Benchmark comparison**

- **Royal Match:** far behind its custom, immediately attributable iconography and consistent object rendering.
- **Block Blast:** less coherent than Block Blast's deliberately minimal, repeated geometric language.
- **Hexa Sort:** current symbols add differentiation, but their font-glyph appearance weakens the otherwise tactile stack concept.

**Locked redesign**

- Retire every tile font symbol and every visible stock Material icon.
- Adopt the complete nature tile symbol family in Section 7.
- Adopt the UI icon family already conceptually listed in `ASSET_MASTER_LIST.md`—flower gear, coral leaf play, seed-bar pause, leaf loop retry, seed house, petal cross, leaf chevrons, petal currency, sprout check, seed speaker, leaf harp, ripple seed, and related forms—but redraw all on the same optical grid.
- Redesign the launcher mark after the Bloom Flower and Magic Seed shapes are locked: one large bloom/seed mark, no tiny multi-tile collage, strong 48 px silhouette, and a clean cyan-to-lavender garden-sky field.

**9/10 acceptance gate**

- Every icon passes silhouette recognition at 24 px without color or label.
- Stroke, relief depth, highlight direction, corner softness, and internal negative space are consistent.
- No emoji, Unicode symbol, system glyph, or stock Material icon remains in player-facing UI.

### 6.13 Mascot — 9/10 VISUAL PASS; MOTION UPGRADE REQUIRED

**Current premium assessment**

Pip is the strongest asset. The cream seed body, two large leaf ears, teal limbs, dark kind eyes, coral cheeks, and glowing seed tail are appealing, readable, and aligned with the magical-garden world. Rendering quality, silhouette, facial focus, and color separation feel premium. **Do not redesign Pip.**

The implementation currently floats and sometimes shakes one static PNG. There is no blink, gaze, mouth change, arm action, independent leaf motion, anticipation, or reaction state. Motion readiness is only **4/10**.

**Benchmark comparison**

- **Royal Match:** Pip's base artwork is competitive in charm, but not yet in animation range or state-specific performance.
- **Block Blast:** Pip gives Hexa Bloom far more emotional identity than Block Blast's largely abstract presentation.
- **Hexa Sort:** Pip is a clear differentiator and can make the garden world more ownable than Hexa Sort's environment.

**Locked animation upgrade — no character redesign**

- Split or rig the approved artwork into body, eyes/lids, pupils, brows, mouth, arms, feet, left leaf, right leaf, and seed-glow layers with stable pivots.
- Idle float: 2.4–3.8 seconds with randomized rest, under 0.7 unit vertical travel.
- Blink: 180–240 ms, randomly every 3–7 seconds, occasional double blink.
- Smile/breath: tiny cheek and mouth change; no face warping.
- Leaf movement: independent slow sway with slight follow-through after body motion.
- Happy bounce: anticipation, upward squash/stretch, feet follow-through, soft seed sparkle.
- Wave: one arm wave, eye contact, optional leaf echo.
- Combo reactions: glance toward board at combo 2; small clap/bounce at 3; delighted airborne turn at 4+ with cooldown.
- Victory: joyful leap, wave, wide smile, leaf flourish, seed glow, then settle into panel pose.
- Failure: brief worried dip, then hopeful smile and seed relight; never shame or scold the player.
- Reduced motion: blink, expression, and gentle light changes remain; translation and rotation are minimized.

**9/10 acceptance gate**

- Pip never repeats the exact same idle sequence twice within 20 seconds.
- All reactions point toward the actual source of action.
- Character edges remain clean at every runtime scale with no chroma fringe.

### 6.14 Logo — 4/10 — REDESIGN REQUIRED

**Current premium assessment**

The current Home logo is live title text under five small rounded color squares. It is readable in production fonts and preserves localization, but it looks like a constructed header rather than an authored entertainment brand. The colored squares reference tiles but do not communicate blooming, gardens, magic, or the seed mascot.

**Benchmark comparison**

- **Royal Match:** far below its confident, immediately recognizable brand lockup and character/world connection.
- **Block Blast:** less bold and less instantly readable at thumbnail size.
- **Hexa Sort:** conveys hex color play, but is more generic and less ownable than the target nature-fantasy identity.

**Locked redesign: “Bloom Crest Lockup”**

- Create a compact brand mark: one Magic Seed opening into a five-petal Bloom Flower, subtly contained by a rounded hex silhouette.
- Build a custom “Hexa Bloom” live-text treatment using the approved font foundation plus authored petal/leaf terminals and a cream-gold dimensional edge. Do not bake localized taglines into the image.
- Word hierarchy: “Hexa” smaller and nestled above/left; “Bloom” dominant, warm, and slightly arced.
- Use mint leaf accents, coral/pink bloom center, and a restrained golden seed glow. Avoid rainbow tile rows.
- Redesign the app icon from the compact crest after the mark passes monochrome and 48 px tests.

**9/10 acceptance gate**

- The compact mark is recognizable without the title at 48 px.
- The wordmark is readable in under one second on a 390 px-wide phone.
- The mark is distinct from generic flower-shop, wellness, and match-puzzle branding.

### 6.15 Popup Panels — 5/10 — REDESIGN REQUIRED

**Current premium assessment**

Cream surfaces, large radii, white borders, and broad shadows create a friendly base. Panels still read as Flutter `Dialog`/`Container` components. The same rectangle is reused regardless of emotional purpose, with stock circle-avatar icons and limited ornament hierarchy.

**Benchmark comparison**

- **Royal Match:** behind its purpose-built panel silhouettes, framing, item wells, and staged reveals.
- **Block Blast:** more thematic, but heavier without delivering additional authored detail.
- **Hexa Sort:** similar cheerful modal clarity, but less tactile and less integrated with board materials.

**Locked redesign: “Enchanted Garden Panels”**

- Standard panel: scalable cream-resin/enchanted-stone 9-slice with pearl rim, inner inset, broad cool shadow, and sparse corner leaves.
- Hero panels use distinct silhouettes: seed-pod victory, supportive leaf cradle for failure, garden sign for pause, and greenhouse card for settings.
- Add dedicated icon/object wells instead of `CircleAvatar`.
- Backdrop uses navy-lavender tint, restrained blur/vignette, and slowed background motion.
- Reveal order is title, hero/objective, result, primary action, secondary action.

**9/10 acceptance gate**

- Panel purpose is distinguishable from silhouette before reading text.
- 9-slice expansion does not stretch corners or ornament.
- Long localization, RTL, safe areas, and 1.5× text scale do not break composition.

### 6.16 Settings — 4/10 — REDESIGN REQUIRED

**Current premium assessment**

The settings sheet is complete and accessible in structure, with clear rows, adaptive switches, language selection, and good touch sizing. Visually it is a Material settings screen inside a cream rounded panel. Stock switches, list tiles, dividers, chevrons, and icons expose the Flutter-demo foundation.

**Benchmark comparison**

- **Royal Match:** far behind its custom controls, compact game-specific rows, and cohesive panel framing.
- **Block Blast:** functionally comparable, but more visually elaborate without yet being more polished.
- **Hexa Sort:** behind its themed toggles and game-native settings treatment.

**Locked redesign: “Greenhouse Controls”**

- Use the standard garden panel with a leaf-tab header and custom petal-cross close control.
- Each setting sits in a shallow ivory planter row with one custom nature UI icon.
- Replace stock switches with seed-pod toggles: dormant gray seed/off; mint sprouting seed/on. Preserve platform semantics and 48 px touch target.
- Use a custom segmented language row with leaf chevron and live native language name.
- Keep Music, Sound, Vibration, Reduced Motion, High Contrast, and Language in the existing logical order. Visual redesign must not remove accessibility features.

**9/10 acceptance gate**

- No stock Material control is visible.
- On/off is understandable without color and announced correctly by accessibility services.
- German, Arabic RTL, and 1.5× text scale pass screenshot review on 360×800.

### 6.17 Victory Screen — 5/10 — REDESIGN REQUIRED

**Current premium assessment**

The runtime overlay includes Pip, a warm panel, title, three stars, score, a primary CTA, and a secondary action. Hierarchy is sound. It feels like a generic success modal because the same static Pip image floats above stock stars and a rounded cream container. There is little relationship to the board becoming a garden in bloom.

**Benchmark comparison**

- **Royal Match:** far behind its event choreography, state-specific character performance, reward emphasis, and multi-stage polish.
- **Block Blast:** communicates more narrative, but lacks Block Blast's immediate cause-and-effect payoff from the final move.
- **Hexa Sort:** behind in transfer-to-clear satisfaction and completion feedback continuity.

**Locked redesign: “Garden in Bloom”**

- Final clear triggers a center-out board light wave and restrained flower opening before the overlay arrives.
- Use a unique seed-pod/blossom panel with three large flower-star seats, live score/reward wells, and a dominant coral Next action.
- Pip performs the approved victory animation without changing character design.
- Petals and pollen frame the panel rather than covering the full screen.
- Stars/blooms fill sequentially with controlled sound/haptic timing and settle into a calm final state.
- Preserve live text, final-level behavior, Replay, and Map/Home alternatives.

**9/10 acceptance gate**

- A silent recording communicates success before the title appears.
- Celebration peaks once, then becomes calm and readable within two seconds.
- Reward, score, and next action remain readable under all particle conditions.

### 6.18 Failure Screen — 4/10 — REDESIGN REQUIRED

**Current premium assessment**

Failure reuses the victory panel structure with a cooler overlay, worried float, title, score, retry, and home action. It is supportive in copy, but visually it is a recolored generic result modal. Pip's static art does not actually look worried, so the whole-image shake is insufficient.

**Benchmark comparison**

- **Royal Match:** behind its state-specific character acting, clear retry hierarchy, and bespoke failure framing.
- **Block Blast:** provides more emotional support, but Block Blast's dead-board state is more immediate and less ceremonially heavy.
- **Hexa Sort:** behind in clearly showing why space ran out and guiding the eye back to the next action.

**Locked redesign: “Garden Resting”**

- Preserve the visible board under a calm navy-lavender veil so the outcome remains understandable.
- Board exhales slightly; a few petals/leaves drift down. No large shake, red flash, or sad confetti.
- Use a supportive leaf-cradle panel distinct from victory.
- Pip dips worriedly, then looks up, smiles gently, and relights the seed to lead toward Retry. This is animation only, not redesign.
- Retry is dominant coral. Home/Map is a quiet secondary action. Optional continue space, if ever enabled, must be ethical and visually secondary.

**9/10 acceptance gate**

- Tone is encouraging, never punishing or manipulative.
- Retry is found in under one second.
- Failure and victory cannot be mistaken for each other in grayscale or with text hidden.

### 6.19 Level Map — 3/10 — COMPLETE REPLACEMENT REQUIRED

**Current premium assessment**

The current map is a reversed vertical list of alternating rounded nodes over the shared sky. It contains no route, continuous landform, meaningful landmarks, chapter identity, world restoration, or sense of travel. It is functional navigation, not a level map.

**Benchmark comparison**

- **Royal Match:** far behind its progression-as-world, environmental rewards, and authored scene changes.
- **Block Blast:** more ambitious than Block Blast's minimal mode selection, but currently less focused because decorative sky does not explain progression.
- **Hexa Sort:** behind its polished progression presentation and reward/level framing.

**Locked redesign: “Blooming Sky Path”**

- Replace the list with a continuous scrollable S-curve journey through floating garden islands.
- Use landmark cadence: flower meadow, seed tree, bridge pair, waterfall gate, reward cave, cloud arch, milestone bloom.
- Current node: glowing garden pedestal with Pip/seed marker and a calm pulse with rest.
- Completed nodes: opened flowers, lit lantern buds, warmer grass, and returning butterflies.
- Locked nodes: sleeping buds or leaf-banded stones; never generic gray boxes.
- Connect routes using pebble paths, vine bridges, cloud bridges, and waterfalls while preserving exact level order.
- Camera arrives at the current node. Distant islands and clouds parallax slowly; interactive nodes never drift in screen space.

**9/10 acceptance gate**

- Current, completed, locked, milestone, and reward nodes are recognizable without labels.
- The current level is visible within one second of entering the map.
- Reused modules are not obvious across three adjacent screens of scrolling.

## 7. New tile symbol family — production specification

This section supersedes the generic symbol direction for `tile_coral_star`, `tile_aqua_wave`, `tile_lemon_sun`, `tile_lavender_moon`, `tile_mint_leaf`, `tile_orange_flame`, and `tile_pink_heart` in `ASSET_MASTER_LIST.md`. Technical identifiers may remain temporarily for save/level compatibility, but the player-facing art and display names must follow this family. A later approved migration can rename internal keys without changing gameplay behavior.

### 7.1 Core color identities

| Existing technical key | Player-facing color | New symbol | Required silhouette | Personality |
|---|---|---|---|---|
| `coral` | Pink | **Bloom Flower** | Five broad rounded petals and one circular center | Friendly, joyful, welcoming |
| `mint` | Green | **Leaf** | One tilted leaf, strong outer contour, one midrib, at most two veins | Fresh, calm, growing |
| `lemon` | Yellow | **Sun Blossom** | Round center with eight short rounded petals/rays | Warm, optimistic, energetic |
| `aqua` | Blue | **Dew Drop** | One clean teardrop with a small inset highlight | Cool, clear, soothing |
| `lavender` | Purple | **Magic Seed** | Almond/seed silhouette with a split seam and one tiny sprout-spark notch | Mysterious, gentle, magical |
| `orange` | Orange | **Butterfly** | Two large upper wings, two compact lower wings, short body | Playful, lively, curious |
| `pink` | White | **Crystal Flower** | Six broad faceted petals around a hex center; unmistakably a flower, not a snowflake | Rare, pure, luminous |

The technical `pink` → White mapping preserves the current seven gameplay identities while removing the duplicate coral/pink personality. The runtime color becomes pearl white with cool lavender/cyan edges; it must not be rendered as transparent or plain gray.

### 7.2 Reserved expansion identities

| Future color/role | Symbol | Silhouette rule |
|---|---|---|
| Dark Green | **Vine** | One S-curve stem with two leaves |
| Teal | **Water Lily** | Three broad petals over one shallow lily-pad arc |
| Red | **Rose** | Compact spiral bud with three outer petals; no detailed petal drawing |
| Gold | **Golden Bloom** | Six rounded petals with a crown-like center; distinct from Sun Blossom |
| Collection/booster | **Daisy** | Five or six white petals and a large center |
| Collection/booster | **Mushroom** | Simple cap and short stem with one highlight spot only |
| Collection/booster | **Sprout** | Two leaves on one short stem |
| Collection/booster | **Lotus** | Three front petals and two rear petals |
| Collection/booster | **Bee** | Round body, two wings, two broad bands; no tiny legs |
| Rare/wild | **Rainbow Petal** | One broad petal with three inset color bands |
| Rare/magic | **Magic Pollen** | Three unequal glowing seed dots orbiting a tiny center |

Reserved icons are not additional primary tile symbols until a future color/feature requires them. This prevents the core board from becoming a collection of unrelated illustrations.

### 7.3 Shared optical construction

- Author each symbol as a clean custom vector mask on a 64×64 grid.
- Occupy 52–58% of tile-face width and 50–56% of height.
- Keep at least 12% clear space to the inner tile bevel.
- Use one optical contour weight equivalent to 4.5–5 px on the 64 px master.
- Prefer one dominant outer silhouette and no more than two internal cuts.
- Center by optical mass, not bounding-box mathematics. Butterfly and Leaf require manual compensation.
- Do not use emoji, font glyphs, clip art, thin veins, realistic anatomy, or detailed illustration.

### 7.4 Embossed material stack

The icon must be physically part of the tile, not printed on it.

1. **Recess/occlusion:** symbol mask shifted 1.5–2 px down-right using a darker, more saturated version of the tile color at restrained opacity.
2. **Relief body:** pearlescent near-white or a 20–28% lighter version of the tile color, depending on contrast.
3. **Upper-left bevel:** thin warm highlight along the top/left interior edge.
4. **Lower-right bevel:** soft colored shadow to show raised thickness.
5. **Inner detail:** at most one or two inset lines using the same shadow/highlight pair.
6. **Gentle glow:** 2–4 px local color bloom at low opacity, visible mainly on selected/merging tiles.
7. **Clear coat:** tile reflection passes softly over both face and symbol so the relief belongs to one material.

The default symbol should feel embossed upward. Crystal Flower and rare Gold may use a shallow inset center for extra material distinction, but silhouette depth must remain consistent.

### 7.5 Symbol QA gate

Every core symbol must pass all of the following before integration:

- Recognized by at least 8 of 10 unprompted viewers at 24 px.
- Distinguishable in silhouette-only black.
- Distinguishable in grayscale and deuteranopia/protanopia simulations.
- No internal feature thinner than one physical pixel at the smallest supported render.
- Same apparent visual weight when placed side by side.
- Center remains stable during stack movement; no symbol appears to wobble because of optical imbalance.

## 8. Cross-asset style lock

All redesigned assets must be produced from one shared style-lock sheet before individual screen production.

### Material palette

- **Bloom resin:** tiles and primary controls.
- **Pearl cream enchanted stone:** board shell, tray, panels, map pedestals.
- **Frosted aqua crystal:** cells, tray wells, selective HUD insets.
- **Soft moss/leaf felt:** sparse seams and environmental trim.
- **Restrained warm gold:** rewards, victory, rare seed glow only.

### Lighting

- Warm upper-left key.
- Cool cyan sky fill from lower-right.
- Soft navy contact AO.
- Mint local magic light at valid targets.
- Coral/gold reward bounce only during success.

### Shape language

- Rounded hexes, seeds, petals, leaves, pods, shallow planters, and garden stones.
- No default rounded rectangles where a themed silhouette can remain equally readable.
- No sharp chrome, realistic wood grain, distressed stone, micro-scratches, or casino-like metallic glare.

### Motion language

- One dominant motion, one supporting motion, and sparse micro-events per screen.
- Independent phases and long rests for all ambient systems.
- Physical compression and follow-through for interactive toy objects.
- Reduced-motion alternatives preserve depth through light and opacity rather than travel.

## 9. Mandatory redesign order

Gameplay remains frozen until these visual gates are completed in order:

1. **Style lock:** approve one composite containing sky, cloud, island, board edge, empty cell, tile, embossed symbol, tray well, button, panel, HUD capsule, UI icon, and unchanged Pip.
2. **Core gameplay set:** produce and approve seven tile variants, seven symbol masks, empty/valid/invalid/blocked cells, board pedestal, bottom tray, HUD, and Growing Vine meter.
3. **Living world set:** approve the seven background planes, cloud library, island family, birds, butterflies, pollen, and foreground mist.
4. **UI system:** approve primary/secondary/utility buttons, UI icon family, standard popup panel, settings controls, and logo/app icon lockup.
5. **Outcome and progression set:** approve distinct victory, failure, and level-map assets.
6. **Pip animation set:** rig the existing design and approve idle, blink, smile, leaf sway, happy bounce, wave, combo, victory, and failure reactions.
7. **Runtime validation:** capture correct Home, Gameplay, Settings, Victory, Failure, and Level Map screens at 360×800, 390×844, 430×932, 768×1024, and 820×1180 with production fonts.

## 10. Final launch-quality gate

Visual implementation may resume only when:

- Every category in the scorecard has a reviewed production candidate scoring at least 9/10.
- The new nature symbol family has replaced all generic tile glyphs in approved masters.
- No stock Material icon, switch, progress indicator, dialog shell, or visible default widget remains.
- Pip's design is unchanged and the required animation states are approved.
- Mockups have been converted into layered, scalable, localization-safe production assets rather than shipped as flattened screens.
- Correct-route screenshots pass phone, tablet, RTL, long-localization, high-contrast, and reduced-motion review.
- The board remains clearer than the world art and reaches stable frame performance on target devices.

**Gate status: CLOSED.** The project is in asset redesign and approval mode, not gameplay development mode.
