# Onboarding — Visit Sharqia

Welcome to the team! 👋

This guide assumes you have **not** worked on a large, real-world app before. It
explains the product, the tools, how to get the app running on your machine, how the
code is organized, and how to make your first change safely. Take it section by section
— you don't need to memorize everything on day one.

> If a word looks unfamiliar (Widget, ViewModel, RLS, Edge Function…), check the
> [**Glossary**](#13-glossary) at the bottom. Every bold term there is explained in plain
> language.

---

## Table of contents

1. [What is Visit Sharqia?](#1-what-is-visit-sharqia)
2. [The technology, in plain language](#2-the-technology-in-plain-language)
3. [Set up your computer](#3-set-up-your-computer)
4. [Run the app](#4-run-the-app)
5. [The big picture: how the app is built (MVVM)](#5-the-big-picture-how-the-app-is-built-mvvm)
6. [A tour of the codebase (the `lib/` folder)](#6-a-tour-of-the-codebase-the-lib-folder)
7. [Core concepts you must understand](#7-core-concepts-you-must-understand)
8. [The backend (Supabase) explained](#8-the-backend-supabase-explained)
9. [The main user journeys](#9-the-main-user-journeys)
10. [The coding rules (read before you write code)](#10-the-coding-rules-read-before-you-write-code)
11. [Your daily workflow + how to do common tasks](#11-your-daily-workflow--how-to-do-common-tasks)
12. [Gotchas and things NOT to touch](#12-gotchas-and-things-not-to-touch)
13. [Glossary](#13-glossary)
14. [Where to find more](#14-where-to-find-more)

---

## 1. What is Visit Sharqia?

**Visit Sharqia** is a bilingual (English + Arabic) tourism app for the **Eastern
Province of Saudi Arabia** (Arabic: *Ash-Sharqiyah*). It runs on **iPhone, Android, and
the web** from one shared codebase.

What a user can do:

- **Browse** destinations, events, restaurants, cafés, hotels, and camping experiences.
- **Search** and open detail pages with photos, info, opening hours, and reviews.
- **Book tickets** — free ones instantly, paid ones through a card/Apple Pay checkout —
  and keep them in a **My Tickets** wallet as scannable **QR codes**.
- **Plan a trip** on an interactive **map** (~600 real places), either with a guided
  quiz or by chatting with an **AI trip planner**.
- **Favorite** places, switch language (EN/AR), and pick their city/region.
- **Staff** with a special "scanner" role get a separate screen to scan visitors'
  ticket QR codes at the gate.

It's part of a bigger product vision ("the Visit platform"). The full strategy lives in
[`01-product/visit_context.md`](./01-product/visit_context.md). The formal requirements
are in [`01-product/visit_sharqia_srs_en.md`](./01-product/visit_sharqia_srs_en.md).

> **Note on the name:** internally you'll sometimes see old "Visit Al Ula" names in the
> code. That's legacy — the product is **Visit Sharqia**.

---

## 2. The technology, in plain language

You don't need to be an expert in all of these. Here's what each one is and *why* we use
it.

| Tool | What it is | Why we use it |
|---|---|---|
| **Flutter** | Google's framework for building apps. You write the UI once and it runs on iOS, Android, and web. | One codebase, three platforms. |
| **Dart** | The programming language Flutter uses. Looks like a mix of Java/JavaScript. | It's the language Flutter requires. |
| **Provider** | A "state management" library — it lets screens read shared data and rebuild when that data changes. | It's the backbone of our **MVVM** structure (see §5). |
| **Supabase** | Our **backend**: a hosted database + login system + small server functions, all behind a web API. | Stores content, users, tickets, payments. No separate server to maintain. |
| **PostgreSQL** | The actual database engine inside Supabase. | Reliable, well-understood SQL database. |
| **Hive** | A tiny database that lives **on the phone** (local cache). | The app shows cached content instantly and works briefly offline. |
| **Moyasar** | A Saudi payment provider (cards, Apple Pay, mada). | Processes real payments for paid tickets. |
| **easy_localization** | A translation library. Text comes from `assets/translations/en.json` and `ar.json`. | Lets the app switch between English and Arabic. |
| **flutter_map** + **geolocator** | An interactive map + the user's GPS location. | Powers the Map and trip features. |

The exact versions are pinned in [`/pubspec.yaml`](../pubspec.yaml) (the file that lists
all the app's dependencies). The required Dart SDK is `^3.9.2`.

---

## 3. Set up your computer

Do these once. Allow ~1 hour the first time (downloads are large).

### 3.1 Install Flutter (this includes Dart)

1. Follow the official guide for your OS: <https://docs.flutter.dev/get-started/install>.
2. After installing, open a terminal and run:
   ```bash
   flutter --version
   flutter doctor
   ```
   `flutter doctor` prints a checklist. Work through anything it flags as ✗ (e.g.
   "Android toolchain", "Xcode" on Mac). You don't need every box green to start — at
   minimum you want **Flutter** itself and **one** device target (a Chrome browser for
   web is the easiest first target; see §4).

### 3.2 Install an editor

Use **VS Code** (lightest) or **Android Studio**. Either way, install the official
**Flutter** and **Dart** extensions/plugins from inside the editor. They give you
autocomplete, error highlighting, and a "Run" button.

### 3.3 Get the code

```bash
git clone https://github.com/RayanAImn/visit-app.git
cd visit-app
```

### 3.4 Create your `.env` file (secrets)

The app reads its backend keys from a file called `.env` at the project root. **This file
is secret and is never committed to git** (it's listed in `.gitignore`). There's a
template showing the shape:

```bash
# from the project root
cp .env.example .env       # on Windows PowerShell: Copy-Item .env.example .env
```

Then open `.env` and fill in the real values. **Ask your team lead** for the development
keys — do not guess them and do not paste them into chat/commits. The keys you'll need at
minimum:

```
SUPABASE_URL=...
SUPABASE_ANON_KEY=...
```

> ⚠️ **Important:** never commit `.env`, never share its contents, and never paste the
> service-role key anywhere. See [§12](#12-gotchas-and-things-not-to-touch) for why this
> matters.

### 3.5 Install the app's dependencies

```bash
flutter pub get
```

This downloads every package listed in `pubspec.yaml`. Re-run it whenever
`pubspec.yaml` changes.

---

## 4. Run the app

The easiest first target is **Chrome** (no emulator setup needed):

```bash
flutter run -d chrome
```

To run on a mobile **emulator/simulator** or a physical device, start the device first
(Android emulator from Android Studio, or iOS simulator on Mac), then:

```bash
flutter run            # Flutter lists available devices and lets you pick
```

While it's running:

- Press **`r`** for **hot reload** — your code change appears in ~1 second without
  losing the app's state. This is the magic of Flutter; use it constantly.
- Press **`R`** for **hot restart** — restarts the app from scratch.
- Press **`q`** to quit.

**Payments note:** real card checkout needs Moyasar keys (`MOYASAR_PUBLISHABLE_KEY`,
passed via `--dart-define` for release builds). Without a valid `pk_` key the checkout UI
is hidden by a guard (`MoyasarKeys.hasValidPublishableKey`). You can develop everything
else without it. For the full deploy/build details see the root
[`/README.md`](../README.md).

---

## 5. The big picture: how the app is built (MVVM)

The whole app follows one pattern: **MVVM** (Model – View – ViewModel). Understanding
this one idea explains 90% of the codebase.

Think of each screen as three separated jobs:

```
   ┌─────────────┐     reads data + sends events    ┌──────────────┐
   │    VIEW      │ ───────────────────────────────► │  VIEWMODEL   │
   │ (the UI you  │ ◄─────────────────────────────── │ (the brain / │
   │  see & tap)  │     notifies "data changed!"     │   state)     │
   └─────────────┘                                   └──────┬───────┘
                                                            │ calls
                                                            ▼
                                                     ┌──────────────┐
                                                     │   SERVICES   │
                                                     │ (talk to     │
                                                     │  Supabase,   │
                                                     │  Hive, etc.) │
                                                     └──────┬───────┘
                                                            │
                                                            ▼
                                                     ┌──────────────┐
                                                     │    MODELS    │
                                                     │ (plain data: │
                                                     │ Destination, │
                                                     │ Ticket, …)   │
                                                     └──────────────┘
```

- **View** = the visual part (buttons, lists, text). It is "dumb": it only *displays*
  data and *forwards* taps. It contains **no business logic**.
- **ViewModel** = the brain of a screen. It holds the screen's data (its "state"),
  decides what happens when the user does something, and calls services. When its data
  changes it calls `notifyListeners()`, and any View watching it rebuilds.
- **Service** = a helper that talks to the outside world (the Supabase backend, the Hive
  cache, the payment SDK). Views and ViewModels never call Supabase directly — they go
  through a service.
- **Model** = a plain data object, e.g. a `Destination` or a `Ticket`. Just fields, no
  logic.

**Provider** is the glue: it makes a ViewModel available to the widgets under it, and
rebuilds those widgets when the ViewModel changes. You'll see two patterns in views:

```dart
context.watch<HomeViewModel>()   // "give me the ViewModel AND rebuild me when it changes"
context.read<HomeViewModel>()    // "give me the ViewModel once, don't rebuild" (for events)
```

Every ViewModel extends **`BaseViewModel`** (`lib/core/base/base_view_model.dart`), which
gives it a simple status flag — `idle`, `loading`, `success`, or `error` — plus helpers
like `setLoading()` / `setError()`. That's why most screens can show a spinner, an error,
or content with the same shape of code.

**The startup sequence** (so you know how the app boots):

1. `lib/main.dart` runs first: it loads `.env`, starts Supabase, opens the Hive caches,
   and sets up localization.
2. It then runs `lib/app.dart` → the `VisitSharqiaApp` widget. This registers all the
   **global** ViewModels (via Provider) and builds the `MaterialApp`.
3. The first screen is `SplashView` (the logo), which then moves to `MainTabsView` — the
   main shell with the bottom navigation bar.

---

## 6. A tour of the codebase (the `lib/` folder)

All the Dart code lives in `lib/`. Here's the layout and what each part is for.

```
lib/
├── main.dart        ← app entry point (startup/bootstrap)
├── app.dart         ← root widget: registers global ViewModels, builds MaterialApp
│
├── core/            ← shared building blocks used everywhere
│   ├── base/            base_view_model.dart (the ViewModel parent class)
│   ├── config/          payment key config
│   ├── constants/       colors, app constants, the SharqiaRegion list
│   ├── localization/    locale setup + translation asset helpers
│   ├── theme/           the dark theme + typography
│   ├── utils/           small helpers (color parsing, icon mapping)
│   └── widgets/         REUSABLE widgets shared across features (see below)
│
├── data/            ← the data layer (no UI here)
│   ├── models/          plain data classes (Destination, Ticket, MapPlace, …)
│   │   └── home/         the many small models for the home feed
│   └── services/        singletons that fetch/cache/save data (see §7 & §8)
│
└── features/        ← one folder per feature of the app
    └── <feature>/
        ├── view/         the screen(s) — orchestrator + UI state only
        ├── viewmodel/    the brain(s) for that feature
        ├── widgets/      UI pieces used only by this feature
        ├── model/        models specific to this feature (some features only)
        └── service/      services specific to this feature (some features only)
```

### The features (`lib/features/`)

| Feature | What it is |
|---|---|
| `splash` | The launch logo screen. |
| `main_tabs` | The app shell: bottom nav bar + the top app bar, and which page each tab shows. |
| `home` | The home feed (the biggest feature): featured cards, categories, events, offers, etc. |
| `auth` | Sign in / sign up / reset password / delete account. |
| `account` | The profile screen (avatar, settings, sign out). |
| `essentials` | Travel essentials: emergency numbers, useful links, "My Booking". |
| `destination_detail` | The detail page for a destination/event, including the **Book** button. |
| `tickets` | The **My Tickets** wallet (QR codes) **and** the staff scanner screens. |
| `payments` | Moyasar checkout, 3-D Secure, Apple Pay. **Highest-risk code — see §12.** |
| `map` | The interactive map of ~600 places, filters, and trip selection. |
| `trip` | The "Smart Filter" trip quiz + the shared trip itinerary/cart. |
| `ai_trip` | The AI trip planner (chat + form), backed by a Claude Edge Function. |
| `events` | The "all events" listing page. |
| `city_about` | City info pages (Dammam, Khobar, …). |
| `camping` | Curated camping experiences (Kashet partner content). |
| `business` | The "Add your business" form for partners. |
| `reviews` | Destination reviews (read + write). |
| `deals` | Offer/deal cards. |
| `content_list` | A generic reusable "view all" grid page. |
| `favorites` | Saved favorites. |
| `search` | Destination search. |
| `placeholder` | A fallback page for unknown routes. |

### Reusable widgets (`lib/core/widgets/`)

Before you build a new UI piece, **check here first** — chances are it already exists.
Examples: `VisitTextField` (form inputs), `EmptyState` (empty/placeholder states),
`SectionLabel` / `SectionTitle` (headings), `VisitChip` / `VisitFilterChip` (pills),
`NetworkImageFill` (images with a fallback), `ShimmerLoading` (loading skeletons). The
full reuse list is in [`/CLAUDE.md`](../CLAUDE.md). Reusing these is a **rule**, not a
suggestion (see §10).

---

## 7. Core concepts you must understand

These five ideas come up constantly.

### 7.1 ViewModels hold state; Views just display it
Already covered in §5 — but it's the rule you'll break most often by accident. If you
find yourself writing a Supabase call or a calculation inside a widget, **stop**: that
belongs in the ViewModel.

### 7.2 Services are singletons
A service like `SupabaseService` or `CacheService` has exactly one shared instance,
reached as `SupabaseService.instance`. You don't create them with `new`; you use the
shared instance. They wrap a specific job:

- `SupabaseService` — the connection to the backend (+ session freshness, see §12).
- `AuthService` — sign in/up/out, password reset, delete account.
- `CacheService` — read/write the local Hive cache.
- `FavoritesService` — saved favorite IDs (local).
- `VisitContentService` — fetch CMS content (destinations, categories, copy…).
- `TicketService` / `PaymentService` — booking, QR refresh, scanning, paid-ticket
  creation.
- `MapPlacesService` — the ~600 map places.

### 7.3 The app reads "views", not raw tables (cache-first)
Most content is fetched from Supabase **views** named `mobile_*` (e.g.
`mobile_destinations`), then **cached in Hive**. The standard pattern is **cache-first**:
show the cached copy instantly, then refresh from the network in the background. This is
why the app feels fast and survives a brief network drop. (More in §8.)

### 7.4 Text comes from two places
1. **App-bundled translations** — `assets/translations/en.json` and `ar.json`, read via
   `easy_localization`. In code: `context.tr('some.key')` or `'some.key'.tr()`.
2. **CMS copy** — text managed in the backend (`mobile_copy`), read via a ViewModel:
   `viewModel.text('some.key')`. This lets non-developers change wording without a new
   app release.

When you add user-facing text, prefer a translation key over a hardcoded string so it
works in both languages.

### 7.5 Money is in *halalas*
Saudi currency: 1 SAR = 100 **halalas**. Payments are handled in halalas (integers) to
avoid rounding errors — e.g. `amountHalalas: 5000` means 50.00 SAR. Don't pass decimals.

---

## 8. The backend (Supabase) explained

Our backend is a Supabase project (hosted PostgreSQL). The **complete reference** —
every table, view, function, and the security rules — is
[`03-backend/DATABASE.md`](./03-backend/DATABASE.md). Here's the mental model.

```
   normalized base tables  (+ *_translations for each language, + media_assets for images)
            │
            ▼
   mobile_*  VIEWS   ← flat, one row per (item, language). THE APP READS THESE.
            │
            ▼
   Flutter app  ──(privileged writes go through)──►  RPC functions (booking, scanning…)
```

Key ideas:

- **Base tables** (`destinations`, `events`, …) hold language-neutral data. The English
  and Arabic text lives in sibling `*_translations` tables. Images live in
  `media_assets`.
- **`mobile_*` views** stitch those together into one flat row per language, so the app
  can read a destination in one simple query. The app reads **views**, almost never the
  raw base tables.
- **RLS (Row Level Security)** is on for every table. It's a database-level rule about
  *who can read/write which rows*. Public content is readable by everyone; a user's
  tickets are readable only by that user. This is enforced by the database, not the app.
- **RPCs** are database functions for sensitive actions (creating a ticket, scanning a
  QR). The app calls them by name (e.g. `create_ticket_for_destination`). They run with
  elevated permissions but contain their own checks.
- **Edge Functions** are small serverless functions (in `supabase/functions/`). Two
  exist: `verify-moyasar-payment` (confirms a payment really happened *before* issuing a
  ticket) and `ai-trip-agent` (calls Claude to plan a trip).

> ⚠️ The Supabase project is the **production** database. Be careful: don't run
> destructive SQL against it. To inspect it safely, `DATABASE.md` §1 explains the
> read-only ways to query it.

---

## 9. The main user journeys

Following a feature end-to-end is the fastest way to learn the codebase. Start with these.

### 9.1 Browse → book → ticket (the core journey)
```
Home (home feature)
  → tap a card → Destination/Event detail (destination_detail feature)
    → tap "Book"
        • not signed in?  → Auth screen (auth feature)
        • free ticket?    → create it instantly via an RPC
        • paid ticket?    → Moyasar checkout (payments feature)
                              → card / Apple Pay / 3-D Secure
                              → verify-moyasar-payment Edge Function (confirms payment)
                              → ticket is created
  → ticket appears in My Tickets (tickets feature) as a QR code
```
The "a paid ticket must never be lost even if something fails after payment" safety net
is described in
[`05-payments/session_and_payment_recovery.md`](./05-payments/session_and_payment_recovery.md)
— read it before touching checkout.

### 9.2 Trip planning
The **map** (`map` feature) lets users pick places into a shared **trip**. The same trip
can be filled by the **Smart Filter quiz** (`trip` feature) or the **AI planner**
(`ai_trip` feature). All three write to one shared `TripViewModel` — the single source of
truth for "the user's current trip". The AI planner calls the `ai-trip-agent` Edge
Function and silently falls back to on-device matching if the backend is unavailable
(see [`04-features/AI_TRIP_AGENT.md`](./04-features/AI_TRIP_AGENT.md)).

### 9.3 Staff scanning
A user whose account has a "scanner" **role** (set in Supabase) doesn't see the normal
app — they get a dedicated **scanner** screen (`tickets` feature) that opens the camera
and validates visitors' QR codes via the `scan_ticket_qr` RPC.

---

## 10. The coding rules (read before you write code)

The repo-root [`/CLAUDE.md`](../CLAUDE.md) is the **authoritative rulebook**, and
[`02-architecture/REFACTORING_PLAN.md`](./02-architecture/REFACTORING_PLAN.md) explains
the history behind it. These rules exist because the codebase once grew 1,000-line files
and a dozen copy-pasted widgets, which took a huge refactor to undo. **Don't recreate
that mess.** The essentials:

1. **One logical unit per file.** One widget, one model, or one service per file. The
   file name matches the class (`EventCard` → `event_card.dart`).
2. **No file over ~300 lines** (a screen may reach ~400 if it's genuinely just wiring).
   If a file is getting big, **split it before adding more**.
3. **Reuse before you write.** Check `core/widgets/` (and the reuse list in `CLAUDE.md`)
   before creating any new widget. Never copy-paste a widget between features — move it
   to a shared place and add a parameter instead.
4. **Respect MVVM boundaries.** Widgets display data and forward events — they never
   fetch data, call Supabase, or contain business logic. That goes in the
   View/ViewModel.
5. **Don't shadow Material names.** Don't name a class `Card`, `Chip`, `Badge`, `Tab`,
   etc. Prefix with the feature or `Visit`: `VisitChip`, `HomeBadge`, `TripStopCard`.
6. **Payments are sacred.** Never casually restructure `features/payments/`; its behavior
   must stay identical.
7. **The verification gate (run after every change):**
   ```bash
   flutter analyze lib/        # must report 0 NEW issues
   dart format <files you touched>   # format ONLY your files, not whole folders
   ```

---

## 11. Your daily workflow + how to do common tasks

### 11.1 Day-to-day git workflow
```bash
git checkout main
git pull                        # get the latest
git checkout -b your-feature    # ALWAYS work on a branch, never directly on main
# ... make your change ...
flutter analyze lib/            # fix any new issues
dart format lib/path/to/the_file_you_changed.dart
git add -p                      # review your changes hunk by hunk
git commit -m "Clear message describing what changed"
git push -u origin your-feature
# then open a Pull Request on GitHub for review
```
Commit in small, logical pieces — it makes review easier and mistakes easy to undo.

### 11.2 Add or change a piece of text (translation)
1. Add the same key to **both** `assets/translations/en.json` and `ar.json`.
2. Use it in code: `Text('my.new.key'.tr())` or `context.tr('my.new.key')`.
   (Never hardcode an English string in a widget if it's user-facing.)

### 11.3 Add a new widget
1. **Search first** — does something in `core/widgets/` or the feature's `widgets/`
   already do this? If close, extend it with a parameter.
2. If genuinely new and used by one feature → `features/<feature>/widgets/`.
   If shared by several features → `core/widgets/`.
3. Give it `super.key` and a one-line `///` doc comment saying what it is and where it's
   used.

### 11.4 Add a new screen
1. Create the View under `features/<feature>/view/` and a ViewModel under
   `features/<feature>/viewmodel/` (extend `BaseViewModel`).
2. If the screen's state should live only while it's open, provide its ViewModel locally
   with a `ChangeNotifierProvider` around the screen. If the state must survive across
   the whole app, register it in `lib/app.dart` (like `HomeViewModel`).
3. Navigate to it with `Navigator.push(... MaterialPageRoute(builder: ...))` — the app
   uses imperative navigation, not named routes.

### 11.5 Read data from the backend
Don't call Supabase from a widget. Add (or reuse) a method on a **service** in
`lib/data/services/`, return a **model**, and call that from your **ViewModel**. Follow
the cache-first pattern that the existing services use (look at `VisitContentService` or
`MapPlacesService` as templates).

---

## 12. Gotchas and things NOT to touch

- 🔴 **Never commit `.env` or any secret key.** In particular the Supabase **service-role
  key** bypasses all security — it must never end up in a build or in git. This is a
  tracked critical issue (ISS-027 in
  [`06-issues/APP_ISSUES.md`](./06-issues/APP_ISSUES.md)). The app should only ever use
  the **anon** key at runtime.
- 🔴 **The database is production.** Don't run destructive SQL. Use the read-only
  inspection methods in [`03-backend/DATABASE.md`](./03-backend/DATABASE.md) §1.
- 🟠 **Don't restructure `features/payments/` casually.** Payment behavior must stay
  byte-identical. If you must change it, read
  [`05-payments/session_and_payment_recovery.md`](./05-payments/session_and_payment_recovery.md)
  first and get a review.
- 🟠 **Don't bolt new code onto an already-oversized file.** A few files are currently
  over the 300-line limit (e.g. `data/services/visit_content_service.dart`,
  `features/ai_trip/viewmodel/ai_trip_viewmodel.dart`,
  `features/trip/view/trip_builder_view.dart`). If you need to add to one, **split it
  first**.
- 🟡 **Check the issues backlog before "fixing" something.** Many rough edges are
  already known and intentionally deferred — see
  [`06-issues/APP_ISSUES.md`](./06-issues/APP_ISSUES.md). There's also a small list of
  *known, accepted* lint warnings in `CLAUDE.md` — don't "fix" those in unrelated PRs.
- 🟡 **Some docs slightly lag the code.** When a doc and the code disagree, the **code is
  the truth** — and please fix the doc (or add a dated note) in your PR.

---

## 13. Glossary

| Term | Plain-language meaning |
|---|---|
| **Flutter** | The framework we use to build the app for iOS, Android, and web from one codebase. |
| **Dart** | The programming language Flutter uses. |
| **Widget** | A piece of UI in Flutter. *Everything* on screen is a widget (a button, a row, a whole screen). |
| **State** | Data that can change while the app runs (e.g. the list of tickets). When it changes, the UI updates. |
| **MVVM** | Model–View–ViewModel: the pattern that separates UI (View) from logic/state (ViewModel) from data (Model). |
| **ViewModel** | The "brain" of a screen — holds its state and logic. Extends `BaseViewModel`. |
| **Provider** | The library that delivers a ViewModel to the widgets and rebuilds them when it changes. |
| **ChangeNotifier / notifyListeners()** | The mechanism a ViewModel uses to announce "my data changed, rebuild". |
| **Service** | A class that talks to the outside world (backend, cache, payments) on behalf of ViewModels. |
| **Model** | A plain data object (e.g. `Destination`, `Ticket`) — just fields. |
| **Singleton** | A class with exactly one shared instance, reached via `.instance`. |
| **Supabase** | Our backend platform (database + auth + functions). |
| **PostgreSQL / Postgres** | The SQL database engine inside Supabase. |
| **Table / View** | A table stores rows of data; a view is a saved query that presents data in a convenient shape. The app reads `mobile_*` **views**. |
| **RLS (Row Level Security)** | Database rules deciding who can read/write which rows. Enforced by the database itself. |
| **RPC** | A database function the app calls by name for sensitive actions (booking, scanning). |
| **Edge Function** | A small serverless function (in `supabase/functions/`) for logic that must run on a server (e.g. verifying a payment). |
| **Hive** | The on-device local cache (a small database on the phone). |
| **Cache-first** | Show cached data instantly, then refresh from the network in the background. |
| **CMS copy** | App text managed in the backend so it can change without a new app release. |
| **Locale / i18n / l10n** | Language settings. i18n = internationalization, l10n = localization. We support `en` and `ar`. |
| **Moyasar** | The Saudi payment provider we use. |
| **Halalas** | 1/100 of a Saudi Riyal. Payments use integer halalas (5000 = 50.00 SAR). |
| **3-D Secure (3DS)** | The bank's extra "confirm it's really you" step during card payment. |
| **QR token** | The unique code inside a ticket's QR image that the scanner validates. |
| **anon key / service-role key** | Two Supabase keys. The **anon** key is safe for the app (limited by RLS). The **service-role** key bypasses everything and must stay server-side only. |
| **Hot reload** | Press `r` while running to apply code changes in ~1s without restarting. |

---

## 14. Where to find more

- 🗺️ **[`docs/README.md`](./README.md)** — the index of every document, grouped by topic.
- 📏 **[`/CLAUDE.md`](../CLAUDE.md)** — the hard coding rules (non-optional).
- 🏛️ **[`02-architecture/AI_CONTEXT.md`](./02-architecture/AI_CONTEXT.md)** — the deep
  architecture reference (services, view models, screens — very detailed).
- 🗄️ **[`03-backend/DATABASE.md`](./03-backend/DATABASE.md)** — the full database
  reference.
- 🐞 **[`06-issues/APP_ISSUES.md`](./06-issues/APP_ISSUES.md)** — the known-issues
  backlog.

**Welcome aboard — and when in doubt, ask. Everyone here was new once.** 🚀
