-- ============================================================
-- Visit Sharqia — Account profiles (user / company / tour guide)
-- ============================================================
-- A profile row is created automatically for every new auth user from the
-- metadata captured at sign-up (account_type, display_name, and the
-- type-specific company_name / permit_number). The Visit Sharqia team can
-- query this table to review company and tour-guide registrations.
--
-- This migration is safe to run on a database where `profiles` already exists:
-- it keeps the existing table and only adds whatever columns are missing.

CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Add any columns that an older `profiles` table may be missing.
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS account_type  text NOT NULL DEFAULT 'user',
  ADD COLUMN IF NOT EXISTS display_name  text,
  ADD COLUMN IF NOT EXISTS company_name  text,   -- set only for account_type = 'company'
  ADD COLUMN IF NOT EXISTS permit_number text,   -- set only for account_type = 'tour_guide'
  ADD COLUMN IF NOT EXISTS created_at    timestamptz NOT NULL DEFAULT now();

-- Restrict account_type to the known values (added only once).
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'profiles_account_type_check'
  ) THEN
    ALTER TABLE public.profiles
      ADD CONSTRAINT profiles_account_type_check
      CHECK (account_type IN ('user', 'company', 'tour_guide'));
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS profiles_account_type_idx
  ON public.profiles (account_type);

-- ------------------------------------------------------------
-- Row Level Security: users see / edit only their own profile.
-- (The team manages all rows via the dashboard / service role.)
-- ------------------------------------------------------------
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users read own profile" ON public.profiles;
CREATE POLICY "Users read own profile" ON public.profiles
  FOR SELECT TO authenticated
  USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users update own profile" ON public.profiles;
CREATE POLICY "Users update own profile" ON public.profiles
  FOR UPDATE TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- ------------------------------------------------------------
-- Auto-create a profile from the sign-up metadata.
-- SECURITY DEFINER so the insert bypasses RLS during the auth trigger.
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, account_type, display_name, company_name, permit_number)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data ->> 'account_type', 'user'),
    NEW.raw_user_meta_data ->> 'display_name',
    NEW.raw_user_meta_data ->> 'company_name',
    NEW.raw_user_meta_data ->> 'permit_number'
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
