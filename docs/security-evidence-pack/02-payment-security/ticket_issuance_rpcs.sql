-- Event ticketing RPCs: free booking (capacity-enforced), a verified-payment
-- path for paid events (called by the verify-moyasar-payment Edge Function), and
-- a capacity helper for "sold out" UI. Mirrors the destination RPCs.

begin;

-- Free event ticket. Locks the event row to prevent overselling under concurrency.
create or replace function public.create_ticket_for_event(
  p_event_id uuid,
  p_title text default null,
  p_valid_until timestamp with time zone default null
)
 returns uuid
 language plpgsql
 security definer
 set search_path to ''
 set row_security to 'off'
as $function$
declare
  v_user_id uuid;
  v_title text;
  v_mode text;
  v_capacity integer;
  v_price numeric;
  v_sold integer;
  v_ticket_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  -- lock the event row so concurrent buyers can't oversell
  perform 1 from public.events where id = p_event_id for update;

  select e.booking_mode, e.capacity, e.price_from,
         coalesce(nullif(btrim(p_title), ''), et.title, e.slug)
    into v_mode, v_capacity, v_price, v_title
  from public.events e
  left join public.event_translations et on et.event_id = e.id and et.locale = 'en'
  where e.id = p_event_id;

  if v_title is null then raise exception 'event_not_found'; end if;
  if v_mode <> 'ticket' then raise exception 'event_not_ticketed'; end if;
  if coalesce(v_price, 0) > 0 then raise exception 'event_requires_payment'; end if;

  if v_capacity is not null then
    select count(*) into v_sold
    from public.tickets
    where event_id = p_event_id and status <> 'cancelled';
    if v_sold >= v_capacity then raise exception 'event_sold_out'; end if;
  end if;

  insert into public.tickets (user_id, event_id, title, valid_until)
  values (v_user_id, p_event_id, v_title, p_valid_until)
  returning id into v_ticket_id;

  return v_ticket_id;
end;
$function$;

-- Paid event ticket — service_role only; called after the Edge Function verifies
-- the Moyasar payment. Enforces capacity and payment idempotency.
create or replace function public.create_ticket_after_verified_moyasar_payment_for_event(
  p_user_id uuid,
  p_event_id uuid,
  p_payment_id text,
  p_payment_status text,
  p_amount_halalas integer,
  p_currency_code text default 'SAR',
  p_provider_payload jsonb default '{}'::jsonb
)
 returns uuid
 language plpgsql
 security definer
 set search_path to ''
 set row_security to 'off'
as $function$
declare
  v_title text;
  v_mode text;
  v_capacity integer;
  v_sold integer;
  v_status text;
  v_ticket_id uuid;
begin
  if p_user_id is null then raise exception 'user_id_required'; end if;

  v_status := lower(coalesce(p_payment_status, ''));
  if v_status not in ('paid', 'authorized') then raise exception 'payment_not_successful'; end if;
  if p_payment_id is null or btrim(p_payment_id) = '' then raise exception 'payment_id_required'; end if;
  if p_amount_halalas is null or p_amount_halalas <= 0 then raise exception 'payment_amount_invalid'; end if;

  perform 1 from public.events where id = p_event_id for update;

  select e.booking_mode, e.capacity, coalesce(et.title, e.slug)
    into v_mode, v_capacity, v_title
  from public.events e
  left join public.event_translations et on et.event_id = e.id and et.locale = 'en'
  where e.id = p_event_id;

  if v_title is null then raise exception 'event_not_found'; end if;
  if v_mode <> 'ticket' then raise exception 'event_not_ticketed'; end if;

  if v_capacity is not null then
    select count(*) into v_sold
    from public.tickets
    where event_id = p_event_id and status <> 'cancelled';
    if v_sold >= v_capacity then raise exception 'event_sold_out'; end if;
  end if;

  insert into public.tickets (user_id, event_id, title)
  values (p_user_id, p_event_id, v_title)
  returning id into v_ticket_id;

  insert into public.ticket_payments (
    user_id, ticket_id, event_id, provider, provider_payment_id,
    provider_status, amount_halalas, currency_code, provider_payload
  )
  values (
    p_user_id, v_ticket_id, p_event_id, 'moyasar', p_payment_id,
    v_status, p_amount_halalas,
    upper(coalesce(nullif(btrim(p_currency_code), ''), 'SAR')),
    coalesce(p_provider_payload, '{}'::jsonb)
  );

  return v_ticket_id;
exception
  when unique_violation then
    raise exception 'payment_already_used';
end;
$function$;

-- Capacity status for "sold out" UI. SECURITY DEFINER so it can count tickets
-- (which are owner-only under RLS) without exposing ticket rows.
create or replace function public.event_capacity_status(p_event_id uuid)
 returns table(capacity integer, sold integer, remaining integer, sold_out boolean)
 language plpgsql
 stable
 security definer
 set search_path to ''
as $function$
declare
  v_capacity integer;
  v_sold integer;
begin
  select e.capacity into v_capacity from public.events e where e.id = p_event_id;
  select count(*) into v_sold
  from public.tickets t
  where t.event_id = p_event_id and t.status <> 'cancelled';

  capacity := v_capacity;
  sold := v_sold;
  remaining := case when v_capacity is null then null else greatest(v_capacity - v_sold, 0) end;
  sold_out := case when v_capacity is null then false else v_sold >= v_capacity end;
  return next;
end;
$function$;

-- Grants mirror the destination equivalents.
revoke all on function public.create_ticket_for_event(uuid, text, timestamp with time zone) from public;
grant execute on function public.create_ticket_for_event(uuid, text, timestamp with time zone) to anon, authenticated, service_role;

revoke all on function public.create_ticket_after_verified_moyasar_payment_for_event(uuid, uuid, text, text, integer, text, jsonb) from public;
grant execute on function public.create_ticket_after_verified_moyasar_payment_for_event(uuid, uuid, text, text, integer, text, jsonb) to service_role;

revoke all on function public.event_capacity_status(uuid) from public;
grant execute on function public.event_capacity_status(uuid) to anon, authenticated, service_role;

commit;
