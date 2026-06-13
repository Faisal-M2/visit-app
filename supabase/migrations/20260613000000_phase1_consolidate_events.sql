-- Phase 1 — Consolidate the duplicated "events" representation.
--
-- Before: events + event_translations (normalized, analytics-only, 2 rows) lived
-- alongside a standalone denormalized mobile_events table (per-locale rows, 32
-- events) that the app was about to read. Same concept, two tables, scattered data.
--
-- After: a single source of truth following the project convention
--   <entity> (language-neutral) + <entity>_translations (locale rows) -> mobile_<entity> VIEW
-- exactly like destinations -> mobile_destinations. The mobile_events TABLE is
-- replaced by a mobile_events VIEW so app code reads the same columns unchanged.
--
-- Safe to run: the Flutter app does not yet read mobile_events (events still come
-- from the mock HomeContentRepository). A backup table is taken before the drop.

begin;

-- 0) Safety backup of the denormalized table (kept until Phase 1 is verified in prod).
create table if not exists public._backup_mobile_events_20260613 as
  select * from public.mobile_events;

-- 1) Language-neutral app fields onto the events base table.
alter table public.events
  add column if not exists price_from numeric(10,2) not null default 0,
  add column if not exists currency_code text not null default 'SAR',
  add column if not exists booking_destination_slug text not null default '',
  add column if not exists image_url text not null default '',
  add column if not exists logo_url text,
  add column if not exists show_in_whats_new boolean not null default false,
  add column if not exists show_in_events_for_you boolean not null default false,
  add column if not exists sort_order integer not null default 0;

-- Card-events carry only a localized date_label, not a real timestamp.
alter table public.events alter column starts_at drop not null;

-- 2) Localized display fields onto event_translations.
alter table public.event_translations
  add column if not exists date_label text not null default '',
  add column if not exists price_label text not null default '',
  add column if not exists duration_label text,
  add column if not exists arrival_time text,
  add column if not exists age_restriction text,
  add column if not exists parking text,
  add column if not exists tags text[] not null default '{}';

-- 3) Migrate events (one row per slug; neutral fields taken from the 'en' row,
--    falling back to whichever locale exists). New slugs only — no collision with
--    the 2 pre-existing events (verified zero slug overlap).
insert into public.events (
  slug, starts_at, is_free, price_from, currency_code, booking_destination_slug,
  image_url, logo_url, show_in_whats_new, show_in_events_for_you, sort_order
)
select distinct on (m.slug)
  m.slug,
  null::timestamptz,                 -- no real timestamp source; date_label holds the display string
  (m.price_from <= 0) as is_free,
  m.price_from,
  m.currency_code,
  m.booking_destination_slug,
  m.image_url,
  m.logo_url,
  m.show_in_whats_new,
  m.show_in_events_for_you,
  m.sort_order
from public.mobile_events m
where not exists (select 1 from public.events e where e.slug = m.slug)
order by m.slug, (m.locale = 'en') desc;   -- prefer the en row for neutral values

-- 4) Migrate translations (one row per (slug, locale)).
insert into public.event_translations (
  event_id, locale, title, summary, description,
  date_label, price_label, duration_label, arrival_time, age_restriction, parking, tags
)
select
  e.id, m.locale, m.title, coalesce(nullif(m.subtitle, ''), m.title), m.description,
  m.date_label, m.price_label, m.duration_label, m.arrival_time, m.age_restriction, m.parking, m.tags
from public.mobile_events m
join public.events e on e.slug = m.slug
where not exists (
  select 1 from public.event_translations et
  where et.event_id = e.id and et.locale = m.locale
);

-- 5) Drop the now-redundant denormalized table and replace it with a view that
--    reproduces the original column shape (NOT NULL display semantics preserved
--    via COALESCE so pre-existing calendar events render cleanly here too).
drop table public.mobile_events;

create view public.mobile_events as
select
  e.id,
  e.slug,
  et.locale,
  et.title,
  coalesce(et.summary, '') as subtitle,
  coalesce(et.description, '') as description,
  coalesce(et.date_label, '') as date_label,
  coalesce(et.tags, '{}') as tags,
  coalesce(et.price_label, '') as price_label,
  e.price_from,
  e.currency_code,
  e.booking_destination_slug,
  e.image_url,
  et.duration_label,
  et.arrival_time,
  et.age_restriction,
  et.parking,
  e.show_in_whats_new,
  e.show_in_events_for_you,
  e.sort_order,
  e.created_at,
  e.logo_url
from public.events e
join public.event_translations et on et.event_id = e.id;

-- 6) Match the read grants of the other mobile_* views.
revoke select on public.mobile_events from anon, authenticated;
grant select on public.mobile_events to anon, authenticated;

commit;
