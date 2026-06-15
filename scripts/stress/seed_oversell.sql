-- Stress-test seed (idempotent). Creates one free, capacity-limited, ticketed
-- event and one auth user (FK target for tickets.user_id), plus an
-- exception-swallowing wrapper so pgbench counts a sold-out rejection as a
-- completed transaction (instead of aborting the client connection).
--
-- Pass capacity with:  psql -v cap=100 -f seed_oversell.sql
-- Fixed test IDs so the assert/cleanup steps can find the rows.

\set ON_ERROR_STOP on

-- Clean any previous run (tickets cascade from the user, but be explicit).
delete from public.tickets where event_id = 'aaaaaaaa-0000-0000-0000-000000000001';
delete from public.events  where id       = 'aaaaaaaa-0000-0000-0000-000000000001';

-- Test user — tickets.user_id is FK -> auth.users(id).
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password,
  email_confirmed_at, created_at, updated_at,
  raw_app_meta_data, raw_user_meta_data, is_super_admin
) values (
  '00000000-0000-0000-0000-000000000000',
  'bbbbbbbb-0000-0000-0000-000000000001',
  'authenticated', 'authenticated', 'stress@test.local', '',
  now(), now(), now(),
  '{"provider":"email","providers":["email"]}', '{}', false
) on conflict (id) do nothing;

-- The event under test: ticketed, free, capacity-limited.
insert into public.events (id, slug, starts_at, booking_mode, capacity, price_from, is_free)
values (
  'aaaaaaaa-0000-0000-0000-000000000001',
  'stress-test-event',
  now() + interval '7 days',
  'ticket', :cap, 0, true
);

-- Wrapper: call the real booking RPC, swallow the sold-out exception so the
-- pgbench client stays alive. The inner subtransaction rolls back the insert on
-- rejection, so NO ticket is created for rejected attempts — exactly what we want.
create or replace function public._stress_try_book(p_event uuid) returns text
language plpgsql as $$
begin
  perform public.create_ticket_for_event(p_event);
  return 'ok';
exception when others then
  return 'rejected';
end;
$$;

\echo 'Seed complete: event aaaaaaaa-...-0001 with capacity =' :cap
