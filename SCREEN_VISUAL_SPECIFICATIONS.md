# Hexa Bloom — Screen-by-Screen Visual Specifications

**Phase:** 2 — Visual Production Preparation  
**Status:** Production reference; no implementation authorized  
**Canonical dependencies:** `GAME_DESIGN_BIBLE.md`, `LOCALIZATION_ARCHITECTURE.md`, `UI_NAVIGATION_FLOW.md`, `UI_COMPONENT_LIBRARY.md`

## 1. Global measurement and rendering contract

Let `u = shortest safe-area side / 100`. All screen measurements below use `u`; there are no device-specific fixed-pixel layouts. Type uses responsive `sp` tokens from `LOCALIZATION_ARCHITECTURE.md`.

### Shared layout constants

- Safe content starts after system insets plus `2u` visual breathing space.
- Outer phone margin: `4u`; compact phone may use `3.5u`; tablet content columns use `5–7u` internal margins.
- Functional spacing: `1.5u`, `2u`, `3u`, `4u`, `6u`, `8u`.
- Functional content stays above P4; world art lives P0–P3; modal backdrops sit P5; modal content P6; celebration particles P7.
- UI shadow base is cool navy, never black: 14–32% opacity depending elevation.
- Background blur is used only beneath blocking panels, equivalent to a soft `1–2u` blur; text and gameplay never render blurred.
- Major glow is reserved for the current objective, valid target, selected item, reward, and result—never all at once.
- Touch targets are at least `11u × 11u`; hover/focus rings are prepared for future desktop/controller use.

### Shared accessibility contract

- All controls expose localized label, role, state, value, and hint.
- Color-dependent information also uses shape/symbol/pattern.
- Reduced motion replaces displacement with short opacity/light cues.
- Text scale 1.30× must remain fully functional; critical flows are reviewed at 1.50×.
- Focus order follows visual and logical order, mirrored for RTL.
- Decorative particles and background art are excluded from semantics.

## 2. Boot screens

### 2.1 Splash

- **Purpose:** Establish brand/world instantly while native assets and Flutter surface hand off without a visible seam.
- **Hierarchy:** Logo bloom → Pip silhouette → living sky; no CTA or status copy.
- **Placement:** Logo centered around 35% safe height; Pip below/behind around 55%; cloud wipe enters from both sides.
- **Padding/margins/spacing:** Essential art inside 12% screen-safe frame; keep bottom 18% quiet for device crop variance.
- **Animation:** Logo petals seat 90 ms apart; Pip floats `1u`; clouds reveal over 700 ms; maximum display 1.8 s before Loading.
- **Depth/shadow:** Pip P3, logo P4; soft islandless world shadow only under Pip’s pollen tail.
- **Glow/blur/particles:** One warm logo halo, 8–12 pollen motes; no backdrop blur.
- **Lighting/camera:** Front hero camera, broad upper-left key, cyan rim, shallow 3D compression.
- **Palette:** `sky.300`, `periwinkle.200`, cream, mint, coral, restrained gold.
- **Typography:** No required copy; any legal engine notice is live `caption`, never art.
- **Responsive/tablet:** Tablet expands sky/cloud spacing; hero art does not scale beyond 72% short side.
- **Future landscape:** Logo/Pip become a horizontal hero pair inside central 60% width.
- **Safe Area:** Hero remains clear of cutouts and home indicator; sky may bleed.
- **Interaction:** Noninteractive; lifecycle pause freezes at current frame.
- **Accessibility:** Static accessible brand label; reduced motion uses crossfade only.

### 2.2 Loading

- **Purpose:** Cover deterministic initialization while preserving delight and reporting recoverable status.
- **Hierarchy:** Living world → seed spinner → short localized status only if load exceeds 1.2 s.
- **Placement:** Spinner centered around 68% safe height; status below with `3u` gap; Pip/splash hero remains above.
- **Padding/margins/spacing:** Status region max 72% phone width, `4u` side margins, two lines maximum.
- **Animation:** Eight-frame seed-to-flower loop at 12 fps with 280 ms rest; clouds continue at 35% Home speed.
- **Depth/shadow:** Spinner P5 with small contact glow; world remains P0–P3.
- **Glow/blur/particles:** Spinner pulse only; 6–10 ambient pollen; no global blur.
- **Lighting/camera:** Same camera/light as Splash for seamless continuity.
- **Palette:** Sky foundation with mint/gold spinner focus.
- **Typography:** `body.compact`; error/retry grows into a themed support panel using live text.
- **Responsive/tablet:** Status width caps at a comfortable reading measure; extra area adds distant islands.
- **Future landscape:** Hero stays left, spinner/status right in central content region.
- **Safe Area:** Spinner never enters gesture inset.
- **Interaction:** Normal load noninteractive; recoverable error exposes Retry and Support actions.
- **Accessibility:** Spinner announces progress state without repeated live-region spam; reduced motion uses glow cycle.

## 3. Main-world screens

### 3.1 Home

- **Purpose:** Deliver instant identity and one unmistakable route into play while surfacing progression and rewards.
- **Hierarchy:** Live Hexa Bloom title → Pip → Play → current level → Map/Collection/Theme → currency/settings/daily utilities.
- **Placement:** Utility cluster in safe top; logo upper-middle; Pip center; Play lower-middle; secondary actions above safe bottom.
- **Padding/margins/spacing:** `4u` outer phone margin; `3u` utility gaps; `4u` hero-to-level; `3u` Play-to-secondary.
- **Animation:** World settles first; logo 0–280 ms; Pip 160–520 ms; Play 360–640 ms; utilities 500–720 ms. Pip blinks/looks at butterflies after rest.
- **Depth/shadow:** Distant islands P1, clouds P2, Pip P3, controls P5. Play uses strongest `0 1.6u 3.8u / 25%` shadow.
- **Glow/blur/particles:** Play breathes once; Daily badge pulses twice; 12–20 pollen and one occasional butterfly. No UI blur while idle.
- **Lighting/camera:** Slight hero elevation, warm key on Pip/logo, cooler sky fill, sun bloom upper-right.
- **Palette:** Sky/cream foundation; coral Play; aqua Map; lavender Themes; mint selected/positive.
- **Typography:** Live title; `display.hero`; current level `title.card`; button labels localization-first with two-line support.
- **Responsive/tablet:** Compact height reduces Pip and decorative gaps before buttons; tablet centers a 68–74% hero column and enriches side scenery.
- **Future landscape:** Pip/logo left hero, Play/meta actions right; utilities remain safe top.
- **Safe Area:** Utilities offset from cutouts; bottom actions clear home indicator.
- **Interaction:** Every visible button routes or changes state; hero world remains nonblocking.
- **Accessibility:** Primary focus lands on Play after title; ambient art excluded; reduced motion removes float/parallax.

### 3.2 Theme Selection

- **Purpose:** Preview, compare, unlock, and equip world themes without losing the premium world fantasy.
- **Hierarchy:** Selected theme diorama → theme name/status → Equip/Unlock → carousel/gallery → back/currency.
- **Placement:** Header safe top; large display pedestal central 50–58% height; action below; theme carousel near safe bottom.
- **Padding/margins/spacing:** `4u` outer, `3u` card gaps, `5u` diorama-to-title, `3u` title-to-action.
- **Animation:** Gallery world-pans between themes over 420–620 ms; selected pedestal rotates ±3°; Equip sends a color/light sweep through background.
- **Depth/shadow:** Theme diorama P3, pedestal P4, controls P5; neighboring carousel items recede to P3 via scale/contrast.
- **Glow/blur/particles:** Selected theme owns one localized halo and theme-specific sparse particles; locked item glow off.
- **Lighting/camera:** 20° elevated product-display camera with consistent key; preview environment changes fill color without changing material identity.
- **Palette:** Foundation cream/navy controls; selected theme supplies environment accent; locked uses blue-gray/gold leaf lock.
- **Typography:** Name `display.screen`; description `body.primary` up to three lines; action two-line capable.
- **Responsive/tablet:** Tablet shows main preview plus two side previews; compact phone uses one preview and bottom carousel.
- **Future landscape:** 55/45 split: preview left, detail/gallery right.
- **Safe Area:** Carousel and Equip remain clear of gestures; scenery may bleed.
- **Interaction:** Swipe/arrow selection, tap detail, equip/unlock confirmation; returning restores selection.
- **Accessibility:** Theme image has localized visual description; selection state announced; no theme distinguished by color alone.

### 3.3 Level Map

- **Purpose:** Make progression feel like exploring and restoring a magical world, not selecting from a list.
- **Hierarchy:** Current level node → next visible landmark → chapter environment → chest/milestone opportunities → utility header.
- **Placement:** Winding normalized S-path across island modules; current node lands near 58–65% safe height on entry; utility header floats over world.
- **Padding/margins/spacing:** Functional nodes maintain `13u` touch separation; edge nodes remain `6u` inside safe content; scenery uses occlusion masks around targets.
- **Animation:** Camera pans to current node; islands bob on independent 5–11 s loops; waterfalls 10 fps; butterflies route around nodes; completed areas bloom.
- **Depth/shadow:** Far islands P1, cloud bridges P2, active island/node P3–P4, header P5, foreground clouds P6 but never over nodes.
- **Glow/blur/particles:** Current node mint/coral halo; claimable chest gold pulse; 10–18 pollen; no blanket blur.
- **Lighting/camera:** 28° elevated map camera, atmospheric depth, warm key and cyan fill; milestone islands have stronger rim.
- **Palette:** Sky/cream/mint base; node states coral current, mint complete, blue-gray locked, lemon stars.
- **Typography:** Live node numbers/captions; chapter title `display.screen`; milestone text container-driven.
- **Responsive/tablet:** Tablet widens S-curve and shows more world; phone preserves node size and crops scenery; camera target uses normalized anchors.
- **Future landscape:** Horizontal chapter travel with the same island modules and semantic route order.
- **Safe Area:** Header, nodes, and chest targets stay clear of cutouts/gestures; decorative clouds may cross unsafe zones.
- **Interaction:** Drag/scroll world, tap unlocked nodes/chests, locked tooltip, return Home. No invisible dead zones over moving scenery.
- **Accessibility:** Logical focus order follows progression, not visual zigzag; node state/earned stars announced; motion-reduced islands rest.

### 3.4 Collection

- **Purpose:** Let players admire, filter, inspect, and equip earned cosmetic content.
- **Hierarchy:** Equipped/selected item → collection category tabs → item grid/shelves → completion progress → back/shop.
- **Placement:** Header safe top; selected pedestal upper-middle; scrollable grid lower; tabs remain sticky beneath header.
- **Padding/margins/spacing:** `4u` outer; `2.5u` grid gaps; cards at least `24u` wide phone; `3u` tab gaps.
- **Animation:** Items stagger from selection outward; selecting raises card `1u` and moves item to pedestal; equip adds one glow sweep.
- **Depth/shadow:** Pedestal P3–P4; grid cards P4; sticky tabs/header P5.
- **Glow/blur/particles:** Selected item halo only; new badges pulse twice; 6–10 themed particles near pedestal.
- **Lighting/camera:** 20° product camera for 3D items; front orthographic UI.
- **Palette:** Cream display furniture, mint selected, lavender categories, theme accents inside item wells.
- **Typography:** Category `label.secondary`; item title `title.card`; completion `body.compact`; all live and expandable.
- **Responsive/tablet:** Measured grid: 2 columns compact, 3 large phone, 4–5 tablet; title width drives card minimum.
- **Future landscape:** Pedestal/detail left, grid right.
- **Safe Area:** Sticky header and bottom scroll padding account for insets.
- **Interaction:** Filter, inspect, equip, route Shop; preserve scroll/filter on return.
- **Accessibility:** Grid order matches reading order; selected/equipped/new/locked states explicit; item art description localized.

### 3.5 Achievements

- **Purpose:** Display long-term goals as living milestone buds and deliver earned rewards.
- **Hierarchy:** Claimable achievement → chapter/milestone tree → active progress → completed archive.
- **Placement:** Milestone tree center with attached achievement cards/buds along a scroll path; header safe top; filter near header.
- **Padding/margins/spacing:** Cards maintain `3u` from branches and `4u` screen edge; progress text gets flexible two-line region.
- **Animation:** Claimable bud glows/unfurls; progress change lights a vein; claimed petals fly to currency counter.
- **Depth/shadow:** Tree P2–P3; buds/cards P4; header P5; claim reward P6.
- **Glow/blur/particles:** One claimable glow at a time; gentle leaf motes; inactive branches low contrast.
- **Lighting/camera:** 25° map camera on tree, consistent warm key/cool fill.
- **Palette:** Mint/cream tree, coral active, lemon claim, blue-gray locked.
- **Typography:** Achievement title `title.card`; description `body.compact` up to four lines; progress live.
- **Responsive/tablet:** Tablet shows tree plus side detail; compact phone uses stacked branch segments.
- **Future landscape:** Full tree left, selected detail right.
- **Safe Area:** Header/claim actions remain unobstructed; branches may bleed.
- **Interaction:** Select, claim, inspect, “Go” to relevant screen.
- **Accessibility:** Tree visual order maps to a simple semantic list; progress and reward described independently.

## 4. Economy and utility screens

### 4.1 Daily Reward

- **Purpose:** Deliver a brief, generous daily ritual without casino pressure.
- **Hierarchy:** Today’s seed pod/reward → Claim → seven-day journey → next reward/countdown → close.
- **Placement:** Modal/full phone panel centered; hero pod upper third; calendar middle; Claim lower; close safe upper end.
- **Padding/margins/spacing:** Panel `5u` internal; hero-to-title `2u`; calendar `3u`; actions `4u`; two-line reward names supported.
- **Animation:** Panel seats; current pod unfolds; reward hovers 450 ms; item flies to counter; future bud glows once.
- **Depth/shadow:** Backdrop P5 with 55% tint and `1.5u` blur; panel P6; reward P7.
- **Glow/blur/particles:** Gold/mint claim halo; 16–24 petals during claim; ambience behind slows.
- **Lighting/camera:** Front product camera, warm celebratory key, cyan rim.
- **Palette:** Cream panel, coral current day, mint claimed, blue-gray future, gold reward.
- **Typography:** `display.screen` heading; live day/status/countdown; calendar reflows by measured text.
- **Responsive/tablet:** Tablet panel caps at comfortable measure and may show seven days in one row; phone supports reflow.
- **Future landscape:** Hero left, calendar/actions right.
- **Safe Area:** Modal clears all insets; bottom action remains reachable.
- **Interaction:** Claim, inspect reward, close after reveal; Back queues during secure claim.
- **Accessibility:** Day state and reward announced; claim completion live-region once; no flashing countdown.

### 4.2 Shop

- **Purpose:** Present mock/local economy and future monetization surfaces clearly, ethically, and consistently.
- **Hierarchy:** Featured nonintrusive offer → category tabs → product cards → currency balance → back.
- **Placement:** Living seed-market island background; header safe top; tabs sticky; cards scroll below; balance at logical end.
- **Padding/margins/spacing:** `4u` outer; `3u` card gap; cards use `4u` internal; actions never closer than `2u`.
- **Animation:** Market awning/pinwheel ambient; cards stagger 60 ms; selection raises card; confirmation panel blooms.
- **Depth/shadow:** World P0–P3; cards P4; tabs/header P5; confirmation/reward P6–P7.
- **Glow/blur/particles:** Featured card restrained halo; no pulsing every product; 8–12 ambient pollen.
- **Lighting/camera:** 20° product camera inside cards, front UI, warm market key/cyan fill.
- **Palette:** Cream/mint base, coral feature, lavender cosmetics, gold currency; no alarm sale red.
- **Typography:** Live localized product name/contents/store price/legal; cards grow before font shrinks.
- **Responsive/tablet:** Grid count is measured: one column under stress, two normal phone, three–four tablet; no fixed locale exceptions.
- **Future landscape:** Category rail left, grid center, selected product preview right.
- **Safe Area:** Sticky elements inset; final card gets gesture-safe bottom padding.
- **Interaction:** Filter, product detail, mock purchase confirmation, reward receipt, restore/help routes when later applicable.
- **Accessibility:** Price and contents read together; badges not sole urgency signal; focus stays in confirmation modal.

### 4.3 Settings

- **Purpose:** Provide immediate control of audio, haptics, motion, contrast, account/legal access, and debug entry in development.
- **Hierarchy:** Screen title/close → core toggles → accessibility → support/legal → destructive/debug footer.
- **Placement:** Bottom/center panel over current world; sections in a scrollable content column; close safe upper end.
- **Padding/margins/spacing:** `5u` panel padding; `2u` row gap; `4u` section gap; switch target at least `11u`.
- **Animation:** Panel bloom; switches use 180–240 ms seed glide; audio/vibration test icons animate once.
- **Depth/shadow:** Backdrop P5; panel P6; nested confirmation P7. `0 3u 7u / 25%` panel shadow.
- **Glow/blur/particles:** Backdrop `1.5u` blur; selected switches mint glow; particles behind slow, none inside panel.
- **Lighting/camera:** Front orthographic UI; world retains original camera at reduced activity.
- **Palette:** Cream surface, ink text, mint on, blue-gray off, coral destructive confirmation only.
- **Typography:** `display.screen`; rows `body.primary`; supporting copy `caption`; long labels wrap without shrinking switch.
- **Responsive/tablet:** Phone sheet may reach 88% safe height; tablet centered 56–66% width panel.
- **Future landscape:** Two balanced setting columns with shared header/footer.
- **Safe Area:** Sheet/close/last row fully inset; keyboard-safe if future text controls appear.
- **Interaction:** Immediate toggle persistence; nested About/Privacy/Credits; destructive reset confirmation; developer entry debug-only.
- **Accessibility:** Toggle role/state/value; 1.5× text supported; haptic/audio sample never auto-repeats.

### 4.4 About

- **Purpose:** Communicate product/version/support identity and route to legal/credits without breaking the visual world.
- **Hierarchy:** Live logo/title → short product statement → version/build → Privacy/Credits/support.
- **Placement:** Calm cream panel centered over living sky; logo upper; text/action stack below.
- **Padding/margins/spacing:** `6u` panel padding; `4u` logo gap; `2.5u` action spacing; readable line measure.
- **Animation:** Low-motion legal fade; logo bloom mark rotates 2° then rests.
- **Depth/shadow:** Panel P5 with softer shadow than reward; world P0–P3.
- **Glow/blur/particles:** Very low halo; background `1u` blur; 4–8 ambient motes.
- **Lighting/camera:** Front UI, neutral warm key.
- **Palette:** Cream/ink/mint with restrained sky accents.
- **Typography:** `display.screen`, `body.primary`, `caption`; all live.
- **Responsive/tablet:** Panel caps at reading width; tablet does not enlarge copy excessively.
- **Future landscape:** Central reading card, unchanged.
- **Safe Area:** Back/close in safe header.
- **Interaction:** Privacy, Credits, support/external links with confirmation when needed.
- **Accessibility:** Logical reading order; logo decorative if title already speaks brand.

### 4.5 Privacy

- **Purpose:** Present localized privacy information and policy links with maximum readability and minimum spectacle.
- **Hierarchy:** Title → effective-date/summary → structured sections → external full-policy/support actions → back.
- **Placement:** Safe header fixed; cream reading surface centered; body scrolls; actions at end of content, not floating over text.
- **Padding/margins/spacing:** `5u` phone side padding; `4u` section spacing; `2u` paragraph spacing; readable 45–75 character line measure where possible.
- **Animation:** 220 ms legal fade; ambient world slows to near rest; no per-paragraph animation.
- **Depth/shadow:** Reading surface P4–P5 with shallow `0 1u 3u / 14%` shadow.
- **Glow/blur/particles:** No content glow; 0–4 distant motes only; background softly blurred `1u`.
- **Lighting/camera:** Front reading plane; neutral warm light, no colored wash behind text.
- **Palette:** `cream.050`, `ink.900`, mint link/action accent, accessible focus outline.
- **Typography:** `display.screen`, `title.card`, `body.primary`, `caption`; script-specific line metrics; no full justification.
- **Responsive/tablet:** Tablet uses a capped centered reading column; compact phone uses full safe width.
- **Future landscape:** Reading column remains centered; optional section index at side.
- **Safe Area:** Header/back and final actions clear insets; overscroll never reveals blank black/white.
- **Interaction:** Scroll, section anchors, external policy link; restore scroll on return.
- **Accessibility:** Semantic headings/links, large text, screen-reader landmarks, no auto-scrolling.

### 4.6 Credits

- **Purpose:** Credit contributors, licensed tools/fonts/audio, and acknowledgements in a calm living-world presentation.
- **Hierarchy:** Title → core team/roles → technology/licenses → special thanks → back.
- **Placement:** Centered cream reading cards floating over slow sky; groups stack with clear headings.
- **Padding/margins/spacing:** `5u` outer; `4u` group gap; `1.5u` name/role gap; line measure capped.
- **Animation:** Cards fade/raise as they enter viewport; clouds drift at 20% speed; no forced auto-roll.
- **Depth/shadow:** Cards P4 with shallow shadow, header P5.
- **Glow/blur/particles:** One soft logo halo; sparse pollen; no decorative obstruction.
- **Lighting/camera:** Front UI and distant world camera; neutral warm key.
- **Palette:** Cream/ink with category accents from the main palette.
- **Typography:** Live localized headings/roles; names preserved; body and link tokens.
- **Responsive/tablet:** Tablet uses two balanced columns only when reading order remains obvious; otherwise centered single column.
- **Future landscape:** Two-column groups with semantic order.
- **Safe Area:** Header/scroll body/end padding fully inset.
- **Interaction:** Scroll, approved license/detail/external links; no hidden tappable art.
- **Accessibility:** Correct heading levels, names pronounced as provided where possible, reduced motion disables card rises.

## 5. Gameplay-session screens

### 5.1 Gameplay

- **Purpose:** Provide an instantly understandable, tactile board where placement, top-color identity, objective progress, and remaining space are continuously readable.
- **Hierarchy:** Active board/drag target → tray stacks → objective progress → pause/level/score → contextual booster access → environment.
- **Placement:** HUD owns safe top band; tray owns safe bottom band; board computes largest fit inside remaining rectangle. Boosters attach to tray band without narrowing stack targets.
- **Padding/margins/spacing:** HUD `3u` outer; board-to-HUD/tray clearance at least `3u`; tray stacks maintain `6u` finger separation; booster targets `11u` minimum.
- **Animation:** Board pedestal rises; cells light center-out; tray staggers; drag lifts 5–8%; placement 180–260 ms; transfers 100–150 ms/tile; clear 520–780 ms.
- **Depth/shadow:** Environment P0–P3; board pedestal P3; cells/stacks P4; dragged stack/effects P5; HUD P6; combo P7. Tile AO/contact shadows exact.
- **Glow/blur/particles:** Valid target mint ring; drag edge glow; placement 6–10 dust particles; clear 20–28 petals; no blur over board.
- **Lighting/camera:** 22–28° elevated near-orthographic game camera; warm upper-left key/cyan fill; board shadow anchors world.
- **Palette:** Sky/cream environment; tile identity palette; mint valid; warning orange only when space becomes critical.
- **Typography:** Objective, level, score, placements live; objective expands/reflows per localization spec; no text on art.
- **Responsive/tablet:** Axial bounds determine cell radius; tablet centers a 68–78% board column and uses side scenery/optional side booster rail.
- **Future landscape:** Board remains center; HUD/boosters move to side rails while logical grid is unchanged.
- **Safe Area:** HUD/tray inset; drag target offset keeps stack above finger and clear of system gestures.
- **Interaction:** Drag/drop, hover validation, pause, objectives, booster selection; board input locks during resolution.
- **Accessibility:** Tile symbols plus colors; localized semantic board cell/stack summaries; haptic settings respected; reduced motion keeps state cues.

### 5.2 Pause

- **Purpose:** Stop action safely and expose Resume, Restart, Settings, Map/Home without losing spatial context.
- **Hierarchy:** Pause heading → Resume → compact Restart/Settings/Home actions → level/objective summary.
- **Placement:** Center panel over visible board; Resume full-width; utility icons row/stack below; close/back behavior is Resume.
- **Padding/margins/spacing:** Panel `5u`; heading-to-Resume `4u`; action gaps `2.5u`; minimum `4u` from panel edge.
- **Animation:** World/audio duck; panel .78→1 with one spring; Resume folds panel then restores world over 180 ms.
- **Depth/shadow:** Board P0–P4 frozen; dim/blur P5; panel P6; nested settings/confirmation P7.
- **Glow/blur/particles:** Backdrop 55% navy + `1.5u` blur; Resume coral highlight; world particles slow to 10%.
- **Lighting/camera:** Board camera remains; card front orthographic with warm face light.
- **Palette:** Cream/ink panel, coral Resume, aqua Settings, blue-gray secondary.
- **Typography:** `display.screen` heading; localized labels two-line capable; summary `body.compact`.
- **Responsive/tablet:** Phone panel 78–88% safe width; tablet 44–56%; actions switch row/column by measurement.
- **Future landscape:** Compact center card, unchanged semantics.
- **Safe Area:** Panel and all actions fully inset.
- **Interaction:** Resume, Restart confirmation, Settings, Map/Home confirmation.
- **Accessibility:** Focus trapped in modal; initial focus Resume; system Back resumes; game timers suspended.

### 5.3 Objectives

- **Purpose:** Explain current goals, progress, special-cell meaning, and completion rewards without leaving gameplay.
- **Hierarchy:** Objective heading → primary objective progress → secondary goals → special-cell help → close.
- **Placement:** Large bottom/center panel; objective rows stack; live board remains visible above/behind where possible.
- **Padding/margins/spacing:** `5u` panel; `3u` row gaps; icon well `11u`; text/progress separation `2u`.
- **Animation:** HUD objective capsule expands into panel; objective rows stagger 70 ms; completed icon blooms.
- **Depth/shadow:** Board P0–P4; soft dim P5; panel P6; tooltip P7.
- **Glow/blur/particles:** Goal mint leading glow only while progress animates; completed row 6–10 petals; no ambient inside.
- **Lighting/camera:** Front UI over unchanged board camera.
- **Palette:** Cream surface, mint goal, coral primary, lemon reward, tile colors for specific-color objectives.
- **Typography:** Description up to three lines; numeric progress nonshrinking; full-message localization.
- **Responsive/tablet:** Phone vertical list; tablet may use two columns when objective reading order stays obvious.
- **Future landscape:** Side panel on logical end, keeping board visible.
- **Safe Area:** Sheet bottom inset; close safe upper end.
- **Interaction:** Inspect tooltip, close; no gameplay mutation.
- **Accessibility:** Progress value/state announced; icon meaning included; color not sole identifier.

### 5.4 Booster

- **Purpose:** Preview inventory, explain effect, confirm valuable use, and guide legal targeting.
- **Hierarchy:** Selected booster hero/icon → effect explanation/count → Use/Cancel → other booster choices → highlighted legal target.
- **Placement:** Inventory panel near safe bottom; selected detail above choices; targeting collapses panel to a compact instruction chip.
- **Padding/margins/spacing:** `4u` panel; booster buttons `11–13u`; `2u` gaps; confirmation `5u` content padding.
- **Animation:** Selected booster rises/tilts; preview light reaches valid targets; use animation matches real state change; inventory count updates after completion.
- **Depth/shadow:** Board P0–P4; target overlay/booster P5; panel P6; confirmation P7.
- **Glow/blur/particles:** Legal targets mint; selected object theme glow; effect-specific 12–24 particles; invalid targets dim, not red.
- **Lighting/camera:** Booster product upper-left three-quarter; board camera preserved.
- **Palette:** Cream panel, lavender magic, mint legal, warning orange confirmation, booster-specific accents.
- **Typography:** Live name, count, description, instruction; three-line support; no baked labels.
- **Responsive/tablet:** Phone bottom panel; tablet side inventory rail plus detail card; targeting overlays scale with cell radius.
- **Future landscape:** Side rail on logical end.
- **Safe Area:** Booster buttons/confirmation clear gestures and cutouts.
- **Interaction:** Select, preview, confirm, target, cancel, Shop route if empty; Back cancels without consuming.
- **Accessibility:** Effect/result announced; legal targets enumerable; confirmation required for scarce boosters.

### 5.5 Victory

- **Purpose:** Celebrate completed objectives, communicate score/stars/reward, and move the player confidently to the next level.
- **Hierarchy:** World celebration → Pip → completion heading → stars → score/objectives → reward → Next Level → Replay/Map.
- **Placement:** Board remains visible beneath celebration; result panel centered lower-middle; Pip overlaps top edge without covering heading.
- **Padding/margins/spacing:** Panel `5u`; Pip overlap reserves `16u`; stars `2u` gaps; action stack `3u`.
- **Animation:** Board wave, butterfly release, Pip bounce, panel elastic seat, stars one-by-one 130 ms stagger, reward hover, CTA by 2.5 s.
- **Depth/shadow:** Board P0–P4; celebration P5; dim/light veil P5; panel P6; Pip/stars/reward P7.
- **Glow/blur/particles:** 32–48 petals max, gold/mint halo, no confetti wall; board remains readable.
- **Lighting/camera:** Board camera pulses ≤2.2%; warm hero light spreads locally; reduced motion uses light wave.
- **Palette:** Cream/gold panel, mint success, lemon stars, coral CTA, full tile accents.
- **Typography:** `display.screen` heading, live level/score/reward; long translations expand panel/actions.
- **Responsive/tablet:** Tablet panel caps width, board/scenery remain visible; phone compacts Pip/reward before text.
- **Future landscape:** Board left, result panel right while celebration crosses both.
- **Safe Area:** CTA/secondary actions fully inset; particles may bleed only.
- **Interaction:** Next, Replay, Map/Home, reward detail; input locked during initial reveal.
- **Accessibility:** Completion announced once after motion; stars/score/reward summarized; Skip celebration option prepared.

### 5.6 Failure

- **Purpose:** Explain that space/moves ran out, encourage retry, and offer fair continue/Map choices without punishment.
- **Hierarchy:** Pip supportive reaction → “Almost there” heading → objective gap → Retry → optional Continue → Map/Home.
- **Placement:** Visible board behind; panel centered lower-middle; Pip at top edge; objective gap card inside.
- **Padding/margins/spacing:** Same result-panel geometry as Victory for consistency; `3u` action gaps; two-line Continue support.
- **Animation:** Board exhales, environment saturation −12%, Pip worried shake then hopeful seed pulse, panel restrained seat.
- **Depth/shadow:** Same result layers as Victory, with softer/lower glow.
- **Glow/blur/particles:** No explosion; 4–8 drifting leaves; Continue seed soft gold pulse; background slight dim/blur.
- **Lighting/camera:** Cooler fill but warm face key on Pip/actions; camera displacement under 1%.
- **Palette:** Cream/periwinkle, ink, coral Retry, lavender Continue, blue-gray fail support.
- **Typography:** Live explanation/objective progress; no alarm-red copy; localized actions reflow.
- **Responsive/tablet:** Same panel cap; objective gap can move beside Pip on tablet.
- **Future landscape:** Board left, support panel right.
- **Safe Area:** All actions inset; no CTA behind system gesture area.
- **Interaction:** Retry, Continue/Booster, Map/Home, objective detail.
- **Accessibility:** Failure reason and available choices announced; no time pressure; focus starts Retry.

### 5.7 Reward

- **Purpose:** Make earned value legible and satisfying, then hand it to the actual inventory/counter.
- **Hierarchy:** Reward hero → title/quantity → source/context → Collect/Continue → detail.
- **Placement:** Center reward stage above source screen; item hero around 42% height; live copy/action below.
- **Padding/margins/spacing:** `6u` panel; hero clear zone `30–38u`; `3u` copy gaps; `4u` before action.
- **Animation:** Item emerges, rotates ≤12°, rests 450 ms, then fans/flies to actual counter; counter bumps once.
- **Depth/shadow:** Source P0–P4; backdrop P5; stage P6; item/particles P7.
- **Glow/blur/particles:** Value-scaled 12–32 petals/stars; selective gold/mint glow; source slowed/blurred.
- **Lighting/camera:** Front product camera with warm spotlight and cyan rim.
- **Palette:** Cream/gold stage, reward-specific accent, coral/mint action.
- **Typography:** Live reward name, quantity, source, action; locale-formatted count.
- **Responsive/tablet:** Hero size caps; tablet can show multi-reward row, phone stacks/fans.
- **Future landscape:** Item group left, summary/action right.
- **Safe Area:** Action fully inset; reward flight path avoids cutouts.
- **Interaction:** Collect/continue, item detail; Back queues until secure claim.
- **Accessibility:** Reward value announced before item flight; reduce-motion mode jumps via fade while counter still updates audibly/haptically if enabled.

## 6. Internal screen

### 6.1 Developer Mode

- **Purpose:** Debug-only control of levels, merge visualization, FPS, game speed, thresholds, currency/boosters, force results, and progress reset.
- **Hierarchy:** Current session status → level/load controls → visualization/performance → economy/progress → destructive actions.
- **Placement:** Full safe-screen cream/navy debug panel; collapsible groups; live game preview may remain behind/on side.
- **Padding/margins/spacing:** `3u` dense but touch-safe outer; `2u` row gap; `4u` section gap; controls `11u` target.
- **Animation:** Minimal 120–180 ms expand/collapse; debug motion can be disabled; no decorative entrance delay.
- **Depth/shadow:** Debug panel P8 above app; nested confirmation P9.
- **Glow/blur/particles:** None except state colors and selected outline; prioritize clarity/performance.
- **Lighting/camera:** Flat front debug surface while retaining Hexa Bloom cream/navy shape grammar.
- **Palette:** Cream/ink, aqua info, mint active, warning orange risky, danger coral destructive.
- **Typography:** Live monospaced numeric diagnostics plus Noto UI labels; localization not required in internal builds but English text still externalized for hardcode detection.
- **Responsive/tablet:** Phone single scroll column; tablet split control/preview; future desktop persistent inspector rail.
- **Future landscape:** Primary developer layout with preview left, inspector right.
- **Safe Area:** All controls inset; debug overlays never intercept system UI unexpectedly.
- **Interaction:** Explicit apply/reset; dangerous actions confirm; temporary overrides labeled and cleared on exit unless saved.
- **Accessibility:** Keyboard/controller focus, semantic labels, high contrast; debug-only status never leaks into release semantics.

## 7. Cross-screen visual QA checklist

- Every screen shows at least three world/depth planes or a justified reading-mode reduction.
- Primary action is identifiable in grayscale and at thumbnail size.
- No visible control is inert.
- No text is baked into imagery.
- German expansion, CJK, Arabic RTL, Hindi, Russian, and pseudo-locales pass the required viewport matrix.
- Tablet uses additional composition, not merely scaled phone UI.
- Future landscape has a documented arrangement without changing information hierarchy.
- Safe areas, system gestures, keyboard, and modal focus remain correct.
- Motion, particles, blur, and glow follow the per-screen budget and reduce correctly.
- Camera/light/material identity remains consistent across every screen.
