# Phase 2 — Normalize the remaining denormalized `mobile_*` tables

**Status:** Not started (deferred by decision on 2026-06-13). This is a
**consistency-only** refactor — there is **no data duplication today** (see the
caveat below), so it is low urgency. Do it when convenient, ideally with the app
running so the **map** and **destination-detail** screens can be retested.

Phase 1 (events consolidation) is **done** — see `docs/03-backend/DATABASE.md` §9.6 and
migration `20260613000000_phase1_consolidate_events.sql`. This document is the
handoff for the two tables that were intentionally left for later.

---

## 1. Goal & the convention

The project's i18n convention (chosen 2026-06-13, dominant across 9 content types):

```
<entity>             -- language-neutral base table
<entity>_translations -- one row per (entity, locale): localized text only
mobile_<entity>       -- VIEW flattening base + translations to one row per (entity, locale)
```

Reference implementation: `destinations` + `destination_translations` →
`mobile_destinations` view (see `supabase/migrations/20260612130400_baseline_05_views.sql`).
Phase 1 made `events` follow it too.

Two tables still break the convention by being **standalone denormalized tables
with a `locale` column, read directly by the app** (Convention B):

| Table | Rows | Locales present | Unique key | Read by |
|---|---|---|---|---|
| `mobile_map_places` | 622 | **`en` only** | `UNIQUE (slug)` | `lib/data/services/map_places_service.dart` |
| `mobile_destination_info_items` | 8 | **`en` only** | `UNIQUE (destination_slug, locale, item_key)` | `lib/data/services/visit_content_service.dart` → `getDestinationInfoItems()` |

### ⚠️ Important caveat — no duplication exists *yet*

Both tables currently hold **only `en` rows** (verified live 2026-06-13):
`mobile_map_places` = 622 *distinct* slugs (not 311×2), `mobile_destination_info_items`
= 8 distinct `en` rows. So unlike the old `mobile_events` (which really did have en+ar
duplicate rows), these do **not** scatter data across duplicate-language rows today.
They violate the convention only *structurally*; the duplicate-row problem would
appear the moment Arabic content is added. That is why this was safe to defer.

If the decision is ever made to **not** localize map places / info items, an
acceptable alternative is to simply **drop the `locale` column** (or document these
as deliberately single-locale denormalized tables) instead of normalizing — cheaper,
and still removes the "is this bilingual or not?" ambiguity. Pick one:
**normalize** (full convention parity, ready for Arabic) **or** **de-i18n** (accept
single-locale, drop the `locale` column). Normalize is recommended for parity.

---

## 2. `mobile_map_places` → `map_places` + `map_place_translations` + view

### Current columns (base table)
`id, slug, name, category, region, latitude, longitude, price_from, currency_code,
avg_visit_minutes, rating, image_url, address, description, starts_at, tags text[],
locale, created_at, user_rating_count`. PK `id`, `UNIQUE (slug)`. RLS: one
`"Allow public read"` SELECT `USING (true)`. Grants: broad anon/authenticated DML
(Supabase default; writes blocked by the SELECT-only policy — same as every other
table here).

### Field classification
- **Language-neutral → `map_places`:** `id, slug, category, region, latitude,
  longitude, price_from, currency_code, avg_visit_minutes, rating, user_rating_count,
  image_url, starts_at, created_at`.
- **Localized → `map_place_translations`** (PK `(map_place_id, locale)`): `name,
  description, address, tags text[]` (treat `tags` as localized — Arabic tags will
  differ; if tags must stay neutral, move them back to the base).

### App code that reads it
`lib/data/services/map_places_service.dart`:
- Selects this exact column list (constant `_columns`):
  `id, slug, name, category, region, latitude, longitude, price_from, currency_code,
  avg_visit_minutes, rating, user_rating_count, image_url, address, description,
  starts_at, tags`
- `.from('mobile_map_places').select(_columns).eq('locale', locale)`
- Maps rows to `MapPlace.fromJson` (`lib/data/models/map_place.dart`). Caches to Hive
  key `visit_mobile_map_places:<locale>`.

### Migration approach (mirror Phase 1)
1. `BEGIN;` + backup: `create table public._backup_mobile_map_places_<date> as select * from public.mobile_map_places;`
2. Create `public.map_places` (neutral cols) and `public.map_place_translations`
   (`map_place_id uuid → map_places(id)`, `locale`, localized cols), both RLS-enabled
   with a `"public read"` SELECT `USING (true)` policy, grants matching siblings.
3. `INSERT INTO map_places SELECT <neutral cols> FROM mobile_map_places;` (distinct on
   slug not needed — slug is already unique, single locale).
4. `INSERT INTO map_place_translations SELECT id, locale, name, description, address, tags FROM mobile_map_places;`
5. `DROP TABLE public.mobile_map_places;`
6. Recreate `mobile_map_places` as a **view** exposing the SAME columns the service
   selects (`id, slug, name, category, region, latitude, longitude, price_from,
   currency_code, avg_visit_minutes, rating, user_rating_count, image_url, address,
   description, starts_at, tags, locale, created_at, user_rating_count`), joining
   `map_places` + `map_place_translations`. **`COALESCE` localized text to `''` and
   `tags` to `'{}'`** so the view preserves the original NOT NULL semantics.
7. `revoke/grant select ... to anon, authenticated;` to match other `mobile_*` views.
8. `COMMIT;`

### Dart change required
**None, if the view reproduces the column names exactly** (PostgREST treats the view
like a table; `.select(_columns).eq('locale', …)` keeps working). Verify by loading
the **Map** tab. The only risk is column-name/typo drift between the view and
`_columns` / `MapPlace.fromJson` — diff them carefully.

---

## 3. `mobile_destination_info_items` → base + translations + view

### Current columns
`id, destination_slug, locale, item_key, label, value, icon_key, action_label,
action_query, sort_order, created_at, updated_at`. PK `id`,
`UNIQUE (destination_slug, locale, item_key)`.

### Field classification
- **Language-neutral → `destination_info_items`** (PK `id`,
  `UNIQUE (destination_slug, item_key)`): `id, destination_slug, item_key, icon_key,
  action_query, sort_order, created_at, updated_at`.
- **Localized → `destination_info_item_translations`** (PK `(info_item_id, locale)`):
  `label, value, action_label`.

### App code that reads it
`lib/data/services/visit_content_service.dart` → `getDestinationInfoItems()`:
- `.from('mobile_destination_info_items').select('item_key, label, value, icon_key,
  action_label, action_query, sort_order').eq('destination_slug', slug).eq('locale',
  locale).order('sort_order')`
- Maps to `DestinationInfoItem.fromJson`; filters out rows with empty `label`/`value`.
- Note: this path is **not cached** (see ISS-013) — unrelated, but worth fixing in the
  same pass.

### Migration approach
Same shape as §2: backup → create base + translations → migrate → drop table →
recreate `mobile_destination_info_items` as a view (columns: `id, destination_slug,
locale, item_key, label, value, icon_key, action_label, action_query, sort_order,
created_at, updated_at`) joining the two new tables → grants. The service's
`.select(...)` and both `.eq()` filters keep working against the view unchanged.

### Dart change required
None if the view column names match. Verify by opening a destination detail page
that has info rows (e.g. `khobar-corniche` — the only slug currently seeded).

---

## 4. Apply & verify (operational notes)

- **Run SQL against the live DB** via the Management API:
  `POST https://api.supabase.com/v1/projects/vdsuwbpvpdzdmmexmgzz/database/query`,
  header `Authorization: Bearer <SUPABASE_ACCESS_TOKEN from .env>`, body `{"query":"..."}`.
  Runs as the `postgres` superuser (bypasses RLS).
- **`jq` and bash `python` are NOT available on this Windows box.** JSON-encode the SQL
  payload with **PowerShell**:
  ```powershell
  $token = ((Get-Content .env | Where-Object {$_ -match '^SUPABASE_ACCESS_TOKEN='}) -replace '^SUPABASE_ACCESS_TOKEN=','').Trim().Trim('"')
  $sql = Get-Content path\to\migration.sql -Raw
  $body = @{ query = $sql } | ConvertTo-Json
  Invoke-RestMethod -Method Post -Uri "https://api.supabase.com/v1/projects/vdsuwbpvpdzdmmexmgzz/database/query" -Headers @{ Authorization = "Bearer $token" } -ContentType "application/json" -Body $body
  ```
- Put each migration in `supabase/migrations/` (timestamp-prefixed) for reproducibility.
- **Verification checklist after each table:**
  1. `relkind` of `mobile_<x>` is now `v` (view).
  2. Base + translations row counts add up; view row count == translations row count.
  3. The exact app query returns the same column set/shape (run it via the API).
  4. `flutter analyze lib/` → 0 new issues (should be 0 Dart edits, but confirm).
  5. Launch the app: **Map** tab loads pins; **destination detail** shows info rows.
  6. Drop the `_backup_*` table only after in-app confirmation.

## 5. Out of scope (already decided / done)

- **`destinations` vs `mobile_map_places`** — kept as separate tables on purpose
  (curated bookable destinations vs ~600 POIs). Shared slug `khobar-corniche` is
  intentional, not a duplicate. No action.
- **Events** — done in Phase 1.
