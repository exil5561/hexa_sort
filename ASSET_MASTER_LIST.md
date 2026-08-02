# Hexa Bloom — Asset Master List

Status: Phase 2 production planning. This inventory authorizes specification and mockup work only; it does **not** authorize implementation or final asset import. `IMAGE_GENERATION_PRODUCTION_PACKAGE.md`, `ANIMATION_BIBLE.md`, and `AUDIO_BIBLE.md` are normative companions.

## 1. Ownership, naming, and delivery rules

| Field | Rule |
|---|---|
| Canonical root | `assets/` for future runtime sources; `artifacts/mockups/phase2/` for non-runtime review images |
| File naming | Lowercase ASCII `snake_case`; semantic name before state or variant; no locale text baked into pixels |
| Source masters | Layered PSD/AFDESIGN/Blender or SVG retained outside runtime bundle; exported runtime copies remain reproducible |
| Raster color | sRGB, straight alpha, clean matte, two-pixel extrusion in atlases |
| Runtime raster | Lossless WebP/PNG for alpha UI; quality-controlled WebP for opaque scenery; device-scale variants generated from one master |
| Vector | SVG for simple icons and scalable shells after path cleanup |
| Audio | 48 kHz/24-bit WAV masters; platform runtime transcodes generated later |
| Font | Script-subset packages only; licenses and attribution travel with files |
| Text policy | All words, numbers, prices, timers, badges, and accessibility labels are live localized content |
| Status vocabulary | `planned`, `prototype-reference`, `approved-master`, `runtime-ready`, `future-theme` |

## 2. Image and vector asset register

Every row maps one-to-one to the same numbered canonical prompt in `GAME_DESIGN_BIBLE.md` §11 and to the production metadata in `IMAGE_GENERATION_PRODUCTION_PACKAGE.md`.

### 2.1 Brand, startup, and loading

| ID | Canonical filename | Asset class | Runtime deliverable | Status |
|---:|---|---|---|---|
| IMG-001 | `brand_logo_bloom_mark` | brand mark | SVG + 2K alpha WebP | planned |
| IMG-002 | `brand_logo_compact_mark` | brand mark | SVG + 1K alpha WebP | planned |
| IMG-003 | `brand_app_icon_master` | app icon | 2K opaque master + native exports | prototype-reference |
| IMG-004 | `brand_adaptive_icon_foreground` | app icon layer | 2K alpha WebP/PNG | planned |
| IMG-005 | `brand_adaptive_icon_background` | app icon layer | 2K opaque WebP/PNG | planned |
| IMG-006 | `splash_pip_sky_garden_hero` | layered hero | layered 2K portrait | planned |
| IMG-007 | `splash_sky_layer` | opaque background | 2K portrait WebP | planned |
| IMG-008 | `loading_seed_bloom_spinner` | sprite sequence | 8-frame alpha atlas | planned |
| IMG-009 | `loading_cloud_wipe` | transition layers | 3 alpha WebP layers | planned |
| IMG-010 | `brand_studio_corner_ornament` | ornament | SVG + alpha WebP | planned |

### 2.2 Sky Garden world

| ID | Canonical filename | Asset class | Runtime deliverable | Status |
|---:|---|---|---|---|
| IMG-011 | `world_sky_day_far` | background plane | portrait opaque WebP | planned |
| IMG-012 | `world_sky_sunset_far` | background plane | portrait opaque WebP | planned |
| IMG-013 | `world_cloud_bank_distant` | parallax layer | wide alpha WebP | planned |
| IMG-014 | `world_cloud_mid_family_a` | modular atlas | 6-item alpha atlas | planned |
| IMG-015 | `world_cloud_mid_family_b` | modular atlas | 6-item alpha atlas | planned |
| IMG-016 | `world_mist_foreground_puffs` | FX atlas | 8-item alpha atlas | planned |
| IMG-017 | `world_island_small_moss` | layered prop | alpha WebP layers | planned |
| IMG-018 | `world_island_waterfall` | layered prop + animation | alpha WebP + waterfall atlas | planned |
| IMG-019 | `world_island_flower_meadow` | layered prop | alpha WebP layers | planned |
| IMG-020 | `world_island_milestone_tree` | layered hero prop | island/tree/bud layers | planned |
| IMG-021 | `world_island_cloud_bridge_pair` | layered prop | island/bridge layers | planned |
| IMG-022 | `world_island_reward_cave` | layered prop | alpha WebP layers | planned |
| IMG-023 | `world_island_distant_silhouettes` | parallax atlas | 12-item alpha atlas | planned |
| IMG-024 | `world_balloon_seed_pod_set` | ambience atlas | 8-item alpha atlas | planned |
| IMG-025 | `world_butterfly_set` | character-FX atlas | 12-item atlas + flap frames | planned |
| IMG-026 | `world_firefly_seed_set` | ambience atlas | 6-item atlas | planned |
| IMG-027 | `world_pollen_particle_atlas` | particle atlas | 32-cell alpha atlas | planned |
| IMG-028 | `world_garden_flower_set` | decoration atlas | 20-item alpha atlas | planned |
| IMG-029 | `world_seed_tree_modular_set` | modular prop atlas | canopy/trunk/bud/leaf atlas | planned |
| IMG-030 | `world_waterfall_mist_atlas` | FX atlas | foam/mist/drop atlas | planned |
| IMG-031 | `world_wind_ribbon_effects` | FX atlas | 10-item alpha atlas | planned |
| IMG-032 | `world_sky_garden_reference_composite` | art-direction reference | review-only portrait image | planned; never shipped |

### 2.3 UI surfaces and containers

| ID | Canonical filename | Asset class | Runtime deliverable | Status |
|---:|---|---|---|---|
| IMG-033 | `ui_button_primary_coral_shell` | scalable control | SVG/9-slice + shadow | planned |
| IMG-034 | `ui_button_primary_mint_shell` | scalable control | SVG/9-slice + shadow | planned |
| IMG-035 | `ui_button_secondary_aqua_shell` | scalable control | SVG/9-slice + shadow | planned |
| IMG-036 | `ui_button_meta_lavender_shell` | scalable control | SVG/9-slice + shadow | planned |
| IMG-037 | `ui_button_disabled_reference` | state reference | token/reference + optional 9-slice | planned |
| IMG-038 | `ui_button_circular_icon_shell` | scalable control | SVG/9-slice | planned |
| IMG-039 | `ui_button_squircle_utility_shell` | scalable control | SVG/9-slice | planned |
| IMG-040 | `ui_panel_standard_cream` | scalable panel | 9-slice + separate shadow | planned |
| IMG-041 | `ui_panel_victory_seed_pod` | result panel | layered 9-slice/alpha parts | planned |
| IMG-042 | `ui_panel_failure_support` | result panel | layered 9-slice/alpha parts | planned |
| IMG-043 | `ui_hud_objective_capsule` | HUD shell | SVG/9-slice | planned |
| IMG-044 | `ui_hud_currency_capsule` | HUD shell | SVG/9-slice | planned |
| IMG-045 | `ui_objective_chip_shell` | chip shell | SVG/9-slice | planned |
| IMG-046 | `ui_tooltip_seed_tail_shell` | guidance shell | SVG/9-slice + reversible tail | planned |
| IMG-047 | `ui_pip_speech_bubble_shell` | guidance shell | 9-slice + reversible tail | planned |
| IMG-048 | `ui_tab_bar_tray` | navigation shell | 9-slice + procedural wells | planned |
| IMG-049 | `ui_notification_banner_shell` | message shell | 9-slice | planned |
| IMG-050 | `ui_reward_item_card_shell` | card shell | 9-slice + item well | planned |
| IMG-051 | `ui_shop_product_card_shell` | card shell | 9-slice + live zones | planned |
| IMG-052 | `ui_daily_reward_calendar_shell` | calendar shell | layered shell + live cells | planned |

### 2.4 Unified icon family

| ID | Canonical filename | ID | Canonical filename |
|---:|---|---:|---|
| IMG-053 | `icon_settings_flower_gear` | IMG-067 | `icon_shop_seed_pouch` |
| IMG-054 | `icon_play_coral_leaf` | IMG-068 | `icon_collection_bloom_book` |
| IMG-055 | `icon_pause_aqua_seed_bars` | IMG-069 | `icon_achievement_bud_medal` |
| IMG-056 | `icon_retry_mint_leaf_loop` | IMG-070 | `icon_sound_seed_speaker` |
| IMG-057 | `icon_home_seed_house` | IMG-071 | `icon_music_harp_leaf` |
| IMG-058 | `icon_close_petal_cross` | IMG-072 | `icon_vibration_ripple_seed` |
| IMG-059 | `icon_back_leaf_chevron` | IMG-073 | `icon_language_speech_seed` |
| IMG-060 | `icon_next_leaf_chevron` | IMG-074 | `icon_privacy_leaf_shield` |
| IMG-061 | `icon_help_question_seed` | IMG-075 | `icon_info_seed` |
| IMG-062 | `icon_star_bloom` | IMG-076 | `icon_credit_bloom` |
| IMG-063 | `icon_petal_currency` | IMG-077 | `icon_hammer_flower_mallet` |
| IMG-064 | `icon_lock_leaf_band` | IMG-078 | `icon_shuffle_pinwheel_seed` |
| IMG-065 | `icon_check_sprout` | IMG-079 | `icon_extra_slot_bloom` |
| IMG-066 | `icon_daily_reward_pod` | IMG-080 | `icon_magic_brush_leaf` |

All IMG-053–080 deliver as cleaned SVG plus 512 px alpha reference, share one optical grid, and remain `planned` until the family passes silhouette and 24 px legibility review.

### 2.5 Board, cells, tiles, and board FX

| ID | Canonical filename | Asset class | Runtime deliverable | Status |
|---:|---|---|---|---|
| IMG-081 | `board_garden_pedestal` | board base | layered large alpha WebP | planned |
| IMG-082 | `cell_empty_cream_socket` | procedural/material reference | SVG/mask + material tokens | planned |
| IMG-083 | `cell_valid_mint_state` | state reference | runtime shader/token target | planned |
| IMG-084 | `cell_invalid_coral_state` | state reference | runtime shader/token target | planned |
| IMG-085 | `cell_blocked_stone` | cell obstacle | SVG/mask + material | planned |
| IMG-086 | `cell_locked_leaf_band` | cell obstacle | layered lock-band parts | planned |
| IMG-087 | `cell_ice_stage_1` | cell obstacle | alpha crack overlay/mask | planned |
| IMG-088 | `cell_ice_stage_2` | cell obstacle | alpha crack overlay/mask | planned |
| IMG-089 | `cell_flower_dormant` | objective cell | layered bud parts | planned |
| IMG-090 | `cell_flower_bloomed` | objective cell | layered bloom/8-frame atlas | planned |
| IMG-091 | `cell_butterfly_cocoon` | objective cell | layered cocoon parts | planned |
| IMG-092 | `cell_portal_pair` | future special cell | pair masks + shader reference | future-theme |
| IMG-093 | `tile_coral_star` | tile reference | procedural geometry + symbol mask | planned |
| IMG-094 | `tile_aqua_wave` | tile reference | procedural geometry + symbol mask | planned |
| IMG-095 | `tile_lemon_sun` | tile reference | procedural geometry + symbol mask | planned |
| IMG-096 | `tile_lavender_moon` | tile reference | procedural geometry + symbol mask | planned |
| IMG-097 | `tile_mint_leaf` | tile reference | procedural geometry + symbol mask | planned |
| IMG-098 | `tile_orange_flame` | tile reference | procedural geometry + symbol mask | planned |
| IMG-099 | `tile_pink_heart` | tile reference | procedural geometry + symbol mask | planned |
| IMG-100 | `tile_golden_collectible` | rare tile reference | procedural geometry + mask/shader | planned |
| IMG-101 | `fx_placement_dust_atlas` | board FX atlas | 16-cell alpha atlas | planned |
| IMG-102 | `fx_clear_flower_particle_atlas` | board FX atlas | 24-cell alpha atlas | planned |
| IMG-103 | `fx_merge_trail_atlas` | board FX reference | 8 streaks + procedural spline | planned |

### 2.6 Map, rewards, shop, and boosters

| ID | Canonical filename | Asset class | Runtime deliverable | Status |
|---:|---|---|---|---|
| IMG-104 | `map_node_current` | map component | layered shell/SVG | planned |
| IMG-105 | `map_node_completed` | map component | layered shell/SVG | planned |
| IMG-106 | `map_node_locked` | map component | layered shell/SVG | planned |
| IMG-107 | `map_node_milestone` | map component | layered shell/SVG | planned |
| IMG-108 | `map_path_seed_segment` | modular map part | atlas/procedural spline elements | planned |
| IMG-109 | `map_bridge_module` | map prop | layered alpha WebP | planned |
| IMG-110 | `map_waterfall_gate` | map prop | layers + water atlas | planned |
| IMG-111 | `map_flower_arch` | map prop | modular alpha layers | planned |
| IMG-112 | `map_pinwheel_decoration` | map prop | layered alpha/SVG | planned |
| IMG-113 | `map_lantern_bud_set` | map prop atlas | 8-item alpha atlas | planned |
| IMG-114 | `reward_seed_chest_closed` | reward prop | layered alpha parts | planned |
| IMG-115 | `reward_seed_chest_open` | reward prop | layered alpha parts | planned |
| IMG-116 | `reward_petal_coin_stack_set` | economy atlas | 5-item alpha atlas | planned |
| IMG-117 | `reward_star_state_set` | state set | SVG/layered alpha | planned |
| IMG-118 | `reward_daily_seed_pod` | reward prop | layered alpha parts | planned |
| IMG-119 | `collection_theme_pedestal` | display prop | layered alpha parts | planned |
| IMG-120 | `shop_seed_pouch` | product prop | layered alpha parts | planned |
| IMG-121 | `booster_hammer_hero` | product illustration | layered alpha image | planned |
| IMG-122 | `booster_shuffle_hero` | product illustration | separated stacks/path | planned |
| IMG-123 | `booster_extra_slot_hero` | product illustration | before/after/petals | planned |
| IMG-124 | `booster_magic_brush_hero` | product illustration | brush/trail/tile layers | planned |
| IMG-125 | `reward_continue_placeholder` | ethical reward reference | layered alpha art | planned |
| IMG-126 | `shop_starter_pack_placeholder` | product-group reference | layered alpha art | planned |

### 2.7 Pip and supporting character

| ID | Canonical filename | Asset class | Runtime deliverable | Status |
|---:|---|---|---|---|
| IMG-127 | `pip_neutral_turnaround` | character model sheet | review master, not shipped | prototype-reference |
| IMG-128 | `pip_idle_pose` | layered character | rig-ready alpha parts | prototype-reference |
| IMG-129 | `pip_blink_sheet` | sprite sequence | 6-frame alpha atlas | planned |
| IMG-130 | `pip_happy_bounce_sheet` | sprite/rig reference | 10-frame atlas + rig keys | planned |
| IMG-131 | `pip_worried_shake_sheet` | sprite/rig reference | 8-frame atlas + rig keys | planned |
| IMG-132 | `pip_pointing_pose` | layered character | mirror-safe alpha parts | planned |
| IMG-133 | `pip_sleep_sheet` | sprite/rig reference | 8-frame alpha atlas | planned |
| IMG-134 | `pip_victory_hero` | layered character hero | character + 3 particle layers | planned |
| IMG-135 | `pip_failure_support_hero` | layered character hero | character + seed glow layers | planned |
| IMG-136 | `pip_tutorial_handoff` | layered tutorial art | Pip/tile/gesture-space layers | planned |
| IMG-137 | `pip_map_explorer` | layered map character | rig-ready alpha parts | planned |
| IMG-138 | `butterfly_friend_hero` | supporting character | layered hero + 8-frame wings | planned |

### 2.8 Future-theme anchors

| ID | Canonical filename | Asset class | Runtime deliverable | Status |
|---:|---|---|---|---|
| IMG-139 | `theme_candy_laboratory_key` | theme key art | review composite + future extraction | future-theme |
| IMG-140 | `theme_moon_playground_key` | theme key art | review composite + future extraction | future-theme |
| IMG-141 | `theme_coral_world_key` | theme key art | review composite + future extraction | future-theme |
| IMG-142 | `theme_neon_toy_city_key` | theme key art | review composite + future extraction | future-theme |
| IMG-143 | `theme_dinosaur_jungle_key` | theme key art | review composite + future extraction | future-theme |
| IMG-144 | `theme_ice_cream_kingdom_key` | theme key art | review composite + future extraction | future-theme |
| IMG-145 | `theme_transition_flower_portal` | transition prop | layers + runtime shader mask | future-theme |

## 3. Procedural and code-native visual register

These items must be authored from vectors, geometry, masks, particles, and shaders during a later approved implementation phase. Generated images are references, never direct replacements.

| ID | Asset | Required source | Runtime role | Budget/constraint |
|---|---|---|---|---|
| PROC-001 | Pointy-top rounded hex path | mathematical path | cells, tiles, icon wells | one canonical winding and corner radius |
| PROC-002 | Tile depth/extrusion mesh | procedural geometry | all tile colors | one mesh; material swaps only |
| PROC-003 | Tile symbol masks | cleaned SVG | seven identities + gold | must remain legible at 24 px |
| PROC-004 | Cell highlight ring | vector/shader | valid, invalid, tutorial target | no alpha texture larger than 256 px |
| PROC-005 | Board shadow | analytic/9-slice | board separation | max 16 px apparent blur at reference scale |
| PROC-006 | Panel shadow | analytic/9-slice | all modal surfaces | elevation tokens only |
| PROC-007 | Button press depth | transform/material state | all action controls | geometry-safe at 60/72/88 px heights |
| PROC-008 | Progress fill | mask + live gradient | goals, loading, XP prep | direction mirrors only where semantic |
| PROC-009 | Map route spline | curve + modular seed steps | campaign route | never bake level numbers |
| PROC-010 | Focus halo | shader/vector | keyboard/switch access | 3:1 non-text contrast |
| PROC-011 | Tutorial spotlight | stencil/blur shader | guidance | reduced-transparency solid fallback |
| PROC-012 | Modal backdrop | color/blur shader | dialogs/sheets | 10–16 px design blur; quality-tier fallback |
| PROC-013 | Merge trail spline | curve + IMG-103 tips | transfer readability | capped particle and trail count |
| PROC-014 | Bloom/clear emitter | pooled particles + IMG-102 | clear feedback | 28 normal / 52 hero cap |
| PROC-015 | Ambient pollen emitter | pooled particles + IMG-027 | world life | 18 normal / 10 low tier |
| PROC-016 | Wind field | deterministic noise | ribbons, leaves, pollen | pauses/reduces under reduced motion |
| PROC-017 | Portal shader | masked polar flow | IMG-092/145 | future feature, no hard neon |
| PROC-018 | Waterfall flow | UV/atlas hybrid | IMG-018/110 | 10–12 fps or shader tier |
| PROC-019 | Live localized text | font/layout system | every screen | no text in raster assets |
| PROC-020 | Safe-area and responsive grid | layout tokens | all screens | 360–430 phone, tablet, future landscape |

## 4. Audio asset register

Each ID below is an individual master asset or a documented variant family. Exact sound recipe, duration, layering, and mix targets are normative in `AUDIO_BIBLE.md`.

| Category | Mandatory IDs | Canonical runtime directory | Count |
|---|---|---|---:|
| UI | `SFX-UI-001`–`SFX-UI-018` | `assets/audio/sfx/ui/` | 18 |
| Gameplay | `SFX-GAME-001`–`SFX-GAME-020` | `assets/audio/sfx/gameplay/` | 20 |
| Boosters | `SFX-BOOST-001`–`SFX-BOOST-006` | `assets/audio/sfx/boosters/` | 6 |
| Obstacles | `SFX-OBS-001`–`SFX-OBS-007` | `assets/audio/sfx/obstacles/` | 7 |
| Rewards | `SFX-REWARD-001`–`SFX-REWARD-007` | `assets/audio/sfx/rewards/` | 7 |
| Map | `SFX-MAP-001`–`SFX-MAP-004` | `assets/audio/sfx/map/` | 4 |
| Meta | `SFX-META-001`–`SFX-META-004` | `assets/audio/sfx/meta/` | 4 |
| Results | `SFX-RESULT-001`–`SFX-RESULT-003` | `assets/audio/sfx/results/` | 3 |
| Mascot | `SFX-MASCOT-001`–`SFX-MASCOT-005` | `assets/audio/sfx/mascot/` | 5 |
| Ambience | `AMB-SKY-001`–`AMB-SKY-006`, `AMB-UI-001` | `assets/audio/ambience/` | 7 |
| Music | `MUS-001`–`MUS-010` | `assets/audio/music/` | 10 |

Prototype files currently under `assets/audio/` are reference-only until they are matched to an ID, loudness-normalized, loop-tested, licensed, and approved. They do not reduce the mandatory count above.

## 5. Font register

| ID | Family | Required script/use | Planned delivery | Status |
|---|---|---|---|---|
| FONT-001 | Noto Sans | Latin, Greek fallback preparation, Cyrillic | Regular/Medium/SemiBold/Bold variable or subset | planned |
| FONT-002 | Noto Sans Arabic | Arabic UI/body | Regular/Medium/SemiBold/Bold | planned |
| FONT-003 | Noto Sans Devanagari | Hindi UI/body | Regular/Medium/SemiBold/Bold | planned |
| FONT-004 | Noto Sans JP | Japanese | Regular/Medium/Bold | planned |
| FONT-005 | Noto Sans SC | Simplified Chinese | Regular/Medium/Bold | planned |
| FONT-006 | Noto Sans TC | Traditional Chinese | Regular/Medium/Bold | planned |
| FONT-007 | Noto Sans KR | Korean | Regular/Medium/Bold | planned |
| FONT-008 | Noto Sans Symbols 2 | semantic symbol fallback only | Regular subset | planned |
| FONT-009 | Fredoka | optional Latin display headings only | SemiBold/Bold | optional; never sole global family |

Font licensing, subset coverage, shaping, glyph fallback, and memory gates are defined in `LOCALIZATION_ARCHITECTURE.md`.

## 6. Non-runtime Phase 2 mockup register

| ID | Filename | Screen | Required state |
|---|---|---|---|
| MOCK-001 | `mockup_01_home.png` | Home | first-session-ready, primary CTA visible |
| MOCK-002 | `mockup_02_gameplay.png` | Gameplay | mid-level, legal placement preview |
| MOCK-003 | `mockup_03_level_map.png` | Level Map | current/completed/locked nodes visible |
| MOCK-004 | `mockup_04_pause.png` | Pause | modal over preserved board |
| MOCK-005 | `mockup_05_victory.png` | Victory | three-star reward reveal |
| MOCK-006 | `mockup_06_failure.png` | Failure | supportive retry state |
| MOCK-007 | `mockup_07_daily_reward.png` | Daily Reward | current day claimable |
| MOCK-008 | `mockup_08_shop.png` | Shop | ethical product browsing |
| MOCK-009 | `mockup_09_settings.png` | Settings | grouped audio/accessibility/language controls |
| MOCK-010 | `mockup_10_booster.png` | Booster | target-confirmation state |
| MOCK-011 | `mockup_11_objectives.png` | Objectives | progress and completed states |
| MOCK-012 | `mockup_12_tutorial.png` | Tutorial | one gesture spotlight, one instruction plate |
| MOCK-013 | `mockup_13_collection.png` | Collection | owned/locked/equipped item states |
| MOCK-014 | `mockup_14_theme_selection.png` | Theme Selection | current and future-theme previews |

Mockups are visual approval artifacts only. Their blank copy plates identify live-text regions; they are not exportable production UI.

## 7. Acceptance and dependency gates

- No generated visual is runtime-ready until silhouette, originality, alpha-edge, palette, small-size, localization-overlay, performance, and animation-separation reviews pass.
- Every animated asset must have pivots, rest pose, frame order, loop mode, and reduced-motion behavior documented before integration.
- Every audio family must pass loop, peak, loudness, voice-cap, interruption, and speaker/headphone tests.
- Every font must pass coverage and shaping tests for all 21 launch locales before UI lock.
- No asset may contain baked copy, digits, prices, currency symbols, or directional instructions.
- Phase 2 ends at approval. Implementation remains blocked until the user explicitly approves the complete document and mockup package.
