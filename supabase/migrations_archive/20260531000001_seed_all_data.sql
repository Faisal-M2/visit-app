-- ============================================================
-- Visit Sharqia — Complete data seed for all base tables
-- Run this in Supabase SQL Editor
-- ============================================================

-- ────────────────────────────────────────────────────────────
-- 0. Ensure the city exists
-- ────────────────────────────────────────────────────────────
INSERT INTO cities (id, slug, region, is_featured)
VALUES ('11111111-1111-1111-1111-111111112001'::uuid, 'al-ula', 'SA', true)
ON CONFLICT (id) DO NOTHING;

INSERT INTO city_translations (city_id, locale, name, summary)
VALUES ('11111111-1111-1111-1111-111111112001'::uuid, 'en', 'Al Ula', 'Ancient wonders in the Saudi desert')
ON CONFLICT DO NOTHING;

-- ────────────────────────────────────────────────────────────
-- 1. UI Translations (app text/copy)
-- ────────────────────────────────────────────────────────────
INSERT INTO ui_translations (key, value, locale) VALUES
  ('brand.word',            'visit',           'en'),
  ('location.default',      'Al Ula',          'en'),
  ('app.title',             'Visit Al Ula',    'en'),
  ('home.hero.summary',     'Curated heritage, stays, events, dining, and desert moments', 'en'),
  ('welcome.greeting',      'Welcome to Al Ula', 'en'),
  ('welcome.summary',       'Save your Visit Card, rewards, and custom itinerary.', 'en'),
  ('section.discoverMore',  'Discover More',   'en'),
  ('section.planByCategory','Plan by Category', 'en'),
  ('action.seeAll',         'See all',         'en'),
  ('ticket.walletTitle',    'My Tickets',      'en'),
  ('ticket.walletSummary',  'All your booked experiences in one place.', 'en'),
  ('ticket.empty',          'No tickets yet — book an experience to get started.', 'en'),
  ('ticket.createDemo',     'Create ticket',   'en'),
  ('ticket.scan',           'Scan ticket',     'en'),
  ('ticket.refreshQr',      'Refresh QR',      'en'),
  ('ticket.validUntil',     'Valid until',     'en'),
  ('ticket.unavailable',    'Tickets could not be loaded. Please try again.', 'en'),
  ('ticket.signInRequired', 'Sign in to book and manage your tickets.', 'en'),
  ('ticket.scanTitle',      'Scan Ticket',     'en'),
  ('ticket.scanSummary',    'Point the camera at a visitor''s QR code to verify their entry.', 'en'),
  ('ticket.startScanning',  'Start Scanning',  'en'),
  ('ticket.verifying',      'Verifying…',      'en'),
  ('ticket.cancel',         'Cancel',          'en')
ON CONFLICT (key, locale) DO UPDATE SET value = EXCLUDED.value;

-- ────────────────────────────────────────────────────────────
-- 2. Navigation items
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_navigation_items (id, route_key, icon_key, is_active, sort_order) VALUES
  (gen_random_uuid(), 'essentials',   'widgets_outlined',      true, 1),
  (gen_random_uuid(), 'map',          'map_outlined',          true, 2),
  (gen_random_uuid(), 'favorites',    'favorite_border',       true, 3),
  (gen_random_uuid(), 'ai_concierge', 'auto_awesome_outlined', true, 4),
  (gen_random_uuid(), 'home',         'home_outlined',         true, 5)
ON CONFLICT DO NOTHING;

INSERT INTO mobile_navigation_item_translations (navigation_item_id, locale, label, title, subtitle)
SELECT id, 'en',
  CASE route_key
    WHEN 'essentials'   THEN 'Essentials'
    WHEN 'map'          THEN 'Map'
    WHEN 'favorites'    THEN 'Favorite'
    WHEN 'ai_concierge' THEN 'AI Concierge'
    WHEN 'home'         THEN 'Home'
  END,
  CASE route_key
    WHEN 'essentials'   THEN 'Profile'
    WHEN 'map'          THEN 'Explore Map'
    WHEN 'favorites'    THEN 'Favourites'
    WHEN 'ai_concierge' THEN 'AI Concierge'
    WHEN 'home'         THEN 'Home'
  END,
  CASE route_key
    WHEN 'essentials'   THEN 'Your account & tickets'
    WHEN 'map'          THEN 'Find places near you'
    WHEN 'favorites'    THEN 'Places you''ve saved'
    WHEN 'ai_concierge' THEN 'Your personal travel assistant'
    WHEN 'home'         THEN 'Discover Al Ula'
  END
FROM mobile_navigation_items
ON CONFLICT DO NOTHING;

-- ────────────────────────────────────────────────────────────
-- 3. Categories
-- ────────────────────────────────────────────────────────────
INSERT INTO categories (id, slug, icon_key, color_hex, kind, sort_order) VALUES
  (gen_random_uuid(), 'heritage',   'landscape_outlined',      '#D8A94E', 'destination', 1),
  (gen_random_uuid(), 'dining',     'restaurant_outlined',     '#9A158F', 'destination', 2),
  (gen_random_uuid(), 'events',     'celebration_outlined',    '#17A8FF', 'destination', 3),
  (gen_random_uuid(), 'stays',      'hotel_outlined',          '#9C27B0', 'destination', 4),
  (gen_random_uuid(), 'activities', 'local_activity_outlined', '#4CAF50', 'destination', 5),
  (gen_random_uuid(), 'shopping',   'shopping_bag_outlined',   '#FF5722', 'destination', 6)
ON CONFLICT DO NOTHING;

INSERT INTO category_translations (category_id, locale, name, description)
SELECT id, 'en',
  CASE slug
    WHEN 'heritage'   THEN 'Heritage'
    WHEN 'dining'     THEN 'Dining'
    WHEN 'events'     THEN 'Events'
    WHEN 'stays'      THEN 'Stays'
    WHEN 'activities' THEN 'Activities'
    WHEN 'shopping'   THEN 'Shopping'
  END,
  CASE slug
    WHEN 'heritage'   THEN 'Ancient sites and cultural landmarks'
    WHEN 'dining'     THEN 'Local and international cuisine'
    WHEN 'events'     THEN 'Festivals, concerts, and happenings'
    WHEN 'stays'      THEN 'Hotels, resorts, and glamping'
    WHEN 'activities' THEN 'Adventure and outdoor experiences'
    WHEN 'shopping'   THEN 'Souks, crafts, and souvenirs'
  END
FROM categories
ON CONFLICT DO NOTHING;

-- ────────────────────────────────────────────────────────────
-- 4. Destinations
-- ────────────────────────────────────────────────────────────
INSERT INTO destinations
  (id, city_id, slug, destination_type, price_level,
   duration_minutes, is_featured, is_recommended,
   latitude, longitude, price_from, currency_code, rating,
   booking_url, website_url)
VALUES
  (gen_random_uuid(), '11111111-1111-1111-1111-111111112001'::uuid,
   'hegra-after-dark', 'heritage', 'moderate',
   120, true, true, 26.1597, 37.9375,
   350, 'SAR', 4.9,
   'https://www.experiencealula.com', 'https://www.experiencealula.com/en/hegra'),
  (gen_random_uuid(), '11111111-1111-1111-1111-111111112001'::uuid,
   'maraya-concert-hall', 'entertainment', 'expensive',
   180, true, true, 26.1509, 37.8881,
   250, 'SAR', 4.8,
   'https://www.experiencealula.com', 'https://maraya.sa'),
  (gen_random_uuid(), '11111111-1111-1111-1111-111111112001'::uuid,
   'dadan-ancient-city', 'heritage', 'budget',
   180, true, true, 26.5289, 37.8622,
   95, 'SAR', 4.7,
   'https://www.experiencealula.com', NULL),
  (gen_random_uuid(), '11111111-1111-1111-1111-111111112001'::uuid,
   'elephant-rock-sunset', 'nature', 'free',
   60, true, true, 26.1381, 37.8744,
   0, 'SAR', 4.6,
   NULL, 'https://www.experiencealula.com/en/elephant-rock'),
  (gen_random_uuid(), '11111111-1111-1111-1111-111111112001'::uuid,
   'desert-stargazing', 'adventure', 'moderate',
   240, true, true, 26.2100, 37.9200,
   180, 'SAR', 4.9,
   'https://www.experiencealula.com', NULL),
  (gen_random_uuid(), '11111111-1111-1111-1111-111111112001'::uuid,
   'camel-trek-ashar-valley', 'adventure', 'moderate',
   180, true, true, 26.1800, 37.9000,
   220, 'SAR', 4.5,
   'https://www.experiencealula.com', NULL)
ON CONFLICT DO NOTHING;

-- Destination translations
INSERT INTO destination_translations (destination_id, locale, title, subtitle, summary, description)
SELECT id, 'en',
  CASE slug
    WHEN 'hegra-after-dark' THEN 'Hegra After Dark'
    WHEN 'maraya-concert-hall' THEN 'Maraya Concert Hall'
    WHEN 'dadan-ancient-city' THEN 'Dadan Ancient City'
    WHEN 'elephant-rock-sunset' THEN 'Elephant Rock at Sunset'
    WHEN 'desert-stargazing' THEN 'Desert Stargazing'
    WHEN 'camel-trek-ashar-valley' THEN 'Camel Trek — Ashar Valley'
  END,
  CASE slug
    WHEN 'hegra-after-dark' THEN 'UNESCO heritage trails, candlelit ambience'
    WHEN 'maraya-concert-hall' THEN 'Mirror architecture in the desert'
    WHEN 'dadan-ancient-city' THEN 'Ruins of a 1st-millennium BC kingdom'
    WHEN 'elephant-rock-sunset' THEN 'Nature''s sculpture in golden hour'
    WHEN 'desert-stargazing' THEN 'Telescope sessions, zero light pollution'
    WHEN 'camel-trek-ashar-valley' THEN 'Sunrise ride through ancient valleys'
  END,
  CASE slug
    WHEN 'hegra-after-dark' THEN 'Walk among 2,000-year-old Nabataean tombs under a sky full of stars.'
    WHEN 'maraya-concert-hall' THEN 'The world''s largest mirrored building hosts world-class performances.'
    WHEN 'dadan-ancient-city' THEN 'Climb ancient carved steps to the Lion Tombs.'
    WHEN 'elephant-rock-sunset' THEN 'Watch the sun melt behind this iconic 52-metre rock formation.'
    WHEN 'desert-stargazing' THEN 'Al Ula''s remote desert is one of Arabia''s darkest skies.'
    WHEN 'camel-trek-ashar-valley' THEN 'Sway through Ashar Valley on camelback at dawn.'
  END,
  CASE slug
    WHEN 'hegra-after-dark' THEN 'Hegra — Saudi Arabia''s first UNESCO World Heritage Site — opens after sunset for an intimate guided experience.'
    WHEN 'maraya-concert-hall' THEN 'Maraya — meaning "mirror" in Arabic — is clad entirely in mirrors, reflecting the rugged Ashar Valley landscape.'
    WHEN 'dadan-ancient-city' THEN 'Dadan was the capital of the Dadan and Lihyan kingdoms — one of the most advanced cities of ancient Arabia.'
    WHEN 'elephant-rock-sunset' THEN 'Jabal AlFil — Elephant Rock — is a naturally sculpted sandstone monolith 52 metres high.'
    WHEN 'desert-stargazing' THEN 'Led by certified astronomers, nightly sessions reveal the full depth of the cosmos.'
    WHEN 'camel-trek-ashar-valley' THEN 'A guided camel trek through palm-fringed Ashar Valley. Departures at sunrise and late afternoon.'
  END
FROM destinations
WHERE city_id = '11111111-1111-1111-1111-111111112001'::uuid
ON CONFLICT DO NOTHING;

-- Media assets (images)
INSERT INTO media_assets (entity_type, entity_id, url, alt_en, alt_ar, role, sort_order)
SELECT 'destination', id,
  CASE slug
    WHEN 'hegra-after-dark' THEN 'https://images.unsplash.com/photo-1509316785289-025f5b846b35?auto=format&fit=crop&w=800&q=80'
    WHEN 'maraya-concert-hall' THEN 'https://images.unsplash.com/photo-1518684079-3c830dcef090?auto=format&fit=crop&w=800&q=80'
    WHEN 'dadan-ancient-city' THEN 'https://images.unsplash.com/photo-1547234935-80c7145ec969?auto=format&fit=crop&w=800&q=80'
    WHEN 'elephant-rock-sunset' THEN 'https://images.unsplash.com/photo-1682687220742-aba13b6e50ba?auto=format&fit=crop&w=800&q=80'
    WHEN 'desert-stargazing' THEN 'https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=800&q=80'
    WHEN 'camel-trek-ashar-valley' THEN 'https://images.unsplash.com/photo-1549465220-1a8b9238cd48?auto=format&fit=crop&w=800&q=80'
  END,
  CASE slug
    WHEN 'hegra-after-dark' THEN 'Hegra After Dark'
    WHEN 'maraya-concert-hall' THEN 'Maraya Concert Hall'
    WHEN 'dadan-ancient-city' THEN 'Dadan Ancient City'
    WHEN 'elephant-rock-sunset' THEN 'Elephant Rock'
    WHEN 'desert-stargazing' THEN 'Desert Stargazing'
    WHEN 'camel-trek-ashar-valley' THEN 'Camel Trek'
  END,
  'صورة', 'hero', 1
FROM destinations
WHERE city_id = '11111111-1111-1111-1111-111111112001'::uuid
ON CONFLICT DO NOTHING;

-- ────────────────────────────────────────────────────────────
-- 5. Discover items
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_discover_items (id, slug, image_url, sort_order, is_active) VALUES
  (gen_random_uuid(), 'old-town',       'https://images.unsplash.com/photo-1578895101408-1a36b834405b?auto=format&fit=crop&w=400&q=80', 1, true),
  (gen_random_uuid(), 'winter-tantora', 'https://images.unsplash.com/photo-1542401886-65d6c61db217?auto=format&fit=crop&w=400&q=80', 2, true),
  (gen_random_uuid(), 'oasis-walk',     'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=400&q=80', 3, true),
  (gen_random_uuid(), 'rock-climbing',  'https://images.unsplash.com/photo-1522163182402-834f871fd851?auto=format&fit=crop&w=400&q=80', 4, true),
  (gen_random_uuid(), 'alula-cuisine',  'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=400&q=80', 5, true),
  (gen_random_uuid(), 'hot-air-balloon','https://images.unsplash.com/photo-1507608616759-54f48f0af0ee?auto=format&fit=crop&w=400&q=80', 6, true)
ON CONFLICT DO NOTHING;

INSERT INTO mobile_discover_item_translations (discover_item_id, locale, title)
SELECT id, 'en',
  CASE slug
    WHEN 'old-town'        THEN 'Old Town Al Ula'
    WHEN 'winter-tantora'  THEN 'Winter at Tantora'
    WHEN 'oasis-walk'      THEN 'Oasis Farm Walk'
    WHEN 'rock-climbing'   THEN 'Rock Climbing'
    WHEN 'alula-cuisine'   THEN 'Traditional Cuisine'
    WHEN 'hot-air-balloon' THEN 'Hot Air Balloon'
  END
FROM mobile_discover_items
ON CONFLICT DO NOTHING;

-- ────────────────────────────────────────────────────────────
-- 6. Promotions
-- ────────────────────────────────────────────────────────────
INSERT INTO promotions (id, slug, discount_percent, accent_color, cta_url, is_active, sort_order) VALUES
  (gen_random_uuid(), 'visit-card', 45, '#17A8FF', 'https://www.experiencealula.com', true, 1)
ON CONFLICT DO NOTHING;

INSERT INTO promotion_translations (promotion_id, locale, eyebrow, title, summary, cta_label)
SELECT id, 'en', 'Visit Card', 'Enjoy up to 45% off', 'Unlock exclusive discounts at partner hotels, restaurants, and experiences across Al Ula.', 'Get it now'
FROM promotions WHERE slug = 'visit-card'
ON CONFLICT DO NOTHING;
