-- ============================================================
-- Hardening: add CHECK constraints to the two free-text columns that still
-- lacked one. (Most status/kind/type/locale columns are already constrained.)
-- Allowed sets include each column's DEFAULT so existing inserts keep working
-- (media_assets.role defaults to 'gallery', businesses.status to 'pending').
-- Verified: no existing rows violate these sets.
-- ============================================================
alter table public.media_assets
  drop constraint if exists media_assets_role_check,
  add constraint media_assets_role_check
    check (role = any (array['hero', 'primary', 'thumbnail', 'gallery']));

alter table public.businesses
  drop constraint if exists businesses_status_check,
  add constraint businesses_status_check
    check (status = any (array['pending', 'approved', 'rejected', 'suspended']));
