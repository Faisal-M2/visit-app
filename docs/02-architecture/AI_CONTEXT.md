# Visit Sharqia - AI Context

> **New here? Read [`docs/ONBOARDING.md`](../ONBOARDING.md) first** — it explains the
> whole project from scratch. This file is the deep architecture *reference*.
>
> **Freshness note (2026-06-14):** this reference is detailed but lags the code in a
> few places. Known deltas: the root widget is now `VisitSharqiaApp` and the app boots
> through `SplashView`; localization uses `easy_localization` with
> `assets/translations/en.json` + `ar.json` (not only the `mobile_copy` CMS); the AI
> **Concierge** was removed and replaced by the **Trip Builder** (`lib/features/trip/`)
> and **AI Trip agent** (`lib/features/ai_trip/`); and several features are not covered
> here yet (`events`, `city_about`, `camping`, `business`, `reviews`, `deals`,
> `content_list`, plus event ticketing). For the current feature list see
> [`docs/README.md`](../README.md) and [`docs/ONBOARDING.md`](../ONBOARDING.md).

## Identity
Flutter tourism app for iOS, Android, and web. Users browse Sharqia destinations and
event-style cards, sign in with Supabase Auth, book free or paid tickets, view QR
tickets, favorite destinations, and open a lightweight AI concierge. Staff users with
a ticket-scanner role get a focused scanner shell for validating visitor QR codes.

App name: `Visit Sharqia`
Package: `visit_app`
Dart SDK: `^3.9.2`

Note: the root app widget is still named `VisitAlUlaApp`; this is a legacy class
name only. User-facing labels use `Visit Sharqia`.

## Stack
| Concern | Library |
|---|---|
| State | `provider` ^6.1.5, ChangeNotifier MVVM |
| Backend/Auth | `supabase_flutter` ^2.12.0 |
| Cache | `hive` ^2.2.3, `hive_flutter` ^1.1.0 |
| Payments | `moyasar` ^3.0.1 |
| QR display | `qr_flutter` ^4.1.0 |
| QR scan | `mobile_scanner` ^6.0.0 |
| Loading UI | `shimmer` ^3.0.0 |
| Env | `flutter_dotenv` ^6.0.0 |
| External links | `url_launcher` ^6.3.1 |
| Sharing | `share_plus` ^10.1.4 |
| Map | `flutter_map` ^8.0.0, `latlong2` ^0.9.0 |
| Geolocation | `geolocator` ^13.0.0 |
| HTTP (map tiles) | `http` ^1.2.0 |

`shared_preferences` is also listed in `pubspec.yaml`, but the current app cache path
uses Hive.

## Secrets / Config
`.env` is a bundled Flutter asset and is gitignored.

Required local keys:
```
SUPABASE_URL
SUPABASE_ANON_KEY
```

Map / import keys (in `.env`):
```
GOOGLE_MAPS_API_KEY   # client Maps key used for Places Photo URLs (and the
                      # optional Google tiles). Restrict it (Places API + app
                      # domains); see docs/06-issues/APP_ISSUES.md ISS-026.
```
Tooling-only secrets used by `tools/import_google_places.mjs` and Management-API
upserts (must NOT ship in client builds — see ISS-027):
```
SUPABASE_SERVICE_ROLE_KEY
SUPABASE_ACCESS_TOKEN
```

Payment keys are compile-time Dart defines:
```
MOYASAR_PUBLISHABLE_KEY
MOYASAR_APPLE_PAY_MERCHANT_ID
MOYASAR_APPLE_PAY_LABEL
```

`MoyasarKeys.hasValidPublishableKey` guards checkout UI; the key must start with
`pk_`. `dart_defines.release.example.json` documents the release values. Web
deployments through Vercel inject these values in `scripts/vercel_build.sh`.

Supabase Edge Function secrets needed by `verify-moyasar-payment`:
```
SUPABASE_URL
SUPABASE_ANON_KEY or SUPABASE_PUBLISHABLE_KEY
SUPABASE_SERVICE_ROLE_KEY
MOYASAR_SECRET_KEY
MOYASAR_BASE_URL optional, defaults to https://api.moyasar.com
```

## Bootstrap
`lib/main.dart`
1. `WidgetsFlutterBinding.ensureInitialized()`
2. `dotenv.load(fileName: '.env')`
3. Validate `SUPABASE_URL` and `SUPABASE_ANON_KEY`
4. `Supabase.initialize(url, anonKey)`
5. `SupabaseService.isSupabaseInitialized = true`
6. `SupabaseService.instance.refreshExpiredSession()` refreshes a stale persisted
   session if one exists
7. `CacheService.instance.init()` opens Hive box `app_cache`
8. `FavoritesService.instance.init()` opens Hive box `favorites`
9. `runApp(const VisitAlUlaApp())`

`lib/app.dart`
- Registers root providers.
- Uses dark theme.
- Starts directly at `MainTabsView`.

`SplashView` still exists and shows `assets/logos/visit-sharqia-wordmark.png` for
2200 ms before pushing `MainTabsView`, but it is not currently wired as the root
`home`.

## Global Providers
Registered at the root in `app.dart`:
```
AuthViewModel
MainTabsViewModel
HomeViewModel
FavoritesViewModel
AiConciergeViewModel
TicketWalletViewModel
TicketScannerViewModel
```

`PaymentCheckoutViewModel` is created locally inside `MoyasarCheckoutView`.

## Architecture Pattern
`BaseViewModel extends ChangeNotifier` provides:
```
ViewState { idle, loading, success, error }
errorMessage
isLoading, hasError
setLoading(), setSuccess(), setError([msg]), setIdle(), onInit()
```

Views mostly use `context.watch<VM>()` and imperative `Navigator.push` /
`MaterialPageRoute`. There are no named routes.

## File Structure
```
lib/
  main.dart
  app.dart
  core/
    base/base_view_model.dart
    config/moyasar_keys.dart
    constants/app_colors.dart, app_constants.dart, sharqia_region.dart
    theme/app_theme.dart
    utils/color_parser.dart, icon_mapper.dart
    widgets/
  data/
    models/
    services/
  features/
    splash/
    main_tabs/
    home/
    auth/
    account/
    essentials/
    favorites/
    ai_concierge/
    destination_detail/
    payments/
    tickets/
    search/
    placeholder/
assets/
  images/
  icons/
  logos/
supabase/
  functions/verify-moyasar-payment/
  migrations/
web/
scripts/vercel_build.sh
vercel.json
```

`lib/features/tickets/view/ticket_scanner_role_view.dart` is the dedicated landing
surface for scanner-role accounts.

## Data Models
Core models are plain Dart classes with null-safe `fromJson` factories. JSON keys
from Supabase are snake_case.

```
Destination {
  id, slug, title, subtitle, summary, description, imageUrl,
  price, priceFrom, currencyCode, rating, bookingUrl?, websiteUrl?,
  openingHours: List<OpeningHours>
}

OpeningHours { day, time }

DestinationInfoItem {
  key, label, value, iconKey, sortOrder, actionLabel?, actionQuery?
}

Ticket {
  id, destinationId?, title, qrToken, status,
  validFrom?, validUntil?, redeemedAt?, createdAt?, imageUrl
}

TicketScanResult { status, ticketId?, title, ownerId?, scannedAt? }

PaymentCheckoutArgs {
  destination, amountHalalas, description, currencyCode, metadata
}

CategoryItem { id, slug, icon, label, color }
Promotion { id, slug, eyebrow, title, summary, ctaLabel, discountPercent?, accentColor?, ctaUrl? }
DiscoverItem
NavigationItem { routeKey, label, title, subtitle, icon }
HomeContent and nested Home* card/section models
HomeEventDetail projects HomeFeatureCard/HomeEventCard into a bookable detail page

MapPlace {
  id, slug, name, category (MapPlaceCategory), region, latitude, longitude,
  priceFrom, currencyCode, avgVisitMinutes, rating, userRatingCount,
  imageUrl?, address?, description, startsAt?, tags: List<String>
}
MapPlaceCategory enum { cafe, restaurant, hotel, event, attraction, other }
```

## Services
All app services are `instance` singletons with private constructors.

### SupabaseService
```
client -> SupabaseClient?
requireClient() -> SupabaseClient or StateError
currentUser -> User?
isAuthenticated -> bool
refreshExpiredSession()
```

### CacheService
Hive box: `app_cache`. Values are stored as JSON strings.
```
init()
saveData(key, Map)
saveList(key, List)
getData(key) -> Map?
getList(key) -> List?
clear(key)
clearAll()
```

### FavoritesService
Hive box: `favorites`. Stores destination IDs as string values keyed by
destination ID.
```
init()
favoriteIds -> List<String>
isFavorite(destinationId)
add(destinationId)
remove(destinationId)
toggle(destinationId)
```

### AuthService
Wrapper around Supabase Auth:
```
currentUser
isAuthenticated
authStateChanges
signInWithEmail(email, password)
signUpWithEmail(email, password, displayName?)
signOut()
sendPasswordResetEmail(email)
deleteAccount()
```

`deleteAccount()` attempts Supabase RPC `delete_user`, then signs out even if the
RPC is not deployed.

### VisitContentService
Supabase CMS tables plus Hive cache. Localized cache key format is
`baseKey:locale`.

| Method | Table | Cache base key |
|---|---|---|
| `getDestinations(locale)` | `mobile_destinations` | `visit_mobile_destinations` |
| `getDiscoverItems(locale)` | `mobile_discover` | `visit_mobile_discover` |
| `getCategories(locale)` | `mobile_categories` | `visit_mobile_categories` |
| `getNavigationItems(locale)` | `mobile_navigation` | `visit_mobile_navigation` |
| `getPromotions(locale)` | `mobile_promotions` | `visit_mobile_promotions` |
| `getOffers(locale)` | `mobile_offers` | `visit_mobile_offers` |
| `getCopy(locale)` | `mobile_copy` | `visit_mobile_copy` |
| `getDestinationInfoItems(destinationSlug, locale)` | `mobile_destination_info_items` | no cache |

Destination loading first tries `mobile_destinations`. If that fails, it falls
back to `destinations`, `destination_translations`, and `media_assets` with media
roles `hero`, `primary`, and `thumbnail`. Cached destination rows with empty
`image_url` are rejected so stale broken cards do not persist. Opening hours are
hydrated from `mobile_destinations.opening_hours` by slug where needed.

### MapPlacesService
Reads map places from the `mobile_map_places` table (Hive cache key
`visit_mobile_map_places:locale`, cache-first fallback on network failure). Singleton,
same pattern as `VisitContentService`. The table is seeded with ~600 real Eastern
Province places (cafes, restaurants, hotels, attractions, plus a few dummy events)
imported from Google Places via `tools/import_google_places.mjs`.

### GoogleTilesService
Builds a Google Map Tiles API tile URL (session token + key from `.env`). Present but
currently unused — `MapView` uses the dark CartoDB basemap.

### HomeContentRepository
`HomeContentRepository.getHomeContent(locale)` returns the composite home feed:
featured carousel, quick access circles and related events, sign-in CTA, promo
banner, discover cards, category buttons, What's New, Events for you, offers,
attractions, experiences, store products, utility links, What's On, social links,
and footer/rating content.

Current implementation is `MockHomeContentRepository`; widgets consume the
repository model so the feed can later be moved to backend content.

### TicketService
```
isAuthenticated
getMyTickets() -> SELECT mobile_tickets ORDER BY created_at DESC
getCachedTickets()
saveTicketDisplayOverride(ticketId, title, imageUrl)
createTicketForDestination(destinationId, title?)
  -> RPC create_ticket_for_destination(p_destination_id, p_title?)
refreshTicketQrToken(ticketId)
  -> RPC refresh_ticket_qr_token(p_ticket_id)
scanTicketQr(token)
  -> RPC scan_ticket_qr(p_token) -> TicketScanResult
```

Ticket cache key: `visit_mobile_tickets`.
Ticket display override cache key: `visit_ticket_display_overrides`.

Ticket loading applies local display overrides, hardcoded image mappings for selected
homepage ticket/destination combinations, and then hydrates missing images from
`mobile_destinations` or `media_assets`. This keeps event-style tickets showing the
event title/image even though the backend ticket belongs to a real destination.

### PaymentService
Payment verification is no longer a direct client-side ticket creation RPC.
`PaymentService.createTicketAfterMoyasarPayment(...)` invokes Supabase Edge
Function `verify-moyasar-payment` with the signed-in user's bearer token.

The function:
1. Verifies the user with Supabase Auth.
2. Fetches the payment from Moyasar using `MOYASAR_SECRET_KEY`.
3. Validates payment ID, paid/authorized status, amount, currency, and metadata
   destination ID.
4. Uses service role to call RPC `create_ticket_after_verified_moyasar_payment`.
5. Returns `{ ticketId }`.

Migration `20260523025219_secure_moyasar_payment_ticket_rpc.sql` revokes the old
direct payment RPC from public/anon/authenticated and grants the verified RPC to
`service_role`.

## ViewModels

### AuthViewModel
- Tracks `AuthMode { signIn, signUp }`, `successMessage`, password visibility.
- Subscribes to Supabase auth state changes and notifies listeners.
- Exposes current user email/display name.
- Exposes `isTicketScanner`, derived from Supabase app metadata role values
  `ticket_scanner`, `ticket-scanner`, or `scanner` in `role` or `roles`.
- Handles sign in, sign up, reset password, sign out, delete account.
- Maps common auth failures to friendly messages.

### MainTabsViewModel
State:
```
navigationItems, copy, currentIndex, selectedRegion, locale, pageController
```
- Default selected region: `SharqiaRegion.khobar`.
- `loadContent({force})` loads navigation and copy, cache-first.
- `refreshData()` force refreshes with 2 second debounce.
- `setRegion(region)` updates only local UI selection.
- `setLocale(locale)` clears nav/copy and refetches.
- `openRoute(routeKey)` resolves ticket aliases plus `essentials`, `profile`, and
  `account` aliases.
- Disposes the `PageController`.

### HomeViewModel
State:
```
destinations, discoverItems, categories, promotions, homeContent, copy, locale,
favoriteHomeCardIds, selectedRating, selectedQuickAccessId
```
- `loadContent({force})` parallel-fetches CMS content and `HomeContent`.
- Cache-first for CMS lists/copy.
- Falls back to mock `HomeContent` if CMS requests fail.
- `bookingDestinationFor(HomeEventDetail)` resolves `bookingDestinationSlug` to a
  real `Destination`, falling back to first destination.
- `detailDestinationFor(HomeEventDetail)` projects an event card onto the existing
  `DestinationDetailView` model while preserving a real destination ID for booking.
- Home card favorite state is separate from persisted destination favorites.

### FavoritesViewModel
- Loads favorite destination IDs from `FavoritesService`.
- Resolves IDs against cached destinations from `VisitContentService`.
- `toggle(destination)` persists the favorite and reloads the filtered list.
- `refresh()` is meant to be called after destination cache updates.

### MapViewModel
- Loads `MapPlace`s from `MapPlacesService` (cache-first, then network refresh).
- Holds filter state (categories, region, max budget, max time) and exposes
  `filteredPlaces`.
- Holds the trip selection (`selectedPlaceIds`) and exposes `selectedPlaces`,
  `selectedCount`, `tripBudget`, `tripMinutes` — the estimate is computed from the
  selected trip, not the filtered set.
- `locateUser()` resolves the device location via `geolocator` (permission flow +
  graceful errors).

### AiConciergeViewModel
- Starts with a static Visit Sharqia assistant greeting.
- `sendMessage(text)` calls Supabase RPC `ai_concierge_message(p_message, p_locale)`.
- Falls back to local rule-based answers using cached destinations if the RPC is not
  available.
- `setLocale(locale)` updates the locale used for future RPC calls.

### TicketWalletViewModel
State:
```
tickets, copy, locale, isCreating, isRefreshingQr
```
- `loadContent({force, bypassDebounce})` loads copy and, if authenticated, tickets.
- Cache-first for tickets/copy.
- `createTicket()` is a demo helper that books the first destination.
- `createTicketForDestination(destinationId, title?, imageUrl?)` creates a ticket
  through RPC, stores local display overrides, and reloads.
- `saveTicketDisplayOverride(ticketId, title, imageUrl)` persists local card display
  metadata for event-style paid tickets.
- `refreshQrToken(ticket)` refreshes token through RPC and reloads tickets.

### TicketScannerViewModel
- Loads copy from cache/network.
- `scanToken(token)` dedupes same token within 2 seconds.
- Calls `TicketService.scanTicketQr(token)`.
- `messageFor(result)` reads `ticket.status.<status>`.

### PaymentCheckoutViewModel
Created inside `MoyasarCheckoutView`.
- Loads payment copy with local fallback labels.
- Handles `PaymentResponse` statuses `paid` and `authorized`.
- On success calls `PaymentService.createTicketAfterMoyasarPayment(...)`.
- Stores ticket title/image display overrides after the Edge Function returns the
  ticket ID.
- Refreshes `TicketWalletViewModel` with `bypassDebounce: true`.
- Includes failure details such as Moyasar reference number and payment ID when present.

## Navigation / Tabs
`MainTabsView` is the main app shell after splash. It:
- Observes app lifecycle.
- Refreshes `MainTabsViewModel`, `HomeViewModel`, and `TicketWalletViewModel` if the
  app resumes after 5+ minutes in background.
- Builds a `PageView` and custom bottom nav from CMS navigation.

Bottom nav behavior:
- CMS routes `ai_concierge`, `ai-concierge`, and `concierge` are hidden. The `map`
  route is now active and renders `MapView`.
- Remaining CMS items are reversed so Home appears on the left.
- A local My Tickets nav item is appended if CMS does not provide
  `tickets`/`ticket`/`booking`/`my_tickets`/`my-tickets`.
- A local Profile nav item is appended if CMS does not provide
  `profile`/`essentials`/`account`.
- If the signed-in user is a ticket-scanner account, the normal tab shell is replaced
  with a single `TicketScannerRoleView` surface.

Page mapping:
```
home -> HomeView
map -> MapView
favorites / favourites -> FavoritesView
scanner -> TicketScannerRoleView
tickets / ticket / booking / my_tickets / my-tickets -> SafeArea(child: TicketWalletView())
essentials / profile / account -> SafeArea(child: EssentialsView())
unknown -> PlaceholderView
```

`TicketScannerView` is opened from `TicketScannerRoleView`.
`AccountView` exists as a pushed profile/account screen from the top app bar, not as the
current bottom-nav page.

## Top App Bar
`VisitTopAppBar` shows:
- `BrandMark`
- selected region button
- search
- language switcher
- AI concierge shortcut
- profile/account button

Region picker uses `SharqiaRegion`:
`dammam`, `khobar`, `dhahran`, `ahsa`, `jubail`, `qatif`, `hafar`,
`rasTanura`, `khafji`.

Language picker supports `en` and `ar` and calls:
```
MainTabsViewModel.setLocale(locale)
HomeViewModel.setLocale(locale)
TicketWalletViewModel.setLocale(locale)
```

## Main Screens

### SplashView
Black screen with `assets/logos/visit-sharqia-wordmark.png`, then navigates to
`MainTabsView`. The widget remains in the repo, but `MaterialApp.home` currently points
directly to `MainTabsView`.

### HomeView
Renders `HomeContent` sections:
featured carousel, quick access, related events, sign-in CTA, promo banner,
discover cards, category grid, event lists, offers, attractions, experiences,
store, utility links, What's On, social follow, and footer/rating.

Featured and event cards open `DestinationDetailView` via `HomeEventDetail`.
Prepared sections show a snack bar instead of real listing pages.

### DestinationDetailView
- Hero image and rating header.
- Favorite, share, search, and AI actions.
- Action pills for Getting There and Website.
- Loads destination info cards from `mobile_destination_info_items`.
- Booking sticky bar:
  - Guest users are sent through `AuthScreen.push(...)`.
  - `priceFrom <= 0` creates a free ticket directly and stores the current title/image
    as display overrides.
  - Paid tickets open `MoyasarCheckoutView`.
  - Successful bookings pop to root and open the `tickets` route.

### EssentialsView
Bottom-nav page for travel essentials:
- Important contacts: emergency 911, ambulance 997, civil defense 998, tourism 930.
- Useful tools: My Booking, Useful apps.
- Information: travel guides, phone/SIM info, weather links.

`My Booking` opens a detail scaffold containing `TicketWalletView`.
External resources use `url_launcher`.

### AccountView
Pushed from the top app bar.
- Guests see a sign-in/create-account prompt.
- Authenticated users see avatar/name/email, embedded `TicketWalletBody`, settings rows,
  sign out, and delete account.

### MapView
Interactive map of the Eastern Province (`lib/features/map/`). Renders places from the
`mobile_map_places` table on a dark `flutter_map` basemap (CartoDB dark tiles + a faint
app-colored tint overlay; camera constrained to the region, `minZoom` 8 to avoid the
world-render freeze). Features:
- Each place is its own marker: a tiny category-coloured dot when zoomed out, expanding
  into a full circle with the place photo when zoomed in (`_PlaceDotsLayer` self-culls to
  the viewport for performance). Photos come from the Google Places Photo endpoint stored
  in `image_url`.
- Tapping the top-left count pill opens `MapPlacesListSheet` (a Google-Maps-style list
  with two tabs: Results and Trip).
- Filters (`MapFilterSheet`): category, area, budget-per-place, time-per-place.
- Trip selection: users add/remove places ("Add to trip"); the bottom estimate bar shows
  the selected trip's place count, estimated budget, and time (NOT the filtered totals).
  Selected places get a gold ring + check badge.
- Crowd heatmap toggle (🔥): a custom `MapHeatmapLayer` painting a brand-magenta glow
  weighted by Google review count × a time-of-day curve (a popularity proxy, not live
  people).
- Per-place actions: "Uber" (deep link with dropoff pre-set, incl. `formatted_address`)
  and "Directions" (Google Maps directions URL). My-location button uses `geolocator`.
- Fully localized via the `map.*` keys in `en.json`/`ar.json`; region names reuse
  `regions.*`.

`GoogleTilesService` exists to fetch Google Map Tiles (Map Tiles API) but is currently
unused — the map intentionally uses the dark CartoDB basemap.

### FavoritesView
Shows persisted favorite destinations resolved from cached destination content.

### SearchView
Full-screen destination search. Filters cached `HomeViewModel.destinations` by title,
subtitle, and summary, then opens `DestinationDetailView`.

### TicketWalletView / TicketWalletBody
Shows ticket actions and ticket cards with QR codes.
- `TicketWalletView` owns a scroll view and header.
- `TicketWalletBody` is embeddable in Account.
- Ticket cards include a network image, status badge, validity row, and QR bottom sheet.
- The scanner is not exposed in the normal wallet UI; scanner-role users use
  `TicketScannerRoleView`.

### TicketScannerRoleView
Dedicated scanner landing surface for users whose Supabase app metadata identifies them
as scanner staff. It exposes a single Scan ticket action that pushes
`TicketScannerView`, plus sign out.

### TicketScannerView
Uses `mobile_scanner`.
- User starts/stops camera manually.
- On detection, scans token through Supabase RPC and shows accepted/not accepted dialog.
- Handles permission/unsupported/start failures with localized copy keys where present.

### MoyasarCheckoutView
Manual card checkout plus Apple Pay surface on web/iOS when merchant ID is configured.
Uses Moyasar `PaymentConfig`, `PaymentRequest`, and the internal
`ThreeDSWebView` for initiated 3DS card payments.

## Key Shared Widgets
| Widget | Purpose |
|---|---|
| `VisitTopAppBar` | Global app bar with brand, region, search, language, AI, profile |
| `AppBottomNavigationBar` | Dynamic bottom nav from `NavigationItem` |
| `NetworkImageFill` | Cover network image with visible fallback |
| `ShimmerLoading` / `Skeleton` | Generic skeleton loading UI |
| `CustomErrorWidget` | Error state with retry |
| `SectionTitle` | Shared section heading |
| `BrandMark` | Logo/brand mark for app bar |
| `AppBarIcon` | Circular app bar icon button |
| `FourPointStarClipper` | Visit-logo-shaped clipping path |

## Theme & Colors
Dark-only theme. Font: Arial.

Core colors:
```
background: #121212
surface: #1B1B1D
elevatedSurface: #18181A
border: #3A3A3F
primaryText: #FFFFFF
secondaryText: #B8B8C0
mutedText: #777781
fuchsia: #9A158F
gold: #D8A94E
blue: #17A8FF
```

Category colors:
```
blue #168CFF, pink #E933A8, green #19A974, orange #FF8A2A,
yellow #E8C04F, purple #735CFF, coral #FF5F6D, cyan #00B8D9
```

## CMS Copy System
UI copy is fetched from Supabase `mobile_copy` and cached by locale.
Access pattern:
```
viewModel.text('dot.notation.key') -> copy[key] ?? ''
```

Important keys used in code include:
```
app.title
brand.word
location.default
action.gettingThere
action.visitWebsite
detail.aiHint
detail.from
detail.bookNow
ticket.unavailable
ticket.empty
ticket.walletTitle
ticket.walletSummary
ticket.createDemo
ticket.scan
ticket.refreshQr
ticket.validUntil
ticket.scanTitle
ticket.scanSummary
ticket.startScanning
ticket.verifying
ticket.accepted
ticket.notAccepted
ticket.scanAgain
ticket.done
ticket.cancel
ticket.cameraPermissionDenied
ticket.scannerUnsupported
ticket.cameraStartFailed
ticket.status.<status_value>
payment.*
```

Several screens still contain hardcoded English fallback/UI strings.

## Supabase Backend Notes
Current checked-in backend files:
- `supabase/migrations/20260523025219_secure_moyasar_payment_ticket_rpc.sql`
- `supabase/migrations/20260523085114_destination_detail_info.sql`
- `supabase/migrations/20260526121349_ticket_custom_title.sql`
- `supabase/functions/verify-moyasar-payment/index.ts`
- seed SQL files: `seed.sql`, `seed_correct.sql`, `supabase_seed.sql`

`mobile_destination_info_items` is readable by anon/authenticated users and seeds
detail info rows for `khobar-corniche`.

`20260526121349_ticket_custom_title.sql` updates
`create_ticket_for_destination` to accept optional `p_title`; it falls back to the
English destination translation title or slug when the title is blank.

## Web Deployment
The repo includes Vercel support:
- `vercel.json`
- `scripts/vercel_build.sh`
- `web/` Flutter web files and icons

Vercel build:
1. Clones Flutter into `.vercel_flutter` if missing.
2. Enables web.
3. Writes `.env` from Vercel env vars.
4. Runs `flutter pub get`.
5. Builds web with `--release --base-href=/ --pwa-strategy=none`.
6. Passes Moyasar values as `--dart-define` when provided.

Vercel config disables caching for core Flutter web boot files and rewrites routes to
`index.html`.

## User Journey
```
Launch
  -> MainTabsView
  -> HomeView
  -> featured/event/destination card
  -> DestinationDetailView
  -> Book now
       guest -> AuthScreen
       free -> createTicketForDestination RPC
       paid -> MoyasarCheckoutView
            -> Moyasar payment / 3DS
            -> verify-moyasar-payment Edge Function
            -> create_ticket_after_verified_moyasar_payment RPC
  -> TicketWalletViewModel.refreshData(bypassDebounce: true)
  -> return to Tickets tab
  -> QR display

Scanner staff path
  -> Sign in with scanner metadata role
  -> MainTabsView renders TicketScannerRoleView
  -> Scan ticket
  -> TicketScannerView
```

## Known Gaps / TODOs
- `TicketWalletViewModel.createTicket()` still creates a demo ticket for
  `destinations.first`, although the current wallet UI does not expose that helper.
- Many Home sections are prepared shells and show a snack bar instead of real listing
  pages.
- `HomeContentRepository` is still mock/in-memory.
- `AiConciergeViewModel` needs backend RPC `ai_concierge_message` for real answers.
- Account settings rows for notifications, language, help, and privacy currently have
  empty handlers.
- Some screens still use hardcoded English instead of `mobile_copy`.
- `FavoritesViewModel` resolves favorites only from cached destinations; a cold cache can
  make favorites appear empty until home content is loaded.
- `SplashView` exists but is not currently wired as `MaterialApp.home`.
- `TicketScannerView` is reachable through the scanner-role surface, not the normal
  visitor wallet.
- AI concierge route is intentionally hidden from bottom nav (the `map` route is now
  active → `MapView`).
- Only the default Flutter widget test exists; no meaningful automated coverage.
- Security items for the map/Google key and the bundled service-role key are tracked in
  `docs/06-issues/APP_ISSUES.md` (ISS-026/027/028): the Google Maps key is shipped to clients and
  was briefly leaked to git history — mitigated by key restriction (decision: restrict,
  not rotate); the Supabase service-role key is bundled in `.env` and must be removed
  before any public release.

## Recent Changes

### 2026-06-06
- Added the **interactive map** feature (`lib/features/map/`): `MapView`, `MapViewModel`,
  `MapPlacesService`, `MapPlace`/`MapPlaceCategory`, and widgets
  (`map_category_style`, `map_filter_sheet`, `map_places_list_sheet`,
  `map_heatmap_layer`). Built on `flutter_map` + `latlong2`, with `geolocator` for
  user location and `http` for the (currently unused) Google tiles service.
- New Supabase table `mobile_map_places` (migration
  `20260605000000_map_places.sql`, later `ALTER`ed to add `user_rating_count`),
  seeded with ~600 real Eastern Province places imported from Google Places API via
  `tools/import_google_places.mjs`.
- Map capabilities: per-place dots that expand into photo circles on zoom; category /
  area / budget / time filters; a Google-Maps-style results+trip list; **trip
  selection** with a budget/time estimate based on selected places; a brand-magenta
  **crowd heatmap** (popularity × time-of-day proxy); per-place **Uber** and **Google
  Maps Directions** deep links; full English/Arabic localization under `map.*`.
- The `map` bottom-nav route is now active (was hidden).
- Added platform location permissions (Android manifest, iOS `Info.plist`).

### 2026-05-31
- Root app startup currently goes directly to `MainTabsView`; `SplashView` remains in
  the repo but is not wired as `MaterialApp.home`.
- Bootstrap now calls `SupabaseService.instance.refreshExpiredSession()` after
  Supabase initialization.
- Added scanner-role behavior: `AuthViewModel.isTicketScanner` checks Supabase app
  metadata, and scanner users get `TicketScannerRoleView` instead of the normal tab
  shell.
- Added a local My Tickets tab when CMS navigation does not provide one, plus ticket
  route aliases in tab opening.
- Ticket booking now passes event/destination title and image context into wallet
  display overrides so generated tickets can preserve event-style card presentation.
- Added `20260526121349_ticket_custom_title.sql`, updating
  `create_ticket_for_destination` to support optional custom ticket titles.

### 2026-05-26
- Added `SplashView` with the Visit Sharqia wordmark asset.
- Added Vercel web deployment support through `vercel.json` and
  `scripts/vercel_build.sh`.
- Added `FavoritesService` backed by a dedicated Hive `favorites` box and initialized it
  during bootstrap.
- Added `SharqiaRegion` and a top-app-bar region picker with English and Arabic labels.
- Updated top app bar profile behavior: guests open auth, authenticated users open the
  pushed `AccountView`.
- Added `EssentialsView` as the bottom-nav profile/essentials surface with contact,
  booking, useful app, guide, phone, and weather links.
- Payment ticket creation now goes through Supabase Edge Function
  `verify-moyasar-payment`, which verifies the payment with Moyasar using a secret key
  before calling the service-role-only ticket RPC.
- Added migration for `mobile_destination_info_items` and destination detail info cards.
- `MoyasarCheckoutView` now includes manual card form validation, 3DS webview handling,
  Apple Pay availability handling, and richer payment failure messages.
- `PaymentCheckoutViewModel` refreshes ticket wallet with `bypassDebounce: true` after
  successful payment.
- Main tabs now hide CMS `map` and AI-concierge route keys from the bottom nav, reverse
  display order so Home appears on the left, and inject a local Profile item if CMS does
  not send one.

### 2026-05-23
- Fixed destination/event detail opening hours: `VisitContentService` hydrates missing
  destination hours from `mobile_destinations.opening_hours` by slug where available.
- Completed booking flow from event tap through the existing detail page.
- Restored featured/event card taps to `DestinationDetailView`.
- Tightened Home Page vertical spacing.
- Rebuilt Home Page around `HomeContent`, `HomeContentRepository`, and reusable section
  widgets.
- Added event detail placeholder navigation from featured/event cards, home-card favorite
  toggling, prepared View all actions, and footer rating selection.
- Changed default selected city to Khobar and kept the bottom navigation label as
  Essentials.
- Renamed app-facing constants and platform labels from Visit Al Ula to Visit Sharqia.
- Improved `NetworkImageFill` resilience and destination image cache invalidation.
- Destination fallback now accepts media roles `hero`, `primary`, and `thumbnail`.

### 2026-05-22
- Initialized Git repository and linked GitHub remote
  `https://github.com/RayanAImn/visit-app.git`.
- Expanded `.gitignore` for Flutter/Dart, local env, Supabase local state, Android/iOS
  local artifacts, and editor config.
- Added asset folders and registered them in `pubspec.yaml`.
- App bar brand mark uses `assets/logos/visit-logo-black-1080.png` clipped by
  `FourPointStarClipper`.
- Discover image masks use the Visit logo/cross silhouette.
- Fixed authenticated greeting, auth close behavior, language refetch, top-left location
  button layout, and city chooser overflow.
