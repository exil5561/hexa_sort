# Hexa Bloom — Content Pipeline

**Status:** Production workflow specification  
**Rule:** Ship versioned capabilities, catalogs, policies, and validated seeds—not hand-authored numbered level files

## 1. Pipeline overview

```mermaid
flowchart LR
  A["Capability proposal"] --> B["Schema + behavior plugin"]
  B --> C["Catalog/world authoring"]
  C --> D["Static lint + compatibility graph"]
  D --> E["Schedule simulation"]
  E --> F["Candidate generation"]
  F --> G["Automated validation"]
  G --> H["Human playtest + visual/audio QA"]
  H --> I["Signed content bundle"]
  I --> J["Staged rollout"]
  J --> K["Telemetry calibration + rollback"]
```

## 2. Repository products

Future content roots should separate:

- `capabilities/`: mechanic/objective/tile/obstacle schemas and metadata;
- `worlds/`: world pools, introduction queues, boss families, rewards;
- `events/`: versioned overlays and schedules;
- `policies/`: scheduler, generator, validator, and difficulty tuning;
- `templates/`: reusable shape/boss/tutorial parameter templates;
- `approved_seeds/`: compact prevalidated address banks and report hashes;
- `schemas/`: JSON Schema or equivalent validators;
- `regressions/`: rejected/approved golden seeds and expected reason codes;
- `localization/`: live-copy keys only;
- `presentation/`: IDs referencing approved art/audio/UI descriptors.

The current `starter_levels.json` is frozen legacy data and must not grow.

## 3. Creating a capability

### Step 1 — Design brief

Answer:

- What emotion/strategy does it add?
- What existing content does it combine with?
- How is it taught without another new major mechanic?
- What states and transitions exist?
- What can make it unfair or unreadable?
- How does it affect solver branching and performance?
- Which visual/audio/accessibility descriptors are required?

### Step 2 — Stable contract

Define:

- namespaced ID and semantic version;
- parameter schema and valid ranges;
- behavior capability interface;
- serialization/migration rules;
- generator placement hooks;
- solver transition hooks;
- objective/progress hooks if applicable;
- compatibility, prerequisites, fatigue, and difficulty metadata;
- tutorial, UI, art, audio, and localization descriptors.

### Step 3 — Tests

- Unit tests for every state transition.
- Property tests across parameter ranges.
- Determinism and serialization tests.
- Solver parity tests between runtime and validator behavior.
- Compatibility/incompatibility tests.
- Visual/state readability tests at smallest supported scale.
- Performance budgets.

Only then may world catalogs reference the capability.

## 4. Catalog authoring

Designers author pools and constraints, not exact numbered levels.

World content entries specify:

- eligibility/unlock window;
- introduction priority and prerequisites;
- major/minor classification;
- purpose/difficulty eligibility;
- compatible/incompatible IDs and tags;
- frequency/fatigue limits;
- parameter ranges;
- visual/audio theme mapping;
- tutorial descriptor;
- reward/collection relationships.

Static tooling builds a compatibility graph, detects cycles, and calculates whether enough distinct combinations exist to satisfy the scheduler's repeat policy across the world span.

## 5. Automated preflight

Before generation:

- validate all JSON against versioned schemas;
- reject unknown IDs and duplicate stable IDs;
- verify semantic-version compatibility;
- detect prerequisite cycles and unreachable unlocks;
- ensure every new major content item has a tutorial descriptor;
- ensure presentation/localization/accessibility descriptors exist;
- prove event overlays retain a valid base pool;
- simulate schedules for new, average, skilled, frustrated, long-session, and returning profiles;
- fail if any expected schedule blocks due to catalog exhaustion or repeat limits.

## 6. Candidate production

Offline workers generate candidates by world, purpose, difficulty band, player band, and seed range. Work partitions use deterministic addresses so machines never duplicate or conflict.

Recommended stages:

1. Generate a broad cheap candidate pool.
2. Run schema/topology/fast invariant validation.
3. Simulate survivors with the agent ensemble.
4. Calibrate difficulty and purpose fit.
5. Deduplicate structurally similar candidates.
6. Rank novelty and confidence.
7. Select an approved seed bank with coverage across target dimensions.
8. Store validation report hashes and reproduction addresses.

No worker writes a manually edited level back into production.

## 7. Human review

Reviewers sample:

- every new mechanic introduction and first combination;
- every boss family and transformation stage;
- every surprise family;
- difficulty-band boundary seeds;
- solver outliers and low-confidence estimates;
- all board-shape families on phone/tablet;
- reduced motion, high contrast, RTL, and long localization;
- visual/audio/haptic cause-and-effect;
- repeated session rhythm, not only isolated levels.

Approved samples become golden addresses. Feedback modifies capability data, policy, or generator constraints, followed by regeneration and revalidation.

## 8. Content bundle

A signed bundle manifest includes:

- bundle ID and semantic version;
- minimum/maximum compatible engine version;
- schema versions;
- checksums;
- world/event catalogs;
- policy versions;
- approved seed banks and validation hashes;
- localization/presentation dependency versions;
- migration and rollback metadata;
- release notes and experiment IDs.

The app keeps the last known-good bundle and an embedded offline base bundle. A failed signature/schema/compatibility check never partially activates content.

## 9. LiveOps without gameplay rewrites

Daily, weekly, weekend, seasonal, limited-garden, community, and Golden Week content are event overlays built from approved capabilities.

LiveOps tooling can choose:

- active world/theme skins;
- purpose/shape/content pools;
- reward and collection tables;
- surprise and boss families;
- schedule windows and eligibility;
- approved seed-bank partitions.

It cannot publish a new unregistered gameplay transition or bypass validation. A truly new mechanic ships through the capability pipeline and engine compatibility checks first.

## 10. Staged release and telemetry

1. Internal deterministic replay.
2. Automated device/performance suite.
3. Staff/closed playtest.
4. Small cohort with rollback monitoring.
5. Compare predicted/observed completion, retries, time, combos, abandonment, and fairness signals.
6. Expand only if thresholds pass.
7. Recalibrate in a new bundle; never mutate an address in place.

Telemetry always includes content/engine/policy version and seed address. Privacy, consent, and data minimization apply. Offline play remains fair.

## 11. CI gates

- Formatting, static analysis, unit/property tests.
- Schema and catalog lint.
- Capability runtime/solver parity.
- Schedule simulation invariant suite.
- Determinism/replay hashes.
- Generator seed batch.
- Validator thresholds.
- Difficulty smoothness and repeat/fatigue reports.
- Visual localization/accessibility screenshots.
- Performance and memory budgets.
- Signed manifest verification and rollback test.

Any failure blocks the content bundle. It does not create a manual exception level.

## 12. Five-year maintenance rules

- Never reuse a retired stable ID for different behavior.
- Migrate data explicitly across schema versions.
- Preserve reproduction support for active/pinned level addresses.
- Deprecate capabilities through catalog eligibility before code removal.
- Keep policies in data and changes versioned.
- Keep behavior plugins small and independent.
- Maintain approved and rejected seed corpora.
- Review fatigue/novelty at session and world scale.
- Prefer content recombination over mechanic proliferation.
- Make rollback a normal operation, not an emergency invention.

## 13. Publication gate

A bundle ships only when it can generate and validate its promised content volume, satisfy scheduler novelty and rhythm for representative profiles, reproduce every selected seed, pass human experience review, and roll back without save loss.
