# Visit Sharqia — AI Context

## Identity
Flutter tourism app (iOS/Android). Users browse destinations, buy tickets (Moyasar), view QR wallet, scan tickets.
App name: `Visit Sharqia` | Package: `visit_app` | Dart SDK: ^3.9.2

## Stack
| Concern | Library |
|---|---|
| State | `provider` ^6.1.5 — ChangeNotifier MVVM |
| Backend | `supabase_flutter` ^2.12.0 |
| Cache | `hive` / `hive_flutter` ^2.2.3 |
| Payments | `moyasar` ^3.0.1 |
| QR display | `qr_flutter` ^4.1.0 |
| QR scan | `mobile_scanner` ^6.0.0 |
| Shimmer | `shimmer` ^3.0.0 |
| Env | `flutter_dotenv` ^6.0.0 |

## Secrets / Config
`.env` (bundled asset, gitignored) → `SUPABASE_URL`, `SUPABASE_ANON_KEY`
`.env.example` documents required Supabase env keys without secrets.
`--dart-define` at build → `MOYASAR_PUBLISHABLE_KEY`, `MOYASAR_APPLE_PAY_MERCHANT_ID`, `MOYASAR_APPLE_PAY_LABEL`
See `dart_defines.release.example.json` for release build example.
`MoyasarKeys.hasValidPublishableKey` guards payment UI (key must start with `pk_`).

## Bootstrap (`main.dart`)
1. `dotenv.load('.env')` → crash if SUPABASE vars missing
2. `Supabase.initialize(url, anonKey)` → `SupabaseService.isSupabaseInitialized = true`
3. `CacheService.instance.init()` → opens Hive box `app_cache`
4. `runApp(VisitAlUlaApp())` → `MultiProvider` → `MainTabsView`

## Global Providers (app.dart)
```
AuthViewModel, MainTabsViewModel, HomeViewModel, FavoritesViewModel,
AiConciergeViewModel, TicketWalletViewModel, TicketScannerViewModel
```
All provided at root. `PaymentCheckoutViewModel` is created locally per checkout screen.

## Architecture Pattern
`BaseViewModel extends ChangeNotifier` → `ViewState { idle, loading, success, error }` + `errorMessage`.
Methods: `setLoading()`, `setSuccess()`, `setError([msg])`, `setIdle()`, `onInit()`.
Views use `context.watch<VM>()`. Navigation is **imperative** (`Navigator.push`) — no named routes.

## File Structure
```
lib/
  main.dart               # bootstrap
  app.dart                # root widget + providers
  core/
    base/base_view_model.dart
    config/moyasar_keys.dart
    constants/app_colors.dart, app_constants.dart
    theme/app_theme.dart
    utils/color_parser.dart, icon_mapper.dart
    widgets/               # shared UI components (see below)
  data/
    models/                # plain Dart, fromJson factories (no codegen)
    services/              # all singletons with ._() private constructor
  features/
    main_tabs/             # shell + bottom nav
    home/                  # browse destinations
    auth/                  # sign-in / sign-up screens and auth gates
    account/               # profile/account surface
    favorites/             # saved destinations
    ai_concierge/           # assistant tab/view
    destination_detail/    # detail + booking entry
    payments/              # Moyasar checkout
    tickets/               # wallet (QR) + scanner (camera)
    search/                # destination search
    placeholder/           # empty tab stub
assets/
  images/                  # general raster images
  icons/                   # app-owned icon/image assets
  logos/                   # brand/logo source files
```

## Data Models
```dart
Destination { id, slug, title, subtitle, summary, description, imageUrl,
  price(label), priceFrom(double?), currencyCode, rating, bookingUrl?,
  websiteUrl?, openingHours: [OpeningHours{day,time}] }

Ticket { id, destinationId?, title, qrToken, status, validFrom?, validUntil?,
  redeemedAt?, createdAt?, imageUrl }

TicketScanResult { status, ticketId?, title, ownerId?, scannedAt? }

PaymentCheckoutArgs { destination, amountHalalas(int), description,
  currencyCode, metadata: Map }

CategoryItem { id, slug, icon(IconData), label, color(Color) }
  // icon from IconMapper.fromKey(icon_key); color from ColorParser.fromHex(color_hex)

Promotion { id, slug, eyebrow, title, summary, ctaLabel,
  discountPercent(int?), accentColor?, ctaUrl? }

DiscoverItem   // CMS content card
NavigationItem // Dynamic tab config { routeKey, label, icon }
HomeContent    // composite home page feed model backed by HomeContentRepository
HomeEventDetail // event detail/booking projection for featured and event cards
```
All JSON keys are snake_case. All fields have null-safe defaults in `fromJson`.

## Services (all `instance` singletons)
### SupabaseService
```dart
client → SupabaseClient?   // null if not initialized
requireClient() → throws StateError if not initialized
currentUser → User?
isAuthenticated → bool
```

### CacheService (Hive box: `app_cache`, values: JSON strings)
```dart
init() | saveData(key, Map) | saveList(key, List)
getData(key)→Map? | getList(key)→List? | clear(key) | clearAll()
```

### VisitContentService — Supabase tables + Hive cache
| Method | Table | Cache key |
|---|---|---|
| getDestinations(locale) | `mobile_destinations` | `visit_mobile_destinations_$locale` |
| getDiscoverItems(locale) | `mobile_discover` | `visit_mobile_discover_$locale` |
| getCategories(locale) | `mobile_categories` | `visit_mobile_categories_$locale` |
| getNavigationItems(locale) | `mobile_navigation` | `visit_mobile_navigation_$locale` |
| getPromotions(locale) | `mobile_promotions` | `visit_mobile_promotions_$locale` |
| getCopy(locale) | `mobile_copy` | `visit_mobile_copy_$locale` |

Each `get*` → writes to cache. Each `getCached*` → reads from Hive, returns `[]`/`{}` on miss.
Default locale: `'en'`.
Actual localized cache key format in code is `baseKey:locale`.

### HomeContentRepository
`HomeContentRepository.getHomeContent(locale)` returns the composite Home Page feed:
featured carousel, quick-access circles, CTA, promo banner, discover navigation cards,
category buttons, What’s New, Events for you, offers, attractions, experience cards,
store products, utility links, What’s On, social links, and footer/rating content.
Current implementation is `MockHomeContentRepository` so the UI is backend-replaceable
without hard-coding feed content in widgets.

### TicketService — Supabase RPCs
```dart
getMyTickets() → SELECT mobile_tickets ORDER BY created_at DESC (cache: visit_mobile_tickets)
createTicketForDestination(destinationId) → RPC create_ticket_for_destination(p_destination_id)
refreshTicketQrToken(ticketId) → RPC refresh_ticket_qr_token(p_ticket_id) → new token string
scanTicketQr(token) → RPC scan_ticket_qr(p_token) → TicketScanResult
```

### PaymentService — Supabase RPC
```dart
createTicketAfterMoyasarPayment({destinationId, paymentId, paymentStatus,
  amountHalalas, currencyCode, providerPayload}) → RPC create_ticket_after_moyasar_payment
```

## Feature ViewModels

### MainTabsViewModel
State: `navigationItems`, `copy`, `currentIndex`, `locale`, `pageController(PageController)`.
`loadContent()` → parallel fetch navigation + copy for current locale. Cache-first.
`setLocale(locale)` → clears nav/copy, resets debounce, refetches current locale.
`onTabTap(i)` → `pageController.animateToPage`.
`openRoute(routeKey)` → resolves normalized CMS route keys (including `essentials`/`profile`/`account`) and opens that tab safely.
`onPageChanged(i)` → updates `_currentIndex`.
Auto-refresh on app resume if backgrounded ≥ 5 min (in `MainTabsView`).

### HomeViewModel
State: `destinations`, `discoverItems`, `categories`, `promotions`, `homeContent`, `copy`, `locale`.
`loadContent({force})` → CMS fetches + `HomeContentRepository.getHomeContent()`. Debounce 2s on force refresh.
Cache-first: Hive read → `notifyListeners()` → then network updates.
`setLocale(locale)` → clears content/copy, resets debounce, refetches current locale.
`text(key)` → `copy[key] ?? ''`.
Also owns `homeContent`, home-card favorite state, and selected footer rating state.

### TicketWalletViewModel
State: `tickets`, `copy`, `locale`, `isCreating`, `isRefreshingQr`.
`loadContent()` → getCopy + (if authenticated) getMyTickets.
`setLocale(locale)` → clears copy, resets debounce, refetches current locale.
`createTicketForDestination(destinationId)→bool` → RPC + reload.
`refreshTicketQrToken(ticketId)` → RPC + reloads tickets.

### TicketScannerViewModel
State: `lastResult(TicketScanResult?)`, `copy`.
`scanToken(token)→TicketScanResult?` — dedupes same token within 2s.
`messageFor(result)` → looks up `ticket.status.${result.status}` in copy.

### PaymentCheckoutViewModel (created locally, not in root providers)
Constructed with `(args: PaymentCheckoutArgs, ticketWalletViewModel)`.
`handlePaymentResult(dynamic result)→bool`:
  - validates `PaymentResponse` with status `paid|authorized`
  - calls `PaymentService.createTicketAfterMoyasarPayment`
  - calls `ticketWalletViewModel.refreshData()`
  - sets `successMessage` from copy key `payment.success`

## Navigation / Tabs
`MainTabsView` builds a `PageView` from normalized CMS navigation items:
```
home → HomeView
ai_concierge / concierge → AiConciergeView
favorites / favourites → FavoritesView
essentials / profile / account → AccountView
unknown route → PlaceholderView
```
Bottom nav icons/labels come from `navigationItems` (Supabase CMS).
Server "Essentials" tab remains labelled "Essentials".
`TicketScannerView` is NOT in the PageView — accessed separately from ticket wallet.
`VisitTopAppBar` language icon opens a language sheet; selecting `en`/`ar` calls
`setLocale()` on `MainTabsViewModel`, `HomeViewModel`, and `TicketWalletViewModel`.

## Key Shared Widgets (lib/core/widgets/)
| Widget | Purpose |
|---|---|
| `VisitTopAppBar` | Global app bar (brand word + location) |
| `AppBottomNavigationBar` | Dynamic bottom nav from NavigationItem list |
| `NetworkImageFill` | BoxFit.cover network image with error fallback |
| `ShimmerLoading` | Generic shimmer skeleton wrapper |
| `CustomErrorWidget` | Error state with retry callback |
| `SectionTitle` | Section header text |
| `BrandMark` | Logo/brand mark widget |
| `AppBarIcon` | Circular icon button for app bar actions |
| `FourPointStarClipper` | Visit logo-shaped clip path for image masks |

## Theme & Colors
Dark-only theme. Font: Arial. Primary: fuchsia `#9A158F`. Secondary: gold `#D8A94E`.
```
background: #121212 | surface: #1B1B1D | elevatedSurface: #18181A | border: #3A3A3F
primaryText: #FFFFFF | secondaryText: #B8B8C0 | mutedText: #777781
blue: #17A8FF | gold: #D8A94E | fuchsia: #9A158F
```
Category colors: blue `#168CFF`, pink `#E933A8`, green `#19A974`, orange `#FF8A2A`,
yellow `#E8C04F`, purple `#735CFF`, coral `#FF5F6D`, cyan `#00B8D9`.

## CMS Copy System
All UI strings fetched from Supabase `mobile_copy` table, cached in Hive.
Access via `viewModel.text('dot.notation.key')` → falls back to `''` if missing.
Known copy keys (partial):
`app.title`, `brand.word`, `location.default`, `home.hero.summary`,
`welcome.greeting`, `welcome.summary`, `welcome.cta`,
`action.addFavorite`, `action.gettingThere`,
`ticket.unavailable`, `ticket.creationFailed`, `ticket.verificationFailed`,
`ticket.status.<status_value>`,
`payment.success`, `payment.status`.

## User Journey
```
Launch → MainTabsView (tabs load from CMS)
  Home → HeroDiscovery cards → tap → DestinationDetailView (Hero anim)
    → BookingStickyBar "Book" → MoyasarCheckoutView
      → pay → RPC creates ticket → TicketWalletViewModel.refreshData()
  Tickets tab → TicketWalletView → QR codes → "Refresh QR" → RPC
  Scanner tab → TicketScannerView → camera → scan QR → RPC → result overlay
```

## Auth Notes
- Email/password auth UI exists in `AuthScreen`; accessible from top-right profile icon,
  auth gates, and guest account view.
- `TicketService.isAuthenticated` = `supabase.auth.currentUser != null`
- Ticket endpoints implicitly require auth (Supabase RLS)
- Auth state is root-provided through `AuthViewModel` and listens to Supabase auth changes.
- Wallet/account/favorites use auth gates or guest states when unauthenticated.

## Known Gaps / TODOs
- `TicketWalletViewModel.createTicket()` (no-arg) uses `destinations.first` — dev helper only
- Moyasar keys blank unless injected via `--dart-define` (guarded by `hasValidPublishableKey`)
- Only 1 stub widget test — no real test coverage
- `TicketScannerView` not wired into the main tab PageView (accessed separately)
- Map tab is still not implemented if CMS sends a `map` route.

## Recent Changes
2026-05-23:
- Fixed destination/event detail opening hours: `VisitContentService` now hydrates missing
  destination hours from `mobile_destinations.opening_hours` by slug where available,
  and `DestinationDetailView` shows a fallback schedule row instead of an empty section.
- Completed the booking flow from event tap through the existing detail page: event cards
  project event title/image/description/price/date onto the destination detail model while
  keeping a real destination ID for ticket creation, `Book now!` opens auth if needed,
  launches Moyasar for paid tickets, creates direct tickets for free entries, bypasses
  ticket-wallet refresh debounce after payment, and returns the user to Essentials.
- Restored featured/event card taps to the existing `DestinationDetailView` flow so the
  full image detail page, action pills, sticky `Book now!` bar, Moyasar checkout, and
  ticket-wallet refresh path are reused. Mock event content carries
  `bookingDestinationSlug` so repository-backed events resolve to real destination IDs
  until a dedicated event ticket backend exists.
- Tightened Home Page vertical spacing between sections by reducing shared section shell,
  horizontal list, quick-access, sign-in, social, footer, and card list spacing.
- Rebuilt Home Page around `HomeContent`, `HomeContentRepository`, and reusable section
  widgets for the featured carousel, quick circles, sign-in CTA, promo banner, discover
  cards, category grid, event lists, offers, attractions, experiences, store, utility
  links, What’s On, social follow card, and footer/rating card.
- Added event detail placeholder navigation from featured/event cards, home-card favorite
  toggling in `HomeViewModel`, prepared View all actions, and footer rating selection.
- Changed default selected city to Khobar and kept the bottom navigation label as
  Essentials to match the Visit Sharqia brief.
- Renamed app-facing constants and platform display labels from Visit Al Ula to
  Visit Sharqia.
- Fixed hero card image loading resilience: `NetworkImageFill` now trims URLs, expands
  images to the available card bounds, and shows a visible image fallback for empty or
  failed URLs instead of a black card.
- Destination cache now rejects stale cached destination rows that have empty `image_url`
  values so the home screen refreshes from Supabase instead of keeping broken cached cards.
- `VisitContentService` destination fallback now accepts destination media roles
  `hero`, `primary`, and `thumbnail`, preferring `hero` when present, and preserves
  price labels/opening hours in cached destination JSON.

2026-05-22:
- Initialized Git repository in `visit-app` (`git init`). No commit has been created yet.
  `.env` is ignored and `.env.example` documents required local env keys.
- Linked local Git repository to GitHub remote `https://github.com/RayanAImn/visit-app.git`
  and prepared initial push on branch `main`.
- Android Gradle wrapper files are intentionally tracked for reproducible Android builds;
  only local Gradle state and local properties remain ignored.
- Supabase CLI local state (`supabase/.temp/`) is ignored; source seed files remain tracked.
- Expanded `.gitignore` coverage for Flutter/Dart generated files, env variants, Supabase
  local state, Android/iOS local build/signing artifacts, and editor local config while
  keeping source files, `pubspec.lock`, `.env.example`, and the Android Gradle wrapper tracked.
- Added source asset folders and registered them in `pubspec.yaml`: `assets/images/`,
  `assets/icons/`, and `assets/logos/`.
- App bar brand mark now uses the black-background logo asset
  `assets/logos/visit-logo-black-1080.png` clipped by `FourPointStarClipper`, avoiding
  the white square artifact from the transparent PNG.
- Discover image masks now use the same Visit logo/cross silhouette via
  `FourPointStarClipper`.
- Earlier Home page title used the selected city (`Visit <selected city>`) with
  line limits/ellipsis to avoid top-header overflow.
- Removed waving emoji from authenticated greeting (`Hey, <user>`).
- Welcome card layout is responsive: CTA stacks vertically on narrow widths and text is
  line-limited to avoid pixel overflow.
- Fixed authenticated welcome CTA: "My Account" now uses `MainTabsViewModel.openRoute()`
  instead of invalid page index `5`.
- Fixed top-right language button: language options now refetch CMS navigation, home content,
  and ticket copy for the selected locale instead of only closing the sheet.
- Fixed auth screen close button: it now explicitly pops with `false` when the screen is on
  a route, avoiding no-op `maybePop()` behavior.
- Fixed top-left location button layout: location selector is now a responsive bounded
  `InkWell` that truncates long region names and collapses to an icon-only button when the
  AppBar is tight, keeping the visible control and tap target aligned.
- Fixed city chooser sheet overflow: the location picker is now an `isScrollControlled`
  draggable bottom sheet backed by a `ListView`, so all cities can be scrolled to on
  small screens.
