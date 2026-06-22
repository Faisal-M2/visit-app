-- ─────────────────────────────────────────────────────────────
-- Offers — CMS-backed partner-deal cards (Home "Explore offers" + Visit Card)
-- Mirrors the promotions → promotion_translations → mobile_promotions pattern.
-- An offer optionally links to an events row (ON DELETE SET NULL).
-- ─────────────────────────────────────────────────────────────

-- 1. Base table
CREATE TABLE IF NOT EXISTS public.offers (
  id               uuid          NOT NULL DEFAULT gen_random_uuid(),
  slug             text          NOT NULL,
  event_id         uuid,
  offer_type       text          NOT NULL DEFAULT 'discount',
  discount_percent integer,
  discount_amount  numeric(10,2),
  accent_color     text,
  image_url        text          NOT NULL DEFAULT '',
  logo_url         text,
  is_active        boolean       NOT NULL DEFAULT true,
  starts_at        timestamp with time zone,
  ends_at          timestamp with time zone,
  sort_order       integer       NOT NULL DEFAULT 0,
  created_at       timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT offers_pkey PRIMARY KEY (id),
  CONSTRAINT offers_slug_key UNIQUE (slug),
  CONSTRAINT offers_event_id_fkey FOREIGN KEY (event_id)
    REFERENCES public.events (id) ON DELETE SET NULL,
  CONSTRAINT offers_offer_type_check
    CHECK (offer_type IN ('discount', 'gift', 'freebie', 'bundle', 'other')),
  CONSTRAINT offers_discount_percent_check
    CHECK (discount_percent IS NULL OR (discount_percent >= 0 AND discount_percent <= 100))
);

-- 2. Translations (one row per locale)
CREATE TABLE IF NOT EXISTS public.offer_translations (
  offer_id         uuid NOT NULL,
  locale           text NOT NULL,
  title            text NOT NULL,
  category         text NOT NULL DEFAULT '',
  description      text NOT NULL DEFAULT '',
  price_label      text NOT NULL DEFAULT '',
  old_price_label  text NOT NULL DEFAULT '',
  redemption_terms text,
  CONSTRAINT offer_translations_pkey PRIMARY KEY (offer_id, locale),
  CONSTRAINT offer_translations_offer_id_fkey FOREIGN KEY (offer_id)
    REFERENCES public.offers (id) ON DELETE CASCADE,
  CONSTRAINT offer_translations_locale_check
    CHECK (locale IN ('ar', 'en'))
);

-- 3. Indexes
CREATE INDEX IF NOT EXISTS offers_slug_idx ON public.offers USING btree (slug);
CREATE INDEX IF NOT EXISTS offers_event_id_idx ON public.offers USING btree (event_id);
CREATE INDEX IF NOT EXISTS offers_is_active_idx ON public.offers USING btree (is_active);

-- 4. RLS — public read (content is public, same as promotions)
ALTER TABLE public.offers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.offer_translations ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "public read offers" ON public.offers;
CREATE POLICY "public read offers" ON public.offers
  FOR SELECT TO public USING (true);

DROP POLICY IF EXISTS "public read offer translations" ON public.offer_translations;
CREATE POLICY "public read offer translations" ON public.offer_translations
  FOR SELECT TO public USING (true);

-- 5. Mobile view — flatten base + translations, expose event slug, filter active + window
CREATE OR REPLACE VIEW public.mobile_offers AS
SELECT
  o.id,
  o.slug,
  ot.locale,
  ot.title,
  ot.category,
  ot.description,
  ot.price_label,
  ot.old_price_label,
  ot.redemption_terms,
  o.offer_type,
  o.discount_percent,
  o.discount_amount,
  o.accent_color,
  o.image_url,
  o.logo_url,
  o.event_id,
  e.slug AS event_slug,
  o.sort_order
FROM public.offers o
JOIN public.offer_translations ot ON ot.offer_id = o.id
LEFT JOIN public.events e ON e.id = o.event_id
WHERE o.is_active = true
  AND (o.starts_at IS NULL OR o.starts_at <= now())
  AND (o.ends_at   IS NULL OR o.ends_at   >= now());

REVOKE SELECT ON public.mobile_offers FROM anon, authenticated;
GRANT  SELECT ON public.mobile_offers TO   anon, authenticated;
