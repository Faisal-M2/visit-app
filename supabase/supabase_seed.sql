-- ============================================================
-- Visit Al Ula — Full Database Seed  (re-runnable)
-- Run this in: Supabase Dashboard → SQL Editor → New query
-- Step 1: Run the SELECT at the top to see what's in the DB.
-- Step 2: Run the rest to wipe & re-seed everything cleanly.
-- ============================================================

-- ── Diagnostic: see current destination rows & their image_url
SELECT id, title, image_url FROM mobile_destinations LIMIT 20;

-- ── Stop here if you only want to inspect. ──────────────────
-- ── To fully re-seed, select from TRUNCATE onwards and run. ─

TRUNCATE mobile_destinations, mobile_discover, mobile_categories,
         mobile_navigation, mobile_promotions, mobile_copy RESTART IDENTITY CASCADE;

-- ────────────────────────────────────────────────────────────
-- 1. mobile_copy  (all app text)
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_copy (key, value, locale) VALUES
  ('brand.word',            'visit',                                        'en'),
  ('location.default',      'Al Ula ✦',                                     'en'),
  ('app.title',             'Visit Al Ula',                                 'en'),
  ('home.hero.summary',     'Curated heritage, stays, events, dining, and desert moments', 'en'),
  ('welcome.greeting',      'Welcome to Al Ula',                            'en'),
  ('welcome.summary',       'Save your Visit Card, rewards, and custom itinerary.', 'en'),
  ('section.discoverMore',  'Discover More',                                'en'),
  ('section.planByCategory','Plan by Category',                             'en'),
  ('action.seeAll',         'See all',                                      'en'),
  ('ticket.walletTitle',    'My Tickets',                                   'en'),
  ('ticket.walletSummary',  'All your booked experiences in one place. Tap a QR code to redeem at the venue.', 'en'),
  ('ticket.empty',          'No tickets yet — book an experience to get started.', 'en'),
  ('ticket.createDemo',     'Create ticket',                                'en'),
  ('ticket.scan',           'Scan ticket',                                  'en'),
  ('ticket.refreshQr',      'Refresh QR',                                   'en'),
  ('ticket.validUntil',     'Valid until',                                  'en'),
  ('ticket.unavailable',    'Tickets could not be loaded. Please try again.','en'),
  ('ticket.signInRequired', 'Sign in to book and manage your tickets.',     'en'),
  ('ticket.scanTitle',      'Scan Ticket',                                  'en'),
  ('ticket.scanSummary',    'Point the camera at a visitor''s QR code to verify their entry.', 'en'),
  ('ticket.startScanning',  'Start Scanning',                               'en'),
  ('ticket.verifying',      'Verifying…',                                   'en'),
  ('ticket.cancel',         'Cancel',                                       'en')
ON CONFLICT (key, locale) DO UPDATE SET value = EXCLUDED.value;

-- ────────────────────────────────────────────────────────────
-- 2. mobile_navigation  (5 tabs — stored reversed so the app
--    displays Home on the left after .reversed in code)
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_navigation (id, route_key, label, title, subtitle, icon_key, sort_order, locale) VALUES
  (gen_random_uuid(), 'essentials',   'Essentials',    'Profile',      'Your account & tickets',         'widgets_outlined',       1, 'en'),
  (gen_random_uuid(), 'map',          'Map',           'Explore Map',  'Find places near you',           'map_outlined',           2, 'en'),
  (gen_random_uuid(), 'favorites',    'Favorite',      'Favourites',   'Places you''ve saved',           'favorite_border',        3, 'en'),
  (gen_random_uuid(), 'ai_concierge', 'AI Concierge',  'AI Concierge', 'Your personal travel assistant', 'auto_awesome_outlined',  4, 'en'),
  (gen_random_uuid(), 'home',         'Home',          'Home',         'Discover Al Ula',                'home_outlined',          5, 'en')
ON CONFLICT DO NOTHING;

-- ────────────────────────────────────────────────────────────
-- 3. mobile_destinations  (hero cards on the home screen)
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_destinations (id, slug, title, subtitle, summary, description, image_url, price_label, price_from, currency_code, rating, booking_url, website_url, opening_hours, locale) VALUES
(
  gen_random_uuid(), 'hegra-after-dark',
  'Hegra After Dark',
  'UNESCO heritage trails, candlelit ambience, guided stories',
  'Walk among 2,000-year-old Nabataean tombs under a sky full of stars.',
  'Hegra — Saudi Arabia''s first UNESCO World Heritage Site — opens its gates after sunset for an intimate guided experience. Candlelit pathways wind between monumental rock-cut tombs as expert guides narrate the stories of the Nabataean civilisation. Limited capacity ensures an exclusive atmosphere.',
  'https://images.unsplash.com/photo-1509316785289-025f5b846b35?auto=format&fit=crop&w=800&q=80',
  'From SAR 350',
  350, 'SAR', 4.9,
  'https://www.experiencealula.com',
  'https://www.experiencealula.com/en/hegra',
  '[{"day":"Tue – Sun","time":"7:00 PM – 11:00 PM"},{"day":"Monday","time":"Closed"}]',
  'en'
),
(
  gen_random_uuid(), 'maraya-mirror-stage',
  'Maraya Concert Hall',
  'Mirror architecture in the heart of the desert',
  'The world''s largest mirrored building hosts world-class performances year-round.',
  'Maraya — meaning "mirror" in Arabic — is an architectural wonder clad entirely in mirrors, reflecting the rugged landscape of Ashar Valley. The 9,740 m² venue hosts concerts, galas, and cultural events drawing global artists to the desert stage.',
  'https://images.unsplash.com/photo-1493246507139-91e8fad9978e?auto=format&fit=crop&w=800&q=80',
  'From SAR 250',
  250, 'SAR', 4.8,
  'https://www.experiencealula.com',
  'https://maraya.sa',
  '[{"day":"Event nights only","time":"Check schedule"}]',
  'en'
),
(
  gen_random_uuid(), 'dadan-archaeological-site',
  'Dadan Ancient City',
  'Explore the ruins of a 1st-millennium BC kingdom',
  'Climb the ancient carved steps to the Lion Tombs and uncover the story of the Dadan and Lihyan kingdoms.',
  'Dadan was the capital of the Dadan and Lihyan kingdoms and one of the most advanced cities of the ancient Arabian Peninsula. The site features extraordinary lion tombs carved high into the cliff face.',
  'https://images.unsplash.com/photo-1539768942893-daf53e448371?auto=format&fit=crop&w=800&q=80',
  'From SAR 95',
  95, 'SAR', 4.7,
  'https://www.experiencealula.com',
  NULL,
  '[{"day":"Daily","time":"8:00 AM – 6:00 PM"}]',
  'en'
),
(
  gen_random_uuid(), 'elephant-rock-sunset',
  'Elephant Rock at Sunset',
  'Nature''s sculpture in golden hour light',
  'Watch the sun melt behind this iconic 52-metre natural rock formation.',
  'Jabal AlFil — Elephant Rock — is a naturally sculpted sandstone monolith that stands 52 metres high. As the sun descends, the rock glows amber and copper against the violet desert sky.',
  'https://images.unsplash.com/photo-1447752741719-da27a19de9bf?auto=format&fit=crop&w=800&q=80',
  'Free entry',
  0, 'SAR', 4.6,
  NULL,
  'https://www.experiencealula.com/en/elephant-rock',
  '[{"day":"Daily","time":"3:00 PM – 10:00 PM"}]',
  'en'
),
(
  gen_random_uuid(), 'desert-stargazing',
  'Desert Stargazing',
  'Astrophotography & telescope sessions in zero light pollution',
  'Al Ula''s remote desert is one of Arabia''s darkest skies.',
  'Led by certified astronomers, these nightly sessions take small groups deep into the desert valley where zero light pollution reveals the full depth of the cosmos.',
  'https://images.unsplash.com/photo-1419242902214-272b3f66ee7a?auto=format&fit=crop&w=800&q=80',
  'From SAR 180',
  180, 'SAR', 4.9,
  'https://www.experiencealula.com',
  NULL,
  '[{"day":"Daily","time":"8:30 PM – 12:00 AM"}]',
  'en'
),
(
  gen_random_uuid(), 'camel-trek-ashar-valley',
  'Camel Trek — Ashar Valley',
  'Sunrise ride through ancient valleys',
  'Sway through Ashar Valley on camelback as the first light of dawn turns the sandstone cliffs gold.',
  'A guided camel trek through the palm-fringed Ashar Valley offers the most authentic way to experience the landscape that has captivated travellers for millennia.',
  'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?auto=format&fit=crop&w=800&q=80',
  'From SAR 220',
  220, 'SAR', 4.5,
  'https://www.experiencealula.com',
  NULL,
  '[{"day":"Daily","time":"6:00 AM – 9:00 AM"},{"day":"Daily","time":"4:00 PM – 7:00 PM"}]',
  'en'
);

-- ────────────────────────────────────────────────────────────
-- 4. mobile_discover  (horizontal "Discover More" section)
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_discover (id, slug, title, image_url, sort_order, locale) VALUES
  (gen_random_uuid(), 'old-town',       'Old Town Al Ula',     'https://images.unsplash.com/photo-1548438294-1ad5d5f4f063?auto=format&fit=crop&w=400&q=80', 1, 'en'),
  (gen_random_uuid(), 'winter-at-ula',  'Winter at Tantora',   'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80', 2, 'en'),
  (gen_random_uuid(), 'oasis-walk',     'Oasis Farm Walk',     'https://images.unsplash.com/photo-1586348943529-beaae6c28db9?auto=format&fit=crop&w=400&q=80', 3, 'en'),
  (gen_random_uuid(), 'rock-climbing',  'Rock Climbing',       'https://images.unsplash.com/photo-1522163182402-834f871fd851?auto=format&fit=crop&w=400&q=80', 4, 'en'),
  (gen_random_uuid(), 'alula-cuisine',  'Traditional Cuisine', 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=400&q=80', 5, 'en'),
  (gen_random_uuid(), 'hot-air-balloon','Hot Air Balloon',     'https://images.unsplash.com/photo-1507608616759-54f48f0af0ee?auto=format&fit=crop&w=400&q=80', 6, 'en');

-- ────────────────────────────────────────────────────────────
-- 5. mobile_categories  (category grid)
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_categories (id, slug, icon_key, label, color_hex, sort_order, locale) VALUES
  (gen_random_uuid(), 'heritage',    'landscape_outlined',       'Heritage',    '#D8A94E', 1, 'en'),
  (gen_random_uuid(), 'dining',      'restaurant_outlined',      'Dining',      '#9A158F', 2, 'en'),
  (gen_random_uuid(), 'events',      'celebration_outlined',     'Events',      '#17A8FF', 3, 'en'),
  (gen_random_uuid(), 'stays',       'hotel_outlined',           'Stays',       '#9C27B0', 4, 'en'),
  (gen_random_uuid(), 'activities',  'local_activity_outlined',  'Activities',  '#4CAF50', 5, 'en'),
  (gen_random_uuid(), 'shopping',    'shopping_bag_outlined',    'Shopping',    '#FF5722', 6, 'en')
ON CONFLICT DO NOTHING;

-- ────────────────────────────────────────────────────────────
-- 6. mobile_promotions  (promo / visit card banner)
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_promotions (id, slug, eyebrow, title, summary, cta_label, discount_percent, accent_color, cta_url, sort_order, locale) VALUES
  (
    gen_random_uuid(), 'visit-card-launch',
    'Visit Card',
    'Enjoy up to 45% off',
    'Unlock exclusive discounts at partner hotels, restaurants, and experiences across Al Ula.',
    'Get it now',
    45, '#17A8FF',
    'https://www.experiencealula.com',
    1, 'en'
  )
ON CONFLICT DO NOTHING;
