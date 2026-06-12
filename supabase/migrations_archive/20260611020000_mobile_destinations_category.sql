-- ============================================================
-- public.mobile_destinations VIEW: surface Sharqia (Eastern Province) content
-- and expose a derived `category` column for the Home category grid.
--
-- - Filters to cities in region 'sharqia' (al-ahsa, al-khobar, dammam, qatif).
--   The old 'alula' direction is intentionally excluded (its rows remain in the
--   base tables but no longer surface to the app — non-destructive).
-- - `category` maps the free-text destinations.destination_type to the themed
--   category slugs used by the app's translation-asset categoryItems
--   (today | this-week | seasons | entertainment | experiences | mice | concerts
--    | nature-outdoor | sports | wellness | stay | food | history-heritage
--    | shopping | art-culture).
--
-- Additive + reversible view change; no table/data changes, no impact on
-- bookings/payments. Original AlUla-filtered view: backup_mobile_destinations_view.sql
-- ============================================================
CREATE OR REPLACE VIEW public.mobile_destinations AS
 SELECT d.id,
    d.slug,
    dt.locale,
    dt.title,
    COALESCE(dt.subtitle, ''::text) AS subtitle,
    dt.summary,
    dt.description,
    COALESCE(hero.url, ''::text) AS image_url,
    d.price_from,
    d.currency_code,
        CASE
            WHEN d.price_from IS NULL THEN NULL::text
            ELSE (d.currency_code || ' '::text) || TRIM(BOTH FROM to_char(d.price_from, 'FM999999990.##'::text))
        END AS price_label,
    d.rating,
    d.booking_url,
    d.website_url,
    d.duration_minutes,
    d.is_featured,
    d.is_recommended,
    COALESCE(hours.items, '[]'::jsonb) AS opening_hours,
    d.created_at,
    -- Themed category slug (matches translation-asset categoryItems ids).
        CASE
            WHEN lower(d.destination_type) ~ 'heritage|history|archaeolog|landmark|oasis' THEN 'history-heritage'
            WHEN lower(d.destination_type) ~ 'concert|music'                               THEN 'concerts'
            WHEN lower(d.destination_type) ~ 'entertainment|show|theat'                    THEN 'entertainment'
            WHEN lower(d.destination_type) ~ 'nature|outdoor|beach|desert|park|hik|waterfront|corniche|coast|sea|island' THEN 'nature-outdoor'
            WHEN lower(d.destination_type) ~ 'sport|adventure|trek|dive|surf'              THEN 'sports'
            WHEN lower(d.destination_type) ~ 'spa|wellness|relax'                          THEN 'wellness'
            WHEN lower(d.destination_type) ~ 'stay|hotel|resort|glamp|lodge|camp'          THEN 'stay'
            WHEN lower(d.destination_type) ~ 'dining|food|restaurant|cuisine|cafe'         THEN 'food'
            WHEN lower(d.destination_type) ~ 'shop|market|souk|mall|store'                 THEN 'shopping'
            WHEN lower(d.destination_type) ~ 'art|culture|museum|gallery'                  THEN 'art-culture'
            ELSE 'experiences'
        END AS category
   FROM destinations d
     JOIN cities ci ON ci.id = d.city_id
     JOIN destination_translations dt ON dt.destination_id = d.id
     LEFT JOIN LATERAL ( SELECT ma.url
           FROM media_assets ma
          WHERE ma.entity_type = 'destination'::text AND ma.entity_id = d.id AND ma.role = 'hero'::text
          ORDER BY ma.sort_order
         LIMIT 1) hero ON true
     LEFT JOIN LATERAL ( SELECT jsonb_agg(jsonb_build_object('day', doh.day_label, 'time', doh.time_display, 'sort_order', doh.sort_order) ORDER BY doh.sort_order) AS items
           FROM destination_opening_hours doh
          WHERE doh.destination_id = d.id AND doh.locale = dt.locale) hours ON true
  WHERE ci.region = 'sharqia'::text;
