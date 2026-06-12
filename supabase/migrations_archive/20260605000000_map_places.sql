-- ============================================================
-- Visit Sharqia — Interactive map places (cafes / restaurants /
-- events / attractions) for the Eastern Province of Saudi Arabia.
--
-- NOTE: This is DUMMY / TEST data. Place names are real, well-known
-- venues in the Eastern Province, but coordinates, prices, ratings,
-- and visit durations are APPROXIMATE and meant only for testing the
-- map + filter feature. Verify before any production use.
-- ============================================================

-- ────────────────────────────────────────────────────────────
-- Table
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS mobile_map_places (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug              text NOT NULL UNIQUE,
  name              text NOT NULL,
  -- cafe | restaurant | event | attraction
  category          text NOT NULL,
  -- matches SharqiaRegion enum names: dammam, khobar, dhahran, jubail,
  -- qatif, hafar, rasTanura, khafji
  region            text NOT NULL,
  latitude          double precision NOT NULL,
  longitude         double precision NOT NULL,
  -- estimated spend per person (used for the budget filter)
  price_from        numeric NOT NULL DEFAULT 0,
  currency_code     text NOT NULL DEFAULT 'SAR',
  -- estimated typical visit length in minutes (used for the time filter)
  avg_visit_minutes int NOT NULL DEFAULT 60,
  rating            numeric NOT NULL DEFAULT 0,
  image_url         text,
  address           text,
  description       text NOT NULL DEFAULT '',
  -- only set for category = 'event'
  starts_at         timestamptz,
  tags              text[] NOT NULL DEFAULT '{}',
  locale            text NOT NULL DEFAULT 'en',
  created_at        timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_map_places_category ON mobile_map_places (category);
CREATE INDEX IF NOT EXISTS idx_map_places_region   ON mobile_map_places (region);

-- ────────────────────────────────────────────────────────────
-- Row Level Security (public read, same pattern as other tables)
-- ────────────────────────────────────────────────────────────
ALTER TABLE mobile_map_places ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow public read" ON mobile_map_places;
CREATE POLICY "Allow public read" ON mobile_map_places FOR SELECT USING (true);

-- ────────────────────────────────────────────────────────────
-- Seed data — re-runnable (upsert on slug)
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_map_places
  (slug, name, category, region, latitude, longitude, price_from, avg_visit_minutes, rating, address, description, starts_at, tags)
VALUES
  -- ── Cafes ──────────────────────────────────────────────────
  ('half-million-khobar',   'Half Million Coffee',        'cafe', 'khobar',  26.2820, 50.2050,  35,  45, 4.6, 'Prince Faisal bin Fahd Rd, Al Khobar', 'Popular Saudi specialty coffee chain with a modern minimalist vibe.', NULL, ARRAY['coffee','specialty','wifi']),
  ('brew92-ajdan',          'Brew92',                     'cafe', 'khobar',  26.2570, 50.2080,  30,  45, 4.5, 'Ajdan Walk, Al Khobar', 'Specialty roastery known for single-origin pour-overs by the waterfront.', NULL, ARRAY['coffee','specialty','waterfront']),
  ('arabica-ajdan',         '% Arabica',                  'cafe', 'khobar',  26.2575, 50.2085,  40,  40, 4.7, 'Ajdan Walk, Al Khobar', 'Japanese minimalist coffee brand with sea-view seating.', NULL, ARRAY['coffee','view','trendy']),
  ('camel-step-khobar',     'Camel Step Coffee Roasters', 'cafe', 'khobar',  26.2900, 50.2010,  32,  50, 4.5, 'Al Ulaya, Al Khobar', 'Local roaster with an industrial-chic space and house blends.', NULL, ARRAY['coffee','roastery']),
  ('draft-coffee-khobar',   'Draft Coffee',               'cafe', 'khobar',  26.2850, 50.2030,  28,  40, 4.4, 'Al Khobar', 'Cozy neighborhood cafe popular for studying and remote work.', NULL, ARRAY['coffee','wifi','study']),
  ('overdose-khobar',       'Overdose Coffee',            'cafe', 'khobar',  26.2790, 50.2070,  30,  40, 4.4, 'Al Khobar', 'Bright cafe with a strong espresso program and sweet treats.', NULL, ARRAY['coffee','dessert']),
  ('elixir-bunn-khobar',    'Elixir Bunn Coffee Roasters','cafe', 'khobar',  26.2750, 50.2090,  33,  45, 4.5, 'Al Khobar', 'Award-winning local roastery and brew bar.', NULL, ARRAY['coffee','roastery','specialty']),
  ('nabt-fenjan-dammam',    'Nabt Fenjan',                'cafe', 'dammam',  26.4180, 50.1050,  27,  45, 4.3, 'Dammam', 'Laid-back cafe blending traditional and modern coffee.', NULL, ARRAY['coffee','casual']),
  ('barns-dammam',          'Barn''s Cafe',               'cafe', 'dammam',  26.4250, 50.1000,  22,  35, 4.2, 'Dammam', 'Saudi coffee chain — reliable everyday spot.', NULL, ARRAY['coffee','chain']),
  ('roastery-lab-dhahran',  'Roastery Lab',               'cafe', 'dhahran', 26.2950, 50.1300,  34,  45, 4.4, 'Dhahran', 'Experimental brew lab with rotating guest beans.', NULL, ARRAY['coffee','specialty']),

  -- ── Restaurants ────────────────────────────────────────────
  ('texas-roadhouse-khobar','Texas Roadhouse',            'restaurant', 'khobar',  26.2810, 50.2150, 120,  90, 4.5, 'Corniche, Al Khobar', 'American steakhouse with ribs, steaks and a lively atmosphere.', NULL, ARRAY['steak','american','family']),
  ('cheesecake-factory-dhahran','The Cheesecake Factory', 'restaurant', 'dhahran', 26.2870, 50.1540, 110,  90, 4.4, 'Mall of Dhahran', 'Huge menu and signature cheesecakes inside Mall of Dhahran.', NULL, ARRAY['american','dessert','mall']),
  ('nozomi-khobar',         'Nozomi',                     'restaurant', 'khobar',  26.2700, 50.2100, 180, 105, 4.6, 'Al Khobar', 'Upscale Japanese dining with sushi and robata.', NULL, ARRAY['japanese','fine-dining','sushi']),
  ('mama-noura-khobar',     'Mama Noura',                 'restaurant', 'khobar',  26.2880, 50.2020,  45,  50, 4.3, 'Al Khobar', 'Casual Levantine grills, shawarma and fresh juices.', NULL, ARRAY['levantine','grill','casual']),
  ('al-tazaj-dammam',       'Al Tazaj',                   'restaurant', 'dammam',  26.4200, 50.1080,  40,  45, 4.2, 'Dammam', 'Famous flame-grilled chicken — a local favorite.', NULL, ARRAY['grill','chicken','casual']),
  ('steak-house-khobar',    'Steak House',                'restaurant', 'khobar',  26.2830, 50.2060, 130,  90, 4.4, 'Al Khobar', 'Classic char-grilled steaks and seafood.', NULL, ARRAY['steak','seafood']),
  ('maharaja-khobar',       'Maharaja Restaurant',        'restaurant', 'khobar',  26.2790, 50.2040,  55,  70, 4.3, 'Al Khobar', 'Long-standing Indian restaurant with rich curries.', NULL, ARRAY['indian','curry']),
  ('beit-lahsa-dammam',     'Beit Lahsa',                 'restaurant', 'dammam',  26.4150, 50.1100,  60,  75, 4.4, 'Dammam', 'Saudi heritage cuisine in a traditional setting.', NULL, ARRAY['saudi','heritage','traditional']),
  ('manoosheh-khobar',      'Manoosheh',                  'restaurant', 'khobar',  26.2860, 50.2010,  35,  40, 4.2, 'Al Khobar', 'Lebanese bakery — manakish, saj wraps and breakfast.', NULL, ARRAY['lebanese','bakery','breakfast']),
  ('heritage-restaurant-dammam','Heritage Village Restaurant','restaurant','dammam', 26.4350, 50.0950, 70, 80, 4.3, 'Dammam', 'Regional dishes served amid heritage decor.', NULL, ARRAY['saudi','heritage']),

  -- ── Attractions ────────────────────────────────────────────
  ('ithra-dhahran',         'Ithra (King Abdulaziz Center for World Culture)', 'attraction', 'dhahran', 26.3126, 50.1419, 0, 180, 4.8, 'Dhahran', 'Iconic cultural center with museums, a library, cinema and galleries.', NULL, ARRAY['culture','museum','family','landmark']),
  ('half-moon-bay-khobar',  'Half Moon Bay (Al Aziziyah Beach)', 'attraction', 'khobar', 26.1050, 50.2300, 0, 150, 4.4, 'Half Moon Bay, Al Khobar', 'Crescent-shaped beach popular for picnics and water sports.', NULL, ARRAY['beach','outdoors','family']),
  ('king-fahd-park-dammam', 'King Fahd Park',             'attraction', 'dammam',  26.4300, 50.1000, 0, 120, 4.3, 'Dammam', 'One of the largest urban parks in the region with a lake.', NULL, ARRAY['park','outdoors','family']),
  ('khobar-corniche',       'Al Khobar Corniche',         'attraction', 'khobar',  26.2820, 50.2180, 0,  90, 4.5, 'Corniche, Al Khobar', 'Waterfront promenade with cafes, play areas and sea views.', NULL, ARRAY['outdoors','waterfront','family']),
  ('dammam-corniche',       'Dammam Corniche',            'attraction', 'dammam',  26.4400, 50.1150, 0,  90, 4.4, 'Dammam', 'Long seafront corniche with gardens and walkways.', NULL, ARRAY['outdoors','waterfront']),
  ('scitech-khobar',        'SciTech (Science & Technology Center)', 'attraction', 'khobar', 26.2680, 50.1980, 35, 150, 4.4, 'Al Khobar', 'Interactive science museum and planetarium — great for kids.', NULL, ARRAY['museum','science','family','kids']),
  ('coral-island-khobar',   'Coral Island (Al Murjan)',   'attraction', 'khobar',  26.2900, 50.2200, 25, 120, 4.1, 'Al Khobar', 'Man-made island park reached by a causeway.', NULL, ARRAY['outdoors','island','family']),
  ('tarout-castle-qatif',   'Tarout Castle',              'attraction', 'qatif',   26.5730, 50.0560, 0, 90, 4.2, 'Tarout Island, Qatif', 'Ancient castle on one of the oldest inhabited sites in the Gulf.', NULL, ARRAY['heritage','history','landmark']),
  ('heritage-village-khobar','Heritage Village',          'attraction', 'khobar',  26.2750, 50.2150, 15, 75, 4.1, 'Al Khobar', 'Recreated traditional village showcasing local crafts.', NULL, ARRAY['heritage','culture']),
  ('modon-lake-dammam',     'Modon Lake Park',            'attraction', 'dammam',  26.3700, 49.9700, 0, 90, 4.3, 'Dammam 2nd Industrial City', 'Landscaped lake park with walking tracks and fountains.', NULL, ARRAY['park','outdoors','lake']),
  ('fanateer-beach-jubail', 'Fanateer Beach',             'attraction', 'jubail',  27.0500, 49.6300, 0, 120, 4.4, 'Fanateer, Jubail', 'Clean family beach with a corniche and play areas.', NULL, ARRAY['beach','outdoors','family']),

  -- ── Events (dummy upcoming) ────────────────────────────────
  ('sharqia-season-opening','Sharqia Season Opening Concert', 'event', 'dhahran', 26.2980, 50.1600, 150, 180, 4.6, 'Dhahran Expo', 'Live opening concert kicking off the Sharqia Season.', '2026-07-10 20:00:00+03', ARRAY['concert','music','nightlife']),
  ('ep-food-festival',      'Eastern Province Food Festival', 'event', 'khobar',  26.2820, 50.2180,  50, 120, 4.4, 'Al Khobar Corniche', 'Outdoor food festival with local and international vendors.', '2026-06-20 17:00:00+03', ARRAY['food','festival','family']),
  ('ithra-film-festival',   'Ithra Film Festival',        'event', 'dhahran', 26.3126, 50.1419,  40, 150, 4.7, 'Ithra, Dhahran', 'Curated film screenings and talks at Ithra.', '2026-08-05 18:00:00+03', ARRAY['film','culture','arts']),
  ('jubail-beach-festival', 'Jubail Beach Festival',      'event', 'jubail',  27.0500, 49.6300,  30, 120, 4.3, 'Fanateer Beach, Jubail', 'Beachside festival with shows, food trucks and activities.', '2026-07-25 16:00:00+03', ARRAY['festival','beach','family'])
ON CONFLICT (slug) DO UPDATE SET
  name              = EXCLUDED.name,
  category          = EXCLUDED.category,
  region            = EXCLUDED.region,
  latitude          = EXCLUDED.latitude,
  longitude         = EXCLUDED.longitude,
  price_from        = EXCLUDED.price_from,
  avg_visit_minutes = EXCLUDED.avg_visit_minutes,
  rating            = EXCLUDED.rating,
  address           = EXCLUDED.address,
  description       = EXCLUDED.description,
  starts_at         = EXCLUDED.starts_at,
  tags              = EXCLUDED.tags;
