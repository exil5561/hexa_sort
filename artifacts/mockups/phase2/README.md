# Hexa Bloom — Phase 2 Mockup Review Set

These 14 images are visual-direction references, not runtime UI exports. They intentionally contain blank live-copy plates so localized Flutter text can be measured and rendered for all 21 launch locales. No screen image is approved for direct slicing or for baked text.

## Reference roles

- `assets/images/characters/pip.png`: mascot identity reference only. The generated screens must preserve Pip's seed body, two leaf ears, teal limbs, navy eyes, and coral cheeks.
- `assets/images/ui/app_icon_1024.png`: color, glossy rounded-hex, and material reference only. It is not a layout reference.

The exact shared and screen-specific prompts are preserved in `IMAGE_GENERATION_PRODUCTION_PACKAGE.md` §5.

## Files and visual-review notes

| File | Screen | Review note |
|---|---|---|
| `mockup_01_home.png` | Home | Clear single primary CTA, generous sky breathing room, utility destinations remain secondary. |
| `mockup_02_gameplay.png` | Gameplay | Strong board focus, one mint legal target, separated tray/boosters, compact live-content HUD. |
| `mockup_03_level_map.png` | Level Map | Route and landmark rhythm are legible; node numbers and stars must remain live during implementation. |
| `mockup_04_pause.png` | Pause | Preserved board context and calm reversible action hierarchy. |
| `mockup_05_victory.png` | Victory | Framed celebration, readable reward zone, restrained particles; all summary values remain live. |
| `mockup_06_failure.png` | Failure | Supportive tone, immediate retry path, ethical optional continue region. |
| `mockup_07_daily_reward.png` | Daily Reward | Exactly seven visual stages, with claimed/current/future readable without digits. |
| `mockup_08_shop.png` | Shop | Calm two-column product browsing without sale pressure, countdowns, or baked prices. |
| `mockup_09_settings.png` | Settings | Large touch targets and wide blank label zones; final order and RTL mirroring follow the localization spec. |
| `mockup_10_booster.png` | Booster | Selected booster, valid target, invalid state, confirm and cancel are visually distinct. |
| `mockup_11_objectives.png` | Objectives | Three progress states with shape/value cues and wide dynamic-copy areas. |
| `mockup_12_tutorial.png` | Tutorial | One action, one path, one spotlight, and one instruction panel. |
| `mockup_13_collection.png` | Collection | Owned, locked, equipped, and selected states are separable; hero pedestal establishes focus. |
| `mockup_14_theme_selection.png` | Theme Selection | Sky Garden hero and six future theme thumbnails share one diorama grammar; locked states are explicit. |
| `phase2_contact_sheet.jpg` | All | QA-only contact sheet for family-level comparison; not a production deliverable. |

## Family-level QA result

- Visual language: pass for Phase 2 reference.
- Pip identity: pass for reference; a final turnaround/model sheet remains the animation source of truth.
- Camera and depth: pass; Gameplay/Booster use board perspective, map/themes use diorama perspective, modals remain frontal.
- Text policy: pass; blank plates are placeholders for live localized text, not visual copy.
- State clarity: pass for concept; implementation must add semantic labels and contrast validation.
- Production slicing: not applicable. None of these flattened images should be imported as a complete screen.
- Originality/provenance: generated specifically for this project from the prompts in the production package and the two labeled local references above; final production assets still require the approval and cleanup gates.

## Approval limitation

Approval of a mockup confirms composition and visual direction only. It does not approve implementation, generated asset extraction, text sizing, purchases, or platform behavior. Those remain governed by the production documents and a separate explicit implementation approval.
