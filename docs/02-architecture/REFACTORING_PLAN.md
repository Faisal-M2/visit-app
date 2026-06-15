# Code Refactoring Plan — Visit App

## Goal
Every file should contain **one logical unit** (one widget, one section, one helper).
No file should exceed ~300 lines. No code should be duplicated.

## Reference Model: `features/home/`
The home feature is the template to follow everywhere:
```
features/home/
├── view/home_view.dart               ← orchestrator only
├── viewmodel/home_viewmodel.dart
└── widgets/
    ├── sections/                     ← one file per section
    │   ├── featured_carousel_section.dart
    │   ├── quick_access_section.dart
    │   └── ...
    ├── shared/                       ← reused across sections
    │   ├── home_badges.dart
    │   ├── home_cards.dart
    │   └── home_section_layout.dart
    └── marketing_hero.dart
```
Every other feature should mirror this pattern.

---

## Status Legend
- [ ] Not started
- [~] In progress
- [x] Done

---

## PHASE 1 — Remove Duplicate Code (Quick Wins) ✅ DONE

> Completed on branch `refactor/phase-1-dedup`. Five shared widgets created
> (`VisitTextField`, `EmptyState`, `SectionLabel`, `VisitChip`/`VisitMiniChip`/
> `VisitFilterChip`, `social_auth_widgets`); ~12 duplicate widgets removed across
> 11 files. Each sub-section committed separately. `flutter analyze` clean (the
> only remaining infos are 3 pre-existing single-line-`if` lints in
> `auth_screen.dart`, unrelated to this work).

### 1.1 Auth — Social Widgets Duplicated in Two Files
`_SocialButton`, `_SocialDivider`, `_SocialButtons` are copy-pasted identically between:
- `features/auth/view/auth_screen.dart`
- `features/auth/view/auth_bottom_sheet.dart`

**Action:**
- [x] Create `features/auth/widgets/social_auth_widgets.dart`
  - Move: `SocialButtons`, `SocialDivider` (+ private `_SocialButton`); reads `AuthViewModel` from context
- [x] Remove duplicates from `auth_screen.dart` and `auth_bottom_sheet.dart`
- [x] Import from new file in both

---

### 1.2 Auth — Form Field Duplicated Across Three Files
`_Field` (labeled text input with validation) appears in:
- `features/auth/view/auth_screen.dart`
- `features/auth/view/auth_bottom_sheet.dart`
- `features/business/view/add_business_screen.dart`

**Action:**
- [x] Create `core/widgets/visit_text_field.dart`
  - Consolidate all `_Field` variants into a single `VisitTextField` (superset: `fillColor` + `maxLines` params)
- [x] Replace in all three files

---

### 1.3 Empty State — Duplicated Across Four Features
`_EmptyState` / `_EmptyHint` / `_EmptyFavorites` appear identically in:
- `features/ai_trip/view/ai_trip_view.dart`
- `features/trip/view/trip_itinerary_view.dart`
- `features/map/widgets/map_places_list_sheet.dart`
- `features/favorites/view/favorites_view.dart`

**Action:**
- [x] Create `core/widgets/empty_state.dart`
  - One `EmptyState` widget with optional `icon`, `title`, `subtitle` (+ size/colour/spacing/style overrides so each call site is pixel-identical)
- [x] Replace all four usages

---

### 1.4 Section Label — Duplicated Across Four Features
`_SectionLabel` / `_SectionHeader` (bold label above a section) appears in:
- `features/account/view/account_view.dart`
- `features/ai_trip/view/ai_trip_view.dart`
- `features/city_about/view/city_about_view.dart`
- `features/map/widgets/map_filter_sheet.dart`

**Action:**
- [x] Checked `core/widgets/section_title.dart` — does not fit (themed `titleLarge` + action button)
- [x] Created `core/widgets/section_label.dart` (text + optional `style` override + optional leading `icon`) and replaced all four; per-feature looks preserved via small file-level style consts

---

### 1.5 Chip Widgets — Duplicated Across Four Features
Selection/filter chip widgets appear in:
- `features/ai_trip/view/ai_trip_view.dart` → `_Chip`
- `features/trip/view/trip_builder_view.dart` → `_ChoiceChip`
- `features/trip/view/trip_itinerary_view.dart` → `_MiniChip`
- `features/map/widgets/map_filter_sheet.dart` → `_CategoryChip`, `_AreaChip`

**Action:**
- [x] Create `core/widgets/visit_chip.dart`
  - Variants: `VisitChip` (standard), `VisitMiniChip` (small), `VisitFilterChip` (toggleable, optional icon + accent colour)
- [x] Replace all usages (`_CategoryChip` kept as a thin adapter that resolves the category style)

---

## PHASE 2 — Decompose Mega Files (1000+ lines) ✅ DONE

### 2.1 Map View — 1,228 lines ✅
**File:** `features/map/view/map_view.dart`

**Extract into `features/map/widgets/`:**
- [x] `map_place_layer.dart`
  - `MapPlaceDotsLayer` (public) + private `_PlaceDot`, `_PlaceMarker`, `_SelectedBadge`, `_IconFallback`
- [x] `map_user_dot.dart`
  - `MapUserLocationDot`
- [x] `map_controls.dart`
  - `MapActionButton`, `MapFilterButton`, `MapCountPill`, `MapBuildTripPill`
- [x] `map_detail_sheet.dart`
  - `MapPlaceDetailSheet` + private `_InfoChip`, `_RideButton` (link-out helpers moved with the sheet)
- [x] `map_estimate_bar.dart`
  - `MapEstimateBar` + private `_EstimateItem`

**Target:** `map_view.dart` under 400 lines (orchestrator + state only) → **289 lines** ✅

---

### 2.2 AI Trip View — 1,080 lines ✅
**File:** `features/ai_trip/view/ai_trip_view.dart`

**Extract into `features/ai_trip/widgets/`:**
- [x] `ai_trip_form.dart`
  - `AiFormSection`, `AiPrimaryButton` (`_SectionLabel`/`_Chip` were already core widgets after Phase 1)
- [x] `ai_suggestion_card.dart`
  - `AiSuggestionCard` + private `_StopThumb`, `_MetaPill`, `_StopRow`
- [x] `ai_trip_chat.dart`
  - `AiChatHistory`, `AiChatInput`, `AiSourceBadge`, `AiThinkingIndicator`, `AiAnimatedResult` + private `_ChatBubble` (`_EmptyHint` was already a core widget after Phase 1)

Note: `_Header` stayed private in the view (fits none of the three themes; view is well under target).

**Target:** `ai_trip_view.dart` under 350 lines → **256 lines** ✅

---

## PHASE 3 — Decompose Large Files (500–900 lines) ✅ DONE

### 3.1 Auth Screen — 856 lines ✅
**File:** `features/auth/view/auth_screen.dart`

**Extract into `features/auth/widgets/`:**
- [x] `auth_form_sheet.dart`
  - `AuthFormSheet` + private `_AccountTypeSelector`, `_AccountTypeChip`
- [x] `auth_banner.dart`
  - `AuthBanner`
- [x] Uses `social_auth_widgets.dart` from Phase 1

**Target:** under 350 lines → **215 lines** ✅

---

### 3.2 Main Tabs View — 835 lines ✅
**File:** `features/main_tabs/view/main_tabs_view.dart`

**Extract into `features/main_tabs/widgets/`:**
- [x] `desktop_nav_bar.dart`
  - `DesktopNavBar` + private `_DesktopCityButton`, `_DesktopNavItem`, `_DesktopProfileButton`, `_DesktopLanguageOption`
- [x] `nav_action_button.dart`
  - `NavActionButton`

**Target:** under 400 lines → **408 lines** (the 4 mandated banner comments account for the slight overage) ✅

---

### 3.3 Trip Itinerary View — 835 lines ✅
**File:** `features/trip/view/trip_itinerary_view.dart`

**Extract into `features/trip/widgets/`:**
- [x] `trip_summary_section.dart`
  - `TripSummaryRow`, `TripStartTimeRow` + private `_SummaryItem`
- [x] `trip_stop_card.dart`
  - `TripStopCard` + private `_NumberBadge`, `_CategoryFallback` (`_MiniChip` was already core `VisitMiniChip` after Phase 1)
- [x] `trip_action_buttons.dart`
  - `TripCalendarAddButton`, `TripAddAllToCalendarButton`, `TripViewOnMapButton` (`_EmptyState` was already core `EmptyState` after Phase 1)

**Target:** under 350 lines → **302 lines** ✅

---

### 3.4 Home View — 864 lines ✅
**File:** `features/home/view/home_view.dart`
(Home sections are already split into `widgets/sections/` — what remains is desktop layout + skeleton)

**Extract into `features/home/widgets/`:**
- [x] `home_desktop_layout.dart`
  - `HomeDesktopHeroSection`, `HomeSectionReveal` + private `_DesktopFeaturedCard`
- [x] `home_skeleton.dart`
  - `HomeSkeleton`
- [x] `home_ai_banner.dart`
  - `HomeAiTripBanner`

**Target:** under 400 lines → **502 lines** (remaining ~240-line sliver wiring + ~200 lines of state-owned navigation orchestration must stay in the view per the extraction rules; hitting 400 would require moving navigation logic, out of scope for a pure move)

---

### 3.5 Payments Checkout — 658 lines ✅
**File:** `features/payments/view/moyasar_checkout_view.dart`

**Extract into `features/payments/widgets/`:**
- [x] `card_payment_form.dart`
  - `VisitCardPaymentForm` + private `_PaymentTextField`, `_CardNumberFormatter`, `_CardExpiryFormatter` (3DS flow moved verbatim with the form State)
- [x] `checkout_messages.dart`
  - `ApplePayUnavailableCard`, `CheckoutMessage`

**Target:** under 300 lines → **248 lines** ✅

---

### 3.6 Ticket Wallet View — 657 lines ✅
**File:** `features/tickets/view/ticket_wallet_view.dart`

**Extract into `features/tickets/widgets/`:**
- [x] `ticket_card.dart`
  - `TicketCard` + private `_TicketStatusBadge`; shared helpers exported as `ticketStatusColor`/`formatTicketDate`
- [x] `wallet_header.dart`
  - `WalletHeader`
- [x] `wallet_states.dart`
  - `TicketCardsList`, `WalletMessage`, `TicketSkeleton` + private `_BrightnessBoost` and the QR bottom sheet

**Target:** under 300 lines → **134 lines** ✅

---

### 3.7 Essentials View — 640 lines ✅
**File:** `features/essentials/view/essentials_view.dart`

**Extract into `features/essentials/widgets/`:**
- [x] `essentials_item.dart`
  - `EssentialsItem`, `EssentialsSection`
- [x] `contact_sheet.dart`
  - `ContactSheet`, `ContactAction`
- [x] `essentials_detail_page.dart`
  - `EssentialsDetailPage`, `EssentialsDetailAppBar`, `EssentialsLink` + private `_EssentialsLinkTile`
- [x] `essentials_launcher.dart` (unplanned 4th file)
  - `launchEssentialsUri` — was the view-static `_launchUri` shared by link tiles and contact actions; one helper avoids a circular import

**Target:** under 300 lines → **282 lines** ✅

---

### 3.8 Core App Bar — 543 lines ✅
**File:** `core/widgets/visit_top_app_bar.dart`

**Extract into `core/widgets/`:**
- [x] `region_picker_sheet.dart`
  - `RegionPickerSheet`, `LanguageOption` + private `_RegionOption` (LanguageOption is public — the app bar's language picker constructs it directly)
- [x] `app_bar_buttons.dart`
  - `AppBarLocationButton`, `AppBarProfileButton`

**Target:** under 250 lines → **176 lines** ✅ (static `showRegionPicker` stays on `VisitTopAppBar`; used by main_tabs_view)

---

## PHASE 4 — Decompose Medium Files (400–500 lines) ✅ DONE

### 4.1 City About View — 483 lines ✅ (468 → 269)
**File:** `features/city_about/view/city_about_view.dart`

**Extract into `features/city_about/widgets/`:**
- [x] `weather_panel.dart` — `CityWeatherPanel` (+ private `_WeatherFact`; hosts the shared `cityAboutSectionLabelStyle`)
- [x] `place_row.dart` — `CityPlaceRow`
- [x] `tips_list.dart` — `CityTipsList`

Widgets take primitive fields; the view-private `_CityAboutContent`/`_CityPlace` data classes stay in the view.

---

### 4.2 Trip Results View — 472 lines ✅ (472 → 170)
**File:** `features/trip/view/trip_results_view.dart`

**Extract into `features/trip/widgets/`:**
- [x] `trip_result_card.dart` — `TripResultCard` (+ private `_Thumb`)
- [x] `trip_results_empty.dart` — `TripResultsEmpty` + `TripResultsAllDone` (both terminal states)

---

### 4.3 Add Business Screen — 450 lines ✅ (417 → 232)
**File:** `features/business/view/add_business_screen.dart`

**Extract into `features/business/widgets/`:**
- [x] `category_picker_field.dart` — `BusinessCategoryField` (now owns `categoryKeys`)
- [x] `business_submit_success.dart` — `BusinessSubmitSuccess` (onDone callback)
- [x] `business_error_banner.dart` — `BusinessErrorBanner`
- ~~`business_form_fields.dart`~~ — dropped: the fields are core `VisitTextField`s wired to seven State-owned controllers + State validators; no clean seam

---

### 4.4 Account View — 447 lines ✅ (446 → 150)
**File:** `features/account/view/account_view.dart`

**Extract into `features/account/widgets/`:**
- [x] `account_guest_section.dart` — `AccountGuestSection` (onSignIn callback)
- [x] `account_profile_section.dart` — `AccountProfileSection` (display vm + action callbacks)
- [x] `account_tile.dart` — `AccountTile` (+ shared `accountSectionLabelStyle`)

Confirmation dialogs, viewmodel mutations and navigation stay in the view.

---

### 4.5 Auth Bottom Sheet — 436 lines ✅ (271 — no further work needed)
**File:** `features/auth/view/auth_bottom_sheet.dart`

- [x] After Phase 1.1/1.2 this shrank to 271 lines: a single sheet widget + its State (one logical unit, under the cap). No `_AuthFormContent` extraction warranted.

---

### 4.6 Marketing Hero — 394 lines ✅ (394 → 216)
**File:** `features/home/widgets/marketing_hero.dart`

**Extract into `features/home/widgets/`:**
- [x] `marketing_hero_card.dart` — `_HeroCard` → `MarketingHeroCard` (renamed: `hero_card.dart` already holds an unrelated `HeroCard`)
- [x] `hero_blob.dart` — `HeroBlob` (radial-gradient circle, not a painter as the plan guessed)
- [x] `hero_sticker_badge.dart` — `HeroStickerBadge`
- `_CtaButton` stays private in marketing_hero.dart (only `MarketingHero` uses it)

---

### 4.7 Reviews Section — 398 lines ✅ (398 → 121)
**File:** `features/reviews/widgets/reviews_section.dart`

**Extract into `features/reviews/widgets/`:**
- [x] `review_card.dart` — `ReviewCard` (+ private `_StaticStars`)
- [x] `review_form.dart` — `ReviewForm` (+ private `_StarSelector`)
- ~~`rating_bar.dart`~~ — dropped: the read-only and interactive star widgets share no code; each stays private with its only user
- `_SignInPrompt` stays private in the section (29 lines)

---

## PHASE 5 — Data Model Organization ✅ DONE

### 5.1 Home Content Models — 409 lines ✅ (Option A)
**File:** `data/models/home_content.dart`
Contained 17 separate data classes in one file (the plan said 16 — `HomeTextLabels` and `HomeEventDetail` were also present).

Created `data/models/home/` subfolder:
- [x] `data/models/home/home_feature_card.dart`
- [x] `data/models/home/home_quick_access_item.dart`
- [x] `data/models/home/home_event_card.dart`
- [x] `data/models/home/home_event_detail.dart` (unlisted — own file per one-unit-per-file)
- [x] `data/models/home/home_offer_card.dart`
- [x] `data/models/home/home_attraction_card.dart`
- [x] `data/models/home/home_product_card.dart`
- [x] `data/models/home/home_navigation_card.dart`
- [x] `data/models/home/home_experience_card.dart`
- [x] `data/models/home/home_category_button.dart`
- [x] `data/models/home/home_promo_banner.dart`
- [x] `data/models/home/home_sign_in_cta.dart`
- [x] `data/models/home/home_whats_on_card.dart`
- [x] `data/models/home/home_social_link.dart`
- [x] `data/models/home/home_utility_link.dart`
- [x] `data/models/home/home_footer_content.dart`
- [x] `data/models/home/home_text_labels.dart` (unlisted — own file per one-unit-per-file)
- [x] `data/models/home/home_content.dart` — `HomeContent` aggregate root + barrel export; all 24 importers updated to the new path; old file deleted

---

### 5.2 Home Content Repository — 321 lines ✅
**File:** `data/services/home_content_repository.dart`

- [x] Split into `home_content_repository.dart` (interface only) and `mock_home_content_repository.dart` (mock + asset parsing/icon/color/image mapping); home_viewmodel & favorites_viewmodel now import the mock explicitly

---

## PHASE 6 — Remaining Files to Check ✅ DONE

These files (≈310–590 lines) were not covered above. Review each and extract if they
contain multiple widgets. Note: `destination_detail_view.dart` (587) is large enough to
belong in Phase 3 — prioritize it accordingly.

- [x] `features/map/widgets/map_places_list_sheet.dart` (353 → 203) — `_PlaceRow` → `MapPlaceRow` in `map_place_row.dart`; `_Tab` stays (small, sheet-specific)
- [x] `features/map/widgets/map_filter_sheet.dart` (299) — **no extraction needed**: under 300 lines after Phases 1; remaining privates (`_CategoryChip` adapter, `_SliderRow`) are small single-use helpers per Rule 1
- [x] `features/tickets/view/ticket_scanner_view.dart` (360 → 301) — `ScannerCameraError` + `ScannerResultDialog` extracted to `tickets/widgets/`; manual-entry dialog deliberately kept (shares a TextEditingController across actions — extraction would change controller lifecycle); scan logic untouched
- [x] `core/widgets/perspective_hover_card.dart` (312 → 262) — `NoiseOverlay` + `_NoisePainter` extracted to `core/widgets/noise_overlay.dart`
- [x] `features/favorites/view/favorites_view.dart` (295 → 113) — `FavoriteCard`, `FavoriteEventCard` (+ private `_FavoriteRow`) → `favorites/widgets/favorite_cards.dart`
- [x] `features/destination_detail/view/destination_detail_view.dart` (587 → 353) — extracted `DestinationDetailHeader`, `DestinationDetailBody`, `DestinationGettingThereSheet`, `DestinationAddToTripPill` into `destination_detail/widgets/`; booking/payment flow, URL launchers, info loading stay in the view State

---

## Extraction Rules (Follow These Every Time)

1. **One public widget per file.** Private helpers (`_Foo`) that are only used by that widget stay in the same file unless they exceed ~80 lines.
2. **Shared across 2+ widgets → move to `shared/` or `core/widgets/`.**
3. **File name matches the main class name.** `EventCard` → `event_card.dart`.
4. **Sections go in `widgets/sections/`.** Reusable sub-pieces go in `widgets/shared/`.
5. **Barrels: one optional per-feature barrel is allowed** (e.g. `home_content_sections.dart` re-exports `sections/*` + `shared/*`), but never a global `index.dart`. **See the Barrel Decision below — it must match what the home feature already does.**
6. **Do not change behavior.** Pure move/split — identical widget trees, styling, params. Verify with the gate below.
7. **MVVM must stay intact (the most important rule).** Extracted widgets are **View-layer only**:
   - They may receive data + callbacks via the constructor, **or** read the ViewModel via `context.read/watch<XViewModel>()` for display and to delegate events (this matches the existing codebase, e.g. `marketing_hero.dart`).
   - They must **never** contain business logic, data fetching, service/Supabase calls, or navigation rules. Those stay in the View/ViewModel. If a private widget currently holds such logic, lift it to the ViewModel during extraction — do not copy it into the new widget file.
8. **Consolidating duplicates (Phase 1): diff the variants first.** The unified widget (`VisitTextField`, `VisitChip`, `EmptyState`…) must be a **superset** — add params so every original call site renders/behaves identically. Never drop a variant's param, validation, or style.
9. **Naming collisions:** don't reuse Material names (`Badge`, `Chip`, `Card`). Prefix with `Visit`/`Home` (e.g. `HomeBadge`, `VisitChip`) — same lesson as the home refactor.
10. **Comment the intent, not the obvious.** Every file's public widget gets a short `///` doc comment stating what it is and where it's used. Add inline (`//`) comments **only where the *why* isn't clear from the code** — non-trivial logic, magic numbers, workarounds, platform/RTL quirks, ordering that matters. **Do NOT** add comments that just restate the code (`// build the column`, `// padding of 8`, `// return the widget`). Prefer a clear name over a comment. Keep existing meaningful comments when moving code; don't strip them.
11. **Separator headers when a file holds more than one unit.** If a file contains 2+ distinct things (e.g. a section + its private helper, or several buttons/cards), put a banner comment above each one so it's obvious where each begins and ends. Use a consistent style:
    ```dart
    // ─────────────────────────────────────────────────────────────
    // EventCard — the main bookable event tile
    // ─────────────────────────────────────────────────────────────
    class EventCard extends StatelessWidget { ... }

    // ─────────────────────────────────────────────────────────────
    // _DateRangeBadge — date pill shown on EventCard (private)
    // ─────────────────────────────────────────────────────────────
    class _DateRangeBadge extends StatelessWidget { ... }
    ```
    A file with a **single** widget does not need a separator (the file is the boundary).

## Verification Gate (run after EVERY file)
1. `flutter analyze lib/` → **must report 0 issues** (no broken imports, no `use_key_in_widget_constructors` — add `super.key` to every newly-public widget).
2. `dart format` the touched files.
3. Confirm the screen still renders identically (it's a pure move — no visual diff expected).
4. **Commit per file or per sub-section** so any regression is trivially revertible.

## Execution Strategy & Ordering
- **Do Phase 1 FIRST and serially.** It creates the shared `core/widgets/*` that later phases import; doing it first prevents re-extracting the same widget twice.
- **Ordering dependency:** Phase 1 edits `auth_screen.dart`, `auth_bottom_sheet.dart`, `add_business_screen.dart` — which are **also** Phase 3/4 targets. Finish the Phase 1 dedup in those files **before** splitting them, so two passes don't collide.
- **Phases 2–6 are mostly independent per feature** (different files) → safe to parallelize with one sub-agent per file. **Hard rule: never let two agents touch the same file at once.** Group all work for a single file into one agent.
- Sub-agents can't run `flutter analyze` in their sandbox — the orchestrator runs the Verification Gate after each agent and fixes leftovers (this is exactly how the home feature was done).
- Suggested sequence: **Phase 1 → home_view (finish the template) → biggest features (map, ai_trip) → remaining views → core app bar → models.**

## Barrel Decision — DECIDED: Choice A (per-feature barrels)
Every feature gets **exactly one shallow barrel** that re-exports its public widgets/sections,
and consuming Views import that single barrel (as `home` already does with
`home_content_sections.dart`). Rules:
- **One barrel per feature, never nested** (a barrel must not export another barrel) and
  **never a global `index.dart`**.
- **Only export what a screen actually composes.** Keep genuinely-internal helpers out of
  the barrel.
- New features mirror the home layout: `widgets/sections/*`, `widgets/shared/*`, and one
  feature barrel.

---

## File Count Summary

| Phase | Files to Create | Lines Saved (est.) |
|-------|-----------------|--------------------|
| 1 — Duplicates | 5 new core widgets | ~400 removed |
| 2 — Mega files | 8 new widget files | ~1,500 moved |
| 3 — Large files | 18 new widget files | ~3,000 moved |
| 4 — Medium files | 14 new widget files | ~1,500 moved |
| 5 — Data models | 16 new model files | ~350 moved |
| 6 — Remaining | ~6 new widget files | ~600 moved |
| **Total** | **~67 new files** | **~7,350 lines reorganized** |
