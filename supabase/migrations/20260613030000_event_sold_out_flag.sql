-- Expose a `sold_out` flag on mobile_events so list cards can show a "Sold out"
-- badge without per-card RPC calls. Computed via a SECURITY DEFINER function so
-- the ticket count works regardless of the caller's RLS (tickets are owner-only).

begin;

create or replace function public.event_is_sold_out(p_event_id uuid)
 returns boolean
 language sql
 stable
 security definer
 set search_path to ''
as $function$
  select case
    when e.capacity is null then false
    else (
      select count(*) from public.tickets t
      where t.event_id = e.id and t.status <> 'cancelled'
    ) >= e.capacity
  end
  from public.events e
  where e.id = p_event_id;
$function$;

revoke all on function public.event_is_sold_out(uuid) from public;
grant execute on function public.event_is_sold_out(uuid) to anon, authenticated, service_role;

-- Append `sold_out` to the view (keeps the existing columns' order/types).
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
  e.booking_mode,
  e.capacity,
  e.external_url,
  e.phone,
  e.address,
  e.latitude,
  e.longitude,
  public.event_is_sold_out(e.id) as sold_out
from public.events e
join public.event_translations et on et.event_id = e.id;

commit;
