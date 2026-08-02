# Hexa Bloom — Phase 2 Visual Production Index

Status: documentation and reference mockups complete; implementation remains forbidden pending explicit user approval.

## Deliverables

| Deliverable | Purpose | Status |
|---|---|---|
| `GAME_DESIGN_BIBLE.md` | Creative north star, art direction, systems, canonical 145 prompts, responsive/performance gates | Phase 2 amended |
| `LOCALIZATION_ARCHITECTURE.md` | 21-locale, dynamic type, CJK/Arabic/Devanagari, RTL, fallback, QA contract | complete |
| `UI_NAVIGATION_FLOW.md` | All screens, routes, transitions, modal priority, back behavior | complete |
| `SCREEN_VISUAL_SPECIFICATIONS.md` | Production visual specification for every named screen | complete |
| `UI_COMPONENT_LIBRARY.md` | Reusable component geometry and all states | complete |
| `ASSET_MASTER_LIST.md` | Visual, procedural, audio, music, font, and mockup inventory | complete |
| `IMAGE_GENERATION_PRODUCTION_PACKAGE.md` | Production metadata for IMG-001–145 and 14 mockup recipes | complete |
| `ANIMATION_BIBLE.md` | M-001–M-070 timing, curves, transforms, particles, sound, and haptics | complete |
| `AUDIO_BIBLE.md` | UI/gameplay/meta/result SFX, ambience, music, mixing, and haptics | complete |
| `IMPLEMENTATION_ROADMAP.md` | Milestones, dependencies, risk, testing, completion gates | complete; not authorized |
| `artifacts/mockups/phase2/` | Fourteen major-screen references plus contact sheet and review notes | complete |

## Traceability

```mermaid
flowchart LR
    GDB["Creative system + canonical prompts"] --> LOC["Localization architecture"]
    GDB --> SPEC["Screen specifications"]
    LOC --> SPEC
    NAV["Navigation flow"] --> SPEC
    SPEC --> COMP["Component library"]
    COMP --> ASSET["Asset master list"]
    GDB --> IMG["Image production package"]
    ASSET --> IMG
    SPEC --> MOCK["14 screen mockups"]
    IMG --> MOCK
    SPEC --> MOTION["Animation bible"]
    MOTION --> AUDIO["Audio bible"]
    LOC --> ROAD["Implementation roadmap"]
    NAV --> ROAD
    COMP --> ROAD
    ASSET --> ROAD
    MOCK --> APPROVAL{"Explicit approval?"}
    ROAD --> APPROVAL
    APPROVAL -->|"No"| STOP["Stop; no Flutter, Flame, gameplay, or UI code"]
    APPROVAL -->|"Later explicit yes"| FUTURE["Begin approved implementation milestone"]
```

## Cross-document source-of-truth order

When documents overlap, apply this order:

1. `LOCALIZATION_ARCHITECTURE.md` governs live text, directionality, script typography, and localized resizing.
2. `SCREEN_VISUAL_SPECIFICATIONS.md` governs per-screen hierarchy and spatial behavior.
3. `UI_COMPONENT_LIBRARY.md` governs component geometry and state behavior.
4. `ANIMATION_BIBLE.md` and `AUDIO_BIBLE.md` govern temporal and sonic behavior.
5. `ASSET_MASTER_LIST.md` governs inventory and canonical filenames.
6. `IMAGE_GENERATION_PRODUCTION_PACKAGE.md` governs image-generation metadata and review gates.
7. `GAME_DESIGN_BIBLE.md` governs the overall creative north star and resolves unspecified art-direction questions.

No document permits baked text. No flattened mockup is a runtime screen asset.

## Phase 2 completion gate

- [x] All 21 launch locales specified.
- [x] All requested screens included in navigation and visual specifications.
- [x] Reusable UI components include geometry, spacing, states, animation, loading, and responsive/localization rules.
- [x] IMG-001–145 have production metadata and canonical prompt/negative references.
- [x] Audio, music, ambience, animation, and haptic inventories are specified.
- [x] Implementation is divided into milestones with risk and testing gates.
- [x] Fourteen required screen mockups exist and have been visually compared as one family.
- [x] No new Flutter, Flame, gameplay, or UI implementation was authored during Phase 2.
- [ ] User explicitly approves moving to implementation.

The unchecked approval item is intentionally the only remaining gate.
