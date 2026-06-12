-- ============================================================
-- Visit Al Ula — Create mobile tables
-- ============================================================

-- 1. mobile_copy (UI translations / app text)
CREATE TABLE IF NOT EXISTS mobile_copy (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  key text NOT NULL,
  value text NOT NULL DEFAULT '',
  locale text NOT NULL DEFAULT 'en',
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (key, locale)
);

-- 2. mobile_navigation (bottom tab items)
CREATE TABLE IF NOT EXISTS mobile_navigation (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  route_key text NOT NULL,
  label text NOT NULL,
  title text NOT NULL DEFAULT '',
  subtitle text NOT NULL DEFAULT '',
  icon_key text NOT NULL DEFAULT '',
  sort_order int NOT NULL DEFAULT 0,
  locale text NOT NULL DEFAULT 'en',
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 3. mobile_destinations (hero cards on home screen)
CREATE TABLE IF NOT EXISTS mobile_destinations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug text NOT NULL,
  title text NOT NULL,
  subtitle text NOT NULL DEFAULT '',
  summary text NOT NULL DEFAULT '',
  description text NOT NULL DEFAULT '',
  image_url text,
  price_label text,
  price_from numeric DEFAULT 0,
  currency_code text DEFAULT 'SAR',
  rating numeric DEFAULT 0,
  booking_url text,
  website_url text,
  opening_hours jsonb,
  locale text NOT NULL DEFAULT 'en',
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 4. mobile_discover (discover more section)
CREATE TABLE IF NOT EXISTS mobile_discover (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug text NOT NULL,
  title text NOT NULL,
  image_url text,
  sort_order int NOT NULL DEFAULT 0,
  locale text NOT NULL DEFAULT 'en',
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 5. mobile_categories (plan by category)
CREATE TABLE IF NOT EXISTS mobile_categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug text NOT NULL,
  icon_key text NOT NULL DEFAULT '',
  label text NOT NULL,
  color_hex text DEFAULT '#FFFFFF',
  sort_order int NOT NULL DEFAULT 0,
  locale text NOT NULL DEFAULT 'en',
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 6. mobile_promotions (promo cards)
CREATE TABLE IF NOT EXISTS mobile_promotions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug text NOT NULL,
  eyebrow text NOT NULL DEFAULT '',
  title text NOT NULL,
  summary text NOT NULL DEFAULT '',
  cta_label text NOT NULL DEFAULT '',
  discount_percent int DEFAULT 0,
  accent_color text DEFAULT '#17A8FF',
  cta_url text,
  sort_order int NOT NULL DEFAULT 0,
  locale text NOT NULL DEFAULT 'en',
  created_at timestamptz NOT NULL DEFAULT now()
);

-- ============================================================
-- Enable Row Level Security (allow public read)
-- ============================================================
ALTER TABLE mobile_copy ENABLE ROW LEVEL SECURITY;
ALTER TABLE mobile_navigation ENABLE ROW LEVEL SECURITY;
ALTER TABLE mobile_destinations ENABLE ROW LEVEL SECURITY;
ALTER TABLE mobile_discover ENABLE ROW LEVEL SECURITY;
ALTER TABLE mobile_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE mobile_promotions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow public read" ON mobile_copy FOR SELECT USING (true);
CREATE POLICY "Allow public read" ON mobile_navigation FOR SELECT USING (true);
CREATE POLICY "Allow public read" ON mobile_destinations FOR SELECT USING (true);
CREATE POLICY "Allow public read" ON mobile_discover FOR SELECT USING (true);
CREATE POLICY "Allow public read" ON mobile_categories FOR SELECT USING (true);
CREATE POLICY "Allow public read" ON mobile_promotions FOR SELECT USING (true);
