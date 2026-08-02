# Hexa Bloom — Difficulty System

**Status:** Scheduler policy implemented; generator/validator calibration pending  
**Objective:** Maximize enjoyment and learning, not maximum difficulty

## 1. Difficulty is multidimensional

A single integer cannot describe a puzzle level. The engine models:

- board capacity and topology complexity;
- active color count and distribution entropy;
- initial congestion and stack-height variance;
- merge threshold and chain opportunity;
- objective count, dependency, and target pressure;
- obstacle count, state depth, and placement centrality;
- spawn uncertainty and dry-streak bounds;
- move/time buffer;
- number of meaningful decisions;
- solver success and solution diversity;
- expected player completion, retries, time, and combos.

The displayed difficulty band is the summary of these features and validation outcomes.

## 2. Difficulty bands

The initial data policy uses:

| Band | Target completion rate | Design role |
|---|---:|---|
| Confidence | 92% | Restore agency after frustration; familiar, generous, never trivial-looking |
| Easy | 86% | Teach, reward, relax, celebrate, early practice |
| Medium | 72% | Main session flow and combination practice |
| Hard | 58% | Focused mastery challenge with low unfair-RNG dependence |
| Boss | 64% | Memorable staged challenge with spectacle and slightly more safety than ordinary hard |

These are starting hypotheses in `mechanic_scheduler_policy.json`, not permanent truths. Calibrate them against ethical aggregate telemetry and player research.

## 3. Player skill estimate

The implemented tracker produces a normalized recent estimate from:

- win rate: 45%;
- retry efficiency: 20%;
- move efficiency: 15%;
- combo frequency: 15%;
- booster-free wins: 5%.

The value gates content eligibility and helps select safe parameter envelopes. It does not label the player publicly and does not need server connectivity.

Future calibration must:

- separate new-mechanic learning from general skill;
- avoid penalizing accessibility settings or slower play;
- use uncertainty bands when history is short;
- decay old evidence gradually;
- keep transparent fallback behavior when a model is unavailable.

## 4. Drop-off risk signal

The implemented heuristic combines:

- fail streak;
- average retries;
- long average completion time;
- long current session;
- mechanic repetition;
- low combo frequency;
- relief from an active win streak.

It is used only to schedule safer or more varied future content. It must not drive pressure, scarcity, monetization prompts, or hidden difficulty increases.

## 5. Smooth difficulty curve

Difficulty progression is a constrained signal, not a staircase keyed only to level number.

Rules:

- enforce maximum adjacent change in predicted completion rate and congestion;
- insert easy breathers after consecutive hard wins;
- schedule confidence after four failures or high risk;
- do not introduce a new major concept on a boss or high-frustration beat;
- introduce on easy, practice on easy/medium, challenge after demonstrated exposure;
- avoid two hard levels when the session lacks success/relaxation facets unless a reviewed event explicitly calls for it;
- let player skill alter parameter bands slightly, not the fundamental rules or rewards.

The validator compares each candidate with recent published candidates for the same player band and rejects unapproved spikes.

## 6. Pre-level assistance only

Dynamic difficulty changes generation before the level begins:

- favorable spawn bias;
- move buffer;
- congestion multiplier;
- validation safety multiplier;
- safer candidate selection.

It does not:

- change the board or spawn odds after seeing a player's move;
- create an unwinnable run to force retry;
- reduce rewards for skilled players;
- increase difficulty after purchases;
- secretly consume boosters;
- present a fake opponent or fake competition.

The chosen schedule and candidate address are fixed at level start and reproducible.

## 7. Anti-frustration constraints

- Zero impossible starts.
- Guaranteed legal opening placement.
- Required content appears within bounded dry streak.
- Base objectives are booster-free solvable.
- Confidence levels lower congestion and increase validation headroom.
- Failure streak assistance is gradual and bounded.
- Repeated failure on the same published level selects an approved safer seed/parameter variant, not a mid-run cheat.
- Retry count is never interpreted as low skill when the failure cause is a crash, interruption, or tutorial exit.

## 8. Learning difficulty versus execution difficulty

The engine tracks exposure state separately from numeric challenge:

- **Unseen:** cannot be combined with another unseen major item.
- **Introduced:** one safe demonstration.
- **Practiced:** repeated in at least two distinct contexts.
- **Proficient:** player succeeds with normal assistance.
- **Mastered:** eligible for hard combinations and bosses.
- **Fatigued:** temporarily down-weighted despite mastery.

A new mechanic can be cognitively difficult even when the board is generous. Difficulty estimates must include novelty and instruction load.

## 9. Measurement plan

Track aggregate cohorts by content/engine version:

- first-attempt and eventual completion;
- retries and abandonment;
- time distribution, excluding background time;
- moves remaining;
- booster use before/after failures;
- combo frequency;
- objective progress at failure;
- dead-board and invalid-action rates;
- tutorial prompt repetition;
- session continuation after each purpose;
- confidence-level recovery without monetization pressure.

Do not optimize a single retention metric. Review enjoyment surveys, perceived fairness, and qualitative playtests alongside telemetry.

## 10. Calibration loop

1. Generate and validate seed banks against target bands.
2. Human-play representative and outlier seeds.
3. Release behind a versioned content bundle.
4. Compare predicted versus observed outcomes.
5. Recalibrate models/policy offline.
6. Revalidate affected content.
7. Publish a new bundle version with rollback support.

Already-started or pinned levels retain their versioned address.

## 11. Difficulty acceptance gate

- Predicted and observed completion rates stay within reviewed tolerance.
- No unexplained adjacent spike.
- Confidence scheduling activates after the configured failure/risk signal.
- Assistance remains bounded and pre-level.
- New mechanics follow introduce → practice → challenge → combine/master.
- Bosses use familiar content and meet their distinct target band.
- Accessibility settings do not reduce rewards or raise difficulty.
- Every change is reproducible by version and seed.
