# Hexa Bloom — UI Component Library

**Phase:** 2 — Visual Production Preparation  
**Status:** Reusable component specification; no widgets are authorized yet  
**Measurement:** `u = shortest safe-area side / 100`; text follows `LOCALIZATION_ARCHITECTURE.md`

## 1. Shared construction rules

- Every raised control has a face, depth band, upper highlight, and cool contact shadow.
- Corners use the Hexa Bloom superellipse/seed grammar, never default Material geometry.
- Borders are warm cream/white on saturated controls and low-contrast colored strokes on cream surfaces.
- Components resolve locale/text scale before their entrance animation.
- Loading state preserves dimensions to prevent layout jumps.
- Hover/focus exists for future desktop/controller even when mobile has no pointer hover.
- Disabled state reduces saturation/elevation and removes glow; it does not disappear.
- Minimum interactive target is `11u × 11u`.

## 2. Action components

### C-001 Primary Button

- **Geometry:** Min width `42u`, flexible to container; one-line min height `14u`, two-line min height `18u`; superellipse radius `6u`.
- **Padding:** Horizontal `7u`, vertical `3.5u`; icon gap `2u`; depth band excluded from text padding.
- **Border/shadow:** `0.55u` cream stroke; coral/mint face; depth band 9% height; shadow `0 1.6u 3.8u / 25%` cool navy.
- **Idle/hover:** Broad upper highlight; hover/focus 101.5% scale plus `0.8u` mint/cream halo.
- **Pressed:** 80–110 ms to 94%; face moves down `0.9u`; shadow shortens; release .94→1.025→1 over 200 ms.
- **Disabled:** Saturation −55%, depth −65%, no glow/haptic/sound; live label remains ≥15 sp.
- **Loading:** Stable width/height; label fades to 30% or remains with spinner at logical end; duplicate activation blocked.
- **Responsive/localization:** One or two centered lines; grows vertically before font reduction; action stacks vertically when paired labels cannot fit.

### C-002 Secondary Button

- **Geometry:** Min width `28u`, height `12u` one line/`16u` two lines; radius `5.2u`.
- **Padding:** Horizontal `5u`, vertical `3u`, icon gap `1.8u`.
- **Border/shadow:** `0.45u` cream; aqua/lavender face; shadow `0 1.2u 3u / 20%`.
- **Idle/hover:** Restrained top glint; 101% focus lift with accessible outline.
- **Pressed:** 95% scale; face down `0.7u`; 180 ms release.
- **Disabled:** Same policy as Primary; no outline-only unreadable state.
- **Loading:** Small seed spinner replaces/joins icon; geometry fixed.
- **Responsive/localization:** Two-line support; full-width variant on compact modal action stacks.

### C-003 Tertiary/Text Action

- **Geometry:** Content-sized but hit target at least `11u`; rounded hover cushion radius `3u`.
- **Padding:** `2.5u × 3u`.
- **Border/shadow:** No idle border/shadow; focus cushion cream/mint at 16% opacity.
- **Idle/hover:** Ink/mint label; underline only for link semantics; hover cushion appears 120 ms.
- **Pressed:** 97% scale and color deepen; no 3D slam.
- **Disabled:** 45% ink, semantics disabled.
- **Loading:** Inline `3u` spinner; label retained when context matters.
- **Responsive/localization:** Wrap to two lines or become full-width row; never ellipsize legal/navigation meaning.

### C-004 Circular Icon Button

- **Geometry:** `11–13u` circle; icon 44–50% diameter.
- **Padding:** Optical centering; badge occupies outside logical end/top without reducing hit area.
- **Border/shadow:** `0.45u` cream stroke, cream resin face, `0 1u 2.5u / 18%` shadow.
- **Idle/hover:** Icon material highlight; focus ring `0.7u`; selected under-cushion.
- **Pressed:** 95% shell scale, icon 92%, depth compress 90 ms.
- **Disabled:** Blue-gray shell, shallow depth, no glow.
- **Loading:** Icon replaced by seed spinner while button size stays fixed.
- **Responsive/localization:** Tooltip/semantic label live; visual icon does not contain text.

### C-005 Squircle Utility Button

- **Geometry:** `12u` superellipse, radius `4.5u`.
- **Padding:** `2.6u`; icon centered optically.
- **Border/shadow:** `0.45u` cream; optional colored underside; `0 1u 2.5u / 18%`.
- **Idle/hover:** Cream face, colored edge; selected state raises `0.5u`.
- **Pressed:** 95% scale, one spring release.
- **Disabled:** Desaturated/shallow, semantics retained.
- **Loading:** Center spinner.
- **Responsive/localization:** Accompanied by tooltip on long press/hover; badge supports localized compact count.

### C-006 Toggle Row

- **Geometry:** Full content width, min height `14u`, row radius `4.5u`; seed-track `13u × 7u`.
- **Padding:** `3u` outer, `2u` label-to-control minimum.
- **Border/shadow:** Row cream cushion, optional `0.3u` inner stroke; switch has inset AO.
- **Idle/hover:** Logical start icon, flexible label, logical end switch; focus outlines whole row.
- **Pressed:** Seed thumb glides 180–240 ms with 103% midpoint; row scales 99%.
- **Disabled:** Label/control 55% saturation; explanation may remain active/readable.
- **Loading:** Switch shows small glow loop and blocks repeat input without moving layout.
- **Responsive/localization:** Label wraps to three lines; switch never shrinks; RTL order mirrors logically.

## 3. Surface and modal components

### C-007 Standard Panel

- **Geometry:** Fluid width; radius `7u`; min clear content region 70% width.
- **Padding:** Phone `5u`, tablet `6u`; decorated corners surrender space first.
- **Border/shadow:** `0.7u` cream highlight stroke; `0 3u 7u / 25%` shadow; optional separate underside.
- **Idle/hover:** Frosted cream face with subtle mint reflection; noninteractive panel has no hover.
- **Pressed:** N/A; interactive child feedback remains independent.
- **Disabled:** N/A; blocked panel uses dim overlay and explicit reason.
- **Loading:** Skeleton preserves final regions; illustration well uses seed spinner.
- **Responsive/localization:** Width/height content-driven, scrollable body before overflow; tablet caps reading width.

### C-008 Popup/Dialog Panel

- **Geometry:** Phone 78–92% safe width, tablet 44–66%; radius `8u`.
- **Padding:** `6u`; title/body/actions separated `3u–4u`.
- **Border/shadow:** `0.8u` cream; `0 4u 9u / 32%`; 55% navy backdrop and `1–2u` blur.
- **Entry/exit:** .78 + `4u` down → 1 over 360–520 ms; exit .96 + `2u` down over 180–240 ms.
- **Pressed:** Panel itself static; close/action children tactile.
- **Disabled:** Blocking state dims child actions and explains why.
- **Loading:** Action region fixed; body can show inline progress; close policy explicit.
- **Responsive/localization:** Two action buttons become vertical; body scrolls; title/action stable.

### C-009 Bottom Sheet

- **Geometry:** Full safe width minus `3u` outer phone gutter; top radii `8u`, bottom follows safe edge; max 88% safe height.
- **Padding:** `5u` top/side plus safe bottom; handle decorative only.
- **Border/shadow:** `0.7u` cream top/side stroke; upward shadow `0 -2u 6u / 22%`.
- **Entry/exit:** Rises from bottom with 420 ms spring; exits 220 ms ease-in.
- **Pressed:** Drag handle may support dismissal only when no destructive/secure state is active.
- **Disabled:** Sheet remains; unavailable items use component states.
- **Loading:** Stable header/action; scroll body skeleton.
- **Responsive/localization:** Becomes centered panel on tablet/landscape; RTL affects content, not vertical gesture.

### C-010 Confirmation Dialog

- **Geometry:** Compact dialog radius `7u`, phone 76–88% width.
- **Padding:** `5u`; icon/title/body/actions with `2.5–4u` gaps.
- **Border/shadow:** Standard popup shadow; warning gets orange edge, destructive coral only on destructive action.
- **Entry/exit:** 320–440 ms restrained bloom; no playful long animation for urgent choice.
- **Pressed:** Actions use Primary/Secondary behavior.
- **Disabled:** Confirm disabled until required condition, with live explanation.
- **Loading:** Confirm locks and shows spinner; Cancel behavior defined by operation safety.
- **Responsive/localization:** Actions stack vertically on measurement; body up to five lines then scroll.

### C-011 Reward Window

- **Geometry:** Dialog radius `8u`; dedicated hero well `30–38u` high.
- **Padding:** `6u`; hero overlap allowed only inside reserved bounds.
- **Border/shadow:** Cream/gold `0.8u` border, deepest standard shadow `0 4u 10u / 32%`.
- **Entry/exit:** Panel bloom, hero emergence, item handoff; close only after secure claim.
- **Pressed:** Collect uses Primary behavior; item may raise on inspect.
- **Disabled:** Collect only disabled during secure reveal, with spinner.
- **Loading:** Reward placeholder silhouette and seed spinner; dimensions fixed.
- **Responsive/localization:** Multi-reward stacks/fans; live name/quantity/action; tablet side-by-side allowed.

### C-012 Reading Panel

- **Geometry:** Centered readable column; radius `5u`; max line length 75 characters equivalent.
- **Padding:** `5u`; section spacing `4u`.
- **Border/shadow:** Shallow `0.35u` stroke, `0 1u 3u / 14%` shadow.
- **Entry/exit:** 220–320 ms low-motion fade/slide.
- **Pressed/disabled/loading:** Links use Tertiary states; body skeleton if remote legal content is ever allowed.
- **Responsive/localization:** Full-height scroll, semantic headings, script line metrics, no full justification.

## 4. Progress, status, and economy components

### C-013 Progress Bar

- **Geometry:** Track height `2–2.6u`, radius 50%; minimum width `24u`.
- **Padding:** Optional label `1.5u` above; icon well separate.
- **Border/shadow:** Inset AO and top highlight; no external shadow.
- **Animation:** Fill 240–420 ms ease-out; leading glow only during change; completion bloom once.
- **Pressed:** Noninteractive unless explicitly a scrubber (not planned).
- **Disabled:** Blue-gray track/fill; value remains readable.
- **Loading:** Indeterminate soft seed-light travel, not Material bar.
- **Responsive/localization:** Value label region does not shrink; vertical layout when description is long.

### C-014 Objective Card

- **Geometry:** Min height `15u`, radius `4.5u`; icon well `11u`.
- **Padding:** `3u`; icon-to-copy `2.5u`; progress `2u` below.
- **Border/shadow:** `0.35u` cream; `0 .8u 2u / 14%`.
- **Animation:** Progress fill; completion icon grows from seed with 6–10 petals.
- **Pressed:** Inspectable card lifts 1.5%; otherwise no false affordance.
- **Disabled:** Optional objective not active uses blue-gray and explanation.
- **Loading:** Stable icon/copy placeholders.
- **Responsive/localization:** Description 2–3 lines; numeric progress nonshrinking; multiple cards measured into list/columns.

### C-015 Coin/Petal Counter

- **Geometry:** Capsule min `18u × 11u`, radius `5u`.
- **Padding:** `2.5u × 3u`; icon gap `1.5u`; plus/action well separate.
- **Border/shadow:** `0.4u` cream, `0 .8u 2u / 15%`.
- **Animation:** Token arrival, digit roll, one 104% bump; overflow particles prohibited.
- **Pressed:** If routes Shop, capsule compresses 97%; otherwise noninteractive.
- **Disabled:** Not normally disabled; offline/sync state uses cloud badge.
- **Loading:** Numeric skeleton or sync spinner without width jump.
- **Responsive/localization:** Locale-formatted number; reserve one growth digit; compact notation only translator/product approved.

### C-016 Gem/Premium Counter Preparation

- **Geometry/padding:** Same shell as C-015 for future economy parity.
- **Border/shadow:** Lavender/pearlescent accent while preserving family.
- **Animation:** Gem-seed arrival and digit bump, never casino shower.
- **Pressed/disabled/loading:** Same contract as C-015.
- **Responsive/localization:** Live locale-formatted value and semantic currency name; not activated in initial release.

### C-017 Score Counter

- **Geometry:** Compact ink capsule min `15u × 12u`, radius `4.5u`.
- **Padding:** `2u × 2.5u`; micro eyebrow above tabular number.
- **Border/shadow:** `0.35u` cream; subtle cool shadow.
- **Animation:** Digit interpolation/roll 180–300 ms; combo bonus tint sweep.
- **Pressed:** Noninteractive.
- **Disabled/loading:** N/A during play; skeleton only before session begins.
- **Responsive/localization:** Live label may move beside number when localized height grows; digits remain tabular.

### C-018 Star Rating Row

- **Geometry:** Three star wells; star `8–10u`; gap `1–2u`.
- **Padding:** `2u` around glow envelope.
- **Border/shadow:** Individual gold underside/contact shadow.
- **Animation:** Stars arc/seat one at a time, 130 ms stagger, 450 ms each.
- **Pressed:** Optional inspect lifts star; normal noninteractive.
- **Disabled:** Unearned cream/blue-gray well, not invisible.
- **Loading:** Empty stable wells.
- **Responsive/localization:** Independent of text; semantic summary localized.

## 5. Content, shop, and reward components

### C-019 Shop Card

- **Geometry:** Min width `38u` phone grid; radius `5u`; content-driven height.
- **Padding:** `4u`; art well `24–30u`; copy gap `2u`; action gap `3u`.
- **Border/shadow:** `0.35u` cream highlight, colored side band, `0 1.4u 3u / 16%`.
- **Animation:** Grid entrance 60 ms stagger; selected card rises `1u`; featured halo rests after one pulse.
- **Pressed:** 97% scale; product art shifts down `0.4u`; detail opens on release.
- **Disabled:** Locked/unavailable retains product silhouette and localized reason; action disabled.
- **Loading:** Stable art/copy/price skeleton; purchase action locks with spinner.
- **Responsive/localization:** One/two/three/four-column grid decided by measured minimum; title/contents/price/legal live; card grows before art scales down.

### C-020 Reward Card

- **Geometry:** Min `28u × 34u`, radius `5u`; rounded-hex item well.
- **Padding:** `4u`; item-to-title `2.5u`; quantity in separate region.
- **Border/shadow:** Cream/gold edge, `0 1.4u 3u / 16%`.
- **Animation:** Item hover ±`0.5u`; claim state petals; selected lift.
- **Pressed:** 97% scale for inspect/select.
- **Disabled:** Claimed state mint check/sprout and reduced elevation, not opaque overlay.
- **Loading:** Item silhouette and seed spinner.
- **Responsive/localization:** Item name two lines; quantity locale-formatted; multi-card layout stacks under stress.

### C-021 Booster Button

- **Geometry:** `13–15u` squircle/circle with external inventory badge; icon 58%.
- **Padding:** `2.5u`; badge outside content well.
- **Border/shadow:** `0.45u` cream, booster-color underside, `0 1u 2.5u / 18%`.
- **Animation:** Idle hero art micro-tilt only when highlighted; selection rises `0.8u`; use preview glow reaches legal targets.
- **Pressed:** 94–96% scale, icon squash.
- **Disabled:** Empty inventory blue-gray with live plus/shop affordance if permitted; no misleading glow.
- **Loading:** Locks during real effect resolution; small orbiting seed light.
- **Responsive/localization:** Name appears in tooltip/panel, not baked; badge supports localized count and `99+` policy.

### C-022 Daily Reward Tile

- **Geometry:** Min `20u × 24u`, radius `4u`; hero well upper, day/status lower.
- **Padding:** `3u`; reward art safe margin `2u`.
- **Border/shadow:** Current coral/cream, claimed mint, future blue-gray; `0 .8u 2u / 14%`.
- **Animation:** Current bud breathes; claim unfurls; claimed check grows once.
- **Pressed:** Inspectable tile lifts 1.5%; future tile gives tooltip, no false press if unavailable.
- **Disabled:** Future state remains readable with availability text.
- **Loading:** Stable reward silhouette.
- **Responsive/localization:** Grid reflows `7`, `4+3`, `3+2+2`, or scroll; live day/reward/countdown.

### C-023 Achievement Card/Bud

- **Geometry:** Card min height `18u`, radius `4.5u`; bud icon `11u`.
- **Padding:** `3u`; progress region `2u` below copy.
- **Border/shadow:** Cream/mint shell, `0 .8u 2u / 14%`; claimable gold edge.
- **Animation:** Progress lights vein; claimable bud unfurls; reward flies to counter.
- **Pressed:** 98% scale/lift to detail.
- **Disabled:** Locked objective visible with prerequisite.
- **Loading:** Copy/progress skeleton.
- **Responsive/localization:** Title two lines, description four, progress nonshrinking; tablet detail side panel.

### C-024 Collection Item Card

- **Geometry:** Min width `24u`, aspect flexible 0.78–0.92; radius `4.5u`.
- **Padding:** `3u`; item well 62–68% card height.
- **Border/shadow:** Cream shell, theme accent side, `0 .8u 2u / 14%`.
- **Animation:** Selection rise `1u`; item moves to pedestal; new badge breathes twice.
- **Pressed:** 97% scale.
- **Disabled:** Locked silhouette plus leaf lock/prerequisite; item category still identifiable.
- **Loading:** Stable silhouette.
- **Responsive/localization:** Grid count measured; title two lines; equipped/locked/new live labels.

## 6. Map components

### C-025 Current Map Node

- **Geometry:** `17–20u` flower-seed pedestal; live-number well `7u`.
- **Padding:** Touch envelope at least `20u`; star/status outside tap-obscuring center.
- **Border/shadow:** `0.65u` cream; coral face; world contact shadow follows island.
- **Animation:** Mint/coral halo 2.4 s with rest; leaf flag slow wave; entry 106%→100%.
- **Pressed:** 94% squash and pedestal depth compression.
- **Disabled:** N/A for current; session-unavailable state shows reason panel.
- **Loading:** Node exists as shell until live number/state resolves.
- **Responsive/localization:** Number live/tabular; level name in separate tooltip/card, not node art.

### C-026 Completed/Locked Map Node

- **Geometry:** Same master size/pivot as Current; completed star seats; locked leaf band.
- **Padding:** Shared touch envelope.
- **Border/shadow:** Completed mint/lemon; locked blue-gray/gold; same world shadow.
- **Animation:** Completed flowers rest after one bloom; locked denied wobble on tap.
- **Pressed:** 95–97% based availability.
- **Disabled:** Locked state is intentionally interactive for prerequisite tooltip but not gameplay entry.
- **Loading:** Stable shell.
- **Responsive/localization:** Live number and semantic state; no baked digits/checks.

### C-027 Map Chest

- **Geometry:** `18–22u` closed seed chest plus `24u` touch envelope.
- **Padding:** Glow/particle safe envelope `4u`.
- **Border/shadow:** Object art uses separate world shadow; gold clasp accent.
- **Animation:** Claimable clasp pulses every 4–7 s, lid anticipation on focus; open 520–780 ms.
- **Pressed:** Chest compresses 96%, latch responds.
- **Disabled:** Future chest lower saturation with visible milestone requirement.
- **Loading:** Closed shell until state arrives.
- **Responsive/localization:** Requirement/reward text appears in live tooltip/reward panel.

### C-028 Level Badge

- **Geometry:** Small seed capsule min `12u × 8u`, radius `4u`.
- **Padding:** `1.5u × 2.5u`.
- **Border/shadow:** `0.3u` cream; shallow shadow.
- **Animation:** Appears 92%→100%; milestone badge petal pulse once.
- **Pressed:** Usually noninteractive; if filter, 97%.
- **Disabled/loading:** Blue-gray/skeleton variants.
- **Responsive/localization:** Live “Level {n}” or locale equivalent; can grow/wrap without covering node.

## 7. Guidance and messaging components

### C-029 Notification Banner

- **Geometry:** Safe width minus `6u`; radius `5u`; min height `13u`, content-driven.
- **Padding:** `3u × 4u`; icon gap `2u`; action own target.
- **Border/shadow:** `0.45u` cream; `0 1.5u 3u / 20%`.
- **Animation:** Slides from safe top over 320–420 ms, waits by content priority, folds away 220 ms.
- **Pressed:** Optional action uses contained Tertiary behavior; banner itself not falsely tappable.
- **Disabled:** N/A; queued state not visible.
- **Loading:** Sync banner uses inline seed spinner.
- **Responsive/localization:** Up to three lines + action; action moves below copy under stress; RTL mirrors.

### C-030 Tooltip

- **Geometry:** Radius `3.5u`, max width 70% phone/`44u` tablet; reversible seed tail.
- **Padding:** `2.2u × 3u`.
- **Border/shadow:** `0.3u` cream, `0 .8u 1.8u / 18%`.
- **Animation:** 120–180 ms scale from target origin; tail tracks normalized target.
- **Pressed:** Noninteractive unless link/action explicitly included.
- **Disabled/loading:** N/A; content availability determines show.
- **Responsive/localization:** Two–four lines; repositions above/below/start/end; never clips safe area or target.

### C-031 Speech Bubble

- **Geometry:** Radius `5u`, cloud-seed body, reversible leaf tail; max width 78% phone.
- **Padding:** `3.5u`; reserve tail outside text padding.
- **Border/shadow:** `0.4u` cream; `0 1u 2.5u / 16%`.
- **Animation:** Bubble seats 160–240 ms; Pip gesture syncs; exits before target changes.
- **Pressed:** Tap-to-continue cushion/indicator responds, bubble does not squash entire text.
- **Disabled:** Blocking tutorial rejects wrong input with target cue, not disabled-looking copy.
- **Loading:** N/A; tutorial content resolved before open.
- **Responsive/localization:** Up to three lines phone/four accessibility; moves to avoid target; RTL tail and alignment logical.

### C-032 Tutorial Spotlight/Target Ring

- **Geometry:** Procedural mask around normalized target plus `1.5–2.5u` clearance; ring radius follows target.
- **Padding:** Nonblocking gap keeps drag path visible.
- **Border/shadow:** Mint/cream `0.7u` soft ring and background dim 45–55%.
- **Animation:** Two slow pulses then rest; hand/arrow uses 600–900 ms path.
- **Pressed:** Correct target reacts normally; wrong areas produce gentle blocked cue.
- **Disabled/loading:** Tutorial waits for target readiness; no spotlight on unresolved geometry.
- **Responsive/localization:** Bubble and gesture independently reposition; directional cue mirrors in RTL.

### C-033 Loading Spinner

- **Geometry:** `8–12u` eight-stage seed bloom.
- **Padding:** `2u` glow envelope.
- **Border/shadow:** No container unless used inside button; soft local glow.
- **Animation:** 12 fps bloom cycle plus 280 ms rest; reduced motion uses opacity sequence.
- **Pressed/disabled:** Noninteractive; color reflects parent state.
- **Loading:** This is the loading visual; announces status only at meaningful changes.
- **Responsive/localization:** Size follows parent token; status copy separate/live.

### C-034 Loading Skeleton

- **Geometry:** Matches final content blocks with seed/petal ends, not generic gray bars.
- **Padding/border/shadow:** Inherits component geometry; low-contrast cream/periwinkle inset.
- **Animation:** Slow 1.4–1.8 s pearl highlight sweep; disabled in reduced motion.
- **Pressed/disabled:** Noninteractive and excluded from semantics.
- **Responsive/localization:** Uses worst-case region sizes so localized content does not cause a second jump.

## 8. Navigation components

### C-035 Tab Rail

- **Geometry:** Frosted cream tray radius `4u`; flexible 3–5 tabs; selected under-cushion.
- **Padding:** `1.5u`; tab min target `11u`; icon-label gap `1u`.
- **Border/shadow:** `0.35u` cream, shallow `0 .6u 1.5u / 12%`.
- **Animation:** Under-cushion glides 220–300 ms spring; content crossfades/shared-axis.
- **Pressed:** Tab 97% scale.
- **Disabled:** Label/icon blue-gray, still focusable only if reason tooltip exists.
- **Loading:** Selected content may load while rail stays stable; tiny spinner in tab only if essential.
- **Responsive/localization:** Labels live/two-line where permitted; becomes scrollable/menu before shrinking under 14 sp; RTL order logical.

### C-036 Dialog Action Group

- **Geometry:** One or two actions; row min gap `2u`; vertical stack gap `2.5u`.
- **Padding:** `1u` top breathing within parent action region.
- **Border/shadow:** Owned by child buttons.
- **Animation:** Actions stagger 50 ms after body; no independent looping.
- **Pressed/disabled/loading:** Inherited; exactly one operation-loading action at a time.
- **Responsive/localization:** Measures labels; row becomes stack if either wraps or targets compress. Primary is logical end in row, first in vertical reading order when appropriate.

### C-037 Modal Backdrop

- **Geometry:** Full viewport including unsafe art region.
- **Padding:** N/A.
- **Border/shadow:** Navy tint 45–62%; optional `1–2u` world blur.
- **Animation:** 160–240 ms opacity/blur; reduced motion unchanged.
- **Pressed:** Dismisses only when modal policy allows; gives subtle blocked ripple otherwise.
- **Disabled/loading:** N/A.
- **Responsive/localization:** Direction-neutral; semantics traps focus inside modal and hides parent.

## 9. Component acceptance gate

Every component must have:

- A master visual, all states, and a dark/light-background contrast proof.
- LTR, RTL, German-expanded, CJK, Arabic, Hindi, and 1.5× text-scale captures.
- Compact phone, standard phone, tall phone, and tablet measurements.
- Sound/haptic event mapping where interactive.
- Semantic role/state/value/hint definition.
- Loading dimensions identical to resolved dimensions.
- No baked text, no Material default geometry, no unreviewed icon.
