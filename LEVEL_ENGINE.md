# Hexa Bloom — Level Engine

**Status:** Architecture locked; player-experience scheduler foundation implemented  
**Scale target:** 10,000+ reproducible levels, 100+ modular content capabilities, unlimited versioned worlds and event overlays  
**Legacy rule:** Do not add manually authored levels to `starter_levels.json`

## 1. Product principle

Hexa Bloom does not generate a board first and ask whether it is fun later. It selects a player-experience purpose, generates candidates that express that purpose, proves those candidates fair, and only then lets one reach the player.

Every launched level must answer “Why does this level exist?” with one primary purpose: teach, practice, challenge, reward, relax, surprise, celebrate, introduce, master, or combine.

## 2. Architecture

```mermaid
flowchart LR
  A["Completed-level telemetry"] --> B["Player Experience Tracker"]
  B --> C["MECHANIC_SCHEDULER"]
  W["World + content catalogs"] --> C
  P["Versioned pacing policy"] --> C
  C -->|"ScheduledExperience"| G["LEVEL_GENERATOR"]
  W --> G
  G -->|"Candidate blueprints"| V["LEVEL_VALIDATOR"]
  V -->|"pass"| R["Runtime Level Adapter"]
  V -->|"reject + reason"| G
  R --> A
  V --> Q["QA corpus + seed registry"]
```

The systems have strict boundaries:

- **Tracker:** describes what the player recently experienced.
- **Scheduler:** decides the next emotional/mechanical brief.
- **World catalog:** says which content is eligible and how it is themed.
- **Generator:** turns parameters into deterministic candidate blueprints.
- **Validator:** proves structural validity, solvability, fairness, and target difficulty.
- **Runtime adapter:** translates an approved blueprint into current gameplay domain objects.

No layer may silently perform another layer's responsibility.

## 3. Stable IDs instead of gameplay branches

Every content item uses a stable namespaced ID, for example:

- `core.merge`
- `objective.clear_flowers`
- `obstacle.stone`
- `tile.rainbow`
- `shape.flower`
- `surprise.butterfly_festival`
- `world.seed_garden`

Data references IDs. Runtime behavior is supplied by capability registries. A new configured variant of an existing capability requires data only. A genuinely new rule requires one isolated behavior plugin and tests, not edits scattered across the generator, UI, validator, and session controller.

This is the realistic meaning of extensibility: events and worlds can recombine approved capabilities without gameplay-code changes; novel rules join through a narrow, versioned plugin interface.

## 4. Core data products

### Scheduled experience

Produced by `MECHANIC_SCHEDULER`:

- purpose and emotional facets;
- difficulty band and target completion rate;
- selected familiar mechanics/objectives/obstacles;
- at most one newly introduced content ID;
- boss/reward/surprise flags;
- deterministic seed;
- bounded anti-frustration generation assistance;
- human-readable rationale;
- generation block reasons.

### Level recipe

Produced by the generator before concrete board construction:

- board shape provider and size range;
- color count and identity pool;
- mechanic capability IDs;
- objective definitions and targets;
- obstacle budgets and placement constraints;
- special-tile budgets;
- tray/spawn policies;
- clear/merge thresholds;
- move/time constraints;
- reward/theme/world/event references;
- tutorial and booster availability;
- target metrics and random seed.

### Candidate blueprint

A fully concrete, immutable, serializable level:

- active/blocked/special cell coordinates;
- initial stacks and stateful objects;
- objective instances;
- deterministic spawn/tray generator state;
- constraints and limits;
- content/version IDs;
- expected metrics;
- source schedule and generation rationale.

### Validation report

- schema and reference validity;
- static topology and placement results;
- solver/agent outcomes;
- objective solvability proof or confidence;
- completion-rate estimate and confidence interval;
- congestion/dead-board/dry-streak statistics;
- expected time, retries, moves, clears, and combos;
- rejection codes and reproduction seed.

## 5. Determinism and versioning

A generated level is addressed by:

`contentBundleVersion + engineVersion + worldId + progressionIndex + playerBand + seed`

The same address must reproduce the same scheduled brief, candidate blueprint, and validation report. Randomness is injected only through named seeded streams so changing decoration selection cannot alter tray generation.

Recommended independent streams:

- schedule tie-breaks;
- board topology;
- initial distribution;
- objective targets;
- obstacle placement;
- tray/spawn sequence;
- rewards;
- cosmetic variation.

Save data stores the full address, not a giant manual level payload. Published or investigated seeds can be pinned in a regression registry.

## 6. Extensibility contracts

### Board shapes

Shape providers return normalized hex-coordinate masks from data parameters. Built-in providers may support flower, honeycomb, heart, butterfly, tree, diamond, circle, ring, spiral, island, randomized composition, and explicit custom masks. The generator depends on the provider interface, never a shape switch statement.

### Objectives

Objective capabilities expose:

- parameter schema;
- eligible mechanics/tile types;
- progress evaluator;
- solver goal representation;
- target estimator;
- UI descriptor ID;
- compatibility and tutorial metadata.

Multiple objectives compose through data and declare logical relationship (`all`, future `any`, or staged).

### Tiles and obstacles

Tile/obstacle capabilities expose state, allowed transitions, placement constraints, solver transitions, serialization, and presentation descriptors. Special content is registered by ID. The board stores capability-backed entities rather than adding enum cases to central logic.

### Events

An event overlay can filter catalogs, alter weights/budgets, select themed rewards and visuals, and add already-supported capability variants. It cannot override fairness gates or mutate a live level after validation.

## 7. Runtime lifecycle

1. Close the previous level and persist its experience record.
2. Resolve active world, event overlays, unlocks, and content versions.
3. Build the player profile.
4. Schedule the next experience.
5. If blocked, use a previously validated fallback seed from the same purpose/band and report the catalog gap.
6. Generate several candidates within a bounded CPU/time budget.
7. Validate cheap stages first, then simulate surviving candidates.
8. Rank valid candidates by fit to the scheduled target, novelty, and confidence.
9. Persist the selected address and validation summary.
10. Adapt the blueprint to runtime objects and launch.

Runtime generation should normally select from prevalidated seed banks produced by the content pipeline. On-device generation is reserved for personalization within already safe parameter envelopes and must still pass fast validation.

## 8. Fairness invariants

- At least one valid opening move.
- No impossible, dead, or hopeless initial board.
- No objective requiring unavailable content.
- No unbounded dry streak in required spawns.
- No more than one newly introduced major concept.
- New mechanics appear in a safe teaching context before combination/mastery.
- Difficulty changes smoothly inside configured deltas.
- Dynamic assistance changes generation parameters only before play begins.
- A started level never becomes harder because the player is winning.
- Same versioned input always reproduces the same result.

## 9. Legacy migration

The current app reads five manual definitions from `assets/levels/starter_levels.json`. They are a prototype regression fixture, not the future content pipeline.

Migration sequence:

1. Freeze the file at five entries.
2. Implement generator and validator contracts beside the current runtime.
3. Re-express the five levels as test expectations/teaching recipes, not production hand-authored boards.
4. Add a runtime adapter from validated blueprint to `LevelDefinition`.
5. Run both paths in shadow mode and compare deterministic outcomes.
6. Switch level selection to validated generated content.
7. Retain the five legacy levels only as automated regression fixtures.

## 10. Scale and performance

The engine does not materialize 10,000 levels in app assets. It stores small catalogs, policy data, approved seed banks, and reproducible addresses.

- Content bundle size grows with capabilities and art, not level count.
- Prevalidation can run in parallel offline across millions of candidates.
- Runtime caches the next few approved blueprints.
- Solver budgets are tiered and cancellable.
- Catalog compatibility matrices are precomputed.
- Telemetry uses aggregate reason codes and metrics, not full board histories by default.

## 11. Definition of done

The level engine is production-ready when:

- 10,000 sequential briefs generate without cadence invariant violations;
- every published candidate has a passing validation report and reproduction address;
- adding a world/event from existing capabilities requires data and art only;
- adding a novel mechanic touches one plugin boundary plus its tests and content metadata;
- no production screen loads a manually added level 6+;
- difficulty dashboards show smooth target/actual curves without hidden spikes;
- rollback can restore a prior content bundle without corrupting saves.
