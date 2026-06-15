-- Self-contained oversell harness for a THROWAWAY native Postgres cluster
-- (used when Docker/Supabase local is unavailable). It reproduces the exact
-- production booking logic so the concurrency guarantee is tested faithfully:
--   * create_ticket_for_event is a BYTE-FOR-BYTE port of the production RPC
--     (supabase/migrations/20260613021000_event_ticketing_rpcs.sql) — same
--     SELECT ... FOR UPDATE lock, same capacity check, same insert.
--   * auth.uid() is stubbed to read the JWT claim GUC, exactly like Supabase.
-- No Supabase auth schema / RLS is needed to prove the row-lock behavior.
--
-- Pass capacity with:  psql -v cap=100 -f harness_native.sql

\set ON_ERROR_STOP on
create extension if not exists pgcrypto;            -- gen_random_bytes for qr_token
create schema if not exists auth;

-- Stand-in for Supabase's auth.uid(): resolve the 'sub' claim from the GUC.
create or replace function auth.uid() returns uuid
language sql stable as $$
  select (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')::uuid;
$$;

create table public.events (
  id uuid primary key,
  slug text not null,
  booking_mode text not null default 'ticket',
  capacity integer,
  price_from numeric,
  created_at timestamptz not null default now()
);

create table public.event_translations (
  event_id uuid, locale text, title text
);

create table public.tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  event_id uuid,
  title text not null,
  qr_token text not null default encode(gen_random_bytes(32), 'hex'),
  status text not null default 'active',
  valid_from timestamptz not null default now(),
  valid_until timestamptz,
  created_at timestamptz not null default now()
);

-- ── BYTE-FOR-BYTE port of the production RPC (event_ticketing_rpcs.sql:8) ──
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
-- ──────────────────────────────────────────────────────────────────────────

-- Exception-swallowing wrapper so pgbench counts a sold-out rejection as a
-- completed transaction (the inner subtransaction rolls back the insert).
create or replace function public._stress_try_book(p_event uuid) returns text
language plpgsql as $$
begin
  perform public.create_ticket_for_event(p_event);
  return 'ok';
exception when others then
  return 'rejected';
end;
$$;

-- Seed: one free, ticketed, capacity-limited event.
insert into public.events (id, slug, booking_mode, capacity, price_from)
values ('aaaaaaaa-0000-0000-0000-000000000001', 'stress-test-event', 'ticket', :cap, 0);

\echo 'Native harness ready: event aaaaaaaa-...-0001 capacity =' :cap
