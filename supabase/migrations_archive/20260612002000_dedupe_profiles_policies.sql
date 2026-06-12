-- ============================================================
-- Remove duplicate (case-variant) RLS policies on profiles. There were two
-- SELECT policies ("Users read own profile" for role authenticated and
-- "users read own profile" for role public) and two matching UPDATE policies,
-- all with the same `auth.uid() = id` predicate. PUBLIC already includes
-- authenticated, so the public-role policies fully cover the behaviour; drop the
-- redundant authenticated-role duplicates. Net behaviour is unchanged.
-- ============================================================
drop policy if exists "Users read own profile" on public.profiles;
drop policy if exists "Users update own profile" on public.profiles;
