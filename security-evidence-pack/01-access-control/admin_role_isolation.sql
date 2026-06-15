-- Technical admin authorization for the admin dashboard (in the website repo
-- `visit sharqia`). Deliberately SEPARATE from `executive_admins` (which gates the
-- executive analytics dashboard) and from `profiles.account_type` (which is
-- user-writable via signup metadata + the self-update RLS policy, so it must NOT
-- gate privileged access).
--
-- Security model: `admin_users` has RLS enabled and NO policies, so it is
-- unreachable from the anon/authenticated API — a user cannot self-promote. Only
-- the service_role (used by the dashboard's server actions, which bypass RLS) and
-- the SECURITY DEFINER `is_admin()` helper can read it.

begin;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  note text,
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;
-- intentionally no policies (only service_role / is_admin() can see it)

create or replace function public.is_admin()
 returns boolean
 language sql
 stable
 security definer
 set search_path to ''
as $function$
  select exists (select 1 from public.admin_users a where a.user_id = auth.uid());
$function$;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to authenticated, service_role;

-- Seed the first technical admin (no-op if the account or row already exists).
insert into public.admin_users (user_id, note)
select id, 'initial technical admin'
from auth.users
where email = 'rayanmodiq@gmail.com'
on conflict (user_id) do nothing;

commit;
