# Hexa Bloom — UI Navigation Flow

**Phase:** 2 — Visual Production Preparation  
**Status:** Navigation contract; no implementation authorized  
**Related sources:** `GAME_DESIGN_BIBLE.md`, `LOCALIZATION_ARCHITECTURE.md`, `SCREEN_VISUAL_SPECIFICATIONS.md`

## 1. Navigation principles

- Navigation always feels like camera movement through one Sky Garden universe; no route cuts to a blank flat screen.
- Full screens own the entire safe viewport. Sheets, dialogs, tutorials, and result cards are modal layers above the current world.
- Only one blocking modal is active at a time. Nonblocking banners/toasts may coexist only when they do not compete with a critical result or confirmation.
- Back behavior is predictable: close the highest modal, close the current sheet, return to the parent screen, then confirm app exit from Home when required by platform convention.
- Every transition resolves direction from logical `start/end`; directional motion mirrors in RTL.
- A transition never begins until localized layout has resolved, preventing cards from resizing after entrance.
- Gameplay state is paused behind blocking overlays and remains visible for spatial continuity.

## 2. Route families

| Family | Screens | Navigation model |
|---|---|---|
| Boot | Splash, Loading | Noninteractive sequential states |
| Main world | Home, Level Map, Theme Selection, Collection, Achievements | Full-screen world-camera routes |
| Session | Gameplay, Objectives, Pause, Victory, Failure, Reward, Booster | Gameplay plus modal/result layers |
| Economy | Shop, Daily Reward | Full screen or large modal depending entry context |
| Utility | Settings, About, Privacy, Credits | Modal sheet or full legal route |
| Internal | Developer Mode | Debug-only full-screen overlay, impossible in release |

## 3. Global navigation map

```mermaid
flowchart TD
    A["Splash"] --> B["Loading"]
    B --> C["Home"]
    C --> D["Level Map"]
    C --> E["Daily Reward"]
    C --> F["Theme Selection"]
    C --> G["Collection"]
    C --> H["Shop"]
    C --> I["Settings"]
    C --> J["Achievements"]
    D --> K["Gameplay"]
    K --> L["Pause"]
    K --> M["Objectives"]
    K --> N["Booster"]
    K --> O["Victory"]
    K --> P["Failure"]
    O --> Q["Reward"]
    Q --> D
    Q --> K
    P --> K
    P --> D
    I --> R["About"]
    R --> S["Privacy"]
    R --> T["Credits"]
    I -. debug gesture .-> U["Developer Mode"]
```

## 4. Transition vocabulary

| Transition | Duration | Visual recipe | Used for |
|---|---:|---|---|
| `cloudReveal` | 620–820 ms | Foreground clouds cross, world behind changes at 45%, clouds separate | Splash→Loading, Loading→Home, major theme transition |
| `worldPan` | 480–680 ms | Camera moves along normalized path; shared clouds/parallax continue | Home↔Map, Map chapter travel |
| `gardenPush` | 380–520 ms | New full screen enters from logical end with 2% scale depth; old screen recedes | Home→Collection/Shop/Theme/Achievements |
| `gardenPop` | 300–420 ms | Reverse shared-axis motion toward logical start | Return from full-screen child |
| `panelBloom` | 360–520 ms | Backdrop dim/defocus; panel rises `4u`, scales .78→1 with one spring | Settings, Objectives, Daily, Pause, Booster |
| `panelFold` | 180–250 ms | Panel .98→.94 and moves `2u` down; backdrop fades | Close modal/sheet |
| `boardFocus` | 650–900 ms | Environment parallax tightens, board pedestal rises, HUD/tray stagger | Map→Gameplay |
| `resultBloom` | 750–1100 ms | Gameplay completes, environment reacts, result panel unfurls | Victory/Failure |
| `rewardHandoff` | 550–900 ms | Result panel opens a reward stage; items fly to actual counters | Victory→Reward/claim |
| `legalFade` | 220–320 ms | Low-motion crossfade/short logical slide | About→Privacy/Credits |

Reduced motion replaces camera displacement and parallax with opacity, light, and short scale changes while preserving route hierarchy.

## 5. Modal hierarchy

From highest to lowest priority:

1. Platform permission/system interruption
2. Destructive purchase/booster/exit confirmation
3. Victory or failure result
4. Reward claim
5. Pause
6. Tutorial blocking step
7. Booster targeting/confirmation
8. Objectives/settings/daily sheets
9. Tooltip
10. Notification banner/toast

A lower-priority layer never opens above a higher one. Incoming low-priority notifications queue until the blocking layer closes.

## 6. Screen flow specifications

### 6.1 Splash

- **Entry:** Native launch surface already uses `sky.300`; logo bloom and Pip hero fade from 92% to 100% while clouds separate.
- **Exit:** `cloudReveal` into Loading. No visible white/black frame.
- **Destination:** Loading only.
- **Back:** Ignored during the brief noninteractive state.
- **Modal:** None.

### 6.2 Loading

- **Entry:** Continues Splash cloud positions; seed spinner blooms near safe lower third.
- **Exit:** `cloudReveal` to Home after save/catalog/fonts/assets are ready; minimum display time prevents flash.
- **Destination:** Home; recoverable data issue opens a themed support panel, not a system alert.
- **Back:** Ignored during boot; app lifecycle still respected.
- **Modal:** Boot-recovery panel only.

### 6.3 Home

- **Entry:** World settles over 700 ms; logo then Pip then Play then utilities appear in hierarchy order.
- **Exit:** `worldPan` to Map, `gardenPush` to meta screens, `panelBloom` to Settings/Daily.
- **Destinations:** Level Map, Daily Reward, Theme Selection, Collection, Achievements, Shop, Settings.
- **Back:** Platform exit confirmation where convention requires; confirmation is themed and concise.
- **Modal:** Daily Reward may be modal on phone; Settings is modal sheet; queued reward banner is nonblocking.

### 6.4 Settings

- **Entry:** `panelBloom` above the current parent; current world slows to 35% ambient speed.
- **Exit:** `panelFold`; parent resumes ambient speed.
- **Destinations:** About, Privacy, Credits; Developer Mode via debug-only hidden gesture.
- **Back:** Closes Settings first. Unsaved preview settings revert only if explicitly marked temporary; normal toggles persist immediately.
- **Modal:** Reset progress and other destructive actions require nested confirmation at higher priority.

### 6.5 Daily Reward

- **Entry:** From Home notification or post-session banner via `panelBloom`; seed-pod reward hero unfolds after panel seats.
- **Exit:** Claimed item follows `rewardHandoff`; unclaimed close uses `panelFold`.
- **Destinations:** Return to origin; optional Shop/Map CTA only after claim completes.
- **Back:** Closes if no claim animation is active; during claim, input locks briefly and Back queues.
- **Modal:** Reward detail tooltip may open; no Shop modal above claim animation.

### 6.6 Theme Selection

- **Entry:** `gardenPush` from Home or Collection; camera reaches a rotating theme-pedestal gallery.
- **Exit:** `gardenPop` to origin or `cloudReveal` when equipping a different world theme.
- **Destinations:** Home, Collection, Shop for locked cosmetic packs.
- **Back:** Returns to the exact origin and restores scroll/selection position.
- **Modal:** Theme preview/info, unlock confirmation, reward requirement.

### 6.7 Level Map

- **Entry:** `worldPan` from Home to the current unlocked node; camera lands with node pulse.
- **Exit:** `boardFocus` into Gameplay; `worldPan` back to Home; `gardenPush` to Shop/Collection if invoked.
- **Destinations:** Gameplay, Home, Reward chest, Shop, Collection, Theme Selection.
- **Back:** Returns Home. If a chest/detail modal is open, closes it first.
- **Modal:** Map chest, milestone reward, node info, locked requirement tooltip.

### 6.8 Gameplay

- **Entry:** `boardFocus`: pedestal rises, active sockets light center-out, tray stacks enter with 140 ms stagger, HUD seats last.
- **Exit:** Victory/Failure via `resultBloom`; Pause/Objective/Booster via `panelBloom`; quitting returns to Map with confirmation.
- **Destinations:** Pause, Objectives, Booster, Victory, Failure, Map.
- **Back:** Opens Pause; never quits immediately.
- **Modal:** Tutorial, Booster targeting, Objectives, Pause. Input is locked during merge/clear resolution and blocking overlays.

### 6.9 Pause

- **Entry:** Gameplay camera eases out 1%; world motion/audio ducks; card uses `panelBloom`.
- **Exit:** Resume uses `panelFold` and a 180 ms countdown-light cue; Restart/Map use confirmation where progress is lost.
- **Destinations:** Gameplay resume, Gameplay restart, Settings, Level Map, Home.
- **Back:** Resumes Gameplay unless a nested Settings/confirmation is open.
- **Modal:** Settings may stack above Pause; destructive confirmation stacks above both.

### 6.10 Objectives

- **Entry:** Compact `panelBloom` from HUD objective capsule; objective icons animate from their live HUD positions.
- **Exit:** Icons return toward HUD; panel folds.
- **Destinations:** Gameplay only.
- **Back:** Closes Objectives.
- **Modal:** Objective tooltip can layer within the panel; no unrelated navigation.

### 6.11 Victory

- **Entry:** Only after all chains settle. Board wave, butterflies, objective completion, stars, then result panel via `resultBloom`.
- **Exit:** `rewardHandoff` into Reward; Replay returns through `boardFocus`; Home/Map uses cloud/world transition.
- **Destinations:** Reward, next Gameplay, replay Gameplay, Level Map, Home.
- **Back:** Disabled during the first result reveal; afterward behaves like the visible secondary Map/Home action after confirmation if rewards are unclaimed.
- **Modal:** Reward detail and optional star/objective breakdown only.

### 6.12 Failure

- **Entry:** Board exhales and environment cools 12%; Pip support pose and panel use a restrained `resultBloom`.
- **Exit:** Retry reverses board focus; Continue opens Booster/continue confirmation; Map/Home uses world transition.
- **Destinations:** Retry Gameplay, Booster Continue, Level Map, Home.
- **Back:** After reveal, equivalent to Map/Home secondary route; never silently discards a purchased continue.
- **Modal:** Continue offer, booster confirmation, objective breakdown.

### 6.13 Reward

- **Entry:** May overlay Victory, Map chest, Daily, Achievement, or Shop purchase result; source remains visible behind.
- **Exit:** Items fly to actual counters/inventory; then return to source’s defined next destination.
- **Destinations:** Next Gameplay, Level Map, Home, Collection depending source.
- **Back:** Queued during item reveal; afterward claims automatically and continues, preventing lost rewards.
- **Modal:** Item detail tooltip only.

### 6.14 Shop

- **Entry:** `gardenPush` to a floating seed-market island; product cards stagger from depth.
- **Exit:** `gardenPop` to origin, preserving origin and scroll. Successful mock purchase opens Reward.
- **Destinations:** Home/Map/Collection origin, Reward, product detail/confirmation.
- **Back:** Closes product detail first, then returns to origin.
- **Modal:** Product details, mock purchase confirmation, insufficient currency notice, Reward.

### 6.15 Booster

- **Entry:** From Gameplay bottom HUD, tutorial, Shop detail, or Failure Continue. Gameplay booster panel uses `panelBloom`; targeting mode collapses panel and highlights legal targets.
- **Exit:** Cancel returns unchanged. Confirmed use animates the real target/state then returns Gameplay. Shop entry returns Shop.
- **Destinations:** Gameplay, Shop, Failure continuation.
- **Back:** Cancels targeting, then closes panel; never consumes inventory.
- **Modal:** Valuable-use confirmation above preview; insufficient inventory route below Shop confirmation.

### 6.16 Collection

- **Entry:** `gardenPush` to floating display shelves; unlocked items arrive from current selection outward.
- **Exit:** `gardenPop` to origin; equipped cosmetic remains visible in shared world transition.
- **Destinations:** Home, Theme Selection, Shop, item detail.
- **Back:** Closes item detail, then returns to origin.
- **Modal:** Item detail, equip confirmation only when the choice affects current preview state.

### 6.17 Achievements

- **Entry:** `gardenPush` to a milestone tree with achievement buds.
- **Exit:** `gardenPop` to Home/Map origin; claimed petals use reward handoff before exit.
- **Destinations:** Origin, Reward, relevant Map node when “Go” is available.
- **Back:** Closes achievement detail, then returns.
- **Modal:** Achievement detail and Reward.

### 6.18 About

- **Entry:** `legalFade` from Settings; calm low-motion cream panel over living sky.
- **Exit:** Reverse `legalFade` to Settings.
- **Destinations:** Privacy, Credits, external support link only after user action.
- **Back:** Returns Settings.
- **Modal:** External-link confirmation when platform policy requires.

### 6.19 Privacy

- **Entry:** `legalFade` from About/Settings.
- **Exit:** Reverse to origin.
- **Destinations:** About/Settings; external policy URL only by explicit action.
- **Back:** Returns to origin and scroll position.
- **Modal:** None except external-link confirmation.

### 6.20 Credits

- **Entry:** `legalFade` from About; tiny environmental elements remain alive while text is readable.
- **Exit:** Reverse to About.
- **Destinations:** About; approved external licenses/support links.
- **Back:** Returns About.
- **Modal:** License detail or external-link confirmation.

### 6.21 Developer Mode

- **Entry:** Debug-only hidden gesture from Settings plus confirmation; never compiled or discoverable in release.
- **Exit:** Direct return to Settings or Gameplay source without saving temporary visual overrides unless explicitly chosen.
- **Destinations:** Any level/session/debug visualization in debug builds only.
- **Back:** Closes the top debug editor, then Developer Mode, then returns to source.
- **Modal:** Level picker, threshold/speed editor, force-result confirmation, reset-progress destructive confirmation.

## 7. Popup behavior matrix

| Popup | Blocks parent | Dismiss by backdrop | Back dismisses | State on interruption |
|---|---:|---:|---:|---|
| Settings | Yes | Yes | Yes | Current committed toggles persist |
| Pause | Yes | No | Resume | Game remains paused |
| Objectives | Yes | Yes | Yes | No gameplay mutation |
| Booster inventory | Yes | Yes before targeting | Yes/cancel | No consumption |
| Booster confirmation | Yes | No | Cancel | No consumption |
| Victory/Failure | Yes | No | Controlled after reveal | Result persists |
| Reward reveal | Yes | No during reveal | Queued | Reward marked safely before animation |
| Tooltip | No | Yes | Yes | No state |
| Notification banner | No | N/A | N/A | Queue/retry |
| Destructive confirmation | Yes | No | Cancel | No mutation |

## 8. Navigation QA gate

- Every route is reachable through a visible or documented debug-only action.
- Every visible action has a destination or defined state change.
- Every screen has deterministic Back/system gesture behavior in LTR and RTL.
- Modals cannot overlap into an invalid priority order.
- Returning restores parent scroll, selected item, camera position, and relevant focus.
- Lifecycle interruption cannot lose rewards, purchases, booster inventory, or gameplay state.
- Reduced motion and localized expansion do not alter navigation semantics.
- No route flashes a default Material page, system dialog, or blank background.
