# Hexa Bloom — Image Generation Production Package

Status: Phase 2 visual-production specification. This package expands the 145 canonical prompts in `GAME_DESIGN_BIBLE.md` §11 without changing their creative intent. It is a production manifest, not permission to import generated output directly into the game.

## 1. How to assemble a generation request

For every row in §4:

1. Start with the **global positive envelope** below.
2. Append the exact dedicated prompt named in the row's `Prompt` field. `GDB-###/P` means the complete positive portion of `GAME_DESIGN_BIBLE.md` §11 prompt ###, incorporated here by normative reference.
3. Use the exact `Avoid:` clause from that prompt as the asset-specific negative. `GDB-###/N` means that complete clause, incorporated here by normative reference.
4. Append the **global negative envelope** below.
5. Apply the row's technical profile codes exactly. A code is a populated production field, not an optional suggestion.
6. Generate four candidates, choose by silhouette and material consistency, then perform alpha cleanup, paint correction, separation, and small-size review. Raw generation output is never final production art.

### Global positive envelope

> Premium original soft-3D mobile-game toy art for Hexa Bloom; inviting miniature Sky Garden; clean rounded silhouettes; tactile candy ceramic, frosted resin, felt moss, cream stone, and pearlescent cloud materials; restrained depth; warm broad upper-left key, cool cyan upper-right fill, soft ambient occlusion; controlled coral, aqua, lemon, mint, lavender, cream, peach, and toy-gold palette; clear mobile-size readability; sRGB; physically coherent light and shadow; generous safe margins; wholly original visual language.

### Global negative envelope

> No words, letters, numbers, glyph-like marks, watermarks, signatures, UI copy, prices, currency signs, copied interface, recognizable copyrighted character, franchise silhouette, logo imitation, casino styling, loot-box pressure, hard black outline, flat Material-symbol look, photorealism, muddy gray color, excessive bloom, overexposure, chromatic aberration, grain, JPEG artifacts, anatomy errors, asymmetry drift, duplicated props, clipped shadow, cropped silhouette, or detail below mobile legibility.

For transparent deliverables, generation may use a perfectly uniform removable chroma field; the final result must be manually keyed, decontaminated, edge-matted, and exported with straight alpha.

## 2. Production profile dictionary

### 2.1 Style references

| Code | Style reference |
|---|---|
| ST-BRAND | Six-petal Hexa Bloom emblem, polished candy ceramic, minimal iconic silhouette |
| ST-WORLD | Premium miniature Sky Garden diorama, plush clouds, felt moss, cream-lavender stone |
| ST-UI | Frosted cream resin and candy-ceramic interface kit; rounded, tactile, no baked copy |
| ST-ICON | Unified rounded relief icon family on a 24-unit optical grid; one bold metaphor |
| ST-BOARD | Procedural soft-3D hex board reference with consistent 25° elevation and pointy-top geometry |
| ST-PIP | Approved Pip identity: warm-cream seed body, two mint-teal leaf ears, teal limbs, navy eyes, coral cheeks |
| ST-PRODUCT | Toy product photography translated into the Hexa Bloom material system |
| ST-THEME | Original miniature world key art retaining the Hexa Bloom camera, shape, and material grammar |

### 2.2 Lighting

| Code | Lighting |
|---|---|
| LI-01 | Warm broad upper-left key, cyan upper-right fill, soft AO, controlled cream highlight |
| LI-02 | Diffuse sky illumination, warm horizon bloom, cool atmospheric fill; no hard cast shadow |
| LI-03 | Celebratory warm hero key, restrained gold/cyan rim, local seed glow |
| LI-04 | Supportive cool-soft surround with warm face/content center; never dark or punitive |
| LI-05 | Dusk lavender/cyan ambient with sparse warm lantern cores |
| LI-06 | Neutral soft studio light for disabled/state comparison, preserving silhouette contrast |
| LI-07 | Theme-specific key noted by the canonical prompt, normalized to the same exposure range as LI-01 |

### 2.3 Camera and perspective

| Code | Camera / perspective |
|---|---|
| CA-01 | Front orthographic, no keystone; UI/icon master |
| CA-02 | Front environmental plane; effectively orthographic |
| CA-03 | Elevated 20° three-quarter, mild orthographic product perspective |
| CA-04 | Elevated 25° three-quarter, pointy-top board perspective |
| CA-05 | Elevated 28° three-quarter, map/world diorama perspective |
| CA-06 | Front three-quarter character portrait; long-lens/low-distortion look |
| CA-07 | Top three-quarter character/FX view aligned to map/board as specified |
| CA-08 | Wide elevated side view for parallax layers |

### 2.4 Palette

| Code | Palette |
|---|---|
| PA-01 | Foundation: cream `#FFF5DF`, sky aqua `#79DDE3`, periwinkle `#AAA7EC`, mint `#8DDBB1`, coral `#FF7F73`, lemon `#FFD86E` |
| PA-02 | Tile identities: coral, aqua, lemon, lavender, mint, orange, pink with fixed cream highlights and darker material sides |
| PA-03 | Reward: cream, warm toy-gold `#E6B84F`, lemon, mint, restrained coral/aqua accents |
| PA-04 | Support/failure: cream, pale periwinkle, muted aqua, warm coral only for CTA/focus |
| PA-05 | Atmospheric: cyan/periwinkle/peach/cream, low-contrast lavender depth |
| PA-06 | Theme-specific palette from canonical prompt, capped to two dominant and three accent hues |

### 2.5 Delivery, compression, atlas, memory

| Code | Meaning |
|---|---|
| CP-V | Clean SVG runtime master; 512/1024 PNG only for visual QA |
| CP-A | Alpha WebP lossless; PNG if platform/tooling shows edge regression |
| CP-O | Opaque WebP quality 88–92 after perceptual comparison |
| CP-S | Alpha sprite sheet/atlas, lossless WebP/PNG with 2 px extrusion and 4 px source gutters |
| CP-R | Reference-only PNG/WebP; never included in runtime bundle |
| AT-UI | UI shell atlas, grouped by scale/elevation and never mixed with text |
| AT-ICON | Unified icon atlas; SVG remains source of truth |
| AT-WORLD | World modular atlas grouped by parallax plane |
| AT-FX | Premultiplied-edge-tested FX atlas; pooled runtime emitters |
| AT-MAP | Map props atlas grouped by chapter scale |
| AT-CHAR | Character frame atlas; fixed pivot and silhouette box |
| AT-NONE | Standalone/layered asset; do not atlas |
| MB-0 | 0 MiB runtime; production/reference source only |
| MB-1 | ≤0.15 MiB at target runtime scale |
| MB-2 | ≤0.40 MiB at target runtime scale |
| MB-3 | ≤1.00 MiB at target runtime scale |
| MB-4 | ≤2.50 MiB at target runtime scale |
| MB-5 | ≤5.00 MiB at target runtime scale, loaded on demand |

Memory values are resident decoded targets for the largest active density tier, not compressed file size. Larger sources remain outside the runtime bundle.

### 2.6 Animation types

| Code | Animation type |
|---|---|
| AN-0 | Static/no runtime animation |
| AN-FW | Flutter/widget transform, opacity, mask, or layout animation |
| AN-FC | Flame component transform or pooled particle motion |
| AN-SS | Sprite-sheet playback |
| AN-SH | Shader/procedural animation |
| AN-RIG | Separated-layer character/prop rig |
| AN-MIX | Two or more of the above; exact handoff in `ANIMATION_BIBLE.md` |

## 3. Resolution notation

`2048²` means 2048×2048; `2K-P` means 2160×3840 portrait; `3K-W` means 3072×2048 or the exact wide size in the canonical prompt. The canonical prompt wins if a shorthand and prompt ever disagree. `A:Y` means transparent final background; `A:N` means opaque; `A:REF` means a review-only composition.

## 4. Per-asset production manifest

Every row explicitly supplies: unique ID, category, filename, prompt, negative prompt, style reference, lighting, camera, perspective, color palette, resolution, transparency, expected output, usage, animation, compression, atlas, and decoded memory budget.

### 4.1 Brand, startup, and loading

| ID | Filename | Prompt · Negative | Style · light · camera/perspective · palette | Resolution · alpha | Expected output · usage | Animation | Compression · atlas · memory |
|---:|---|---|---|---|---|---|---|
| 001 | `brand_logo_bloom_mark` | GDB-001/P · GDB-001/N | ST-BRAND · LI-01 · CA-01/front ortho · PA-01 | 2048² · A:Y | six-petal emblem; title companion | AN-FW | CP-V · AT-ICON · MB-1 |
| 002 | `brand_logo_compact_mark` | GDB-002/P · GDB-002/N | ST-BRAND · LI-01 · CA-01/front ortho · PA-01 | 1024² · A:Y | compact sprout mark; HUD/loading | AN-FW | CP-V · AT-ICON · MB-1 |
| 003 | `brand_app_icon_master` | GDB-003/P · GDB-003/N | ST-BRAND+ST-PIP · LI-03 · CA-01/front · PA-01 | 2048² · A:N | full-bleed app icon master; native export | AN-0 | CP-O · AT-NONE · MB-0 |
| 004 | `brand_adaptive_icon_foreground` | GDB-004/P · GDB-004/N | ST-BRAND+ST-PIP · LI-01 · CA-01/front ortho · PA-01 | 2048² · A:Y | safe-zone foreground; Android adaptive icon | AN-0 | CP-A · AT-NONE · MB-0 |
| 005 | `brand_adaptive_icon_background` | GDB-005/P · GDB-005/N | ST-BRAND · LI-02 · CA-02/flat plane · PA-05 | 2048² · A:N | calm radial sky; adaptive background | AN-0 | CP-O · AT-NONE · MB-0 |
| 006 | `splash_pip_sky_garden_hero` | GDB-006/P · GDB-006/N | ST-PIP+ST-WORLD · LI-03 · CA-05/28° three-quarter · PA-01 | 2K-P · A:Y layered | Pip/board/petals hero; Splash | AN-MIX | CP-A · AT-NONE · MB-5 |
| 007 | `splash_sky_layer` | GDB-007/P · GDB-007/N | ST-WORLD · LI-02 · CA-02/environmental plane · PA-05 | 2K-P · A:N | quiet full-bleed sky; Splash/Loading | AN-SH | CP-O · AT-NONE · MB-4 |
| 008 | `loading_seed_bloom_spinner` | GDB-008/P · GDB-008/N | ST-BRAND · LI-01 · CA-01/front ortho · PA-03 | 1024² sheet · A:Y | equal-gutter eight-frame bloom; Loading | AN-SS | CP-S · AT-FX · MB-2 |
| 009 | `loading_cloud_wipe` | GDB-009/P · GDB-009/N | ST-WORLD · LI-02 · CA-01/front · PA-05 | 2048×1024 · A:Y | three separable cloud clusters; transition | AN-FW | CP-A · AT-NONE · MB-3 |
| 010 | `brand_studio_corner_ornament` | GDB-010/P · GDB-010/N | ST-BRAND · LI-01 · CA-01/front ortho · PA-01 | 1024×512 · A:Y | seed/petal flourish; studio card | AN-FW | CP-V · AT-ICON · MB-1 |

### 4.2 Sky Garden world layers and modules

| ID | Filename | Prompt · Negative | Style · light · camera/perspective · palette | Resolution · alpha | Expected output · usage | Animation | Compression · atlas · memory |
|---:|---|---|---|---|---|---|---|
| 011 | `world_sky_day_far` | GDB-011/P · GDB-011/N | ST-WORLD · LI-02 · CA-02/environmental · PA-05 | 2K-P · A:N | band-free far day sky; world background | AN-SH | CP-O · AT-NONE · MB-4 |
| 012 | `world_sky_sunset_far` | GDB-012/P · GDB-012/N | ST-WORLD · LI-02 · CA-02/environmental · PA-05 | 2K-P · A:N | sunset alternate; world background | AN-FW | CP-O · AT-NONE · MB-4 |
| 013 | `world_cloud_bank_distant` | GDB-013/P · GDB-013/N | ST-WORLD · LI-02 · CA-08/wide elevated side · PA-05 | 3072×1024 · A:Y | layered bank; far parallax | AN-FC | CP-A · AT-NONE · MB-3 |
| 014 | `world_cloud_mid_family_a` | GDB-014/P · GDB-014/N | ST-WORLD · LI-02 · CA-08/side-front · PA-05 | 2048² · A:Y | six distinct plush clouds; mid parallax | AN-FC | CP-S · AT-WORLD · MB-3 |
| 015 | `world_cloud_mid_family_b` | GDB-015/P · GDB-015/N | ST-WORLD · LI-02 · CA-08/side · PA-05 | 2048² · A:Y | six wispy clouds; sunset/mid parallax | AN-FC | CP-S · AT-WORLD · MB-3 |
| 016 | `world_mist_foreground_puffs` | GDB-016/P · GDB-016/N | ST-WORLD · LI-02 · CA-01/front · PA-05 | 2048×1024 · A:Y | eight translucent puffs; foreground wipes | AN-FC | CP-S · AT-FX · MB-2 |
| 017 | `world_island_small_moss` | GDB-017/P · GDB-017/N | ST-WORLD · LI-01 · CA-05/28° three-quarter · PA-01 | 2048² · A:Y | top/decor/base/shadow layers; map/home | AN-FC | CP-A · AT-NONE · MB-4 |
| 018 | `world_island_waterfall` | GDB-018/P · GDB-018/N | ST-WORLD · LI-01 · CA-05/28° three-quarter · PA-01 | 2048² · A:Y | island layers + water frames; map | AN-MIX | CP-S · AT-NONE · MB-4 |
| 019 | `world_island_flower_meadow` | GDB-019/P · GDB-019/N | ST-WORLD · LI-01 · CA-05/28° three-quarter · PA-01 | 3072×2048 · A:Y | broad meadow layers; home/map | AN-MIX | CP-A · AT-NONE · MB-5 |
| 020 | `world_island_milestone_tree` | GDB-020/P · GDB-020/N | ST-WORLD · LI-03 · CA-05/28° three-quarter · PA-01 | 3072² · A:Y | island/tree/buds separated; milestone | AN-MIX | CP-A · AT-NONE · MB-5 |
| 021 | `world_island_cloud_bridge_pair` | GDB-021/P · GDB-021/N | ST-WORLD · LI-01 · CA-05/28° three-quarter · PA-01 | 3072×2048 · A:Y | two islands + bridge layers; map | AN-FC | CP-A · AT-NONE · MB-5 |
| 022 | `world_island_reward_cave` | GDB-022/P · GDB-022/N | ST-WORLD · LI-03 · CA-05/28° three-quarter · PA-03 | 2048² · A:Y | friendly lit grotto layers; map reward | AN-MIX | CP-A · AT-NONE · MB-4 |
| 023 | `world_island_distant_silhouettes` | GDB-023/P · GDB-023/N | ST-WORLD · LI-02 · CA-08/elevated side · PA-05 | 2048×1024 · A:Y | twelve atmospheric silhouettes; far parallax | AN-FC | CP-S · AT-WORLD · MB-2 |
| 024 | `world_balloon_seed_pod_set` | GDB-024/P · GDB-024/N | ST-WORLD · LI-01 · CA-08/side-elevated · PA-01 | 2048×1024 · A:Y | eight distinct balloons; ambience | AN-FC | CP-S · AT-WORLD · MB-2 |
| 025 | `world_butterfly_set` | GDB-025/P · GDB-025/N | ST-WORLD · LI-01 · CA-07/top three-quarter · PA-01 | 2048² · A:Y | twelve butterflies + flap variants; ambience | AN-MIX | CP-S · AT-FX · MB-3 |
| 026 | `world_firefly_seed_set` | GDB-026/P · GDB-026/N | ST-WORLD · LI-05 · CA-06/front three-quarter · PA-03 | 1024² · A:Y | six fireflies; dusk ambience | AN-MIX | CP-S · AT-FX · MB-2 |
| 027 | `world_pollen_particle_atlas` | GDB-027/P · GDB-027/N | ST-WORLD · LI-01 · CA-01/front ortho · PA-01 | 2048² · A:Y | 32 isolated particle shapes; world/clear FX | AN-FC | CP-S · AT-FX · MB-2 |
| 028 | `world_garden_flower_set` | GDB-028/P · GDB-028/N | ST-WORLD · LI-01 · CA-05/28° three-quarter · PA-01 | 3072×2048 · A:Y | twenty modular flowers; island decoration | AN-FC | CP-S · AT-WORLD · MB-3 |
| 029 | `world_seed_tree_modular_set` | GDB-029/P · GDB-029/N | ST-WORLD · LI-01 · CA-05/28° three-quarter · PA-01 | 3072² · A:Y | canopy/trunk/bud/leaf modules; islands | AN-MIX | CP-S · AT-WORLD · MB-4 |
| 030 | `world_waterfall_mist_atlas` | GDB-030/P · GDB-030/N | ST-WORLD · LI-02 · CA-08/front-side · PA-05 | 2048×1024 · A:Y | foam/mist/drops/sparkles; waterfalls | AN-MIX | CP-S · AT-FX · MB-2 |
| 031 | `world_wind_ribbon_effects` | GDB-031/P · GDB-031/N | ST-WORLD · LI-02 · CA-02/front environmental · PA-05 | 2048×1024 · A:Y | ten low-opacity ribbons; ambience | AN-FC | CP-S · AT-FX · MB-2 |
| 032 | `world_sky_garden_reference_composite` | GDB-032/P · GDB-032/N | ST-WORLD · LI-01 · CA-05/28° three-quarter · PA-01 | 2K-P · A:REF | complete reference composite; art alignment only | AN-0 | CP-R · AT-NONE · MB-0 |

### 4.3 UI surfaces, controls, and containers

| ID | Filename | Prompt · Negative | Style · light · camera/perspective · palette | Resolution · alpha | Expected output · usage | Animation | Compression · atlas · memory |
|---:|---|---|---|---|---|---|---|
| 033 | `ui_button_primary_coral_shell` | GDB-033/P · GDB-033/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 2048×768 · A:Y | empty-center raised capsule; primary CTA | AN-FW | CP-V · AT-UI · MB-1 |
| 034 | `ui_button_primary_mint_shell` | GDB-034/P · GDB-034/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 2048×768 · A:Y | mint primary variant; positive CTA | AN-FW | CP-V · AT-UI · MB-1 |
| 035 | `ui_button_secondary_aqua_shell` | GDB-035/P · GDB-035/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 1536×640 · A:Y | secondary capsule; navigation/action | AN-FW | CP-V · AT-UI · MB-1 |
| 036 | `ui_button_meta_lavender_shell` | GDB-036/P · GDB-036/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 1536×640 · A:Y | lavender capsule; meta actions | AN-FW | CP-V · AT-UI · MB-1 |
| 037 | `ui_button_disabled_reference` | GDB-037/P · GDB-037/N | ST-UI · LI-06 · CA-01/front ortho · PA-04 | 1536×640 · A:Y | disabled token/state reference | AN-0 | CP-R · AT-NONE · MB-0 |
| 038 | `ui_button_circular_icon_shell` | GDB-038/P · GDB-038/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 1024² · A:Y | circular shell with empty icon well | AN-FW | CP-V · AT-UI · MB-1 |
| 039 | `ui_button_squircle_utility_shell` | GDB-039/P · GDB-039/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 1024² · A:Y | utility shell; HUD/meta | AN-FW | CP-V · AT-UI · MB-1 |
| 040 | `ui_panel_standard_cream` | GDB-040/P · GDB-040/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 2048² · A:Y | clean content panel + separate shadow | AN-FW | CP-A · AT-UI · MB-2 |
| 041 | `ui_panel_victory_seed_pod` | GDB-041/P · GDB-041/N | ST-UI · LI-03 · CA-01/front ortho · PA-03 | 2048² · A:Y | crown/panel separated; Victory | AN-MIX | CP-A · AT-NONE · MB-3 |
| 042 | `ui_panel_failure_support` | GDB-042/P · GDB-042/N | ST-UI · LI-04 · CA-01/front ortho · PA-04 | 2048² · A:Y | supportive leaf-corner panel; Failure | AN-MIX | CP-A · AT-NONE · MB-3 |
| 043 | `ui_hud_objective_capsule` | GDB-043/P · GDB-043/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 2048×512 · A:Y | icon well + live progress channel; HUD | AN-FW | CP-V · AT-UI · MB-1 |
| 044 | `ui_hud_currency_capsule` | GDB-044/P · GDB-044/N | ST-UI · LI-01 · CA-01/front ortho · PA-03 | 1536×512 · A:Y | token well + live-number zone; economy | AN-FW | CP-V · AT-UI · MB-1 |
| 045 | `ui_objective_chip_shell` | GDB-045/P · GDB-045/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 1024×512 · A:Y | seed chip shell; objective states | AN-FW | CP-V · AT-UI · MB-1 |
| 046 | `ui_tooltip_seed_tail_shell` | GDB-046/P · GDB-046/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 1536×768 · A:Y | resizable bubble + separate tail | AN-FW | CP-V · AT-UI · MB-1 |
| 047 | `ui_pip_speech_bubble_shell` | GDB-047/P · GDB-047/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 2048×1024 · A:Y | large live-copy bubble + reversible tail | AN-FW | CP-A · AT-UI · MB-2 |
| 048 | `ui_tab_bar_tray` | GDB-048/P · GDB-048/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 2048×512 · A:Y | adaptable wells + movable cushion; tabs | AN-FW | CP-V · AT-UI · MB-1 |
| 049 | `ui_notification_banner_shell` | GDB-049/P · GDB-049/N | ST-UI · LI-01 · CA-01/front ortho · PA-01 | 2048×640 · A:Y | live-content banner shell | AN-FW | CP-V · AT-UI · MB-1 |
| 050 | `ui_reward_item_card_shell` | GDB-050/P · GDB-050/N | ST-UI · LI-03 · CA-01/front ortho · PA-03 | 1024×1280 · A:Y | pedestal/card with empty item well | AN-FW | CP-A · AT-UI · MB-2 |
| 051 | `ui_shop_product_card_shell` | GDB-051/P · GDB-051/N | ST-UI+ST-PRODUCT · LI-01 · CA-01/front ortho · PA-01 | 1536×2048 · A:Y | icon/copy/price zones; Shop | AN-FW | CP-A · AT-UI · MB-2 |
| 052 | `ui_daily_reward_calendar_shell` | GDB-052/P · GDB-052/N | ST-UI · LI-01 · CA-01/front ortho · PA-03 | 2048×1536 · A:Y | seven connected live-content wells | AN-MIX | CP-A · AT-NONE · MB-3 |

### 4.4 Unified icon family

| ID | Filename | Prompt · Negative | Style · light · camera/perspective · palette | Resolution · alpha | Expected output · usage | Animation | Compression · atlas · memory |
|---:|---|---|---|---|---|---|---|
| 053 | `icon_settings_flower_gear` | GDB-053/P · GDB-053/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | six-lobed flower gear; Settings | AN-FW | CP-V · AT-ICON · MB-1 |
| 054 | `icon_play_coral_leaf` | GDB-054/P · GDB-054/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | broad leaf triangle; primary play CTA | AN-FW | CP-V · AT-ICON · MB-1 |
| 055 | `icon_pause_aqua_seed_bars` | GDB-055/P · GDB-055/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | paired seed capsules; Gameplay pause | AN-FW | CP-V · AT-ICON · MB-1 |
| 056 | `icon_retry_mint_sprout_arrow` | GDB-056/P · GDB-056/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | leaf-ended retry loop; Failure | AN-FW | CP-V · AT-ICON · MB-1 |
| 057 | `icon_shop_seed_storefront` | GDB-057/P · GDB-057/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | seed-pouch storefront; Shop | AN-FW | CP-V · AT-ICON · MB-1 |
| 058 | `icon_booster_seed_vial` | GDB-058/P · GDB-058/N | ST-ICON · LI-03 · CA-01/front ortho · PA-03 | 512² · A:Y | pearlescent seed vial; booster category | AN-MIX | CP-V · AT-ICON · MB-1 |
| 059 | `icon_currency_petal_token` | GDB-059/P · GDB-059/N | ST-ICON · LI-03 · CA-03/slight upper-left three-quarter · PA-03 | 512² · A:Y | flower-embossed token; economy counters | AN-FW | CP-V · AT-ICON · MB-1 |
| 060 | `icon_star_bloom` | GDB-060/P · GDB-060/N | ST-ICON · LI-03 · CA-01/front ortho · PA-03 | 512² · A:Y | puffy bloom-star; ratings/rewards | AN-FW | CP-V · AT-ICON · MB-1 |
| 061 | `icon_energy_dew` | GDB-061/P · GDB-061/N | ST-ICON · LI-03 · CA-01/front ortho · PA-01 | 512² · A:Y | leaf-vein dew drop; future energy | AN-FW | CP-V · AT-ICON · MB-1 |
| 062 | `icon_home_seed_cottage` | GDB-062/P · GDB-062/N | ST-ICON+ST-WORLD · LI-01 · CA-03/15° three-quarter · PA-01 | 512² · A:Y | cottage/island silhouette; Home | AN-FC | CP-V · AT-ICON · MB-1 |
| 063 | `icon_map_cloud_path` | GDB-063/P · GDB-063/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | folded cloud path + nodes; Level Map | AN-FW | CP-V · AT-ICON · MB-1 |
| 064 | `icon_back_lavender_leaf` | GDB-064/P · GDB-064/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | wide curved leaf arrow; Back | AN-FW | CP-V · AT-ICON · MB-1 |
| 065 | `icon_daily_reward_pod` | GDB-065/P · GDB-065/N | ST-ICON · LI-03 · CA-01/front ortho · PA-03 | 512² · A:Y | opening pod/sunrise; Daily Reward | AN-FW | CP-V · AT-ICON · MB-1 |
| 066 | `icon_gift_seed_pod` | GDB-066/P · GDB-066/N | ST-ICON · LI-03 · CA-03/slight three-quarter · PA-03 | 512² · A:Y | pod gift with leaf bow; rewards | AN-FW | CP-V · AT-ICON · MB-1 |
| 067 | `icon_objectives_flower_list` | GDB-067/P · GDB-067/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | three petal rows; Objectives | AN-FW | CP-V · AT-ICON · MB-1 |
| 068 | `icon_booster_hammer` | GDB-068/P · GDB-068/N | ST-ICON+ST-PRODUCT · LI-01 · CA-03/upper-left three-quarter · PA-01 | 768² · A:Y | flower mallet; Hammer booster | AN-FW | CP-V · AT-ICON · MB-1 |
| 069 | `icon_booster_shuffle` | GDB-069/P · GDB-069/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 768² · A:Y | pinwheel arrows/seed; Shuffle | AN-FW | CP-V · AT-ICON · MB-1 |
| 070 | `icon_booster_magic_brush` | GDB-070/P · GDB-070/N | ST-ICON+ST-PRODUCT · LI-03 · CA-03/upper-left three-quarter · PA-01 | 768² · A:Y | leaf brush + bead; Magic Brush | AN-MIX | CP-V · AT-ICON · MB-1 |
| 071 | `icon_booster_extra_slot` | GDB-071/P · GDB-071/N | ST-ICON+ST-BOARD · LI-03 · CA-04/elevated · PA-01 | 768² · A:Y | unfolding hex cell; Extra Slot | AN-FW | CP-V · AT-ICON · MB-1 |
| 072 | `icon_lock_seed_closed` | GDB-072/P · GDB-072/N | ST-ICON · LI-01 · CA-01/front ortho · PA-03 | 512² · A:Y | closed leaf shackle; locked state | AN-FW | CP-V · AT-ICON · MB-1 |
| 073 | `icon_lock_seed_open` | GDB-073/P · GDB-073/N | ST-ICON · LI-01 · CA-01/front ortho · PA-03 | 512² · A:Y | open matching shackle; unlock state | AN-FW | CP-V · AT-ICON · MB-1 |
| 074 | `icon_audio_seed_speaker` | GDB-074/P · GDB-074/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | seed speaker + sound petals; SFX setting | AN-FW | CP-V · AT-ICON · MB-1 |
| 075 | `icon_music_sprout_note` | GDB-075/P · GDB-075/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | sprout-note silhouette; music setting | AN-FW | CP-V · AT-ICON · MB-1 |
| 076 | `icon_vibration_seed_ripples` | GDB-076/P · GDB-076/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | seed + symmetric motion leaves; haptics | AN-FW | CP-V · AT-ICON · MB-1 |
| 077 | `icon_cloud_save_seed` | GDB-077/P · GDB-077/N | ST-ICON+ST-WORLD · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | cloud cradling seed; save status | AN-FW | CP-V · AT-ICON · MB-1 |
| 078 | `icon_close_leaf_cross` | GDB-078/P · GDB-078/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | crossing coral leaves; Close | AN-FW | CP-V · AT-ICON · MB-1 |
| 079 | `icon_info_dew_badge` | GDB-079/P · GDB-079/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | non-letterform info metaphor; About/help | AN-FW | CP-V · AT-ICON · MB-1 |
| 080 | `icon_check_sprout` | GDB-080/P · GDB-080/N | ST-ICON · LI-01 · CA-01/front ortho · PA-01 | 512² · A:Y | sprout check silhouette; completed state | AN-FW | CP-V · AT-ICON · MB-1 |

### 4.5 Gameplay board, cells, tiles, and effects

| ID | Filename | Prompt · Negative | Style · light · camera/perspective · palette | Resolution · alpha | Expected output · usage | Animation | Compression · atlas · memory |
|---:|---|---|---|---|---|---|---|
| 081 | `board_garden_pedestal` | GDB-081/P · GDB-081/N | ST-BOARD+ST-WORLD · LI-01 · CA-04/25° three-quarter · PA-01 | 3072×2048 · A:Y | base/shadow/highlight layers; board support | AN-MIX | CP-A · AT-NONE · MB-5 |
| 082 | `cell_empty_cream_socket` | GDB-082/P · GDB-082/N | ST-BOARD · LI-01 · CA-04/25° pointy-top · PA-01 | 1024² · A:Y | reference/mask for canonical empty cell | AN-SH | CP-R · AT-NONE · MB-0 |
| 083 | `cell_valid_mint_state` | GDB-083/P · GDB-083/N | ST-BOARD · LI-03 · CA-04/25° pointy-top · PA-01 | 1024² · A:REF | valid-glow target; runtime material state | AN-MIX | CP-R · AT-NONE · MB-0 |
| 084 | `cell_invalid_dim_state` | GDB-084/P · GDB-084/N | ST-BOARD · LI-06 · CA-04/25° pointy-top · PA-04 | 1024² · A:REF | occupied/invalid dim target | AN-SH | CP-R · AT-NONE · MB-0 |
| 085 | `cell_blocked_stone` | GDB-085/P · GDB-085/N | ST-BOARD · LI-01 · CA-04/25° pointy-top · PA-04 | 1024² · A:Y | stone plug + mask; blocked cell | AN-FC | CP-A · AT-WORLD · MB-2 |
| 086 | `cell_locked_leaf_band` | GDB-086/P · GDB-086/N | ST-BOARD · LI-01 · CA-04/25° pointy-top · PA-03 | 1024² · A:Y | three separated leaf bands + lock | AN-RIG | CP-A · AT-WORLD · MB-2 |
| 087 | `cell_ice_stage_1` | GDB-087/P · GDB-087/N | ST-BOARD · LI-01 · CA-04/25° pointy-top · PA-01 | 1024² · A:Y | translucent intact candy-ice overlay | AN-SH | CP-A · AT-WORLD · MB-2 |
| 088 | `cell_ice_stage_2` | GDB-088/P · GDB-088/N | ST-BOARD · LI-01 · CA-04/25° pointy-top · PA-01 | 1024² · A:Y | matched cracked/melting overlay | AN-MIX | CP-A · AT-WORLD · MB-2 |
| 089 | `cell_flower_dormant` | GDB-089/P · GDB-089/N | ST-BOARD+ST-WORLD · LI-01 · CA-04/25° pointy-top · PA-01 | 1024² · A:Y | closed bud layers; flower objective | AN-RIG | CP-A · AT-WORLD · MB-2 |
| 090 | `cell_flower_bloomed` | GDB-090/P · GDB-090/N | ST-BOARD+ST-WORLD · LI-03 · CA-04/25° pointy-top · PA-01 | 1024² · A:Y | matching open flower + bloom frames | AN-MIX | CP-S · AT-FX · MB-2 |
| 091 | `cell_butterfly_cocoon` | GDB-091/P · GDB-091/N | ST-BOARD+ST-WORLD · LI-01 · CA-04/25° pointy-top · PA-01 | 1024² · A:Y | cocoon/seam layers; release objective | AN-MIX | CP-A · AT-WORLD · MB-2 |
| 092 | `cell_portal_pair` | GDB-092/P · GDB-092/N | ST-BOARD · LI-07 · CA-04/25° pointy-top · PA-06 | 2048×1024 · A:Y | paired masks and rim references; portal | AN-SH | CP-A · AT-WORLD · MB-2 |
| 093 | `tile_coral_star` | GDB-093/P · GDB-093/N | ST-BOARD · LI-01 · CA-04/25° pointy-top · PA-02 | 1024² · A:REF | geometry/material/symbol master; coral tile | AN-FC | CP-R · AT-NONE · MB-0 |
| 094 | `tile_aqua_wave` | GDB-094/P · GDB-094/N | ST-BOARD · LI-01 · CA-04/25° pointy-top · PA-02 | 1024² · A:REF | matched aqua tile reference | AN-FC | CP-R · AT-NONE · MB-0 |
| 095 | `tile_lemon_sun` | GDB-095/P · GDB-095/N | ST-BOARD · LI-01 · CA-04/25° pointy-top · PA-02 | 1024² · A:REF | matched lemon tile reference | AN-FC | CP-R · AT-NONE · MB-0 |
| 096 | `tile_lavender_moon` | GDB-096/P · GDB-096/N | ST-BOARD · LI-01 · CA-04/25° pointy-top · PA-02 | 1024² · A:REF | matched lavender tile reference | AN-FC | CP-R · AT-NONE · MB-0 |
| 097 | `tile_mint_leaf` | GDB-097/P · GDB-097/N | ST-BOARD · LI-01 · CA-04/25° pointy-top · PA-02 | 1024² · A:REF | matched mint tile reference | AN-FC | CP-R · AT-NONE · MB-0 |
| 098 | `tile_orange_flame` | GDB-098/P · GDB-098/N | ST-BOARD · LI-01 · CA-04/25° pointy-top · PA-02 | 1024² · A:REF | matched orange tile reference | AN-FC | CP-R · AT-NONE · MB-0 |
| 099 | `tile_pink_heart` | GDB-099/P · GDB-099/N | ST-BOARD · LI-01 · CA-04/25° pointy-top · PA-02 | 1024² · A:REF | matched pink tile reference | AN-FC | CP-R · AT-NONE · MB-0 |
| 100 | `tile_golden_collectible` | GDB-100/P · GDB-100/N | ST-BOARD · LI-03 · CA-04/25° pointy-top · PA-03 | 1024² · A:REF | rare material/mask reference; collectible | AN-MIX | CP-R · AT-NONE · MB-0 |
| 101 | `fx_placement_dust_atlas` | GDB-101/P · GDB-101/N | ST-WORLD · LI-01 · CA-07/board-matched · PA-01 | 2048×1024 · A:Y | sixteen isolated puffs/flecks; placement | AN-FC | CP-S · AT-FX · MB-2 |
| 102 | `fx_clear_flower_particle_atlas` | GDB-102/P · GDB-102/N | ST-WORLD · LI-03 · CA-07/front/board mix · PA-02 | 2048² · A:Y | 24 isolated petals/stars/leaves/seeds; clear | AN-FC | CP-S · AT-FX · MB-3 |
| 103 | `fx_merge_trail_atlas` | GDB-103/P · GDB-103/N | ST-BOARD · LI-03 · CA-04/board-level three-quarter · PA-01 | 2048×1024 · A:Y | eight streak/tip references; merge transfer | AN-MIX | CP-S · AT-FX · MB-2 |

### 4.6 Level map, rewards, collection, shop, and boosters

| ID | Filename | Prompt · Negative | Style · light · camera/perspective · palette | Resolution · alpha | Expected output · usage | Animation | Compression · atlas · memory |
|---:|---|---|---|---|---|---|---|
| 104 | `map_node_current` | GDB-104/P · GDB-104/N | ST-UI+ST-WORLD · LI-03 · CA-04/25° map perspective · PA-03 | 1024² · A:Y | empty live-number well; current node | AN-FW | CP-V · AT-MAP · MB-1 |
| 105 | `map_node_completed` | GDB-105/P · GDB-105/N | ST-UI+ST-WORLD · LI-01 · CA-04/25° map perspective · PA-01 | 1024² · A:Y | three empty live-star seats; completed node | AN-FW | CP-V · AT-MAP · MB-1 |
| 106 | `map_node_locked` | GDB-106/P · GDB-106/N | ST-UI+ST-WORLD · LI-06 · CA-04/25° map perspective · PA-04 | 1024² · A:Y | low-emphasis pedestal/leaf band; locked node | AN-FW | CP-V · AT-MAP · MB-1 |
| 107 | `map_node_milestone` | GDB-107/P · GDB-107/N | ST-UI+ST-WORLD · LI-03 · CA-04/25° map perspective · PA-03 | 1536² · A:Y | blossom pedestal with live center; milestone | AN-RIG | CP-A · AT-MAP · MB-2 |
| 108 | `map_path_seed_segment` | GDB-108/P · GDB-108/N | ST-WORLD · LI-01 · CA-04/25° map perspective · PA-01 | 2048×1024 · A:Y | modular stepping seeds; runtime path spline | AN-SH | CP-S · AT-MAP · MB-2 |
| 109 | `map_bridge_module` | GDB-109/P · GDB-109/N | ST-WORLD · LI-01 · CA-05/28° map perspective · PA-01 | 2048×1024 · A:Y | bridge/flowers/shadow layers; map landmark | AN-MIX | CP-A · AT-MAP · MB-3 |
| 110 | `map_waterfall_gate` | GDB-110/P · GDB-110/N | ST-WORLD · LI-03 · CA-05/28° map perspective · PA-01 | 2048² · A:Y | cliffs/arch/water layers; milestone gate | AN-MIX | CP-S · AT-NONE · MB-4 |
| 111 | `map_flower_arch` | GDB-111/P · GDB-111/N | ST-WORLD · LI-01 · CA-05/28° map perspective · PA-01 | 1536² · A:Y | modular arch/blossoms; map landmark | AN-MIX | CP-A · AT-MAP · MB-2 |
| 112 | `map_pinwheel_decoration` | GDB-112/P · GDB-112/N | ST-WORLD · LI-01 · CA-05/28° map perspective · PA-01 | 1024² · A:Y | separated petals/pivot/post; map ambience | AN-RIG | CP-A · AT-MAP · MB-2 |
| 113 | `map_lantern_bud_set` | GDB-113/P · GDB-113/N | ST-WORLD · LI-05 · CA-05/28° map perspective · PA-03 | 2048×1024 · A:Y | eight isolated lantern buds; dusk map | AN-FC | CP-S · AT-MAP · MB-2 |
| 114 | `reward_seed_chest_closed` | GDB-114/P · GDB-114/N | ST-PRODUCT · LI-01 · CA-04/25° product perspective · PA-03 | 1536² · A:Y | body/lid/clasp/petals; closed chest | AN-RIG | CP-A · AT-NONE · MB-3 |
| 115 | `reward_seed_chest_open` | GDB-115/P · GDB-115/N | ST-PRODUCT · LI-03 · CA-04/25° product perspective · PA-03 | 1536² · A:Y | matching open chest + empty staging space | AN-MIX | CP-A · AT-NONE · MB-3 |
| 116 | `reward_petal_coin_stack_set` | GDB-116/P · GDB-116/N | ST-PRODUCT · LI-03 · CA-03/upper-left three-quarter · PA-03 | 2048×1024 · A:Y | five distinct token arrangements; rewards/economy | AN-MIX | CP-S · AT-UI · MB-2 |
| 117 | `reward_star_state_set` | GDB-117/P · GDB-117/N | ST-ICON · LI-03 · CA-01/front · PA-03 | 1536×512 · A:Y | unlit/earned/perfect matched stars | AN-FW | CP-V · AT-ICON · MB-1 |
| 118 | `reward_daily_seed_pod` | GDB-118/P · GDB-118/N | ST-PRODUCT · LI-03 · CA-03/20° product perspective · PA-03 | 1536² · A:Y | separated pod leaves/core; Daily Reward | AN-RIG | CP-A · AT-NONE · MB-3 |
| 119 | `collection_theme_pedestal` | GDB-119/P · GDB-119/N | ST-PRODUCT+ST-WORLD · LI-01 · CA-03/20° product perspective · PA-01 | 2048×1536 · A:Y | island/platform/light-well; Collection/Theme | AN-RIG | CP-A · AT-NONE · MB-3 |
| 120 | `shop_seed_pouch` | GDB-120/P · GDB-120/N | ST-PRODUCT · LI-03 · CA-03/upper-left three-quarter · PA-03 | 1536² · A:Y | pouch/tokens/tag layers; Shop | AN-MIX | CP-A · AT-NONE · MB-3 |
| 121 | `booster_hammer_hero` | GDB-121/P · GDB-121/N | ST-PRODUCT+ST-BOARD · LI-03 · CA-04/25° product perspective · PA-01 | 1536² · A:Y | mallet/socket/ring layers; booster preview | AN-MIX | CP-A · AT-NONE · MB-3 |
| 122 | `booster_shuffle_hero` | GDB-122/P · GDB-122/N | ST-PRODUCT+ST-BOARD · LI-01 · CA-04/25° product perspective · PA-02 | 1536² · A:Y | separated stacks/pivot; shuffle preview | AN-MIX | CP-A · AT-NONE · MB-3 |
| 123 | `booster_extra_slot_hero` | GDB-123/P · GDB-123/N | ST-PRODUCT+ST-BOARD · LI-03 · CA-04/25° product perspective · PA-01 | 1536² · A:Y | before/after socket + six hinges | AN-MIX | CP-A · AT-NONE · MB-3 |
| 124 | `booster_magic_brush_hero` | GDB-124/P · GDB-124/N | ST-PRODUCT+ST-BOARD · LI-03 · CA-04/25° product perspective · PA-02 | 1536² · A:Y | brush/bead/tile/trail layers | AN-MIX | CP-A · AT-NONE · MB-3 |
| 125 | `reward_continue_placeholder` | GDB-125/P · GDB-125/N | ST-PIP+ST-BOARD · LI-04 · CA-03/20° three-quarter · PA-01 | 2048×1536 · A:Y | Pip/seed/board layers; ethical continue card | AN-RIG | CP-A · AT-NONE · MB-3 |
| 126 | `shop_starter_pack_placeholder` | GDB-126/P · GDB-126/N | ST-PRODUCT+ST-WORLD · LI-03 · CA-03/20° product perspective · PA-03 | 2048×1536 · A:Y | separated product group; Shop placeholder | AN-FW | CP-A · AT-NONE · MB-4 |

### 4.7 Pip and supporting character production

| ID | Filename | Prompt · Negative | Style · light · camera/perspective · palette | Resolution · alpha | Expected output · usage | Animation | Compression · atlas · memory |
|---:|---|---|---|---|---|---|---|
| 127 | `pip_neutral_turnaround` | GDB-127/P · GDB-127/N | ST-PIP · LI-01 · CA-06/front/side/back/three-quarter ortho · PA-01 | 3072×2048 · A:REF | proportion-locked four-view model sheet | AN-0 | CP-R · AT-NONE · MB-0 |
| 128 | `pip_idle_pose` | GDB-128/P · GDB-128/N | ST-PIP · LI-01 · CA-06/front three-quarter · PA-01 | 1536² · A:Y | body/ears/limbs/face/pollen separated | AN-RIG | CP-A · AT-NONE · MB-3 |
| 129 | `pip_blink_sheet` | GDB-129/P · GDB-129/N | ST-PIP · LI-01 · CA-06/locked three-quarter · PA-01 | 3072×1024 · A:Y | six registration-locked eye frames | AN-SS | CP-S · AT-CHAR · MB-2 |
| 130 | `pip_happy_bounce_sheet` | GDB-130/P · GDB-130/N | ST-PIP · LI-03 · CA-06/locked three-quarter · PA-01 | 4096×2048 · A:Y | ten-frame anticipation/bounce/landing | AN-SS | CP-S · AT-CHAR · MB-4 |
| 131 | `pip_worried_shake_sheet` | GDB-131/P · GDB-131/N | ST-PIP · LI-04 · CA-06/locked three-quarter · PA-04 | 3072×1536 · A:Y | eight-frame supportive worry gesture | AN-SS | CP-S · AT-CHAR · MB-3 |
| 132 | `pip_pointing_pose` | GDB-132/P · GDB-132/N | ST-PIP · LI-01 · CA-06/front three-quarter · PA-01 | 1536² · A:Y | mirror-safe body/hand/ear layers | AN-RIG | CP-A · AT-NONE · MB-3 |
| 133 | `pip_sleep_sheet` | GDB-133/P · GDB-133/N | ST-PIP · LI-05 · CA-06/front three-quarter · PA-04 | 3072×1536 · A:Y | eight-frame breath loop + separate bubble | AN-SS | CP-S · AT-CHAR · MB-3 |
| 134 | `pip_victory_hero` | GDB-134/P · GDB-134/N | ST-PIP · LI-03 · CA-06/front three-quarter · PA-03 | 2048² · A:Y | Pip + three independent petal/pollen layers | AN-MIX | CP-A · AT-NONE · MB-4 |
| 135 | `pip_failure_support_hero` | GDB-135/P · GDB-135/N | ST-PIP · LI-04 · CA-06/front three-quarter · PA-04 | 2048² · A:Y | Pip + offered seed/glow layers | AN-RIG | CP-A · AT-NONE · MB-4 |
| 136 | `pip_tutorial_handoff` | GDB-136/P · GDB-136/N | ST-PIP+ST-BOARD · LI-01 · CA-06/front three-quarter · PA-01 | 2048×1536 · A:Y | Pip/tile/clear gesture space separated | AN-RIG | CP-A · AT-NONE · MB-3 |
| 137 | `pip_map_explorer` | GDB-137/P · GDB-137/N | ST-PIP+ST-WORLD · LI-01 · CA-05/28° map perspective · PA-01 | 2048×1536 · A:Y | Pip/satchel/limbs separated; map route | AN-RIG | CP-A · AT-NONE · MB-3 |
| 138 | `butterfly_friend_hero` | GDB-138/P · GDB-138/N | ST-PIP+ST-WORLD · LI-03 · CA-07/top three-quarter · PA-01 | 1536² · A:Y | hero body + eight-frame wing set | AN-MIX | CP-S · AT-CHAR · MB-3 |

### 4.8 Future world-theme key art and transition

| ID | Filename | Prompt · Negative | Style · light · camera/perspective · palette | Resolution · alpha | Expected output · usage | Animation | Compression · atlas · memory |
|---:|---|---|---|---|---|---|---|
| 139 | `theme_candy_laboratory_key` | GDB-139/P · GDB-139/N | ST-THEME · LI-07 · CA-05/28° diorama · PA-06 | 2K-P · A:REF | candy-lab key art + extraction map | AN-MIX | CP-R · AT-NONE · MB-0 |
| 140 | `theme_moon_playground_key` | GDB-140/P · GDB-140/N | ST-THEME · LI-07 · CA-05/28° diorama · PA-06 | 2K-P · A:REF | moon-playground key art + extraction map | AN-MIX | CP-R · AT-NONE · MB-0 |
| 141 | `theme_coral_world_key` | GDB-141/P · GDB-141/N | ST-THEME · LI-07 · CA-05/28° diorama · PA-06 | 2K-P · A:REF | coral-world key art + extraction map | AN-MIX | CP-R · AT-NONE · MB-0 |
| 142 | `theme_neon_toy_city_key` | GDB-142/P · GDB-142/N | ST-THEME · LI-07 · CA-05/28° diorama · PA-06 | 2K-P · A:REF | neon-toy-city key art + extraction map | AN-MIX | CP-R · AT-NONE · MB-0 |
| 143 | `theme_dinosaur_jungle_key` | GDB-143/P · GDB-143/N | ST-THEME · LI-07 · CA-05/28° diorama · PA-06 | 2K-P · A:REF | dinosaur-jungle key art + extraction map | AN-MIX | CP-R · AT-NONE · MB-0 |
| 144 | `theme_ice_cream_kingdom_key` | GDB-144/P · GDB-144/N | ST-THEME · LI-07 · CA-05/28° diorama · PA-06 | 2K-P · A:REF | dessert-garden key art + extraction map | AN-MIX | CP-R · AT-NONE · MB-0 |
| 145 | `theme_transition_flower_portal` | GDB-145/P · GDB-145/N | ST-THEME+ST-WORLD · LI-03 · CA-05/28° diorama · PA-06 | 2048² · A:Y | seed frame/mask/petals; theme transition | AN-MIX | CP-A · AT-NONE · MB-3 |

## 5. Screen mockup generation recipes

The 14 mockups use the same visual system and portrait frame. They are **opaque 1024×1536 review images**, not runtime UI. All apparent copy zones must be empty cream/aqua bars or blank live-text plates—no words, letters, numbers, or pseudo-writing.

### Shared mockup prompt prefix

> High-fidelity portrait mobile-game UI concept mockup for Hexa Bloom, premium original soft-3D toy-diorama style, polished candy-ceramic controls and hex tiles, frosted cream-resin panels, floating Sky Garden with cyan-to-periwinkle air and warm peach sunlight, mint moss, pearlescent clouds, tactile soft shadows, consistent elevated board/map perspective, production-level spacing and hierarchy, 1024×1536 portrait, full screen, clear safe-area margins. Use the supplied Pip image only as the mascot identity reference: preserve the warm-cream seed body, two mint-teal leaf ears, teal limbs, navy eyes, and coral cheeks. Leave all localization regions as clean blank plates or simple non-linguistic bars. No words, letters, numbers, prices, currency symbols, watermarks, copied game UI, black outlines, casino treatment, clutter, unreadably tiny controls, or landscape crop.

| Mock ID | Filename | Screen-specific prompt suffix | State and acceptance focus |
|---|---|---|---|
| MOCK-001 | `mockup_01_home.png` | Airy hero Home: compact logo mark at top, live currency capsule, central Pip over a tiny garden island, one dominant coral capsule CTA with blank label plate, four small utility destinations, daily-reward bud notification, open cloud depth and butterflies. | Primary CTA dominates; no dense menu grid; thumb-reachable utilities. |
| MOCK-002 | `mockup_02_gameplay.png` | Mid-level Gameplay: compact top HUD with pause, score, moves, and two objective chips as blank live-content zones; central floating cream garden pedestal carrying a readable pointy-top hex board; stacked coral/aqua/lemon/mint/lavender tiles; mint legal landing halo; three-piece tray and four booster controls near bottom. | Board is focal; legal target clear without text; HUD never overlaps play space. |
| MOCK-003 | `mockup_03_level_map.png` | Vertical Level Map over layered floating islands: winding cream seed path, completed mint nodes with star seats, one pulsing coral current node, muted locked nodes, flower arch, waterfall gate, reward chest, Pip explorer, compact top bar and bottom navigation tray. | Route direction obvious; current/completed/locked states differ by shape and value, not color alone. |
| MOCK-004 | `mockup_04_pause.png` | Pause modal centered above a preserved dimmed Gameplay board: frosted cream seed-pod panel, blank heading plate, one coral resume capsule, aqua retry, lavender settings, small leaf-back/home action, calm Pip peeking from a panel edge. | Modal hierarchy strong; board context survives; no destructive-looking action. |
| MOCK-005 | `mockup_05_victory.png` | Victory celebration: cream-gold blossom panel, three large star seats filling sequentially, happy Pip airborne, warm petals and pollen, one reward card, blank score/reward plates, dominant coral continue CTA and smaller map action. | Reward legible; celebration framed, not full-screen confetti; CTA clear. |
| MOCK-006 | `mockup_06_failure.png` | Supportive Failure result: cream/periwinkle panel with recovering leaf corners, Pip offering a glowing seed, partially visible preserved board, blank objective summary rows, coral retry CTA, aqua return action, optional ethical continue card with no ad branding. | No shame/danger imagery; recovery path is immediate and clear. |
| MOCK-007 | `mockup_07_daily_reward.png` | Daily Reward ritual: large cream garden board with seven connected flower-petal wells, one glowing current bud, earlier claimed buds visibly bloomed, future buds closed, central reward seed pod, small Pip, dominant claim CTA with blank label plate. | Seven-day progression readable without digits; current day unmistakable; no casino styling. |
| MOCK-008 | `mockup_08_shop.png` | Ethical Shop on a floating market island: tab tray, live currency capsule, two-column seed-pod product cards with generous item wells, petal pouch and four boosters, clear blank price/action zones, no countdown or sale burst, small Pip shopkeeper gesture. | Browsing calm; hierarchy separates currency, product, and action; no pressure patterns. |
| MOCK-009 | `mockup_09_settings.png` | Settings as a large frosted cream reading panel: grouped rounded rows for sound, music, haptics, reduced motion, contrast, text size, and language; large tactile toggles, a language row wide enough for long/CJK/RTL labels, back action, restrained Sky Garden backdrop. | 44–48 px targets; groups scannable; localization row prominent; no tiny switches. |
| MOCK-010 | `mockup_10_booster.png` | Booster targeting overlay on a preserved board: bottom sheet with four booster cards, flower hammer selected and raised, valid cells ringed mint, invalid cells dimmed, blank short instruction plate, clear confirm/cancel controls, Pip pointing at the valid target. | Selection and target states distinct; board remains interactive focal; cancel always visible. |
| MOCK-011 | `mockup_11_objectives.png` | Objectives panel: three generous flower-seed objective cards with distinct object icons, live blank copy areas, thick mint progress channels, one completed card blooming into petals, board softly visible beneath modal backdrop, close and help controls. | Progress understandable without copy; completion not color-only; dynamic-text space generous. |
| MOCK-012 | `mockup_12_tutorial.png` | Tutorial overlay on early Gameplay: one bright target cell inside a soft spotlight, one ghost tile path/hand-off gesture, Pip pointing, a single cream speech panel with two blank live-text bars, dim but still recognizable board, skip and next controls separated. | Exactly one action taught; target/action relationship immediate; no baked instructional glyphs. |
| MOCK-013 | `mockup_13_collection.png` | Collection gallery on a floating display island: tab tray, hero rotating flower pedestal, two-column item cards with owned, locked, and equipped states shown by silhouette/seat treatment, Pip admiring the selected item, blank name/detail plates, coral equip CTA. | Ownership states accessible; selected item has focal depth; gallery remains calm. |
| MOCK-014 | `mockup_14_theme_selection.png` | Theme Selection carousel: large current Sky Garden diorama card on a cream floating pedestal, adjacent previews for Candy Laboratory, Moon Playground, Coral World, Neon Toy City, Dinosaur Jungle, and Ice Cream Kingdom, locked buds on future cards, blank theme-name plates and one equip CTA. | Current/available/locked states clear; previews consistent; future worlds remain secondary. |

## 6. Generation review checklist

For every candidate, reviewers must record pass/fail for:

- identity: reads as Hexa Bloom within one second and does not resemble a specific competitor;
- silhouette: survives at intended runtime size and grayscale;
- camera: matches the assigned orthographic/elevated perspective and does not drift across a family;
- material: ceramic/resin/felt/cloud highlights behave consistently under the assigned light;
- palette: uses named tokens and avoids unapproved hue drift;
- localization: contains no baked language and leaves the specified expansion space;
- alpha: no chroma contamination, fringe, pinholes, or clipped soft shadow;
- animation: movable parts are separable, pivots are unobstructed, and the rest pose is documented;
- accessibility: semantic state is not conveyed by color alone and small icons remain distinct;
- performance: runtime scale and decoded budget meet the row's cap;
- originality: no copied UI, logo, silhouette, or recognizable franchise character;
- handoff: source, export, prompt, seed/version, selected candidate, edit notes, and license/provenance record are archived.

## 7. Approval gate

The manifest and mockups may be reviewed in Phase 2. Generation output can become a source candidate only after art-direction approval; implementation and runtime import remain blocked until the user gives a separate explicit approval.
