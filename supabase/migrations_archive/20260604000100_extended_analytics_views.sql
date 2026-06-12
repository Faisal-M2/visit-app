-- =============================================================
-- Extended Analytics Views for Executive Dashboard
-- =============================================================

-- -------------------------------------------------------------
-- 1. public_events_monthly
--    Event count grouped by month (Jan–Dec) for the current year
--    and the prior year, for a 2-year line chart.
-- -------------------------------------------------------------
create or replace view public.public_events_monthly as
select
  extract(year  from starts_at at time zone 'Asia/Riyadh')::int  as year,
  extract(month from starts_at at time zone 'Asia/Riyadh')::int  as month,
  count(*)                                                        as event_count,
  count(*) filter (where is_free  = true)                        as free_count,
  count(*) filter (where is_free  = false)                       as ticketed_count
from public.events
group by 1, 2
order by 1, 2;

grant select on public.public_events_monthly to anon, authenticated;

-- -------------------------------------------------------------
-- 2. public_events_by_category
--    Event count per category with localized name.
-- -------------------------------------------------------------
create or replace view public.public_events_by_category as
select
  c.id                                                     as category_id,
  c.slug                                                   as category_slug,
  coalesce(
    (select ct.name from public.category_translations ct
     where ct.category_id = c.id and ct.locale = 'en' limit 1),
    c.slug
  )                                                        as name_en,
  coalesce(
    (select ct.name from public.category_translations ct
     where ct.category_id = c.id and ct.locale = 'ar' limit 1),
    c.slug
  )                                                        as name_ar,
  count(e.id)                                              as event_count
from public.categories c
left join public.events e on e.category_id = c.id
where c.kind in ('event', 'festival', 'activity')
group by c.id, c.slug
having count(e.id) > 0
order by event_count desc;

grant select on public.public_events_by_category to anon, authenticated;

-- -------------------------------------------------------------
-- 3. public_experiences_by_region
--    Destinations + Activities + Events per city/region.
-- -------------------------------------------------------------
create or replace view public.public_experiences_by_region as
select
  ci.id                                                    as city_id,
  ci.slug                                                  as city_slug,
  ci.region,
  coalesce(
    (select ct.name from public.city_translations ct
     where ct.city_id = ci.id and ct.locale = 'en' limit 1),
    ci.slug
  )                                                        as city_name_en,
  coalesce(
    (select ct.name from public.city_translations ct
     where ct.city_id = ci.id and ct.locale = 'ar' limit 1),
    ci.slug
  )                                                        as city_name_ar,
  count(distinct d.id)                                     as destination_count,
  count(distinct a.id)                                     as activity_count,
  count(distinct e.id)                                     as event_count,
  count(distinct d.id) + count(distinct a.id) + count(distinct e.id) as total_experiences
from public.cities ci
left join public.destinations d  on d.city_id  = ci.id
left join public.activities  a  on a.city_id  = ci.id
left join public.events      e  on e.city_id  = ci.id
group by ci.id, ci.slug, ci.region
order by total_experiences desc;

grant select on public.public_experiences_by_region to anon, authenticated;

-- -------------------------------------------------------------
-- 4. public_tickets_by_region
--    Ticket count per city, derived from destination city_id.
-- -------------------------------------------------------------
create or replace view public.public_tickets_by_region as
select
  ci.id                                                    as city_id,
  ci.slug                                                  as city_slug,
  ci.region,
  coalesce(
    (select ct.name from public.city_translations ct
     where ct.city_id = ci.id and ct.locale = 'en' limit 1),
    ci.slug
  )                                                        as city_name_en,
  coalesce(
    (select ct.name from public.city_translations ct
     where ct.city_id = ci.id and ct.locale = 'ar' limit 1),
    ci.slug
  )                                                        as city_name_ar,
  count(tk.id)                                             as ticket_count,
  count(tk.id) filter (where tk.status = 'active')        as active_count,
  count(tk.id) filter (where tk.status = 'redeemed')      as redeemed_count,
  count(distinct tk.user_id)                               as unique_bookers
from public.cities ci
left join public.destinations d  on d.city_id = ci.id
left join public.tickets      tk on tk.destination_id = d.id
group by ci.id, ci.slug, ci.region
order by ticket_count desc;

grant select on public.public_tickets_by_region to anon, authenticated;

-- -------------------------------------------------------------
-- 5. public_revenue_estimate
--    Estimated revenue from tickets × destination price_from.
--    For paid tickets only (price_from > 0).
--    Split: 70% service provider, 20% Visit platform, 10% SDA client.
-- -------------------------------------------------------------
create or replace view public.public_revenue_estimate as
select
  count(tk.id)                                             as paid_ticket_count,
  coalesce(sum(d.price_from), 0)                          as gross_revenue_sar,
  coalesce(sum(d.price_from) * 0.70, 0)                   as provider_revenue_sar,
  coalesce(sum(d.price_from) * 0.20, 0)                   as platform_revenue_sar,
  coalesce(sum(d.price_from) * 0.10, 0)                   as client_revenue_sar,
  count(distinct tk.destination_id)                        as destinations_generating_revenue
from public.tickets tk
join public.destinations d on d.id = tk.destination_id
where d.price_from > 0
  and tk.status in ('active', 'redeemed');

grant select on public.public_revenue_estimate to anon, authenticated;

-- -------------------------------------------------------------
-- 6. public_discount_summary
--    Promotions and estimated savings for users.
-- -------------------------------------------------------------
create or replace view public.public_discount_summary as
select
  count(*)                                                 as total_promotions,
  count(*) filter (where is_active = true)                 as active_promotions,
  coalesce(avg(discount_percent) filter (where is_active = true), 0) as avg_discount_pct,
  coalesce(max(discount_percent) filter (where is_active = true), 0) as max_discount_pct,
  -- Estimated SAR savings: avg ticket price × avg discount × redeemed tickets
  coalesce(
    (select avg(d.price_from) from public.destinations d where d.price_from > 0) *
    (coalesce(avg(discount_percent) filter (where is_active = true), 0) / 100.0) *
    (select count(*) from public.tickets where status = 'redeemed'),
    0
  )                                                        as estimated_savings_sar
from public.promotions;

grant select on public.public_discount_summary to anon, authenticated;

-- -------------------------------------------------------------
-- 7. public_content_overview
--    Total offerings by type — single summary row.
-- -------------------------------------------------------------
create or replace view public.public_content_overview as
select
  (select count(*) from public.destinations)              as total_destinations,
  (select count(*) from public.activities)                as total_activities,
  (select count(*) from public.events)                    as total_events,
  (select count(*) from public.trips)                     as total_trips,
  (select count(*) from public.categories)                as total_categories,
  (select count(*) from public.cities)                    as total_cities,
  (select count(*) from public.promotions where is_active = true) as active_promotions,
  (select count(*) from public.media_assets)              as total_media_assets,
  (select count(*) from public.destinations) +
  (select count(*) from public.activities)  +
  (select count(*) from public.events)      +
  (select count(*) from public.trips)                     as total_offerings,
  -- Events split
  (select count(*) from public.events where ends_at < now() or
    (ends_at is null and starts_at < now()))               as ended_events,
  (select count(*) from public.events where starts_at > now()) as future_events,
  (select count(*) from public.events
   where starts_at <= now() and (ends_at is null or ends_at >= now())) as active_events_now,
  -- Users
  (select count(*) from public.profiles)                  as total_app_users;

grant select on public.public_content_overview to anon, authenticated;
