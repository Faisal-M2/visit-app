-- ─────────────────────────────────────────────────────────────
-- Seed offers — preserves the two offers previously shipped in the bundled
-- translation JSON (homeContent.offers in en.json / ar.json) so migrating to
-- the DB introduces no content gap. Idempotent (safe to re-run).
-- ─────────────────────────────────────────────────────────────

INSERT INTO public.offers (slug, offer_type, image_url, sort_order)
VALUES
  ('grand-hyatt', 'discount',
   'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=900&q=80', 0),
  ('jareed-restaurant', 'discount',
   'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&w=900&q=80', 1)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.offer_translations
  (offer_id, locale, title, category, description, price_label, old_price_label)
SELECT o.id, v.locale, v.title, v.category, v.description, v.price_label, v.old_price_label
FROM (
  VALUES
    ('grand-hyatt', 'en', 'Grand Hyatt', 'Accommodation',
     'Experience world-class luxury at Grand Hyatt, offering elegant accommodations, fine dining, and exceptional hospitality in the heart of Al Khobar.',
     'Starting from SAR 783', 'SAR 930'),
    ('grand-hyatt', 'ar', 'فندق جراند حياة', 'الفنادق والمنتجعات',
     'استمتع بالفخامة العالمية في جراند حياة مع إقامة أنيقة وتجارب طعام راقية وضيافة استثنائية في قلب الخبر.',
     'SAR 783', ''),
    ('jareed-restaurant', 'en', 'Jareed Restaurant', 'Food',
     'Where exceptional flavors meet a calm atmosphere, offering a rich dining experience inspired by local tastes in a warm and welcoming setting.',
     'Starting from SAR 160 per person', ''),
    ('jareed-restaurant', 'ar', 'مطعم جريد', 'أفضل المطاعم',
     'حيث تلتقي النكهات الاستثنائية بالأجواء الهادئة لتجربة طعام غنية مستوحاة من الذائقة المحلية.',
     'SAR 160', '')
) AS v(slug, locale, title, category, description, price_label, old_price_label)
JOIN public.offers o ON o.slug = v.slug
ON CONFLICT (offer_id, locale) DO NOTHING;
