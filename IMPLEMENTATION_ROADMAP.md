# Hexa Bloom — Implementation Roadmap

**Phase:** 3 — Implementation  
**Gate:** P0 was approved by the user on 2026-08-01 with an explicit instruction to continue. Milestone 1 implementation is authorized.

## 1. Estimation scale

| Difficulty | Meaning |
|---|---|
| S | Straightforward, isolated, established pattern |
| M | Multiple states/platforms, moderate coordination |
| L | Cross-system architecture or substantial visual/performance work |
| XL | High-risk core system requiring prototypes and repeated validation |

Risk is rated Low/Medium/High/Critical. Effort is an indicative production band for a focused senior team after all Phase 2 assets and decisions are approved; it is not a delivery promise.

## 2. Pre-implementation approval gate — Milestone P0

**Status:** Complete — Phase 2 documents, the canonical asset registry, production package, and 14-screen mockup set were delivered; the user then explicitly authorized implementation.

### Scope

- Approve Game Design Bible, localization architecture, navigation flow, screen specifications, component library, asset list, image package, animation bible, audio bible, and this roadmap.
- Generate and approve all 14 major-screen mockups.
- Lock style kit: logo, Pip, one island, one panel, one primary button, five icons, one board cell, seven tile identities, one clear effect frame.

| Field | Estimate |
|---|---|
| Difficulty | L |
| Dependencies | All Phase 2 documents; native-script reviewers; art/UX approval |
| Risk | Critical — implementation must not start with unresolved visual/layout decisions |
| Testing | Cross-document audit, mockup comparison, localization stress review, contrast/readability review |
| Completion criteria | All documents complete; 14 mockups approved; no open critical decision; explicit user authorization to implement |
| Indicative effort | 1–3 production weeks depending on review cycles |

## 3. Milestone 1 — Technical foundation

### Active scope

- Flutter project composition, portrait policies, navigation shell, Riverpod composition root, versioned local storage, analytics/audio/haptics abstractions.
- Flame integration surface and lifecycle contract.
- Design token/theme system generated from approved UI kit.
- Localization resource pipeline and script-specific fonts.

| Field | Estimate |
|---|---|
| Difficulty | L |
| Dependencies | P0 approval, font licenses/files, navigation and component contracts |
| Risk | High — architecture drift from approved UI; font bundle size; lifecycle integration |
| Testing | Static analysis, unit tests for save migration, route tests, locale loading, lifecycle/audio tests, golden shells at viewport matrix |
| Completion criteria | Clean launch→Home shell; all locales load without tofu; route/back contracts exist; no default Material surfaces leak |
| Indicative effort | 1.5–2.5 weeks |

## 4. Milestone 2 — Pure game domain

### Future scope

- Axial/cube coordinates, board shapes, cells, tiles, stacks, placement rules, deterministic merge resolver, threshold clearing, chain reactions, failure checks.
- Domain models remain independent from Flutter/Flame rendering.

| Field | Estimate |
|---|---|
| Difficulty | XL |
| Dependencies | Approved rules/config schema, deterministic tie-break specification |
| Risk | Critical — state/animation desynchronization, edge cases, infinite loops, nondeterminism |
| Testing | Property tests, neighbor/top-run/destination/transfer/clear/chain/no-move tests, deterministic snapshots, fuzzed seeded boards |
| Completion criteria | Rule suite fully deterministic; every mutation emits an ordered operation log; 100% critical-path unit coverage target |
| Indicative effort | 2–3 weeks |

## 5. Milestone 3 — Flame board rendering and input

### Future scope

- Responsive 2.5D board, cell materials, stack rendering, drag lift/projection, valid/invalid states, tray stacks, coordinate mapping, camera safe rectangle.

| Field | Estimate |
|---|---|
| Difficulty | XL |
| Dependencies | M1 shell, M2 domain, approved board/gameplay mockup and material kit |
| Risk | High — hit testing, visual perspective vs exact grid, tablet fitting, GPU cost |
| Testing | Coordinate hit tests, drag interaction tests, screenshot matrix, 60 FPS profiling, touch-offset usability |
| Completion criteria | All board shapes scale without overlap; every drag state matches mockup; no rule calculation in frame loop |
| Indicative effort | 2–3 weeks |

## 6. Milestone 4 — Merge, clear, and game-feel animation

### Future scope

- Visual operation queue for transfer, compression, clear spiral, combo, score, objective update, camera pulse, particles, synchronization/input lock.

| Field | Estimate |
|---|---|
| Difficulty | XL |
| Dependencies | M2 ordered operation log, M3 renderer, Animation/Audio Bibles, effect atlases |
| Risk | Critical — visual/logical divergence, skipped operations, long chains, particle spikes |
| Testing | Operation replay tests, interruption/lifecycle tests, reduced-motion timeline, long-chain stress, audio/haptic timing capture |
| Completion criteria | Every visible tile corresponds to real state; chains finish deterministically; animation budgets hold 60 FPS |
| Indicative effort | 2–3.5 weeks |

## 7. Milestone 5 — Complete vertical gameplay loop

### Future scope

- Tray generation, objectives, score/combo, win/failure, restart/next, pause/objective/booster overlays, five starter levels, local progression.

| Field | Estimate |
|---|---|
| Difficulty | L |
| Dependencies | M1–M4, five approved level definitions and result mockups |
| Risk | High — soft locks, objective timing, reward/save atomicity, failure false positives |
| Testing | Launch-to-victory integration, fail/retry/continue, save restore, no-valid-move, background/resume, automated seeded play scenarios |
| Completion criteria | Five levels playable from launch through reward and next level without code changes; no inert buttons; rewards cannot be lost/duplicated |
| Indicative effort | 2–3 weeks |

## 8. Milestone 6 — Global UI and localization

### Future scope

- Home, Settings, Daily Reward, Theme Selection, Level Map, Shop, Collection, Achievements, About/Privacy/Credits, Developer Mode.
- 21 launch locales, RTL mirroring, script fonts, adaptive component layouts.

| Field | Estimate |
|---|---|
| Difficulty | XL |
| Dependencies | M1 component system, M5 progression/session, approved screen mockups, translations and font package |
| Risk | Critical — overflow, RTL errors, CJK/Arabic/Hindi shaping, huge font/asset bundles |
| Testing | Locale screenshot matrix, `en-XA`/`ar-XB`, native linguistic review, 1.3×/1.5× scale, semantic traversal, restoration tests |
| Completion criteria | All screens pass every release blocker in `LOCALIZATION_ARCHITECTURE.md`; no baked/hardcoded visible text |
| Indicative effort | 3–5 weeks plus translation review |

## 9. Milestone 7 — Special cells and boosters

### Future scope

- Locked, two-stage Ice, Flower, Butterfly; Portal architecture prepared.
- Hammer, Shuffle, Extra Slot, Magic Brush with preview, confirmation, inventory, disabled/loading states.

| Field | Estimate |
|---|---|
| Difficulty | XL |
| Dependencies | M2 extensible rules, M4 operation animation, M5 session, approved assets/audio |
| Risk | High — interaction ambiguity, rule combinations, inventory atomicity, target cancellation |
| Testing | Combinatorial special-cell cases, booster preview/cancel/confirm, save interruption, accessibility targeting, seeded regression levels |
| Completion criteria | All four specials and boosters behave deterministically and meet visual/audio timelines; Portal schema introduces no current gameplay side effects |
| Indicative effort | 2.5–4 weeks |

## 10. Milestone 8 — Content pipeline and 30-level campaign

### Future scope

- Structured definitions, curated 30-level campaign, tutorial gating, difficulty curve, level validator, special-cell introductions, balancing telemetry abstraction.

| Field | Estimate |
|---|---|
| Difficulty | XL |
| Dependencies | M2, M5, M7, final objective/special schemas |
| Risk | Critical — impossible/unfun levels, progression spikes, tutorial mismatch |
| Testing | Automated validators, seeded simulations, manual playtest cohorts, fail/win rate targets, level-duration tracking |
| Completion criteria | 30 validated levels; early levels 1–3 minutes; mechanics introduced without copy overload; no impossible initial states |
| Indicative effort | 4–7 weeks including balance iteration |

## 11. Milestone 9 — Endless generator

### Future scope

- Seeded constrained generator, complementary stack probability, congestion/risk model, validator, reproducible bug seeds, high score.

| Field | Estimate |
|---|---|
| Difficulty | XL |
| Dependencies | Stable M2 rules, content data from M8, difficulty model |
| Risk | Critical — impossible states, monotonous patterns, exploitable scoring |
| Testing | Thousands of seeded simulations, distribution analysis, replay determinism, device performance, manual fun review |
| Completion criteria | Target solvability/risk bands achieved; every run reproducible; variety and chain frequency meet design targets |
| Indicative effort | 3–5 weeks |

## 12. Milestone 10 — Full art/audio integration

### Future scope

- Production Pip animations, world layers, UI masters, icon family, map modules, reward/shop assets, adaptive music, final SFX/ambience, atlas/compression pass.

| Field | Estimate |
|---|---|
| Difficulty | XL |
| Dependencies | Approved image package, delivered masters, M3–M7 integration hooks |
| Risk | High — alpha/pivot inconsistency, memory, visual drift, mix clutter |
| Testing | Runtime-size art review, atlas/memory profiling, loop/seam review, bus/lifecycle tests, low-tier quality fallback |
| Completion criteria | No placeholder/default asset visible; style lock preserved; memory/frame/audio budgets pass |
| Indicative effort | 4–6 weeks, parallel with systems after gate |

## 13. Milestone 11 — Accessibility and device hardening

### Future scope

- Screen-reader semantics, focus order, scalable UI, reduced motion, high contrast preparation, haptic/audio capability handling, compact/tablet/future landscape proofs.

| Field | Estimate |
|---|---|
| Difficulty | L |
| Dependencies | All functional screens, localization, final assets/motion |
| Risk | High — late layout regressions and inaccessible custom Flame interactions |
| Testing | TalkBack/VoiceOver, keyboard/controller future proof, contrast, 1.5× scale, reduced motion, notches/gestures, low-end devices |
| Completion criteria | All critical flows operable without color alone; screen-reader board summaries usable; no motion/accessibility release blocker |
| Indicative effort | 2–3 weeks plus ongoing earlier work |

## 14. Milestone 12 — Release verification

### Future scope

- Android/iOS builds, signing/config review, save migration, crash/performance soak, offline startup, store artwork/privacy/credits, analytics mock audit.

| Field | Estimate |
|---|---|
| Difficulty | L |
| Dependencies | M1–M11 complete |
| Risk | High — platform-specific lifecycle, bundle size, store/legal gaps |
| Testing | Analyze/unit/widget/integration, debug/profile/release builds, physical device matrix, 30-minute soak, upgrade/corrupted-save, offline/low-memory |
| Completion criteria | Zero analyzer errors; all automated tests green; signed candidates run on target devices; privacy/credits/assets/licenses complete |
| Indicative effort | 2–3 weeks |

## 15. Cross-milestone risk register

| Risk | Probability | Impact | Mitigation |
|---|---|---|---|
| Design drift from mockups | Medium | High | Image-diff review at each screen; component tokens are canonical |
| Logic/animation desynchronization | Medium | Critical | Ordered operation log; visual replay; input lock ownership |
| Localization overflow/RTL | High | Critical | Localization-first components; pseudo-locales from M1 onward |
| Font/texture bundle growth | High | High | Locale/theme packages, subsetting after freeze, atlas budgets |
| Particle/audio overload | Medium | High | Hard caps, bus polyphony, quality tiers |
| Impossible generated levels | Medium | Critical | Seeded simulation/validator, no fully random generation |
| Save/reward duplication | Medium | Critical | Versioned atomic state transitions before reward animation |
| Low-end device frame drops | Medium | High | Profile from M3, quality tiers, no per-frame rule scans |

## 16. Definition of done for every future milestone

- Approved scope and mockup comparison complete.
- Analyzer and relevant automated tests green.
- Localization and accessibility checks included, not postponed.
- Compact phone, standard phone, tall phone, and tablet captures reviewed.
- Reduced-motion and lifecycle behavior verified.
- Performance/audio/memory budgets measured in proportion to scope.
- Remaining limitations documented; no core visible TODO or inert control.
- User accepts the milestone before the next risk-bearing stage proceeds.

## 17. Current gate state

**Implementation is authorized.** P0 is complete and Milestone 1 is active. The localization-first foundation now includes 21 locales, system/manual locale resolution, persistent language settings, RTL directionality, locale-aware visible strings and numbers, bundled Arabic/Devanagari fallbacks, and compact German/Arabic layout previews. Remaining Milestone 1 work is tracked through its completion criteria and must pass the analyzer, automated tests, routing/back-contract checks, and viewport review before the next risk-bearing stage is accepted.
