-- ============================================================
-- Visit Al Ula — Full Database Seed  (re-runnable via CLI)
-- npx supabase db execute --file supabase/seed.sql
-- Images use picsum.photos/id/{n} — stable, no redirects.
-- ============================================================

TRUNCATE mobile_destinations, mobile_discover, mobile_categories,
         mobile_navigation, mobile_promotions, mobile_copy
         RESTART IDENTITY CASCADE;

-- ────────────────────────────────────────────────────────────
-- 1. mobile_copy
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_copy (key, value, locale) VALUES
  ('brand.word',            'visit',                                                                              'en'),
  ('location.default',      'Al Ula ✦',                                                                          'en'),
  ('app.title',             'Visit Al Ula',                                                                      'en'),
  ('home.hero.summary',     'Curated heritage, stays, events, dining, and desert moments',                       'en'),
  ('welcome.greeting',      'Welcome to Al Ula',                                                                 'en'),
  ('welcome.summary',       'Save your Visit Card, rewards, and custom itinerary.',                              'en'),
  ('section.discoverMore',  'Discover More',                                                                     'en'),
  ('section.planByCategory','Plan by Category',                                                                  'en'),
  ('action.seeAll',         'See all',                                                                           'en'),
  ('ticket.walletTitle',    'My Tickets',                                                                        'en'),
  ('ticket.walletSummary',  'All your booked experiences in one place. Tap a QR code to redeem at the venue.',  'en'),
  ('ticket.empty',          'No tickets yet — book an experience to get started.',                               'en'),
  ('ticket.createDemo',     'Create ticket',                                                                     'en'),
  ('ticket.scan',           'Scan ticket',                                                                       'en'),
  ('ticket.refreshQr',      'Refresh QR',                                                                        'en'),
  ('ticket.validUntil',     'Valid until',                                                                       'en'),
  ('ticket.unavailable',    'Tickets could not be loaded. Please try again.',                                    'en'),
  ('ticket.signInRequired', 'Sign in to book and manage your tickets.',                                          'en'),
  ('ticket.scanTitle',      'Scan Ticket',                                                                       'en'),
  ('ticket.scanSummary',    'Point the camera at a visitor''s QR code to verify their entry.',                  'en'),
  ('ticket.startScanning',  'Start Scanning',                                                                    'en'),
  ('ticket.verifying',      'Verifying…',                                                                        'en'),
  ('ticket.cancel',         'Cancel',                                                                            'en')
ON CONFLICT (key, locale) DO UPDATE SET value = EXCLUDED.value;

-- ────────────────────────────────────────────────────────────
-- 2. mobile_navigation  (sort_order reversed so Home is left)
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_navigation (id, route_key, label, title, subtitle, icon_key, sort_order, locale) VALUES
  (gen_random_uuid(), 'essentials',   'Essentials',   'Profile',       'Your account & tickets',         'widgets_outlined',      1, 'en'),
  (gen_random_uuid(), 'map',          'Map',          'Explore Map',   'Find places near you',           'map_outlined',          2, 'en'),
  (gen_random_uuid(), 'favorites',    'Favorite',     'Favourites',    'Places you''ve saved',           'favorite_border',       3, 'en'),
  (gen_random_uuid(), 'ai_concierge', 'AI Concierge', 'AI Concierge',  'Your personal travel assistant', 'auto_awesome_outlined', 4, 'en'),
  (gen_random_uuid(), 'home',         'Home',         'Home',          'Discover Al Ula',                'home_outlined',         5, 'en');

-- ────────────────────────────────────────────────────────────
-- 3. mobile_destinations
--    Images: picsum.photos/id/{n}/800/600 — permanent & direct
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_destinations
  (id, slug, title, subtitle, summary, description,
   image_url, price_label, price_from, currency_code,
   rating, booking_url, website_url, opening_hours, locale)
VALUES
(
  gen_random_uuid(), 'hegra-after-dark',
  'Hegra After Dark',
  'UNESCO heritage trails, candlelit ambience, guided stories',
  'Walk among 2,000-year-old Nabataean tombs under a sky full of stars.',
  'Hegra — Saudi Arabia''s first UNESCO World Heritage Site — opens its gates after sunset for an intimate guided experience. Candlelit pathways wind between monumental rock-cut tombs as expert guides narrate the stories of the Nabataean civilisation.',
  'https://picsum.photos/id/96/800/600',
  'From SAR 350', 350, 'SAR', 4.9,
  'https://www.experiencealula.com', 'https://www.experiencealula.com/en/hegra',
  '[{"day":"Tue – Sun","time":"7:00 PM – 11:00 PM"},{"day":"Monday","time":"Closed"}]', 'en'
),
(
  gen_random_uuid(), 'maraya-concert-hall',
  'Maraya Concert Hall',
  'Mirror architecture in the heart of the desert',
  'The world''s largest mirrored building hosts world-class performances year-round.',
  'Maraya — meaning "mirror" in Arabic — is clad entirely in mirrors, reflecting the rugged landscape of Ashar Valley. The 9,740 m² venue hosts concerts, galas, and cultural events drawing global artists to the desert stage.',
  'https://picsum.photos/id/42/800/600',
  'From SAR 250', 250, 'SAR', 4.8,
  'https://www.experiencealula.com', 'https://maraya.sa',
  '[{"day":"Event nights only","time":"Check schedule"}]', 'en'
),
(
  gen_random_uuid(), 'dadan-ancient-city',
  'Dadan Ancient City',
  'Ruins of a 1st-millennium BC kingdom',
  'Climb the ancient carved steps to the Lion Tombs and uncover the Dadan and Lihyan kingdoms.',
  'Dadan was the capital of the Dadan and Lihyan kingdoms — one of the most advanced cities of the ancient Arabian Peninsula. Lion tombs are carved high into the cliff face, thought to be royal burial chambers dating back 3,000 years.',
  'https://picsum.photos/id/29/800/600',
  'From SAR 95', 95, 'SAR', 4.7,
  'https://www.experiencealula.com', NULL,
  '[{"day":"Daily","time":"8:00 AM – 6:00 PM"}]', 'en'
),
(
  gen_random_uuid(), 'elephant-rock-sunset',
  'Elephant Rock at Sunset',
  'Nature''s sculpture in golden hour light',
  'Watch the sun melt behind this iconic 52-metre natural rock formation.',
  'Jabal AlFil — Elephant Rock — is a naturally sculpted sandstone monolith 52 metres high. As the sun descends, the rock glows amber and copper against the violet desert sky.',
  'https://picsum.photos/id/67/800/600',
  'Free entry', 0, 'SAR', 4.6,
  NULL, 'https://www.experiencealula.com/en/elephant-rock',
  '[{"day":"Daily","time":"3:00 PM – 10:00 PM"}]', 'en'
),
(
  gen_random_uuid(), 'desert-stargazing',
  'Desert Stargazing',
  'Telescope sessions under zero light pollution',
  'Al Ula''s remote desert is one of Arabia''s darkest skies.',
  'Led by certified astronomers, nightly sessions take small groups deep into the desert where zero light pollution reveals the full depth of the cosmos. Powerful telescopes, blankets, hot tea, and traditional dates.',
  'https://picsum.photos/id/110/800/600',
  'From SAR 180', 180, 'SAR', 4.9,
  'https://www.experiencealula.com', NULL,
  '[{"day":"Daily","time":"8:30 PM – 12:00 AM"}]', 'en'
),
(
  gen_random_uuid(), 'camel-trek-ashar-valley',
  'Camel Trek — Ashar Valley',
  'Sunrise ride through ancient valleys',
  'Sway through Ashar Valley on camelback as the first light of dawn turns the sandstone cliffs gold.',
  'A guided camel trek through the palm-fringed Ashar Valley offers the most authentic way to experience the landscape. Departures at sunrise and late afternoon. Suitable for all ages.',
  'https://picsum.photos/id/76/800/600',
  'From SAR 220', 220, 'SAR', 4.5,
  'https://www.experiencealula.com', NULL,
  '[{"day":"Daily","time":"6:00 AM – 9:00 AM"},{"day":"Daily","time":"4:00 PM – 7:00 PM"}]', 'en'
);

-- ────────────────────────────────────────────────────────────
-- 4. mobile_discover
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_discover (id, slug, title, image_url, sort_order, locale) VALUES
  (gen_random_uuid(), 'old-town',        'Old Town Al Ula',     'https://picsum.photos/id/119/400/500', 1, 'en'),
  (gen_random_uuid(), 'winter-tantora',  'Winter at Tantora',   'https://picsum.photos/id/145/400/500', 2, 'en'),
  (gen_random_uuid(), 'oasis-walk',      'Oasis Farm Walk',     'https://picsum.photos/id/116/400/500', 3, 'en'),
  (gen_random_uuid(), 'rock-climbing',   'Rock Climbing',       'https://picsum.photos/id/64/400/500',  4, 'en'),
  (gen_random_uuid(), 'alula-cuisine',   'Traditional Cuisine', 'https://picsum.photos/id/103/400/500', 5, 'en'),
  (gen_random_uuid(), 'hot-air-balloon', 'Hot Air Balloon',     'https://picsum.photos/id/77/400/500',  6, 'en');

-- ────────────────────────────────────────────────────────────
-- 5. mobile_categories
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_categories (id, slug, icon_key, label, color_hex, sort_order, locale) VALUES
  (gen_random_uuid(), 'heritage',   'landscape_outlined',      'Heritage',   '#D8A94E', 1, 'en'),
  (gen_random_uuid(), 'dining',     'restaurant_outlined',     'Dining',     '#9A158F', 2, 'en'),
  (gen_random_uuid(), 'events',     'celebration_outlined',    'Events',     '#17A8FF', 3, 'en'),
  (gen_random_uuid(), 'stays',      'hotel_outlined',          'Stays',      '#9C27B0', 4, 'en'),
  (gen_random_uuid(), 'activities', 'local_activity_outlined', 'Activities', '#4CAF50', 5, 'en'),
  (gen_random_uuid(), 'shopping',   'shopping_bag_outlined',   'Shopping',   '#FF5722', 6, 'en');

-- ────────────────────────────────────────────────────────────
-- 6. mobile_promotions
-- ────────────────────────────────────────────────────────────
INSERT INTO mobile_promotions
  (id, slug, eyebrow, title, summary, cta_label,
   discount_percent, accent_color, cta_url, sort_order, locale)
VALUES (
  gen_random_uuid(), 'visit-card',
  'Visit Card',
  'Enjoy up to 45% off',
  'Unlock exclusive discounts at partner hotels, restaurants, and experiences across Al Ula.',
  'Get it now',
  45, '#17A8FF', 'https://www.experiencealula.com',
  1, 'en'
);
