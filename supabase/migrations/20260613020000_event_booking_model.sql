-- Event booking model — make events first-class bookable with a bounded set of
-- "booking modes", capacity, and event-linked tickets (WeBook-style flow).
--
-- booking_mode decides the app's primary action and which fields matter:
--   ticket   → buy in-app → real QR ticket in wallet → staff scan (price_from, capacity)
--   external → open external_url
--   location → show map (latitude/longitude/address) + call (phone)
--   info     → announcement only, no action
-- Supporting fields can still be shown regardless of mode; the mode only drives
-- the primary CTA. Hotels/restaurants (in mobile_map_places) will use
-- external/location later — see docs/04-features/EVENT_TICKETING_AND_BOOKING_MODES.md.

begin;

alter table public.events
  add column if not exists booking_mode text not null default 'ticket',
  add column if not exists capacity integer,            -- null = unlimited
  add column if not exists external_url text,
  add column if not exists phone text,
  add column if not exists address text,
  add column if not exists latitude numeric,
  add column if not exists longitude numeric;

alter table public.events
  drop constraint if exists events_booking_mode_check;
alter table public.events
  add constraint events_booking_mode_check
  check (booking_mode in ('ticket', 'external', 'location', 'info'));

alter table public.events
  drop constraint if exists events_capacity_check;
alter table public.events
  add constraint events_capacity_check
  check (capacity is null or capacity >= 0);

-- Tickets and payments can now reference an event (in addition to a destination).
-- Kept nullable + SET NULL so history survives if the event is removed.
alter table public.tickets
  add column if not exists event_id uuid references public.events(id) on delete set null;
alter table public.ticket_payments
  add column if not exists event_id uuid references public.events(id) on delete set null;

create index if not exists tickets_event_id_idx on public.tickets(event_id);

-- Expose the new event fields on the app-facing view (append-only: the original
-- 22 columns keep their name/order/type so CREATE OR REPLACE is allowed).
create or replace view public.mobile_events as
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
  e.logo_url,
  -- new booking-model columns (appended)
  e.booking_mode,
  e.capacity,
  e.external_url,
  e.phone,
  e.address,
  e.latitude,
  e.longitude
from public.events e
join public.event_translations et on et.event_id = e.id;

commit;
