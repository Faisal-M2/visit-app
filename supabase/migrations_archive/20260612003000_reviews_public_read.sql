-- ============================================================
-- Make reviews publicly readable so a destination's reviews are visible to all
-- users (the in-app Reviews feature lists them). Writes remain owner-scoped via
-- the existing "users insert/update/delete own reviews" policies. Replaces the
-- previous read-own-only SELECT policy.
-- ============================================================
drop policy if exists "users read own reviews" on public.reviews;
drop policy if exists "public read reviews" on public.reviews;
create policy "public read reviews" on public.reviews for select using (true);
