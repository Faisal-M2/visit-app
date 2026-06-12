-- ============================================================
-- Test event priced at 0.50 SAR (50 halalas)
-- ------------------------------------------------------------
-- Used to exercise the real Moyasar payment + ticket flow with
-- the smallest possible charge.
--
-- The app charges price_from * 100 halalas (see destination_detail_view
-- _amountHalalas), so price_from = 0.5 => 50 halalas => 0.50 SAR.
--
-- IMPORTANT: on the hosted DB, `mobile_destinations` is a VIEW assembled
-- from these base tables (destinations + destination_translations [+ media_assets]),
-- so you do NOT (and cannot) insert into it directly. Insert into the base
-- tables below and the view will surface the row automatically.
-- ============================================================

-- Fixed id so re-running this migration is idempotent and both tables match.
-- 11111111-1111-1111-1111-111111112001 is the AlUla city seeded in
-- 20260531000001_seed_all_data.sql.

-- 1. Normalized destination (read by the payment RPC to create the ticket).
INSERT INTO destinations
  (id, city_id, slug, destination_type, price_level,
   duration_minutes, is_featured, is_recommended,
   latitude, longitude, price_from, currency_code, rating,
   booking_url, website_url)
VALUES
  ('eee00000-0000-0000-0000-0000000000ee'::uuid,
   '11111111-1111-1111-1111-111111112001'::uuid,
   'test-event-half-sar', 'entertainment', 'budget',
   60, true, true, 26.1509, 37.8881,
   0.5, 'SAR', 5.0,
   NULL, NULL)
ON CONFLICT (id) DO UPDATE
  SET price_from = EXCLUDED.price_from,
      currency_code = EXCLUDED.currency_code;

-- 2. English translation for the normalized destination.
INSERT INTO destination_translations
  (destination_id, locale, title, subtitle, summary, description)
VALUES
  ('eee00000-0000-0000-0000-0000000000ee'::uuid, 'en',
   'Test Event (0.50 SAR)',
   'Payment test ticket',
   'A 0.50 SAR test event for verifying the booking and payment flow.',
   'This is a test event priced at 0.50 SAR (50 halalas). Use it to verify the end-to-end Moyasar payment and ticket-creation flow with the smallest possible real charge.')
ON CONFLICT (destination_id, locale) DO UPDATE
  SET title = EXCLUDED.title;

-- NOTE: `mobile_destinations` is a VIEW over the two tables above (plus
-- media_assets for the image), so there is no third insert. The view row
-- appears automatically. If the view INNER-joins media_assets (i.e. the
-- event needs an image to show), also insert a hero image — uncomment:
--
-- INSERT INTO media_assets (entity_type, entity_id, url, role, sort_order)
-- VALUES ('destination', 'eee00000-0000-0000-0000-0000000000ee'::uuid,
--         'https://YOUR-IMAGE-URL.jpg', 'hero', 0)
-- ON CONFLICT DO NOTHING;
