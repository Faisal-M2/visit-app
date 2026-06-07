-- ============================================================
-- Visit Al Ula — Business directory ("Add your business")
-- ============================================================

-- 1. Category lookup (referenced by key, never duplicated as free text)
CREATE TABLE IF NOT EXISTS business_categories (
  key text PRIMARY KEY,
  label_en text NOT NULL,
  label_ar text NOT NULL,
  sort_order int NOT NULL DEFAULT 0
);

INSERT INTO business_categories (key, label_en, label_ar, sort_order) VALUES
  ('restaurant', 'Restaurant',      'مطعم',          1),
  ('cafe',       'Café',            'مقهى',          2),
  ('hotel',      'Hotel / Stay',    'فندق / إقامة',  3),
  ('attraction', 'Attraction',      'معلم سياحي',    4),
  ('shop',       'Shop',            'متجر',          5),
  ('tour',       'Tour / Activity', 'جولة / نشاط',   6),
  ('other',      'Other',           'أخرى',          7)
ON CONFLICT (key) DO NOTHING;

-- 2. Business profiles (reviewed / approved by the Visit Sharqiah team).
--    commercial_registration_id is UNIQUE so the same business cannot be
--    submitted twice — a duplicate insert is rejected instead of duplicated.
CREATE TABLE IF NOT EXISTS businesses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  commercial_registration_id text NOT NULL UNIQUE,
  name text NOT NULL,
  category_key text REFERENCES business_categories(key),
  contact_name text NOT NULL DEFAULT '',
  phone text NOT NULL DEFAULT '',
  email text NOT NULL DEFAULT '',
  city text NOT NULL DEFAULT '',
  description text NOT NULL DEFAULT '',
  status text NOT NULL DEFAULT 'pending',
  submitted_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS businesses_submitted_by_idx ON businesses (submitted_by);
CREATE INDEX IF NOT EXISTS businesses_status_idx ON businesses (status);

-- ============================================================
-- Row Level Security
-- ============================================================
ALTER TABLE business_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE businesses ENABLE ROW LEVEL SECURITY;

-- Categories are public (used to populate the form dropdown)
CREATE POLICY "Allow public read" ON business_categories
  FOR SELECT USING (true);

-- Signed-in users submit and read back only their own businesses.
-- The team manages all rows from the dashboard (service role bypasses RLS).
CREATE POLICY "Users insert own business" ON businesses
  FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = submitted_by);

CREATE POLICY "Users read own business" ON businesses
  FOR SELECT TO authenticated
  USING (auth.uid() = submitted_by);
