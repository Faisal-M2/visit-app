-- BACKUP of the original public.mobile_destinations view definition,
-- captured 2026-06-11 before adding a `category` column.
-- To revert the category change, run this exact statement.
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
    d.created_at
   FROM destinations d
     JOIN destination_translations dt ON dt.destination_id = d.id
     LEFT JOIN LATERAL ( SELECT ma.url
           FROM media_assets ma
          WHERE ma.entity_type = 'destination'::text AND ma.entity_id = d.id AND ma.role = 'hero'::text
          ORDER BY ma.sort_order
         LIMIT 1) hero ON true
     LEFT JOIN LATERAL ( SELECT jsonb_agg(jsonb_build_object('day', doh.day_label, 'time', doh.time_display, 'sort_order', doh.sort_order) ORDER BY doh.sort_order) AS items
           FROM destination_opening_hours doh
          WHERE doh.destination_id = d.id AND doh.locale = dt.locale) hours ON true
  WHERE d.city_id = '11111111-1111-1111-1111-111111112001'::uuid;
