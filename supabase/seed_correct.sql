-- ============================================================
-- Visit Al Ula — Seed Data (Fixed Schema)
-- Populates destinations, images, and navigation items
-- ============================================================

-- Al Ula city ID
-- 11111111-1111-1111-1111-111111112001

-- ────────────────────────────────────────────────────────────
-- 1. Create destination records (6 destinations)
-- ────────────────────────────────────────────────────────────
INSERT INTO destinations
  (id, city_id, slug, destination_type, price_level,
   duration_minutes, is_featured, is_recommended,
   latitude, longitude, price_from, currency_code, rating,
   booking_url, website_url)
VALUES
  -- Hegra After Dark
  (gen_random_uuid(), '11111111-1111-1111-1111-111111112001'::uuid,
   'hegra-after-dark', 'heritage', 'moderate',
   120, true, true,
   26.1597, 37.9375,
   350, 'SAR', 4.9,
   'https://www.experiencealula.com', 'https://www.experiencealula.com/en/hegra'),

  -- Maraya Concert Hall
  (gen_random_uuid(), '11111111-1111-1111-1111-111111112001'::uuid,
   'maraya-concert-hall', 'entertainment', 'expensive',
   180, true, true,
   26.1509, 37.8881,
   250, 'SAR', 4.8,
   'https://www.experiencealula.com', 'https://maraya.sa'),

  -- Dadan Ancient City
  (gen_random_uuid(), '11111111-1111-1111-1111-111111112001'::uuid,
   'dadan-ancient-city', 'heritage', 'budget',
   180, true, true,
   26.5289, 37.8622,
   95, 'SAR', 4.7,
   'https://www.experiencealula.com', NULL),

  -- Elephant Rock at Sunset
  (gen_random_uuid(), '11111111-1111-1111-1111-111111112001'::uuid,
   'elephant-rock-sunset', 'nature', 'free',
   60, true, true,
   26.1381, 37.8744,
   0, 'SAR', 4.6,
   NULL, 'https://www.experiencealula.com/en/elephant-rock'),

  -- Desert Stargazing
  (gen_random_uuid(), '11111111-1111-1111-1111-111111112001'::uuid,
   'desert-stargazing', 'adventure', 'moderate',
   240, true, true,
   26.2100, 37.9200,
   180, 'SAR', 4.9,
   'https://www.experiencealula.com', NULL),

  -- Camel Trek — Ashar Valley
  (gen_random_uuid(), '11111111-1111-1111-1111-111111112001'::uuid,
   'camel-trek-ashar-valley', 'adventure', 'moderate',
   180, true, true,
   26.1800, 37.9000,
   220, 'SAR', 4.5,
   'https://www.experiencealula.com', NULL);

-- Store the destination IDs for reference (will be inserted in next queries)
-- Note: We can't directly reference them yet, so we'll use subqueries

-- ────────────────────────────────────────────────────────────
-- 2. Add translations for each destination
-- ────────────────────────────────────────────────────────────
INSERT INTO destination_translations
  (destination_id, locale, title, subtitle, summary, description)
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
    WHEN 'hegra-after-dark' THEN 'UNESCO heritage trails, candlelit ambience, guided stories'
    WHEN 'maraya-concert-hall' THEN 'Mirror architecture in the heart of the desert'
    WHEN 'dadan-ancient-city' THEN 'Ruins of a 1st-millennium BC kingdom'
    WHEN 'elephant-rock-sunset' THEN 'Nature''s sculpture in golden hour light'
    WHEN 'desert-stargazing' THEN 'Telescope sessions under zero light pollution'
    WHEN 'camel-trek-ashar-valley' THEN 'Sunrise ride through ancient valleys'
  END,
  CASE slug
    WHEN 'hegra-after-dark' THEN 'Walk among 2,000-year-old Nabataean tombs under a sky full of stars.'
    WHEN 'maraya-concert-hall' THEN 'The world''s largest mirrored building hosts world-class performances year-round.'
    WHEN 'dadan-ancient-city' THEN 'Climb the ancient carved steps to the Lion Tombs and uncover the Dadan and Lihyan kingdoms.'
    WHEN 'elephant-rock-sunset' THEN 'Watch the sun melt behind this iconic 52-metre natural rock formation.'
    WHEN 'desert-stargazing' THEN 'Al Ula''s remote desert is one of Arabia''s darkest skies.'
    WHEN 'camel-trek-ashar-valley' THEN 'Sway through Ashar Valley on camelback as the first light of dawn turns the sandstone cliffs gold.'
  END,
  CASE slug
    WHEN 'hegra-after-dark' THEN 'Hegra — Saudi Arabia''s first UNESCO World Heritage Site — opens its gates after sunset for an intimate guided experience. Candlelit pathways wind between monumental rock-cut tombs as expert guides narrate the stories of the Nabataean civilisation.'
    WHEN 'maraya-concert-hall' THEN 'Maraya — meaning "mirror" in Arabic — is clad entirely in mirrors, reflecting the rugged landscape of Ashar Valley. The 9,740 m² venue hosts concerts, galas, and cultural events drawing global artists to the desert stage.'
    WHEN 'dadan-ancient-city' THEN 'Dadan was the capital of the Dadan and Lihyan kingdoms — one of the most advanced cities of the ancient Arabian Peninsula. Lion tombs are carved high into the cliff face, thought to be royal burial chambers dating back 3,000 years.'
    WHEN 'elephant-rock-sunset' THEN 'Jabal AlFil — Elephant Rock — is a naturally sculpted sandstone monolith 52 metres high. As the sun descends, the rock glows amber and copper against the violet desert sky.'
    WHEN 'desert-stargazing' THEN 'Led by certified astronomers, nightly sessions take small groups deep into the desert where zero light pollution reveals the full depth of the cosmos. Powerful telescopes, blankets, hot tea, and traditional dates.'
    WHEN 'camel-trek-ashar-valley' THEN 'A guided camel trek through the palm-fringed Ashar Valley offers the most authentic way to experience the landscape. Departures at sunrise and late afternoon. Suitable for all ages.'
  END
FROM destinations
WHERE slug IN ('hegra-after-dark', 'maraya-concert-hall', 'dadan-ancient-city', 'elephant-rock-sunset', 'desert-stargazing', 'camel-trek-ashar-valley')
  AND city_id = '11111111-1111-1111-1111-111111112001'::uuid
ON CONFLICT DO NOTHING;

-- ────────────────────────────────────────────────────────────
-- 3. Add media assets (images) for each destination
-- ────────────────────────────────────────────────────────────
INSERT INTO media_assets
  (entity_type, entity_id, url, alt_en, alt_ar, role, sort_order)
SELECT 'destination', id,
  CASE slug
    WHEN 'hegra-after-dark' THEN 'https://picsum.photos/id/96/800/600'
    WHEN 'maraya-concert-hall' THEN 'https://picsum.photos/id/42/800/600'
    WHEN 'dadan-ancient-city' THEN 'https://picsum.photos/id/29/800/600'
    WHEN 'elephant-rock-sunset' THEN 'https://picsum.photos/id/67/800/600'
    WHEN 'desert-stargazing' THEN 'https://picsum.photos/id/110/800/600'
    WHEN 'camel-trek-ashar-valley' THEN 'https://picsum.photos/id/76/800/600'
  END,
  CASE slug
    WHEN 'hegra-after-dark' THEN 'Hegra After Dark'
    WHEN 'maraya-concert-hall' THEN 'Maraya Concert Hall'
    WHEN 'dadan-ancient-city' THEN 'Dadan Ancient City'
    WHEN 'elephant-rock-sunset' THEN 'Elephant Rock at Sunset'
    WHEN 'desert-stargazing' THEN 'Desert Stargazing'
    WHEN 'camel-trek-ashar-valley' THEN 'Camel Trek'
  END,
  'Primary image', 'primary', 1
FROM destinations
WHERE slug IN ('hegra-after-dark', 'maraya-concert-hall', 'dadan-ancient-city', 'elephant-rock-sunset', 'desert-stargazing', 'camel-trek-ashar-valley')
  AND city_id = '11111111-1111-1111-1111-111111112001'::uuid
ON CONFLICT DO NOTHING;
