# Hexa Bloom — World Design System

**Status:** Data architecture and progression philosophy  
**Principle:** Worlds curate capabilities and emotion; they do not contain thousands of hand-authored numbered levels

## 1. World responsibility

A world is a versioned content catalog and presentation envelope. It defines:

- identity, theme, environment, music, and collectible families;
- eligible board-shape providers;
- mechanic/objective/obstacle/special-tile pools;
- ordered introduction candidates and prerequisites;
- difficulty envelope and allowed purpose weights;
- boss recipe families;
- reward tables and meta-garden unlocks;
- surprise pool;
- tutorial descriptors;
- event-overlay compatibility;
- transition and completion celebration.

The world does not prescribe every tray, board, or objective target.

## 2. World data shape

```json
{
  "id": "world.seed_garden",
  "schemaVersion": 1,
  "contentVersion": "seed-garden-1.0.0",
  "displayNameKey": "world.seedGarden",
  "themeId": "theme.seed_garden",
  "levelSpan": {"recommendedMin": 1, "recommendedMax": 100},
  "shapePool": [],
  "contentPool": [],
  "introductionQueue": [],
  "bossFamilies": [],
  "rewardTableId": "rewards.seed_garden",
  "surprisePool": [],
  "metaUnlockTableId": "garden.seed_garden",
  "eventCompatibilityTags": ["spring", "rain", "golden_week"]
}
```

Arrays reference stable catalog IDs with weights, constraints, and unlock metadata. Content definitions live once and can be reused by multiple worlds.

## 3. Ten-world macro progression

The following is a world identity plan, not a manually numbered level list.

| World | Fantasy | Primary learning arc | Signature presentation |
|---|---|---|---|
| 1. Seed Garden | Pip's first nursery | Merge, combo, leaf collection, stone foundations | Dormant beds gradually bloom |
| 2. Leaf Valley | Breezy layered terraces | Rescue/escort movement, butterflies, early rainbow interactions | Leaf bridges and butterfly flocks |
| 3. Butterfly Meadow | Open flower fields | Multi-objective planning and moving helpers | Festival clearings and color trails |
| 4. Crystal Lake | Water gardens | Ice, water flow, crystal state changes | Water-lily islands and refracted light |
| 5. Bloom Forest | Dense magical canopy | Vines, roots, protected seeds | Growing paths and restored tree houses |
| 6. Magic Jungle | Reactive plants | Magic seeds, weeds, poison/fog combinations | Bioluminescent flowers and rain |
| 7. Sky Garden | Floating islands | Portals, wind, separated regions | Cloud bridges and waterfalls |
| 8. Rainbow Hills | Color transformation | Rainbow/golden systems and high-combo mastery | Prismatic petals and festivals |
| 9. Moon Garden | Nocturnal calm | Fireflies, shadow/fog, timing/survival objectives | Moon blossoms and luminous ponds |
| 10. Ancient Tree | Culmination | Mastery combinations and restoration bosses | Living world tree and grand bloom |

After these worlds, the same system can introduce new catalogs without changing scheduler/generator architecture.

## 4. Introduction arcs

World data supplies an introduction queue. The scheduler controls timing from player experience and never introduces more than one eligible major item.

Every content item advances through states:

1. **Locked:** not eligible.
2. **Introduce:** isolated, safe, explicit focus.
3. **Practice:** simple topology and familiar support.
4. **Challenge:** meaningful pressure.
5. **Combine:** pair with one already mastered concept.
6. **Master:** broader topology or multi-objective use.
7. **Rest:** frequency reduced by fatigue.
8. **Return:** reintroduced in a fresh relationship/world skin.

The catalog carries prerequisites and minimum skill. The scheduler chooses when the eligible introduction fits the 12–15 level policy window. Policy can be tuned through data after testing.

## 5. Boss system

Bosses occur at the configured cadence, normally every 25 progression levels. They are puzzle spectacles, never combat.

Boss families are parameterized objective arcs:

- grow a giant flower;
- save the Queen Bee;
- restore the Ancient Tree;
- heal the Crystal Garden;
- clean a Poison Forest;
- relight a Moon Garden;
- reconnect floating islands.

Boss rules:

- no new major mechanic;
- use two or three familiar mechanics with a clear staged objective;
- unique board silhouette or landmark, not arbitrary numerical inflation;
- explicit beginning, midpoint transformation, and completion bloom;
- validator target completion rate remains fair for the intended band;
- boss win schedules celebration/reward next;
- boss failure receives bounded confidence assistance on regeneration, never mid-level manipulation.

## 6. Surprise catalog

Worlds declare eligible rare experiences such as:

- bonus level;
- coin shower;
- gift garden;
- butterfly festival;
- golden flowers;
- rainbow board;
- rare collectible encounter;
- secret garden.

Each surprise has capability requirements, cooldown, reward tag, visual package, difficulty envelope, and validation overrides. A surprise is rare because of scheduling, not because it is unfair or incomprehensible.

## 7. Seasonal and live-event overlays

Events are versioned overlays, not forks of gameplay code.

An overlay can:

- add/remove/weight existing catalog content;
- add themed presentation descriptors;
- select event reward/collection tables;
- provide event-specific shape templates built from existing shape providers;
- add surprise definitions and boss presentation skins;
- define dates/eligibility outside the deterministic gameplay seed.

An overlay cannot:

- bypass compatibility or validation;
- introduce unavailable behavior plugins;
- change a started level;
- make base completion require a purchase or ad;
- invalidate offline fallback content.

Supported overlay identities can include Spring, Halloween, Christmas, Summer Garden, Cherry Blossom, Rain Festival, Golden Week, daily levels, weekly challenge, weekend event, limited garden, community event, and season progression.

## 8. Meta-garden progression

Winning levels emits reward descriptors that update a separate magical-garden state. World tables can unlock:

- flowers and rare seeds;
- trees and magic trees;
- bridges and ponds;
- butterflies and birds;
- statues, windmills, lantern buds, and decorations.

The Home screen renders this persistent state from data. It does not infer decorations from specific numbered levels. World completion produces a durable garden transformation and a collection entry.

## 9. Collection system

Collectibles use stable IDs and rarity/source metadata:

- flowers;
- butterflies;
- trees;
- birds;
- magic creatures;
- rare seeds;
- golden blossoms.

Collections can be awarded by world progression, boss completion, surprise encounters, or events. Random rewards use disclosed tables and pity protection where applicable. Collection content never changes base-level fairness.

## 10. World transition rhythm

A world ending should follow:

1. Mastery preparation.
2. Boss challenge.
3. Victory celebration.
4. Visible meta-garden restoration.
5. Collection/reward reveal.
6. Calm world-complete vista.
7. New-world curiosity teaser.
8. Safe first introduction in the next world.

This arc is scheduled through purposes and world state, not a fixed list of manually built levels.

## 11. World authoring gate

A world cannot publish until:

- it has enough compatible content to satisfy novelty and repeat limits across its intended span;
- introduction prerequisites form an acyclic graph;
- every major mechanic has introduce/practice/challenge/master coverage;
- no boss requires unmastered content;
- surprise cooldowns and reward tables validate;
- event overlays preserve a playable base catalog;
- 10,000 simulated schedules across representative player profiles do not block unexpectedly;
- visual, audio, localization, accessibility, and validator descriptors exist for every referenced ID.
