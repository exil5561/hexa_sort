# Hexa Bloom — Localization-First UI Architecture

**Phase:** 2 — Visual Production Preparation  
**Status:** Production specification; no implementation authorized  
**Core rule:** No visible word, number, price, objective, badge count, button label, tutorial message, or legal notice may exist inside a raster or vector image. All text is rendered dynamically by the future Flutter UI layer.

## 1. Launch locale matrix

| Locale | Language | Script | Direction | Primary UI family | Fallback |
|---|---|---|---|---|---|
| `en` | English | Latin | LTR | Noto Sans / optional Fredoka display | Noto Sans Symbols 2, system sans |
| `tr` | Turkish | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `de` | German | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `fr` | French | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `es` | Spanish | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `pt` | Portuguese | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `it` | Italian | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `nl` | Dutch | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `pl` | Polish | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `sv` | Swedish | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `nb` | Norwegian Bokmål | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `da` | Danish | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `fi` | Finnish | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `cs` | Czech | Latin | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `ru` | Russian | Cyrillic | LTR | Noto Sans | Noto Sans Symbols 2, system sans |
| `ja` | Japanese | Kana + Han | LTR | Noto Sans JP | Noto Sans, system Japanese sans |
| `ko` | Korean | Hangul + Han | LTR | Noto Sans KR | Noto Sans, system Korean sans |
| `zh-Hans` | Chinese Simplified | Simplified Han | LTR | Noto Sans SC | Noto Sans, system Chinese sans |
| `zh-Hant` | Chinese Traditional | Traditional Han | LTR | Noto Sans TC | Noto Sans, system Chinese sans |
| `ar` | Arabic | Arabic | RTL | Noto Sans Arabic | Noto Sans, system Arabic sans |
| `hi` | Hindi | Devanagari | LTR | Noto Sans Devanagari | Noto Sans, system Devanagari sans |

The Noto project recommends script-specific families, dedicated CJK variants, and UI-conscious Arabic/Indic choices. The official guidance also recommends keeping general Noto Sans in the CJK fallback stack and limiting families/weights to those actually used. Sources: [Use Noto](https://notofonts.github.io/noto-docs/website/use/), [Noto Sans Arabic](https://notofonts.github.io/noto-docs/specimen/NotoSansArabic/), and [Noto Sans Devanagari](https://notofonts.github.io/noto-docs/specimen/NotoSansDevanagari/).

## 2. Font strategy

### 2.1 Family roles

- **Noto Sans is the UI baseline.** It supplies a neutral, friendly structure that can be matched across scripts without visible brand fragmentation.
- **Fredoka is optional display seasoning for verified Latin-only headings.** It is never a hard dependency for meaning and never used when the locale’s script is unsupported.
- **Noto Sans JP, SC, TC, and KR** are separate locale-specific CJK assets; they are not substituted for one another because regional glyph forms differ.
- **Noto Sans Arabic** is used for Arabic UI. A compact UI-specific cut may be evaluated during font licensing/build preparation, but connected forms and vertical extents must never be artificially compressed.
- **Noto Sans Devanagari** is used for Hindi. Matras, conjuncts, and the headline require generous vertical metrics.
- **Noto Sans Symbols 2** is the fallback for Unicode symbols that are intentionally rendered as text. Game icons remain the custom icon system, not font glyphs.

### 2.2 Weight policy

Only three shipped weights per active script are planned unless QA proves a fourth is necessary:

| Role | Weight | Use |
|---|---:|---|
| Regular | 400 | Body, legal, descriptions |
| Semibold | 600 | Labels, counters, objective text |
| ExtraBold | 800 | Screen titles, reward headings |

Artificial bold, synthetic italic, horizontal compression, and font transform scaling are prohibited. If a requested weight does not exist for a script, use the nearest real master and adjust color/elevation, not glyph geometry.

### 2.3 Font loading and memory plan

- Latin/Cyrillic core ships in the base bundle.
- CJK, Arabic, and Devanagari families are organized as locale-specific font groups for packaging analysis; offline availability at first launch remains mandatory.
- CJK subsets must retain all characters needed by approved translations, punctuation, numbers, and player-facing names. Subsetting happens only after translation freeze plus a reserved coverage set.
- Font swap is forbidden after first meaningful paint; a loading screen covers initial family activation.
- Every font file receives license, version, checksum, glyph-coverage, and source records in `ASSET_MASTER_LIST.md`.

## 3. Text token system

Text tokens are semantic, not screen-specific. The future UI uses a locale-aware type token rather than manually choosing font/size in each screen.

| Token | Nominal size | Minimum | Max lines | Typical use |
|---|---:|---:|---:|---|
| `display.hero` | responsive 42–56 sp | 32 sp | 2 | Victory/home hero heading |
| `display.screen` | responsive 28–36 sp | 25 sp | 2 | Screen title |
| `title.card` | responsive 20–26 sp | 18 sp | 2 | Dialog/card title |
| `label.primary` | responsive 17–21 sp | 15 sp | 2 | Primary button |
| `label.secondary` | responsive 15–18 sp | 14 sp | 2 | Secondary action/tab |
| `body.primary` | responsive 16–19 sp | 15 sp | 5 | Instructions/descriptions |
| `body.compact` | responsive 14–16 sp | 13 sp | 4 | Shop/objective detail |
| `caption` | responsive 12–14 sp | 12 sp | 2 | Supporting metadata |
| `counter` | responsive 17–22 sp | 15 sp | 1 | Currency/score/quantity |

The 12 sp minimum applies only to nonessential caption metadata. Action labels, objective state, prices, errors, and tutorial copy never fall below 14–15 sp. Platform text scaling must remain functional from 0.85× through at least 1.30×; critical screens are additionally reviewed at 1.50×.

## 4. Dynamic text fitting policy

Text adapts in this strict order:

1. Use the locale-specific font and real font metrics.
2. Consume the component’s flexible horizontal content region.
3. Grow the component within its allowed responsive size.
4. Wrap at approved semantic breakpoints.
5. Grow vertically and reflow adjacent secondary content.
6. Use a more compact layout variant.
7. Reduce size only to the token minimum.
8. If still impossible, scroll body content or split the step; never clip, ellipsize a critical instruction, or exceed the minimum.

Auto-sizing is deterministic and bounded. It does not repeatedly shrink during animation. Layout is resolved before the entry animation begins, so the panel does not visibly jump after appearing.

## 5. Component-specific localization rules

### 5.1 Buttons

- Primary and secondary buttons permit one line by default and two centered lines when required.
- Button height expands from its one-line aspect to a two-line aspect; the text area never overlaps icon, badge, or depth band.
- Icon-to-label spacing uses logical `start/end`, never physical `left/right`.
- German test width is 160% of the English reference. Finnish and Russian are reviewed at 140%; French/Spanish/Portuguese/Italian/Dutch/Polish/Czech/Turkish/Nordic languages at 125–140%.
- Two adjacent textual actions collapse into a vertical action stack before either label falls below 15 sp.
- Destructive/secondary text links may wrap; they cannot shrink into a low-priority footnote.

### 5.2 Dialogs and popups

- Dialog width is responsive; height is content-driven up to the safe viewport limit.
- Header, illustration, body, rewards, and actions are independent regions. The illustration yields space before text does.
- Long content scrolls inside the body region while title and primary action remain stable.
- A two-button row changes to a vertical stack when either label needs more than one line.
- Popup entry motion starts only after final locale layout is known.
- Reward object art never contains quantity or title; quantity remains a live counter below or beside the art.

### 5.3 Objective panels

- Objective icon, description, current/target values, and completion state are separate elements.
- Description may occupy two lines on phone and three on accessibility layouts.
- Numeric progress remains in its own nonshrinking region.
- Multiple objectives switch from horizontal chips to a vertical or two-column list according to measured text, not language name.
- Color names are never assembled into a sentence at runtime; translators receive complete messages with placeholders.

### 5.4 Shop layouts

- Product title, product contents, localized price supplied by the store, discount/legal line, and action are independent regions.
- Shop cards grow vertically; product illustration scales down to its minimum before text shrinks.
- A two-column phone grid changes to one column based on measured card width, not a fixed locale blacklist.
- Store price strings are never parsed or concatenated. Currency placement and spacing remain platform/store supplied.
- “Best value” and offer badges are live text containers with two-line support.

### 5.5 Reward and daily-reward layouts

- Day label, availability state, reward quantity, reward title, and countdown are live fields.
- The seven-day board may reflow from a row to `4 + 3`, `3 + 2 + 2`, or a horizontal scroller depending on text scale and width.
- Countdown units are localized with plural rules; compact counters use locale-approved abbreviations only when translators provide them.
- Reward summary stacks items when localized names exceed the inline threshold.

### 5.6 Tutorial windows

- One instruction = one action. Copy target is short, but the panel supports three lines without covering the target.
- The bubble may move above, below, start, or end of the focus region after measuring text and safe areas.
- The hand/arrow animation is a separate visual layer and mirrors in RTL where directional meaning requires it.
- Progress like “2 of 4” uses a localized complete message or locale-aware number formatting, never string concatenation.

### 5.7 Navigation, tabs, and banners

- Bottom/top tabs use icons plus live labels. If labels cannot fit at minimum size, the layout switches to a scrollable tab rail or a menu; labels are not hidden silently.
- Notification banners support three lines plus an optional action on phone.
- Screen titles may wrap to two lines; back/close controls retain fixed logical positions and touch sizes.

## 6. Script-specific typography and spacing

### 6.1 Long Latin strings, especially German

- German compound nouns must not be broken by arbitrary character clipping. Use translator-approved soft hyphens only when linguistically valid.
- Button verbs are translated in context and may differ from menu nouns.
- All-caps is prohibited for localized action labels because expansion, accents, and script tone suffer.
- Nonbreaking spaces remain around values/units only where locale rules require them.

### 6.2 Japanese

- Do not add spaces between Japanese words as an English-layout fix.
- Observe kinsoku shori: opening punctuation cannot end a line; closing punctuation cannot start one.
- Avoid letter spacing on kana/kanji body text. Display tracking remains zero unless native review approves it.
- Japanese copy uses locale-appropriate punctuation and full-width forms where expected.
- Ruby/furigana is outside launch scope; copy must avoid requiring it for comprehension.

### 6.3 Chinese Simplified and Traditional

- Simplified and Traditional Chinese are separate translations and use SC/TC font variants respectively.
- Do not convert one locale mechanically into the other for final production.
- Body tracking is zero; headings may use only negligible positive spacing after native review.
- Line breaks occur between Han characters when typographically valid, but punctuation remains attached according to CJK line-breaking rules.
- Compact four-character labels are not assumed; layouts still support longer natural translations.

### 6.4 Korean

- Hangul text uses Noto Sans KR with script-appropriate line metrics.
- Avoid excessive tracking; word spacing is retained naturally.
- Do not split a Hangul syllable block. Line wrapping occurs at valid cluster/word boundaries.

### 6.5 Arabic

- The entire interface direction changes to RTL, including reading order, alignment, horizontal navigation, progress flow where culturally appropriate, and gesture diagrams.
- Arabic shaping and ligatures remain enabled. Never insert letter spacing, split connected words into spans, or apply per-character animation.
- Diacritics and tall glyphs require extra vertical metrics; clipping by tight button bounds is a release blocker.
- Mixed Arabic + numbers/currency/Latin product codes use bidirectional isolation so runs do not reorder unpredictably.
- Directional icons mirror: back, forward, carousel chevrons, path arrows, tutorial hands, and “next.” Nondirectional icons do not mirror: play, pause, settings, audio, currency, stars, brush, hammer.
- The order of icon and label follows logical start/end. Badge placement moves to logical end.
- Numeral style is chosen consistently during Arabic linguistic review; the layout supports both Western and Arabic-Indic digits.

### 6.6 Hindi / Devanagari

- Shaping is performed on the complete string; conjuncts and matras may not be separated into individually animated glyphs.
- Line height includes headstroke and below-baseline marks. Containers grow before size reduction.
- Do not use Latin-style negative tracking.
- Numbers, units, and punctuation use locale-approved formatting and bidi-safe runs where mixed.

### 6.7 Russian / Cyrillic

- Noto Sans real Cyrillic glyphs are mandatory; visually substituted Latin lookalikes are prohibited.
- Bold headings receive extra width allowance because heavy Cyrillic forms can appear denser than Latin.
- Manual uppercasing is avoided for actions and long headings.

## 7. RTL layout contract

| System | LTR | RTL |
|---|---|---|
| Navigation start | Left | Right |
| Back motion | Toward left | Toward right |
| Dialog text alignment | Start | Start (right) |
| Primary action in row | Logical end | Logical end (left) |
| Currency icon | Logical start unless locale layout says otherwise | Logical start (right) |
| Map chapter flow | Design may retain world geography | Labels, arrows, and controls mirror; world art does not blindly mirror |
| Gameplay axial board | Unchanged logical board | HUD/order/tutorial cues mirror; game rules unchanged |
| Progress bar | Locale/product decision | Mirrored for reading progress unless the metric is spatial/time-direction invariant |

No asset contains a baked arrow tied to LTR. Directional art is supplied as a mirror-safe vector/layer or generated at runtime from a neutral master.

## 8. Message architecture

- Every message has a stable semantic key, description, screen context, character limit guidance, and screenshot reference.
- Complete sentences/messages are translated; fragments are not concatenated.
- Plurals use locale-aware plural categories. Zero, one, two, few, many, and other are supported where the locale requires them.
- Select/gender variants are used only when game content actually needs them.
- Variables use named placeholders (`count`, `level`, `rewardName`) with examples and type metadata.
- Numbers, decimal separators, grouping, dates, times, durations, percentages, and currencies are locale-formatted.
- Player-generated names are isolated from surrounding direction and never transformed to uppercase.
- Tutorial punctuation and emotional tone are localized, not copied mechanically from English.

## 9. Safe margins and measured layout budgets

- Text never touches a decorated edge; minimum internal text clearance is one full cap-height or the component’s larger design token.
- Icons keep at least `0.75×` label cap-height from text.
- A two-line button reserves at least `0.45×` line height above and below the text block, excluding its 3D depth band.
- Dialog text region uses at least 70% of the panel width on compact devices; corner decorations yield first.
- Objective progress numbers reserve width for 4-digit values plus separators or the defined game maximum, whichever is larger.
- Currency counters reserve one additional digit of growth before switching to a locale-approved compact form.
- Safe-area obstruction, display cutouts, and system gesture areas are tested per direction.

## 10. Accessibility interaction with localization

- System text scale and game UI scale are separate settings but compose predictably.
- Screen readers receive the localized semantic label, value, hint, selected/disabled state, and live-region announcement.
- Decorative symbols are excluded from semantics; color tile semantics use localized color + symbol names.
- Timed tutorials and banners pause or remain until dismissed when accessibility timing requires it.
- Motion-reduced mode does not remove the localized state message.
- Contrast is verified after font substitution because weight and glyph density affect perceived contrast.

## 11. Localization QA gates

### 11.1 Required pseudo-locales

- `en-XA`: expands every string by 35–60%, adds accents, preserves placeholders, and exposes hardcoded text.
- `ar-XB`: RTL mirrored pseudo-Arabic layout with bidi markers and expanded runs.
- A CJK stress set exercises dense glyphs, punctuation, and mixed digits.
- A Devanagari stress set exercises conjuncts and top/bottom extents.

### 11.2 Screenshot matrix

Every major screen is captured at 360×800, 390×844, 430×932, 768×1024, and 820×1180 for:

1. English baseline
2. German expansion
3. Russian Cyrillic
4. Japanese
5. Simplified Chinese
6. Traditional Chinese
7. Korean
8. Arabic RTL
9. Hindi Devanagari
10. `en-XA` and `ar-XB`

### 11.3 Release blockers

- Missing glyph/tofu
- Clipped mark, diacritic, matra, or Arabic connection
- Critical ellipsis or unreadable shrink
- Overlap with icon, decoration, safe area, or 3D depth band
- Wrong RTL ordering or unmirrored directional cue
- Concatenated grammar, incorrect plural, or raw placeholder
- Baked text in any image
- Wrong SC/TC/JP/KR font variant
- Price/currency formatting altered from store-provided value
- Screen-reader semantics left in another language

## 12. Translation handoff package

Each localization handoff contains:

- Key and source message
- Screenshot/mockup ID and highlighted text region
- Purpose and tone
- Character/line guidance that is advisory, never a reason for unnatural translation
- Placeholder definitions and examples
- Plural/select context
- Button noun/verb distinction
- Whether the message is announced by a screen reader
- Whether it appears beside an icon or counter
- Glossary term and do-not-translate flags

## 13. Approval gate

Localization architecture is ready only after native linguistic reviewers approve the font rendering and the screen mockups for German, Japanese, both Chinese variants, Korean, Arabic, Hindi, and Russian. Implementation remains forbidden until the screen/component specifications use these rules and the Phase 2 document set passes cross-document review.
