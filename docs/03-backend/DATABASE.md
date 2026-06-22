# Visit Sharqia — Database Reference

Complete reference for the Supabase/PostgreSQL database behind the Visit Sharqia app
(Eastern Province, Saudi Arabia). Generated from a live introspection of the linked
project `vdsuwbpvpdzdmmexmgzz` on 2026-06-11.

---

## 1. How to inspect / run SQL

The local Supabase tooling (`supabase db dump` / `db push`) needs Docker, which is not
always running. Two reliable alternatives:

- **Management API** (used to build this doc): `psql` not required.
  `POST https://api.supabase.com/v1/projects/<ref>/database/query`
  with header `Authorization: Bearer <SUPABASE_ACCESS_TOKEN from .env>` and JSON body
  `{"query": "<SQL>"}`. This runs arbitrary SQL (same engine as the dashboard SQL editor).
- **psql** is installed at `C:\Program Files\PostgreSQL\18\bin\psql.exe`; it needs the
  database password (not stored locally) or the pooler connection string in
  `supabase/.temp/pooler-url`.

> ⚠️ This is a **production** database (the `.env` holds a `pk_live` Moyasar key). The
> repo migrations under `supabase/migrations/` are **partially** applied — several
> (e.g. `20260531000000`, `20260531000001`) are local-only and do **not** describe the
> live schema. Always introspect the live DB rather than trusting the migration files.

---

## 2. Architecture & data flow

```
                 normalized base tables (+ *_translations, media_assets)
                                 │
        ┌────────────────────────┼─────────────────────────┐
        ▼                        ▼                          ▼
   mobile_* VIEWS          public_* VIEWS              SECURITY DEFINER
   (per-locale, flat)      (aggregates, no PII)        functions (RPC)
        │                        │                          │
        ▼                        ▼                          ▼
   Mobile app (Flutter)    Executive dashboard         Ticketing / payments
```

- **Base tables** hold language-neutral rows; localized text lives in sibling
  `*_translations` tables keyed by `(<parent>_id, locale)`. Images live in `media_assets`
  (polymorphic via `entity_type`/`entity_id`).
- **`mobile_*` views** flatten base + translation + media into one row per
  `(entity, locale)` for the app. The app reads **only views** for content (never the raw
  base tables, except a fallback path and a few mobile-specific tables).
- **`public_*` views** expose aggregate-only analytics (no user PII) to an executive
  dashboard; granted to `anon` + `authenticated`.
- **RPCs** (SECURITY DEFINER) handle privileged writes: ticket creation, QR refresh,
  ticket scanning, and new-user profile bootstrap.

### What the Flutter app actually queries

| Source | Used by |
|---|---|
| `mobile_destinations` (view) | Home destinations, content lists, category filter |
| `mobile_categories` (view) | (fetched; grid currently uses bundled asset categories) |
| `mobile_discover` (view) | Discover section |
| `mobile_navigation` (view) | Bottom navigation |
| `mobile_promotions` (view) | Promo banner |
| `mobile_offers` (view) | Home "Explore offers" list + Visit Card partner deals (`VisitContentService.getOffers`) |
| `mobile_copy` (view) | App text/copy |
| `mobile_tickets` (view) | Ticket wallet |
| `mobile_events` (view) | Home "What's New" / "Events for you" overlay (`SupabaseHomeContentRepository`) |
| `mobile_destination_info_items` (table) | Destination detail info rows |
| `mobile_map_places` (table) | Map + AI trip builder (client-side) |
| `media_assets`, `destinations`, `destination_translations` (tables) | Fallback hydration only |
| `businesses` (table, insert) | "Add your business" form |
| RPC `create_ticket_for_destination` | Booking → ticket |
| RPC `refresh_ticket_qr_token` | Rotate ticket QR |
| RPC `scan_ticket_qr` | Gate/scanner redemption |

---

## 3. Conventions

- **PK**: `id uuid` (default `gen_random_uuid()`) on entity tables; translations use a
  composite PK `(<parent>_id, locale)`; `ui_translations` uses `(key, locale)`.
- **Slugs**: human-readable unique keys on content tables (`destinations.slug`, etc.).
- **Locale**: `'en'` / `'ar'` throughout.
- **Timestamps**: `created_at timestamptz default now()`.
- **RLS**: enabled on **every** table. Public content is `SELECT … USING (true)`;
  user-owned rows are scoped to `auth.uid()`; privileged writes go through RPCs.
- **No enums**: status/kind/type/category/role columns are **free text** (no DB-level
  CHECK). See audit §9.

---

## 4. Tables (by domain)

Row counts are live as of 2026-06-11. "App" = read/written directly by the Flutter app.

### 4.1 Geography & taxonomy

**`cities`** (5 rows) — PK `id`; unique `slug`.
`id, slug, region, latitude, longitude, is_featured, created_at`.
Regions: `sharqia` (al-ahsa, al-khobar, dammam, qatif) and the legacy `alula` (al-ula).
The app surfaces only `region='sharqia'` (see `mobile_destinations`).

**`city_translations`** (10) — PK `(city_id, locale)`; FK `city_id → cities` (CASCADE).
`name, summary, description, seo_title, seo_description`.

**`categories`** (13) — PK `id`; unique `slug`.
`id, slug, kind, icon_key, color_hex, sort_order`. `kind` ∈ {destination, activity, event,
trip} (free text). Drives `mobile_categories`, `public_events_by_category`.

**`category_translations`** (26) — PK `(category_id, locale)`; FK → `categories` (CASCADE).
`name, description`.

### 4.2 Destinations (primary app content)

**`destinations`** (8) — PK `id`; unique `slug`; FK `city_id → cities` (SET NULL).
`id, city_id, slug, destination_type, price_level, duration_minutes, is_featured,
is_recommended, latitude, longitude, created_at, price_from, currency_code, rating,
booking_url, website_url`. `destination_type` is free text (e.g. "Beach", "Heritage
oasis"). Referenced by `tickets`/`ticket_payments` for bookings.

**`destination_translations`** (15) — PK `(destination_id, locale)`; FK → `destinations`
(CASCADE). `title, subtitle, summary, description, highlights, visitor_tips, seo_*`.

**`destination_opening_hours`** (18) — PK `id`; unique `(destination_id, locale, day_label)`;
FK → `destinations` (CASCADE). `day_label, opens_at, closes_at, time_display, sort_order`.

**`media_assets`** (21) — PK `id`. Polymorphic images:
`entity_type, entity_id, url, alt_en, alt_ar, role, sort_order`. `role='hero'` is the
primary image picked by the mobile views.

### 4.3 Other content types (analytics + future app features)

**`activities`** (3) — PK `id`; unique `slug`; FKs `city_id`, `destination_id`,
`category_id` (all SET NULL). `activity_type, difficulty, family_friendly,
duration_minutes, price_from, is_featured`. **Not read by the app**; feeds analytics.

**`activity_translations`** (6) — PK `(activity_id, locale)`; FK → `activities` (CASCADE).

**`events`** (34) — PK `id`; unique `slug`; FKs `city_id`, `category_id` (SET NULL).
Time-based events plus home-card fields: `starts_at` (now **nullable** — card events
carry a localized `date_label` instead), `ends_at, venue, ticket_url, is_free,
is_featured`, and the app fields added in the 2026-06-13 consolidation
(`price_from, currency_code, booking_destination_slug, image_url, logo_url,
show_in_whats_new, show_in_events_for_you, sort_order`). Read by the app via the
`mobile_events` view (below) and feeds `public_events_*` analytics. **Was duplicated**
by a standalone denormalized `mobile_events` table; that table was folded into
`events` + `event_translations` and replaced with a view — see §9.6.

**`event_translations`** (66) — PK `(event_id, locale)`; FK → `events` (CASCADE).
Localized event display: `title, summary, description, seo_*` plus the home-card
display fields added 2026-06-13 (`date_label, price_label, duration_label,
arrival_time, age_restriction, parking, tags`).

**Event booking model** (added 2026-06-13, migrations `20260613020000/21000/22000`) —
`events` also has `booking_mode` (CHECK `ticket|external|location|info`, default
`ticket`), `capacity` (null = unlimited), `external_url, phone, address, latitude,
longitude`. Tickets are now bookable directly against an event: `tickets.event_id`
and `ticket_payments.event_id` (FK → events, SET NULL). See
`docs/04-features/EVENT_TICKETING_AND_BOOKING_MODES.md` for the full model + the still-pending
Edge Function + Flutter work.

**`trips`** (3) — PK `id`; unique `slug`. `duration_days, is_recommended`.
**Not read by the app** (the app's AI trip builder assembles trips client-side from
`mobile_map_places`); feeds `public_content_overview`.

**`trip_translations`** (6) — PK `(trip_id, locale)`; FK → `trips` (CASCADE).

**`trip_items`** (0) — PK `(trip_id, entity_type, entity_id)`; FK → `trips` (CASCADE).
`day_number, sort_order`. Empty + unused.

**`promotions`** (1) — PK `id`; unique `slug`. `discount_percent, accent_color, cta_url,
starts_at, ends_at, is_active, sort_order`. Drives `mobile_promotions`.

**`promotion_translations`** (2) — PK `(promotion_id, locale)`; FK → `promotions` (CASCADE).
`eyebrow, title, summary, cta_label`.

**`offers`** — PK `id`; unique `slug`. Optional `event_id` FK → `events` (SET NULL).
`offer_type` (CHECK discount|gift|freebie|bundle|other), `discount_percent, discount_amount,
accent_color, image_url, logo_url, is_active, starts_at, ends_at, sort_order`. Drives
`mobile_offers`. Added 2026-06-20.

**`offer_translations`** — PK `(offer_id, locale)`; FK → `offers` (CASCADE).
`title, category, description, price_label, old_price_label, redemption_terms`.

### 4.4 Mobile-specific content tables

**`mobile_map_places`** (622) — PK `id`; unique `slug`. Denormalized, self-contained map
dataset: `name, category, region, latitude, longitude, price_from, currency_code,
avg_visit_minutes, rating, image_url, address, description, starts_at, tags[], locale,
user_rating_count`. Read directly by the **map** and **AI trip** features.

**`mobile_destination_info_items`** (8) — PK `id`; unique `(destination_slug, locale,
item_key)`. Key/value detail rows shown on destination detail screens. Read by the app.

**`mobile_discover_items`** (4) / **`mobile_discover_item_translations`** (8) — discover
cards. Drives `mobile_discover`.

**`mobile_navigation_items`** (4) / **`mobile_navigation_item_translations`** (8) — bottom
nav. Drives `mobile_navigation`. Routes: home, favorites, map, essentials. (The abandoned
`ai_concierge` route and its translations were removed on 2026-06-11.)

**`ui_translations`** (330) — PK `(key, locale)`. All app copy. Keys prefixed `mobile.` are
exposed (prefix stripped) via `mobile_copy`.

### 4.5 Users & engagement

**`profiles`** (24) — PK `id` (= `auth.users.id`). `display_name, avatar_url,
preferred_locale, account_type, company_name, permit_number`. Auto-created by the
`handle_new_user` trigger on signup.

**`favorites`** (0) — PK `id`; unique `(user_id, entity_type, entity_id)`. Empty + not
queried by the app (favorites are currently device-local). Unused.

**`reviews`** (0 at last introspection) — PK `id`. `user_id, entity_type, entity_id,
rating, comment`. **Now has an app code path** (added after this doc's 2026-06-11
introspection): the `reviews` feature (`lib/features/reviews/`, `ReviewService` →
`data/services/review_service.dart`) writes `entity_type='destination'` rows on the
destination detail screen and reads them back. RLS scopes writes/reads to
`user_id = auth.uid()`. Row count may have grown since.

**`businesses`** (2) — PK `id`; unique `commercial_registration_id`; FK `category_key →
business_categories` (NO ACTION). Submitted via the "Add your business" form (app INSERT).
`name, contact_name, phone, email, city, description, status, submitted_by`.

**`business_categories`** (7) — PK `key`. Lookup for `businesses.category_key`:
`key, label_en, label_ar, sort_order`.

### 4.6 Ticketing & payments

**`tickets`** (31) — PK `id`; unique `qr_token`; FK `destination_id → destinations` (SET
NULL). `user_id, title, qr_token, status, valid_from, valid_until, redeemed_at,
redeemed_by, created_at`. Written by RPCs only; owner-readable via `mobile_tickets`.

**`ticket_payments`** (1) — PK `id`; unique `(provider, provider_payment_id)` (idempotency);
FKs `ticket_id`, `destination_id` (SET NULL). `user_id, provider, provider_payment_id,
provider_status, amount_halalas, currency_code, provider_payload jsonb`.

**`ticket_scans`** (8) — PK `id`; FK `ticket_id → tickets` (CASCADE). `scanned_by,
scan_status, scanned_at`. Audit trail of gate scans.

---

## 5. Views

### 5.1 App-facing (`mobile_*`) — one row per (entity, locale)

| View | Source | Notes |
|---|---|---|
| `mobile_destinations` | destinations + translations + hero media + opening_hours | **Filtered to `region='sharqia'`**; derives a themed `category` slug from `destination_type` |
| `mobile_categories` | categories + translations | Filtered to a fixed set of 8 category ids |
| `mobile_copy` | ui_translations WHERE key LIKE 'mobile.%' | Strips the `mobile.` prefix |
| `mobile_discover` | mobile_discover_items + translations | `is_active = true` |
| `mobile_navigation` | mobile_navigation_items + translations | `is_active = true` |
| `mobile_promotions` | promotions + translations | active + within start/end window |
| `mobile_offers` | offers + translations (+ event slug) | active + within start/end window; exposes `event_slug`; filter on `locale`, order by `sort_order` |
| `mobile_tickets` | tickets + hero media + event image | `image_url` falls back to `events.image_url`; exposes `event_id` (2026-06-13) |
| `mobile_events` | events + event_translations | Per-locale home event cards (+ booking_mode/capacity/external_url/phone/address/lat/long + `sold_out` via `event_is_sold_out()`); filter on `locale`, order by `sort_order` |

### 5.2 Analytics (`public_*`) — aggregate only, granted to anon+authenticated

| View | Purpose |
|---|---|
| `public_ticket_stats` | Overall ticket counts by status, unique bookers |
| `public_destination_demand` | Per-destination bookings & redemptions (localized title) |
| `public_events_monthly` | Events per month (Asia/Riyadh), free vs ticketed |
| `public_events_by_category` | Event counts per category (kind in event/festival/activity) |
| `public_experiences_by_region` | Destinations + activities + events per city/region |
| `public_tickets_by_region` | Tickets per city (via destination.city_id) |
| `public_revenue_estimate` | Gross/estimated revenue split 70/20/10 (paid tickets) |
| `public_discount_summary` | Promotion counts & estimated SAR savings |
| `public_content_overview` | One-row totals across all content types + users |

All 16 views were verified queryable (no broken references) on 2026-06-11.

---

## 6. Functions (RPC) & triggers

All functions are `SECURITY DEFINER`.

| Function | Args | Returns | Grants | Status |
|---|---|---|---|---|
| `create_ticket_for_destination` | `p_destination_id, p_valid_until?, p_title?` | uuid | anon, authenticated, service_role | **Used by app** (booking) |
| `create_ticket_for_event` | `p_event_id, p_title?, p_valid_until?` | uuid | anon, authenticated, service_role | Free event ticket; capacity-enforced (2026-06-13) |
| `create_ticket_after_verified_moyasar_payment_for_event` | `p_user_id, p_event_id, p_payment_id, p_payment_status, p_amount_halalas, p_currency_code?, p_provider_payload?` | uuid | service_role | Paid event ticket — called by `verify-moyasar-payment` (deployed 2026-06-13) |
| `event_capacity_status` | `p_event_id` | record | anon, authenticated, service_role | `(capacity, sold, remaining, sold_out)` for sold-out UI |
| `create_ticket_for_destination` | `p_destination_id, p_valid_until?` | uuid | anon, authenticated, service_role | **Redundant overload** (app uses the 3-arg form) |
| `create_ticket_after_verified_moyasar_payment` | `p_user_id, p_destination_id, p_payment_id, p_payment_status, p_amount_halalas, p_currency_code?, p_provider_payload?` | uuid | service_role | Secure payment→ticket path |
| `create_ticket_after_moyasar_payment` | (no user_id) | uuid | service_role | **Superseded / dead** |
| `refresh_ticket_qr_token` | `p_ticket_id` | text | anon, authenticated, service_role | **Used by app** |
| `scan_ticket_qr` | `p_token` | record | anon, authenticated, service_role | **Used by app** (scanner) |
| `handle_new_user` | — | trigger | — | Trigger fn (creates `profiles` row) |

**Triggers**
- `auth.users → on_auth_user_created` → `handle_new_user()` — bootstraps a `profiles` row
  on signup.
- System triggers exist on `storage.*` and `realtime.*` (Supabase-managed; not app logic).

**Referenced by the app but MISSING in the database**
- `delete_user` — called by `auth_service.dart` (account deletion). **Does not exist** →
  this path fails at runtime.
- `ai_concierge_message` — was called by the abandoned AI Concierge feature. The feature
  (code, provider, nav item, copy) was **removed** on 2026-06-11, so this is no longer
  referenced.

---

## 7. Security / RLS model

- RLS is **enabled on all 32 tables**.
- **Public content** (cities, categories, destinations, activities, events, trips,
  promotions, media, all `*_translations`, ui_translations, mobile_* content,
  business_categories): `SELECT USING (true)`.
- **User-owned**: `favorites`, `reviews` (own rows), `profiles` (own row),
  `businesses` (own, insert+select), `tickets`/`ticket_payments`/`ticket_scans`
  (owner read; writes via SECURITY DEFINER RPCs only).
- Analytics `public_*` views are aggregate-only and granted to `anon`+`authenticated`.

**Booking trust boundary**: `create_ticket_for_destination` is granted to
`authenticated`, so the client mints tickets directly after a client-side payment. The
stricter server-verified path (`create_ticket_after_verified_moyasar_payment`,
`service_role` only) exists but is not on the client flow. Treat client-created tickets as
**unverified** until payment verification is enforced server-side.

---

## 8. Relationship diagram

```mermaid
erDiagram
  cities ||--o{ city_translations : ""
  cities ||--o{ destinations : ""
  cities ||--o{ activities : ""
  cities ||--o{ events : ""
  categories ||--o{ category_translations : ""
  categories ||--o{ activities : ""
  categories ||--o{ events : ""
  destinations ||--o{ destination_translations : ""
  destinations ||--o{ destination_opening_hours : ""
  destinations ||--o{ activities : ""
  destinations ||--o{ tickets : ""
  destinations ||--o{ ticket_payments : ""
  activities ||--o{ activity_translations : ""
  events ||--o{ event_translations : ""
  trips ||--o{ trip_translations : ""
  trips ||--o{ trip_items : ""
  promotions ||--o{ promotion_translations : ""
  mobile_discover_items ||--o{ mobile_discover_item_translations : ""
  mobile_navigation_items ||--o{ mobile_navigation_item_translations : ""
  business_categories ||--o{ businesses : ""
  tickets ||--o{ ticket_scans : ""
  tickets ||--o{ ticket_payments : ""
  auth_users ||--|| profiles : "handle_new_user"
  auth_users ||--o{ tickets : ""
```

`media_assets` links to any entity via `entity_type`/`entity_id` (no FK — polymorphic).
`favorites`/`reviews` likewise reference entities polymorphically.

---

## 9. Audit — findings & recommendations

### 9.1 Correctness ✅
- All 22 foreign keys are consistent (CASCADE on dependent translation/child rows,
  SET NULL on optional references). No orphaned or contradictory relationships found.
- All 16 views compile and are queryable.
- RLS is enabled everywhere; trigger `handle_new_user` is wired correctly.

### 9.2 Unused / not surfaced
| Object | State | Recommendation |
|---|---|---|
| `favorites` | 0 rows; app favourites are local (Hive), polymorphic destinations+events | Keep — reserved for future server sync of the local favourites |
| `reviews` | ~~0 rows, no code path~~ → **reviews feature now built** (`lib/features/reviews/`, `ReviewService`) | Keep — the destination-detail reviews UI reads/writes it |
| `trip_items` | 0 rows, app builds trips from `mobile_map_places` | Remove or populate |
| `events`, `activities`, `trips` (+translations) | Not read by app; **do** feed `public_*` analytics | Keep (analytics); surface in app later |
| Legacy AlUla data (`al-ula` city, `hegra-after-dark`, `maraya-moments`, `oasis-heritage-walk`, `test-event-half-sar`) | Hidden by the Sharqia filter, still in base tables | Delete if the AlUla direction is fully dropped (note: `test-event-half-sar` is the payment test row) |

### 9.3 Redundant / dead — ✅ RESOLVED 2026-06-12
- **`create_ticket_after_moyasar_payment`** (old) — **dropped** (migration
  `20260612001000`). The verified version is what the `verify-moyasar-payment` edge
  function calls.
- **`create_ticket_for_destination` 2-arg overload** — **dropped** (same migration);
  removed a call-ambiguity. The 3-arg form (used by the app) remains.
- **Duplicate `profiles` RLS policies** — **deduped** (migration `20260612002000`):
  dropped the redundant authenticated-role SELECT/UPDATE policies; the public-role
  policies (which cover authenticated users) remain. `profiles` now has exactly one
  policy per command.

### 9.4 Missing (referenced but absent)
- **`delete_user`** RPC — ✅ **created** (migration `20260612000000`, SECURITY DEFINER,
  deletes `auth.users` for `auth.uid()`; cascades remove the user's data). Account
  deletion now works.
- **`ai_concierge_message`** RPC — abandoned feature; the app call, AI Concierge feature
  files, provider, nav item, and copy were removed on 2026-06-11. ✅ Done.

### 9.5 Data-integrity hardening — ✅ MOSTLY DONE
- Correction to the original audit: the DB **already had** comprehensive CHECK
  constraints (`tickets.status`, `categories.kind`, `profiles.account_type`, `reviews.*`,
  all `*_translations.locale`, etc.). Only two columns lacked one: **added**
  `media_assets_role_check` and `businesses_status_check` (migration `20260612004000`,
  allowed sets include each column's default).
- `destination_type` and `mobile_map_places.category` are intentionally free text
  (descriptive) — left unconstrained on purpose.
- ✅ `ANALYZE` run 2026-06-12 (stats were stale).

### 9.6 Duplicate-entity consolidation (i18n convention) — events ✅, places pending

The project convention is **`<entity>` (language-neutral) + `<entity>_translations`
(locale rows) → `mobile_<entity>` VIEW** (e.g. `destinations` → `mobile_destinations`).
A few newer `mobile_*` tables broke it by folding both languages into duplicate
per-locale rows in a standalone table:

- **`mobile_events`** — ✅ **RESOLVED 2026-06-13** (migration
  `20260613000000_phase1_consolidate_events.sql`). The standalone table (32 events ×
  en/ar) duplicated the existing `events`/`event_translations` concept. It was folded
  into `events` (+ app card columns) and `event_translations` (+ localized display
  columns) and replaced with a `mobile_events` **view**. App code (`SupabaseHomeContentRepository`)
  reads the view unchanged. A backup table `_backup_mobile_events_20260613` is retained
  until the change is confirmed in the running app, then should be dropped.
- **`mobile_map_places`** (622 rows, **`en` only** — 622 distinct slugs, `UNIQUE (slug)`)
  and **`mobile_destination_info_items`** (8 rows, **`en` only**) — ⏳ **still
  denormalized** (Convention B). They violate the convention *structurally* (standalone
  table + `locale` column, read directly), but hold **no duplicate-language rows today**,
  so there is no actual data scatter yet — only a latent risk once Arabic is added.
  Normalizing to base + `_translations` + view requires Dart changes
  (`map_places_service.dart`, `visit_content_service.dart`) and map/detail retesting.
  **Deferred to Phase 2 — full handoff in `docs/03-backend/PHASE2_NORMALIZE_MOBILE_TABLES.md`.**

**Destinations vs `mobile_map_places`**: kept as separate tables on purpose — curated
bookable `destinations` (11) vs the ~600-place map/POI dataset. The single shared slug
`khobar-corniche` (a curated destination that is also a map pin) is **intentional, not a
bug**; no FK links them by design.

---

_Last verified: 2026-06-13 against project `vdsuwbpvpdzdmmexmgzz` (live). Events
consolidation applied 2026-06-13; see §9.6._
