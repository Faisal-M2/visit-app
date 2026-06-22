# Visit Sharqia App Issues Register

**Last updated:** 2026-06-06  
**Purpose:** Working backlog of current app issues, product gaps, and implementation risks to resolve later.

Severity convention:
- **Critical:** Blocks core launch, security, payment, account, or ticket validation.
- **High:** Breaks or weakens an important user journey.
- **Medium:** Important product completeness, maintainability, or quality issue.
- **Low:** Nice-to-have, polish, or strategic feature not needed for the immediate app.

Status convention:
- **Open:** Not fixed.
- **Partial:** Some implementation exists, but the user journey is incomplete.
- **Needs Verification:** Code exists, but deployment/backend/configuration must be confirmed.

## ISS-001: Splash screen exists but is not wired as app entry

**Severity:** Low  
**Status:** Open  
**Area:** Startup / Branding  
**Related requirements:** FR-002, FR-003  
**Evidence:** `lib/app.dart` uses `home: const MainTabsView()`. `lib/features/splash/view/splash_view.dart` exists but is not used as root.

**Description:**  
The app has a branded `SplashView`, but the current app starts directly at `MainTabsView`. If the intended experience is to show the Visit Sharqia wordmark before the main app, this is not currently happening.

**Impact:**  
Users do not see the branded splash experience. Documentation and requirements may be confusing because the splash widget exists but is not active.

**Suggested fix:**  
Decide whether the splash screen is still desired. If yes, change `MaterialApp.home` to `const SplashView()`. If no, remove or archive the unused splash screen and update requirements accordingly.

**Acceptance criteria:**  
The app startup behavior is intentional and documented. Either the splash screen appears before `MainTabsView`, or the unused splash code is removed from the active scope.

## ISS-002: Opening hours are hydrated in data but not displayed in destination detail

**Severity:** Medium  
**Status:** Partial  
**Area:** Destination Detail  
**Related requirements:** FR-021, FR-022  
**Evidence:** `VisitContentService._applyOpeningHoursFallback()` fills `Destination.openingHours`, and `OpeningHoursRow` exists in `lib/features/destination_detail/widgets/opening_hours_row.dart`, but no destination detail screen currently renders `OpeningHoursRow`.

**Description:**  
Opening-hours hydration works at the data layer, but the user does not currently see those hours on the destination detail page.

**Impact:**  
Destination detail pages miss useful operating-hour information even when the data is available.

**Suggested fix:**  
Render `destination.openingHours` inside `DestinationDetailView`, likely near `DestinationInfoSection` or before the booking sticky bar content.

**Acceptance criteria:**  
When a destination has opening hours, the detail page displays all hours in a readable section. When no hours exist, the UI either hides the section or shows a clear fallback.

## ISS-003: Home content repository is still mock/in-memory

**Severity:** High  
**Status:** Open  
**Area:** Home / CMS  
**Related requirements:** FR-015, FR-016, DR-001  
**Evidence:** `HomeViewModel` defaults to `const MockHomeContentRepository()`. `lib/data/services/home_content_repository.dart` contains hardcoded home feed data.

**Description:**  
The home screen depends on a mock repository for many rich content sections. This means a large part of the home experience cannot be managed through Supabase CMS yet.

**Impact:**  
Content teams cannot update many homepage sections without code changes. Production content may become stale or inconsistent with CMS records.

**Suggested fix:**  
Create a backend-backed `HomeContentRepository` that reads the full home feed from Supabase tables or a structured CMS endpoint. Keep mock content only for local fallback or tests.

**Acceptance criteria:**  
Production home sections load from backend-managed content, and changing backend content updates the app without a Flutter release.

## ISS-004: Many home section actions are placeholders

**Severity:** High  
**Status:** Open  
**Area:** Home Navigation  
**Related requirements:** FR-017  
**Evidence:** `HomeView` calls `_showPreparedMessage(...)` for multiple sections. `HomeContentRepository` defines `preparedActionMessage: 'This listing page is prepared for future navigation.'`

**Description:**  
Many "View all", category, utility, and listing actions show a snack bar instead of opening real pages.

**Impact:**  
The home screen looks feature-rich but several user paths stop immediately. This weakens the discovery experience.

**Suggested fix:**  
Prioritize the most important listing pages: events, offers, attractions, experiences, store, and travel guides. Replace snack bars with real routes.

**Acceptance criteria:**  
Each visible home action either opens a real destination/listing/detail page or is hidden until implemented.

## ISS-005: AI concierge backend RPC may be missing

**Severity:** High  
**Status:** Open  
**Area:** AI Concierge  
**Related requirements:** FR-054, FR-055, FR-056  
**Evidence:** `AiConciergeViewModel.sendMessage()` calls Supabase RPC `ai_concierge_message(p_message, p_locale)`. No matching migration or function is present in the checked-in backend files.

**Description:**  
The app has an AI concierge UI and local fallback logic, but the production RPC required for real answers is not included in the repo.

**Impact:**  
Users may only receive local rule-based answers, not a true AI concierge experience.

**Suggested fix:**  
Implement and deploy `ai_concierge_message` in Supabase. Define prompt rules, destination context access, locale support, rate limits, and safe fallback behavior.

**Acceptance criteria:**  
Sending a message returns a real backend-generated concierge response in English and Arabic, and fallback logic only runs when the RPC is unavailable.

## ISS-006: Account settings rows have empty handlers

**Severity:** Medium  
**Status:** Open  
**Area:** Account  
**Related requirements:** FR-034, FR-035  
**Evidence:** `AccountView` settings rows for Notifications, Language, Help & Support, and Privacy Policy use `onTap: () {}`.

**Description:**  
The settings rows are visible but do nothing.

**Impact:**  
Users may think the app is broken or unfinished when tapping settings.

**Suggested fix:**  
Wire each row to a real action. Language can open the existing language picker, Help can open support contact or page, Privacy can open a URL or in-app page, and Notifications can open preferences or explain unavailable status.

**Acceptance criteria:**  
Every visible account settings row performs a meaningful action or is removed until available.

## ISS-007: Localization is incomplete and many strings are hardcoded English

**Severity:** High  
**Status:** Partial  
**Area:** Localization / Accessibility  
**Related requirements:** FR-013, FR-014, NFR-009  
**Evidence:** Multiple screens contain literal English strings, including Account, Ticket Scanner Role, Destination Detail snack bars, Auth prompts, Essentials, and Payment fallback copy.

**Description:**  
The app supports English and Arabic CMS copy loading, but many UI strings are still hardcoded in English.

**Impact:**  
Arabic users will see mixed-language UI. Some screens may not meet bilingual launch expectations.

**Suggested fix:**  
Move user-facing strings into `mobile_copy` or local localization resources. Add Arabic values and test layout in Arabic.

**Acceptance criteria:**  
All primary user journeys are fully localized in English and Arabic, with no visible hardcoded English in Arabic mode.

## ISS-008: Ticket wallet demo creation helper remains in ViewModel

**Severity:** Low  
**Status:** Open  
**Area:** Tickets / Code Hygiene  
**Related requirements:** FR-037, FR-045  
**Evidence:** `TicketWalletViewModel.createTicket()` still books `destinations.first`.

**Description:**  
A demo helper remains in the ticket wallet viewmodel. The current wallet UI does not expose it, but the method is still available.

**Impact:**  
Future UI changes could accidentally expose demo behavior that creates tickets for the wrong destination.

**Suggested fix:**  
Remove the demo helper or rename it clearly as test-only. Keep only destination-specific ticket creation for production flows.

**Acceptance criteria:**  
No production viewmodel method creates a ticket for the first destination without explicit user-selected destination context.

## ISS-009: Favorites can appear empty on cold cache

**Severity:** Medium  
**Status:** Open  
**Area:** Favorites / Cache  
**Related requirements:** FR-028, NFR-003  
**Evidence:** Documentation notes `FavoritesViewModel` resolves favorite IDs only against cached destinations.

**Description:**  
Favorite IDs are stored locally, but FavoritesView depends on cached destination content to render cards. If destination cache is cold or cleared, favorites may appear empty until home content loads.

**Impact:**  
Users may think their favorites were lost.

**Suggested fix:**  
When favorite IDs exist but destination cache is empty, fetch destinations before rendering the empty state. Consider storing a minimal favorite destination snapshot with title and image.

**Acceptance criteria:**  
FavoritesView reliably displays saved favorites after fresh app install/session when favorite IDs exist and network is available.

## ISS-010: Account deletion depends on missing or unverified backend RPC

**Severity:** High  
**Status:** Needs Verification  
**Area:** Account / Backend  
**Related requirements:** FR-032  
**Evidence:** `AuthService.deleteAccount()` calls RPC `delete_user`; no matching checked-in migration was found in the repo scan.

**Description:**  
The app attempts account deletion through `delete_user`, then signs out even if the RPC is not deployed.

**Impact:**  
Users may see successful sign-out but their account may not actually be deleted.

**Suggested fix:**  
Add and deploy a secure `delete_user` RPC or Edge Function using service-role permissions. Return clear success/failure to the client.

**Acceptance criteria:**  
Deleting an account removes the Supabase auth user and associated user data according to policy, and the app only shows deletion success after backend confirmation.

## ISS-011: Ticket scanner access appears client-gated only

**Severity:** Critical  
**Status:** Needs Verification  
**Area:** Ticket Scanner / Security  
**Related requirements:** FR-050, FR-051, SEC-005  
**Evidence:** Client checks scanner role through `AuthViewModel.isTicketScanner`. The scanner calls RPC `scan_ticket_qr`, but checked-in migrations do not show the RPC authorization policy.

**Description:**  
The UI restricts scanner screens to scanner-role users, but backend authorization for `scan_ticket_qr` must be confirmed. Client-side gating alone is not enough for ticket validation security.

**Impact:**  
If backend RPC permissions are too broad, authenticated users may be able to scan or redeem tickets outside staff roles.

**Suggested fix:**  
Audit and enforce scanner authorization inside the `scan_ticket_qr` RPC or related RLS/policies. The backend should validate the caller role independently of the Flutter UI.

**Acceptance criteria:**  
Only users with approved scanner role metadata can successfully call `scan_ticket_qr`; all other users receive an authorization error.

## ISS-012: Ticket image mapping includes hardcoded destination/title cases

**Severity:** Medium  
**Status:** Open  
**Area:** Tickets / Data Quality  
**Related requirements:** FR-048, FR-049  
**Evidence:** `TicketService._homePageImageForTicket()` contains hardcoded destination IDs and title checks for Khobar, Ahsa/Oasis, and Hegra.

**Description:**  
Ticket images are partly corrected through hardcoded mappings. This is brittle and will not scale to new events or destinations.

**Impact:**  
New tickets may show incorrect or blank images unless code is updated.

**Suggested fix:**  
Store event/ticket display image metadata in the ticket record, booking metadata, or a backend ticket view. Remove hardcoded client mappings once backend data is reliable.

**Acceptance criteria:**  
Ticket card images come from backend ticket/destination/event data without hardcoded client-specific destination IDs.

## ISS-013: Destination detail info items are not cached

**Severity:** Medium  
**Status:** Open  
**Area:** Destination Detail / Offline Resilience  
**Related requirements:** FR-023, NFR-003  
**Evidence:** `VisitContentService.getDestinationInfoItems()` queries `mobile_destination_info_items`; documentation notes no cache.

**Description:**  
Destination detail info cards depend on a live Supabase query every time.

**Impact:**  
Detail info may disappear or fail when network is unavailable, even if the destination itself is cached.

**Suggested fix:**  
Cache destination info items by locale and destination slug.

**Acceptance criteria:**  
Previously loaded destination info cards remain visible when offline or when the detail info request fails.

## ISS-014: Payment and ticket flows lack meaningful automated tests

**Severity:** Critical  
**Status:** Open  
**Area:** Testing / Payments / Tickets  
**Related requirements:** NFR-008, FR-037, FR-039, FR-041, FR-051  
**Evidence:** `test/widget_test.dart` only verifies that the app shell renders.

**Description:**  
Core flows such as booking, payment verification handling, wallet refresh, ticket display overrides, scanner role routing, and scanner RPC handling do not have meaningful automated test coverage.

**Impact:**  
High-risk flows can regress without detection, especially payment and ticket validation.

**Suggested fix:**  
Add viewmodel/service tests with mocked services for Auth, Ticket, Payment, Home, and Scanner flows. Add widget tests for route-level behavior where feasible.

**Acceptance criteria:**  
Automated tests cover free booking, paid payment success/failure, scanner role routing, QR refresh, favorites, locale switching, and account actions.

## ISS-015: Existing widget test depends on local .env and live Supabase initialization

**Severity:** Medium  
**Status:** Open  
**Area:** Testing  
**Related requirements:** NFR-008  
**Evidence:** `test/widget_test.dart` loads `.env` and calls `Supabase.initialize(...)`.

**Description:**  
The only widget test depends on local environment configuration. This can make tests fragile in CI or on another developer machine.

**Impact:**  
Tests may fail for missing local `.env` or invalid Supabase config before they test the Flutter UI.

**Suggested fix:**  
Use mock configuration for tests or dependency-inject Supabase-facing services. Avoid requiring real secrets for basic widget tests.

**Acceptance criteria:**  
`flutter test` can run in CI without a real `.env` file or network-dependent Supabase setup.

## ISS-016: Apple Pay support depends on configuration and deployment verification

**Severity:** Medium  
**Status:** Needs Verification  
**Area:** Payments  
**Related requirements:** FR-043  
**Evidence:** Moyasar keys are read from Dart defines or env fallback. `web/well-known/apple-developer-merchantid-domain-association.txt` exists.

**Description:**  
Apple Pay surfaces are implemented conditionally, but real Apple Pay operation depends on merchant ID, domain association, iOS entitlement, and Moyasar configuration.

**Impact:**  
Apple Pay may appear unavailable or fail in production if configuration is incomplete.

**Suggested fix:**  
Verify Apple Pay in web and iOS release environments with real merchant settings.

**Acceptance criteria:**  
Apple Pay availability and successful test payments are confirmed on supported iOS/web environments.

## ISS-017: Web deployment support exists but live deployed state is unknown

**Severity:** Medium  
**Status:** Needs Verification  
**Area:** Deployment  
**Related requirements:** NFR-006, NFR-007  
**Evidence:** `vercel.json` and `scripts/vercel_build.sh` exist, but no deployment verification output is recorded in repo context.

**Description:**  
The repo supports Vercel deployment, but there is no confirmed status that the current app version is deployed and working.

**Impact:**  
Stakeholders may assume web is live while only build support exists.

**Suggested fix:**  
Run and document a deployment verification checklist: env vars, Flutter web build, route rewrites, Moyasar defines, Supabase connectivity, and Apple Pay domain association.

**Acceptance criteria:**  
Current commit is deployed to the expected web URL and smoke-tested for home, auth, booking, payment config guard, and tickets.

## ISS-018: Several commercial/product features are planned but not implemented

**Severity:** Medium  
**Status:** Open  
**Area:** Product Scope  
**Related requirements:** BR-003, BR-004, FR-061, FR-062, FR-063, FR-064, OPS-003  
**Evidence:** Requirements and strategic context include Visit Card, provider onboarding, creator collaborations, city quests, Visit TV, and reporting dashboard. Current app files do not include implemented workflows for these features.

**Description:**  
The pitch deck scope is broader than the current app implementation.

**Impact:**  
Commercial and engagement expectations may not match the current app deliverable.

**Suggested fix:**  
Separate MVP scope from future roadmap. Create epics for each missing product capability and define dependencies, owner, and launch phase.

**Acceptance criteria:**  
Each planned feature is either implemented, explicitly deferred, or removed from MVP launch materials.

## ISS-019: Provider and content approval workflows are not implemented in app tooling

**Severity:** High  
**Status:** Open  
**Area:** Operations / CMS Governance  
**Related requirements:** BR-003, FR-060, OPS-004  
**Evidence:** Governance workflow is documented in `visit_context.md`, but no provider/admin/content approval UI or workflow code exists in the current Flutter app.

**Description:**  
The strategic content approval workflow is not represented in app or admin tooling in this repo.

**Impact:**  
Manual processes may be required to prevent unapproved content, providers, or marketing content from going live.

**Suggested fix:**  
Implement approval states in CMS tables and admin tooling, or document the external system that owns this workflow.

**Acceptance criteria:**  
Content/provider records cannot be published until approval states are complete and auditable.

## ISS-020: CMS copy and requirements traceability files are not automatically synced to Notion

**Severity:** Low  
**Status:** Open  
**Area:** Documentation / Requirements Management  
**Related requirements:** None  
**Evidence:** `requirements.csv`, `feature_requirements_map.csv`, and `user_feature_requirements_map.csv` are local CSV files.

**Description:**  
The CSV files can be imported into Notion manually, but there is no live sync or upsert automation.

**Impact:**  
Notion can drift from repo files if updates are made in one place only.

**Suggested fix:**  
Add a Notion API sync script that upserts rows by stable IDs such as `RequirementID`, `FeatureID`, and `UserFeatureID`.

**Acceptance criteria:**  
Running a documented sync command updates Notion databases without creating duplicate rows.

## ISS-021: Unknown bottom-nav routes fall back to placeholder pages

**Severity:** Medium  
**Status:** Open  
**Area:** Navigation / CMS Governance  
**Related requirements:** FR-009, NFR-004  
**Evidence:** `MainTabsView._buildPages()` maps unknown route keys to `_NavPlaceholder`.

**Description:**  
If CMS sends a route key that the app does not recognize, the user sees a placeholder page.

**Impact:**  
CMS changes can introduce visible placeholder screens in production.

**Suggested fix:**  
Validate CMS navigation route keys before publishing, and consider hiding unknown routes instead of showing placeholders in production.

**Acceptance criteria:**  
Production users never see placeholder nav pages caused by unsupported CMS route keys.

## ISS-022: Some critical backend functions are not fully represented in migrations

**Severity:** High  
**Status:** Needs Verification  
**Area:** Backend / Deployment  
**Related requirements:** FR-032, FR-047, FR-051, FR-055  
**Evidence:** App calls RPCs including `delete_user`, `refresh_ticket_qr_token`, `scan_ticket_qr`, and `ai_concierge_message`; only some backend migrations are checked in.

**Description:**  
The app depends on backend functions that may exist in the live Supabase project but are not all represented in the repo.

**Impact:**  
New environments may not work from repo migrations alone. Production behavior may be hard to reproduce.

**Suggested fix:**  
Export or recreate all required Supabase migrations/functions in source control. Add a backend setup checklist.

**Acceptance criteria:**  
A fresh Supabase environment can be created from checked-in migrations/functions and support all app flows.

## ISS-023: Hardcoded external image URLs remain in home mock content

**Severity:** Medium  
**Status:** Open  
**Area:** Content / Reliability  
**Related requirements:** FR-015, FR-016  
**Evidence:** `MockHomeContentRepository` uses several Unsplash and Supabase storage URLs directly.

**Description:**  
Hardcoded external image URLs are used in mock home content.

**Impact:**  
Images may break, load slowly, or conflict with official destination media policy.

**Suggested fix:**  
Move image references to CMS-managed media assets or app-owned storage. Add fallback images for missing media.

**Acceptance criteria:**  
Home media comes from approved CMS/media sources, and every image slot has a reliable fallback.

## ISS-024: Normal visitor wallet no longer exposes scanning, but documentation and older requirements may imply scanning is general

**Severity:** Low  
**Status:** Open  
**Area:** Requirements / UX Clarity  
**Related requirements:** FR-050, FR-051  
**Evidence:** Current implementation exposes scanner through `TicketScannerRoleView`; earlier wording described users scanning ticket QR codes generally.

**Description:**  
The scanner is a staff operation feature, not a normal visitor wallet feature. Some wording in older documents can be read as visitor-facing scanning.

**Impact:**  
Stakeholders may misunderstand who can scan tickets.

**Suggested fix:**  
Keep requirements and user-facing feature maps explicit: visitors display QR codes; scanner staff scan and validate QR codes.

**Acceptance criteria:**  
All product documents use consistent role language for visitor ticket display versus staff ticket scanning.

## ISS-025: Home page loads many sections as one parallel batch

**Severity:** Medium  
**Status:** Open  
**Area:** Home / Performance / Scalability  
**Related requirements:** NFR-003, NFR-004  
**Evidence:** `HomeViewModel.loadContent()` uses one `Future.wait(...)` call to load destinations, discover items, categories, promotions, copy, and home content together.

**Description:**  
The current home screen loads several datasets at the same time. This is acceptable for the current app size because the requests run in parallel, but it can become a performance issue as the home page grows. If more sections, larger lists, recommendations, offers, events, or personalized content are added to the same batch, the user may wait longer before the home screen feels ready.

**Impact:**  
The first home load can become slower and more fragile. A slow or failing lower-priority section may delay the overall home state, even though the user mainly needs the first visible screen quickly.

**Suggested fix:**  
Split home loading into progressive sections. Load critical above-the-fold content first, such as copy, hero/featured destinations, and navigation. Then load lower-priority sections like discover, categories, promotions, offers, events, and recommendations independently. Keep using cached Hive data first, then refresh sections in the background. Add limits or pagination for large lists.

**Acceptance criteria:**  
The home screen can render its first visible content quickly without waiting for every home section. Lower sections show their own loading, cached, empty, or error states independently. Large home datasets are limited or paginated so future content growth does not block initial rendering.

## ISS-026: Google Maps API key exposed (git history + shipped to clients)

**Severity:** High  
**Status:** Open  
**Area:** Security / Maps / Secrets  
**Related requirements:** NFR (security)  
**Evidence:** Commit `fd30151` committed `tools/_b*.json` and `tools/places_data.json` containing the key in Places Photo URLs; GitHub secret scanning flagged it. The key is also read from the bundled `.env` (`GOOGLE_MAPS_API_KEY`) and embedded in every `mobile_map_places.image_url`, so it ships to clients (on web it is downloadable from the asset bundle).

**Description:**  
The Google Maps/Places API key is exposed in two ways: (1) it was pushed to git history, and (2) it is a *client* key that is shipped to users by design (in the app bundle and in photo URLs). The leaked temp files were removed and gitignored (commit `333a1b6`), but the key remains in history and in shipped builds.

**Impact:**  
A client key is inherently public, so secrecy is not the protection model. Rotating and re-shipping the same way gains nothing. Unrestricted, the key could be abused to run up Places/Maps billing from any origin.

**Suggested fix (decision: restrict, do not rotate):**  
- **Application restriction → Websites (HTTP referrers):** add this app and any other app sharing the key — `visitapp.sa/*`, `*.visitapp.sa/*`, plus the other app's domains, plus dev origins (`localhost/*`, `*.vercel.app/*`) as needed.
- **API restriction:** restrict to the *union of APIs actually used* across the apps sharing the key (not "all APIs"). Referrers can be spoofed, so this is the defense-in-depth layer.
- **Budget/quota cap:** small daily quota + billing budget alert as a backstop against referrer spoofing.
- Referrer restriction is **web-only**; iOS/Android need their own platform-restricted keys (see ISS-028). 
- Optional cleanup: rewrite git history to purge the blobs (force-push) and dismiss the GitHub alert.

**Acceptance criteria:**  
The key is restricted to the app domains + used APIs, has a budget cap, and cannot be used from other origins. Decision to skip rotation is documented. (Deferred: app is not yet published, so live-abuse risk is low for now.)

## ISS-027: Supabase service-role key is bundled in the app (.env shipped as asset)

**Severity:** Critical  
**Status:** Open  
**Area:** Security / Backend / Secrets  
**Related requirements:** NFR (security)  
**Evidence:** `pubspec.yaml` lists `.env` under `flutter: assets:`, and `.env` contains `SUPABASE_SERVICE_ROLE_KEY` (and `SUPABASE_ACCESS_TOKEN`). Flutter bundles assets into the build; on web the `.env` asset is publicly downloadable.

**Description:**  
The Supabase service-role key bypasses all Row Level Security. Shipping it inside the app (especially web, where it is trivially downloadable) would let anyone read/write the entire database.

**Impact:**  
Full database compromise if a build is released. This is the most serious item here.

**Suggested fix:**  
Remove `SUPABASE_SERVICE_ROLE_KEY` and `SUPABASE_ACCESS_TOKEN` from the bundled `.env`. The app should only ever use the **anon** key (`SUPABASE_ANON_KEY`) at runtime, with RLS enforcing access. Keep service-role/PAT only in server-side tooling environments (never in `flutter: assets`). Consider not bundling `.env` at all — inject runtime config via `--dart-define` for the few public values needed.

**Acceptance criteria:**  
No service-role key or personal access token is present in any shipped build (verify the web build output). The app authenticates with the anon key only.

## ISS-028: Place photo URLs embed the Maps key; no proxy; web-only restriction breaks mobile

**Severity:** Medium  
**Status:** Open  
**Area:** Security / Maps / Architecture  
**Related requirements:** NFR (security, maintainability)  
**Evidence:** `tools/import_google_places.mjs` builds `image_url` as `https://places.googleapis.com/v1/{photo}/media?...&key=<KEY>`; these URLs are stored in `mobile_map_places.image_url` and rendered by the map markers/sheets.

**Description:**  
Photos are shown by hot-linking the Places Photo media endpoint with the key in the URL, so the key must ship to clients. A single key supports only one application-restriction type, so a domain (referrer) restriction protects web but blocks iOS/Android, and vice-versa.

**Impact:**  
Forces the key to be public, complicates multi-platform restriction (needs separate per-platform keys), and ties stored data to a specific key (rotating/replacing the key breaks all stored `image_url`s — fixable with a single SQL `replace()` over `image_url`).

**Suggested fix (the "do it right" option):**  
Add a small **photo proxy** (Supabase Edge Function) that holds a secret server-side key and returns the image; store proxy URLs in `image_url` instead of Google URLs. Then no Maps key ships to clients, photos work on all platforms, and the in-app key can be locked down or removed. Alternatively, issue separate Android/iOS/web-restricted keys.

**Acceptance criteria:**  
Place photos load on web, iOS, and Android without shipping a Maps key in client URLs (or with correctly per-platform-restricted keys). Replacing the key does not require re-importing place data.

## ISS-029 — Migrate the remaining Home content off bundled JSON

- **Area:** Content / CMS (`MockHomeContentRepository`, `mobile_*` tables)
- **Severity:** Medium (product/ops — not a crash)
- **Raised:** 2026-06-20

**Problem.** As of 2026-06-20, **offers** are the only Home content moved to Supabase
(new `offers` / `offer_translations` tables + `mobile_offers` view, read via
`VisitContentService.getOffers`). The rest of the Home feed still ships inside the app
bundle through `MockHomeContentRepository` (`assets/translations/{en,ar}.json` →
`homeContent.*`), so it **cannot be updated over-the-air** — any copy/content change needs
a new app release.

**Sections still JSON-backed:** featured carousel, quick-access items, promo-banner copy,
discover cards, category buttons, attractions, experiences, store products + store
subtitle/payment link, utility links, What's On, social links, footer, and the home text
labels.

**Proposed fix.** Migrate each section the same way offers were done — a normalized base
table + `*_translations` + a `mobile_*` view (RLS public-read), a `VisitContentService`
loader (cache-first), and a matching admin CMS form in the Next.js admin repo. Retire
`MockHomeContentRepository` only once every section it serves has a backend source (keep it
as a fallback until then). Track sub-tasks per section.

**References.** Pattern to copy: `supabase/migrations/20260620100000_create_offers.sql`,
`VisitContentService.getOffers`, and the offers migration plan.
