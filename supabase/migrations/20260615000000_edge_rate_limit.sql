-- Generic fixed-window rate limiter for public Edge Functions.
--
-- Motivation: `ai-trip-agent` runs with `verify_jwt = false` (it is called with
-- the new publishable key, which is NOT a JWT, so the gateway cannot verify it)
-- and it spends money on every call (Anthropic API). Without a limiter, anyone
-- who reads the public key from the web bundle can drive unbounded cost. The
-- limiter is keyed by an opaque bucket string (e.g. caller IP, or a global key)
-- so the same table can back any function.
--
-- Security: RLS is enabled with NO policies, so the table is unreachable from the
-- anon/authenticated API. Only `service_role` (the Edge Function's admin client)
-- and the SECURITY DEFINER helper below may touch it.

begin;

create table if not exists public.edge_rate_limits (
  bucket text primary key,
  window_start timestamptz not null default now(),
  count integer not null default 0
);

alter table public.edge_rate_limits enable row level security;
-- intentionally no policies

-- Atomically record a hit against `p_bucket` and report whether the caller is
-- still within `p_limit` hits per `p_window_seconds`. Fixed-window: when the
-- current window has elapsed, the counter resets to 1. Returns true when the
-- request is ALLOWED (count after this hit is <= the limit), false when it
-- should be rejected.
create or replace function public.check_and_bump_rate_limit(
  p_bucket text,
  p_limit integer,
  p_window_seconds integer
)
 returns boolean
 language plpgsql
 security definer
 set search_path to ''
as $function$
declare
  v_now timestamptz := now();
  v_count integer;
begin
  insert into public.edge_rate_limits as rl (bucket, window_start, count)
  values (p_bucket, v_now, 1)
  on conflict (bucket) do update
    set count = case
                  when rl.window_start < v_now - make_interval(secs => p_window_seconds)
                  then 1
                  else rl.count + 1
                end,
        window_start = case
                  when rl.window_start < v_now - make_interval(secs => p_window_seconds)
                  then v_now
                  else rl.window_start
                end
  returning rl.count into v_count;

  return v_count <= p_limit;
end;
$function$;

-- Lock down execution to service_role only. We must revoke from anon and
-- authenticated EXPLICITLY (not just PUBLIC): Supabase's default privileges
-- (ALTER DEFAULT PRIVILEGES … GRANT EXECUTE ON FUNCTIONS TO anon, authenticated)
-- auto-grant execute to those roles at creation, so a bare `revoke from public`
-- leaves them able to call this and poison the shared counters (a DoS on the
-- limiter itself).
revoke all on function public.check_and_bump_rate_limit(text, integer, integer) from public, anon, authenticated;
grant execute on function public.check_and_bump_rate_limit(text, integer, integer) to service_role;

commit;
