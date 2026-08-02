# Hexa Bloom — Level Validator

**Status:** Design contract  
**Principle:** No generated candidate is playable merely because generation completed  
**Output:** Immutable validation report with pass/reject result and reproduction data

## 1. Validator responsibilities

`LEVEL_VALIDATOR` independently checks:

- schema and content references;
- board topology and opening playability;
- legal placements and dead-board risk;
- objective reachability and solvability;
- minimum possible merges and expected combo opportunities;
- congestion and dry-streak bounds;
- estimated completion rate, time, retries, moves, and difficulty;
- scheduled-purpose fit;
- tutorial/new-mechanic safety;
- deterministic reproduction.

It cannot repair a candidate silently. It returns rejection codes to the generator.

## 2. Validation tiers

### Tier 0 — Schema and catalog

- Required fields present and within numeric bounds.
- IDs exist in the declared content bundle.
- Capability versions are compatible.
- At most one unintroduced major content ID.
- Prerequisites and unlocks are satisfied.
- Incompatibility graph has no conflict.
- Event/world/theme references are legal.

### Tier 1 — Static topology

- Active cell count in recipe range.
- Required connectivity or explicitly supported multi-region topology.
- Blocked/broken/special cells are subsets of the board.
- No duplicate entities or overlapping exclusive cell states.
- Minimum opening legal placements.
- Objective interactables exist and can be reached topologically.
- Board bounds fit supported device compositions.

### Tier 2 — Fast gameplay invariants

- At least one legal opening move.
- Initial tray cannot be entirely unplaceable.
- Minimum possible merge opportunities exist.
- Spawn/tray bags contain all required objective contributors.
- Maximum guaranteed dry streak is below policy limit.
- Capacity after required placements stays above safety margin.
- No immediate unavoidable dead board under all legal opening choices.

### Tier 3 — Search/solver validation

Run deterministic agents with increasing budgets:

- greedy color-match agent;
- congestion-aware agent;
- objective-priority agent;
- combo-seeking agent;
- risk-averse placement agent;
- bounded lookahead/beam solver.

Record solution rate, move distribution, objective completion, congestion peaks, dead ends, and dependence on unusually lucky spawns.

For deterministic fixed-spawn candidates, require a solution witness for the applicable skill band. For stochastic spawn policies, validate across a fixed seed ensemble and require probability bounds.

### Tier 4 — Difficulty calibration

Map simulation features to expected player outcomes:

- completion-rate mean and confidence interval;
- expected retries;
- median and tail completion time;
- moves used versus limit;
- combo frequency and chain depth;
- booster-free success rate;
- maximum congestion;
- number of meaningful decisions;
- objective progress curve.

The candidate passes only if its confidence interval overlaps the scheduled target band and does not cross configured spike limits relative to recent published content.

### Tier 5 — Purpose and experience fit

Examples:

- Teach: new concept is encountered early, safely, and in isolation.
- Practice: repeated concept appears in a genuinely different context.
- Reward: high success and combo opportunity; reward output is valid.
- Relax: low congestion variance and low retry expectation.
- Challenge: planning matters more than favorable RNG.
- Surprise: rare presentation does not obscure rules or lower fairness.
- Boss: memorable objective arc, familiar mechanics, no simultaneous major introduction.

## 3. Required metrics

Every report includes:

| Metric | Use |
|---|---|
| Opening legal placements | Reject impossible/unfair starts |
| Minimum/expected merges | Ensure the core loop can occur |
| Objective success rate | Prove reachability under the spawn model |
| Completion-rate interval | Match scheduled difficulty |
| Median/P90 completion time | Avoid fatigue and session disruption |
| Median/P90 retries | Detect hidden spikes |
| Congestion peak/distribution | Reject hopeless board pressure |
| Dead-board rate | Must remain under strict band; zero where guaranteed |
| Required-color dry streak | Detect unfair RNG |
| Expected combo count | Match reward/celebration intent |
| Booster-free completion | Ensure boosters are optional assistance |
| Solution diversity | Avoid single obscure forced paths unless tutorial-authored |

## 4. Difficulty estimation

Do not use a single “difficulty number” from the generator. Validator difficulty is derived from observed features and simulated outcomes.

Recommended model layers:

1. Transparent analytic estimate for author debugging.
2. Simulation model calibrated against real aggregate player cohorts.
3. Versioned prediction model with offline evaluation and fallback to analytic bands.

Model inputs and versions must be stored in reports. A model update never changes an already published seed address without a content-version change.

## 5. Stochastic fairness

When spawns are probabilistic:

- validate a fixed stratified set of spawn seeds;
- test worst permitted dry streaks, not just average RNG;
- enforce bag/pity constraints structurally;
- reject candidates whose success depends on a narrow lucky tail;
- use confidence intervals sized to the decision risk;
- pin failure seeds in the regression corpus.

“The average is solvable” is insufficient if a meaningful percentage of players can receive a hopeless run.

## 6. Rejection codes

Stable machine-readable families:

- `schema.*`
- `catalog.*`
- `topology.*`
- `opening.*`
- `objective.*`
- `spawn.*`
- `congestion.*`
- `dead_board.*`
- `difficulty.*`
- `purpose.*`
- `tutorial.*`
- `performance.*`
- `determinism.*`

Each rejection includes path, expected range, observed value, candidate address, and reproduction seed. The generator may only respond using documented mutations associated with that code.

## 7. Offline and runtime validation

### Offline publish pipeline

- Millions of candidate/seed simulations.
- Full agent ensemble and high search budgets.
- Cross-version regression.
- Device/performance profiling for unusual board sizes/effects.
- Human design review of selected representatives and outliers.

### Runtime fast gate

- Schema/reference verification.
- Reproduction hash.
- Opening legality.
- Cached approved validation signature.
- Small deterministic sanity simulation when personalized parameters vary.

The app should prefer prevalidated seed banks. It must never run an expensive open-ended solver on the main isolate.

## 8. Human review

Automation rejects bad levels and estimates fit; it does not replace taste. Every new capability, world, boss family, and surprise family requires human review of:

- teaching clarity;
- emotional arc;
- visual readability;
- perceived fairness;
- satisfying interaction;
- exploit/degenerate strategies;
- accessibility and localization impact.

Human-approved examples become golden regression seeds, not manually numbered production levels.

## 9. Acceptance gates

- Zero schema, reference, opening, or determinism violations.
- Objective solvability above the configured confidence threshold.
- Dead-board and hopeless-RNG limits met for the difficulty/purpose.
- Completion-rate confidence interval fits the schedule.
- No unapproved difficulty delta from adjacent progression.
- Exact mechanic-combination repeat policy respected.
- New mechanics taught in isolation and never combined as another new mechanic.
- Full report stored with the published seed address.

Rejected candidates are discarded or regenerated. They are never hand-edited into exceptions.
