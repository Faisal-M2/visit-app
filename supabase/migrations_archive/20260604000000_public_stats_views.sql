-- =============================================================
-- Public Stats Views for Executive Decision Dashboard
-- These views expose aggregate-only metrics (no user PII).
-- They are readable by anon + authenticated via RLS policy.
-- =============================================================

-- -------------------------------------------------------------
-- 1. public_ticket_stats
--    Aggregate ticket health across all bookings.
-- -------------------------------------------------------------
create or replace view public.public_ticket_stats as
select
  count(*)                                                      as total_tickets,
  count(*) filter (where status = 'active')                    as active_tickets,
  count(*) filter (where status = 'redeemed')                  as redeemed_tickets,
  count(*) filter (where status = 'cancelled')                 as cancelled_tickets,
  count(*) filter (where status = 'expired')                   as expired_tickets,
  count(distinct user_id)                                      as unique_bookers,
  count(distinct destination_id)                               as destinations_with_bookings,
  max(created_at)                                              as last_booking_at,
  min(created_at)                                              as first_booking_at
from public.tickets;

-- Grant read access — no RLS on a view (backed by security definer logic below)
grant select on public.public_ticket_stats to anon, authenticated;

-- -------------------------------------------------------------
-- 2. public_destination_demand
--    Per-destination booking demand and redemption signals.
--    Joins with destination_translations for localized title.
-- -------------------------------------------------------------
create or replace view public.public_destination_demand as
select
  t.destination_id,
  coalesce(
    (select dt.title
     from public.destination_translations dt
     where dt.destination_id = t.destination_id
       and dt.locale = 'en'
     limit 1),
    t.destination_id::text
  )                                                            as title_en,
  coalesce(
    (select dt.title
     from public.destination_translations dt
     where dt.destination_id = t.destination_id
       and dt.locale = 'ar'
     limit 1),
    (select dt.title
     from public.destination_translations dt
     where dt.destination_id = t.destination_id
     limit 1),
    t.destination_id::text
  )                                                            as title_ar,
  count(*)                                                     as ticket_count,
  count(*) filter (where t.status = 'active')                 as active_count,
  count(*) filter (where t.status = 'redeemed')               as redemption_count,
  count(*) filter (where t.status = 'cancelled')              as cancelled_count,
  count(distinct t.user_id)                                   as unique_bookers,
  max(t.created_at)                                           as last_booked_at,
  min(t.created_at)                                           as first_booked_at
from public.tickets t
group by t.destination_id;

-- Grant read access
grant select on public.public_destination_demand to anon, authenticated;
