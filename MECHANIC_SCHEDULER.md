# Hexa Bloom — MECHANIC_SCHEDULER

**Status:** Foundation implemented; not connected to the legacy five-level runtime  
**Purpose:** Choose the emotional and mechanical purpose of the next level before level generation begins  
**Rule:** The scheduler never designs a board, tray, spawn sequence, or manual level

## 1. Responsibility

`MECHANIC_SCHEDULER` turns recent player experience into a deterministic `ScheduledExperience` brief. The brief answers:

- Why does the next level exist?
- What should the player feel?
- Should the next beat teach, practice, challenge, reward, relax, surprise, celebrate, introduce, master, or combine?
- What difficulty band and target completion rate are appropriate?
- Which already-unlocked mechanics should rotate in or rest?
- Is exactly one new mechanic/objective/obstacle/special tile due?
- Is a boss, reward, breather, confidence level, or surprise due?
- Is content generation allowed, or must it stop because the active catalog cannot meet novelty/fairness rules?

The scheduler does not manipulate a live board and does not alter outcomes after a level starts.

## 2. Implemented files

| File | Responsibility |
|---|---|
| `lib/features/level_engine/domain/experience_models.dart` | Persistent level-result history and computed player profile contracts |
| `lib/features/level_engine/domain/mechanic_schedule.dart` | Data-driven content catalog, policy, request, and schedule contracts |
| `lib/features/level_engine/services/player_experience_tracker.dart` | Recent metrics, streaks, skill estimate, session coverage, fatigue, and drop-off risk |
| `lib/features/level_engine/services/mechanic_scheduler.dart` | Scheduling rules, priority resolution, content rotation, surprise selection, and generation gate |
| `lib/features/level_engine/data/mechanic_scheduler_policy_loader.dart` | Runtime policy loading from the asset bundle |
| `assets/level_engine/mechanic_scheduler_policy.json` | Tunable cadence, thresholds, rhythm, and difficulty assistance data |
| `test/level_engine/` | Deterministic behavior and serialization tests |

## 3. Tracked player experience

The tracker retains a bounded cross-session history and computes a recent profile over a configurable window.

| Requested signal | Definition |
|---|---|
| Levels since last new mechanic | Completed level records since the most recent `introducedContentId` |
| Levels since last obstacle | Records since an obstacle ID appeared |
| Levels since last boss | Records since `isBoss` |
| Levels since last easy level | Records since `easy` or `confidence` difficulty |
| Levels since last reward level | Records since `isRewardLevel` |
| Average completion time | Successful-level average in the recent window; all results if no win exists |
| Average retries | Mean retries per recent level |
| Combo frequency | Fraction of recent levels with at least one combo |
| Booster usage | Mean boosters consumed per recent level, plus per-booster counts in raw history |
| Fail streak | Consecutive failures from the newest result backward |
| Win streak | Consecutive wins from the newest result backward |
| Player skill estimate | Normalized blend of win rate, retry efficiency, move efficiency, combos, and unboosted wins |
| Session length | Current time minus stored session start |
| Drop-off risk | Transparent heuristic using failure streak, retries, time, session fatigue, repetition, combos, and win relief |

The risk value is a scheduling signal, not a claim about a player's psychology and not an ML prediction. Raw event data remains available so the formula can be replaced by a calibrated model later.

## 4. Level-purpose taxonomy

| Purpose | Primary emotional job | Typical difficulty |
|---|---|---|
| Teach | Explain one concept safely | Easy |
| Practice | Reinforce a recently learned idea | Easy/Medium |
| Challenge | Create focused tension | Medium/Hard |
| Reward | Deliver generosity and success | Easy |
| Relax | Lower cognitive pressure | Confidence/Easy |
| Surprise | Introduce a rare, catalog-authored event | Easy/Medium |
| Celebrate | Mark a boss/world/milestone success | Easy |
| Introduce | Add exactly one eligible new content item | Easy |
| Master | Test fluent use of familiar systems | Hard |
| Combine | Mix familiar concepts in a new relationship | Medium |

Each purpose maps to one or more session facets: learning, success, challenge, reward, surprise, celebration, relaxation, and curiosity. After the configurable session review time, missing facets can influence ordinary rhythm beats.

## 5. Scheduling priority

Conflicting rules resolve in this order:

1. **Tutorial contract:** levels in the configured tutorial band introduce at most one tutorial-eligible concept, otherwise practice.
2. **Boss cadence:** every configured boss interval produces a boss brief and never introduces a new major concept at the same time.
3. **Confidence protection:** fail streak or high drop-off risk schedules a confidence level.
4. **Post-boss celebration:** a boss win is followed by an easy celebration/reward beat.
5. **New content cadence:** between the minimum and maximum gap, a configured introduction rhythm may introduce; at the maximum gap, introduction becomes mandatory.
6. **Reward drought:** a reward is scheduled when the configured maximum reward gap is reached.
7. **Breather:** consecutive hard wins or an easy-level drought schedules relaxation.
8. **Session coverage:** after the configured review time, a missing emotional facet can replace an ordinary rhythm beat.
9. **Cinematic rhythm:** the data-defined rhythm supplies the default purpose and difficulty.
10. **Surprise opportunity:** only after the above rules, only outside tutorial/boss/introduction/confidence beats, and only when catalog cooldowns allow it.

This order makes introductions deliberate. Surprise selection can be probabilistic; mechanic introduction cannot.

## 6. Mechanic fatigue and combination repetition

Every mechanic, objective, obstacle, and special tile has a frequency in the recent profile. Familiar content candidates receive a fatigue score from:

- recent appearance frequency;
- recency-weighted appearances inside the configured fatigue window;
- a small data-authored novelty weight;
- a deterministic seed tie-breaker.

Lower-fatigue compatible content is selected first. The scheduler then builds a sorted combination signature from mechanic, objective, and obstacle IDs. When that exact signature has reached the configured repeat limit, it attempts to swap an objective, obstacle, or mechanic with the lowest-fatigue compatible alternative.

If rotation is impossible, `ScheduledExperience.canGenerate` becomes `false`. The generator must not silently continue. The content pipeline must add a compatible option, change an unlock, or explicitly update the policy after design review.

## 7. Content introduction

Content definitions are data, not scheduler branches. Each catalog item provides:

- stable ID;
- kind: mechanic, obstacle, objective, or special tile;
- earliest available level;
- tutorial eligibility;
- major/minor classification;
- introduction priority;
- minimum skill estimate;
- prerequisites;
- incompatibilities;
- tags and novelty weight.

An introduction selects the first eligible item by authored priority and unlock level. All other selected content must already be introduced. This is how the system guarantees no more than one new major concept at once.

If novelty cadence is overdue and the active world catalog has no eligible new content, generation is blocked. A random surprise does not pretend to be a missing mechanic introduction.

## 8. Surprise scheduling

Surprises are also catalog data. Examples can include bonus level, coin shower, gift level, butterfly festival, golden flowers, rainbow board, rare collectible, or secret garden.

Every surprise supplies its own availability level, cooldown, weight, and tags. The scheduler:

- excludes tutorial, boss, introduction, and confidence levels;
- respects global probability and per-surprise cooldown;
- avoids the last three used surprise IDs when alternatives exist;
- makes the same selection for the same seed and request;
- can mark the result as a reward level through a data tag.

Surprises alter presentation and generation parameters through catalog capabilities. They do not bypass validation.

## 9. Difficulty assistance

The schedule emits generation guidance rather than changing an active level:

- target completion rate;
- favorable spawn bias;
- move buffer;
- congestion multiplier;
- validation safety multiplier.

All values are data-driven per difficulty band. High-risk players receive a bounded blend toward safer generation. Boss identity is preserved, but its generated candidate can gain a small move/safety buffer. The same input history, content version, policy version, and seed always produce the same brief.

## 10. Persistence contract

`PlayerExperienceHistory` and every `LevelExperienceRecord` serialize to JSON. The future save repository must store:

- schema version;
- bounded records;
- active session ID and start time;
- content bundle version used by each record when integration is added.

No personally identifying information is required. Analytics upload is separate from local scheduling and must not be required for fair offline level generation.

## 11. Integration contract

The future runtime flow is:

1. Record the completed or abandoned level experience.
2. Build a `PlayerExperienceProfile`.
3. Load the active world catalog and scheduler policy.
4. Call `MechanicScheduler.schedule` with a deterministic seed.
5. Stop if `canGenerate == false`.
6. Pass the brief to `LEVEL_GENERATOR`.
7. Pass generated candidates to `LEVEL_VALIDATOR`.
8. Only launch a candidate that passes every required validation tier.
9. Store the brief, candidate seed, validator report, and content version for reproduction.

The existing `starter_levels.json` path must remain a legacy bootstrap only until generator and validator integration are complete. Do not add level 6 or later to that file.

## 12. Acceptance gate

The scheduler is ready for runtime integration only when:

- the world/content catalog schema is versioned and validated;
- generator and validator consume the schedule without hidden manual overrides;
- every blocking schedule prevents generation;
- 10,000 deterministic simulated schedule sequences show no cadence, cooldown, one-new-concept, or repeat-limit violation;
- telemetry replay reproduces the same scheduled brief from the same versioned inputs;
- designers can change cadence and difficulty tuning through data without a code release.
