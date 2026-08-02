# Hexa Bloom — Level Generator

**Status:** Design contract; implementation follows scheduler approval  
**Input:** A non-blocked `ScheduledExperience`, versioned world/content catalogs, and deterministic seed streams  
**Output:** Candidate level blueprints, never an unvalidated playable level

## 1. Generator objective

`LEVEL_GENERATOR` translates an emotional/mechanical brief into several concrete candidates. It does not decide pacing and it does not declare a level fair. Its job is constrained search.

The generator optimizes for:

- scheduled purpose and difficulty;
- novelty without rule overload;
- readable board topology;
- objective/mechanic compatibility;
- solvability headroom;
- expected completion time and combo opportunity;
- world/theme coherence;
- deterministic reproduction.

## 2. Input contract

The generator receives:

- level address and independent named seeds;
- purpose, difficulty, emotional facets, and target completion rate;
- familiar content IDs and at most one introduced content ID;
- active world and optional event overlay;
- player capability band, never raw monetization status;
- generation assistance values from the scheduler;
- content schemas, constraints, incompatibilities, and budgets;
- validator target ranges.

If `ScheduledExperience.canGenerate` is false, generation must not start.

## 3. Parameter-only recipe

The intermediate recipe contains parameters rather than a hand-authored board:

| Domain | Example parameters |
|---|---|
| Board | shape provider ID, radius/size band, symmetry, holes, regions, custom-mask reference |
| Colors | available identities, active count, distribution entropy, adjacency bias |
| Initial state | occupancy band, stack-height distribution, guaranteed opening relationships |
| Spawn/tray | piece-count policy, height band, color weights, pity/dry-streak bounds, lookahead depth |
| Merge | threshold, transfer rules, chain budget |
| Special content | capability IDs, count/budget, legal regions, state parameters |
| Objectives | capability IDs, targets, staged/all relationship, progress sources |
| Limits | move/turn/time values, safety buffer |
| Rewards | reward table ID and scheduled tier |
| Presentation | world, theme, event skin, tutorial descriptor |
| Runtime | booster availability, random seed, content/engine versions |

No recipe lists every tray stack. Spawn rules produce deterministic stacks within validated constraints.

## 4. Board shape providers

The generator calls a registry by `shapeProviderId`.

```text
BoardShapeProvider.generate(parameters, topologySeed) -> Set<HexCoordinate>
```

Provider families:

- **Parametric:** honeycomb, circle, diamond, ring, spiral.
- **Symmetry template:** flower, heart, butterfly, tree.
- **Compositional:** island clusters connected by bridges/corridors.
- **Random constrained:** noise/region-based mask with connectivity and readability checks.
- **Custom data:** explicit normalized coordinate mask for rare bosses/tutorials, versioned as a reusable template rather than a numbered level.

All providers return canonical coordinates and metadata for regions, edges, symmetry axes, safe objective zones, and visual framing.

Cheap topology checks run immediately:

- connected playable regions unless the recipe explicitly supports portals/bridges;
- minimum and maximum cell count;
- no single-cell accidental pockets;
- sufficient legal placement cells;
- boundary complexity inside the readability limit;
- screen-fit aspect ratio.

## 5. Candidate construction pipeline

### Stage 1 — Resolve capability constraints

Intersect the scheduled content with world, event, tutorial, difficulty, and player-unlock constraints. Build a compatibility graph. Reject the recipe if required capabilities cannot coexist.

### Stage 2 — Select structural parameters

Choose shape family, cell count, regions, color count, initial occupancy, and objective count within the difficulty envelope. Teaching/reward/relax levels prefer simpler topology; mastery/boss levels may use more regions or interactions, not just higher numbers.

### Stage 3 — Place special cells and obstacles

Use constraint-guided placement:

- respect capability legal-region rules;
- keep the opening state playable;
- avoid blocking all high-connectivity hubs;
- limit visually adjacent new concepts;
- reserve tutorial focus zones;
- maintain objective reachability.

### Stage 4 — Generate initial tile distribution

Use entropy and compatibility targets rather than uniform random filling. Guarantee the configured minimum opening opportunities without scripting the exact solution. Confidence/easy levels receive more complementary colors and lower congestion.

### Stage 5 — Build deterministic spawn/tray policy

Spawn policies define weights and constraints:

- minimum/maximum stack height;
- color availability;
- required-objective support;
- complementary-stack probability;
- maximum color dry streak;
- maximum unplaceable-risk streak;
- special-tile budget;
- limited lookahead or bag composition.

The generator emits policy state and seed, not thousands of future pieces.

### Stage 6 — Estimate targets and limits

Objective estimators propose reachable targets from cell count, colors, threshold, spawn budget, and expected clear rate. Move limits include scheduled buffer and validator safety. A hard level should demand stronger planning, not rely on an arbitrary shortage.

### Stage 7 — Decorate presentation references

Select theme-compatible visual IDs using a cosmetic seed isolated from gameplay seeds. Decorative choice cannot change cells, spawns, goals, or solver results.

### Stage 8 — Emit immutable candidate

The blueprint contains all concrete state, parameter sources, seeds, versions, and generation rationale. It is not playable until the validator marks it accepted.

## 6. Purpose-to-generation guidance

| Purpose | Generator emphasis |
|---|---|
| Teach | One focus concept, clear affordance, generous space, scripted tutorial descriptor, no unrelated obstacle |
| Practice | Same concept in a new simple topology, slightly less assistance |
| Challenge | Meaningful trade-off, tighter but fair congestion, clear planability |
| Reward | Fast progress, high combo opportunity, rich reward presentation, low fail risk |
| Relax | Familiar content, broad space, low objective complexity, calming theme density |
| Surprise | Rare catalog modifier with normal readability and validation |
| Celebrate | Short generous play or non-level reward vignette, depending catalog capability |
| Introduce | Exactly one new content ID plus one familiar support concept |
| Master | Familiar multi-step interaction with low RNG dependence |
| Combine | Two familiar systems whose interaction is the learning goal |

## 7. Anti-frustration generation rules

- Guarantee at least one valid opening placement.
- Reserve a safety fraction of board capacity.
- Bound required-color dry streaks.
- Do not place mutually dependent objectives behind each other unless the solver proves the order.
- Do not require a booster for base completion.
- Do not use hidden assistance after level start.
- Never respond to purchases by increasing difficulty.
- Prefer generating a new candidate over patching an invalid candidate with ad hoc exceptions.

## 8. Candidate search

Generation uses a bounded beam/search pool rather than accepting the first random result.

1. Create `N` structural recipes from independent seeds.
2. Run cheap compatibility/topology screens.
3. Materialize the best `K` initial states and spawn policies.
4. Send candidates to fast validation.
5. Expand or mutate only candidates with actionable rejection reasons.
6. Send survivors to simulation validation.
7. Rank passing candidates by distance from scheduled target, novelty, and validation confidence.

Search budgets differ between offline content production and on-device generation. The algorithm and seed streams remain the same.

## 9. Extending generation

A new capability contributes declarative generator hooks:

- parameter schema and default ranges;
- compatibility/incompatibility tags;
- placement constraints;
- difficulty contribution model;
- objective support relationships;
- solver transition adapter;
- presentation descriptor IDs.

The central generator composes these hooks. It does not add `if mechanic == ...` branches.

## 10. Generator tests

- Determinism for the same address and content version.
- Different named random streams do not influence one another.
- Property tests for shape connectivity and screen-fit bounds.
- Catalog compatibility matrix tests.
- Introduction recipes contain only one unintroduced content ID.
- Confidence/reward recipes stay within safe congestion/target bands.
- Dry-streak and opening-placement constraints hold across large seed sets.
- Serialization round trips preserve the exact candidate.
- Rejected-seed regression corpus never becomes accepted without an intentional version change.

## 11. Definition of done

The generator is complete when it can emit diverse candidates for every approved purpose/shape/objective combination, reproduce all candidates from their addresses, and sustain large offline generation runs without manual level patches. It is not complete until the validator can independently reject its bad output.
