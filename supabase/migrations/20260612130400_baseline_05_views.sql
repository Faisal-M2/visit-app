-- Baseline: views (mobile_* app views + gated public_* analytics views).

CREATE OR REPLACE VIEW public.mobile_categories AS  SELECT c.id,
    c.slug,
    ct.locale,
    ct.name AS label,
    ct.description,
    COALESCE(c.icon_key, 'widgets_outlined'::text) AS icon_key,
    COALESCE(c.color_hex, '#777781'::text) AS color_hex,
    c.sort_order
   FROM categories c
     JOIN category_translations ct ON ct.category_id = c.id
  WHERE c.id = ANY (ARRAY['22222222-2222-2222-2222-222222223001'::uuid, '22222222-2222-2222-2222-222222223002'::uuid, '22222222-2222-2222-2222-222222223003'::uuid, '22222222-2222-2222-2222-222222223004'::uuid, '22222222-2222-2222-2222-222222223005'::uuid, '22222222-2222-2222-2222-222222223006'::uuid, '22222222-2222-2222-2222-222222223007'::uuid, '22222222-2222-2222-2222-222222223008'::uuid]);

CREATE OR REPLACE VIEW public.mobile_copy AS  SELECT replace(key, 'mobile.'::text, ''::text) AS key,
    locale,
    value
   FROM ui_translations
  WHERE key ~~ 'mobile.%'::text;

CREATE OR REPLACE VIEW public.mobile_destinations AS  SELECT d.id,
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
        CASE
            WHEN lower(d.destination_type) ~ 'heritage|history|archaeolog|landmark|oasis'::text THEN 'history-heritage'::text
            WHEN lower(d.destination_type) ~ 'concert|music'::text THEN 'concerts'::text
            WHEN lower(d.destination_type) ~ 'entertainment|show|theat'::text THEN 'entertainment'::text
            WHEN lower(d.destination_type) ~ 'nature|outdoor|beach|desert|park|hik|waterfront|corniche|coast|sea|island'::text THEN 'nature-outdoor'::text
            WHEN lower(d.destination_type) ~ 'sport|adventure|trek|dive|surf'::text THEN 'sports'::text
            WHEN lower(d.destination_type) ~ 'spa|wellness|relax'::text THEN 'wellness'::text
            WHEN lower(d.destination_type) ~ 'stay|hotel|resort|glamp|lodge|camp'::text THEN 'stay'::text
            WHEN lower(d.destination_type) ~ 'dining|food|restaurant|cuisine|cafe'::text THEN 'food'::text
            WHEN lower(d.destination_type) ~ 'shop|market|souk|mall|store'::text THEN 'shopping'::text
            WHEN lower(d.destination_type) ~ 'art|culture|museum|gallery'::text THEN 'art-culture'::text
            ELSE 'experiences'::text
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

CREATE OR REPLACE VIEW public.mobile_discover AS  SELECT di.id,
    di.slug,
    dit.locale,
    dit.title,
    di.image_url,
    di.sort_order
   FROM mobile_discover_items di
     JOIN mobile_discover_item_translations dit ON dit.discover_item_id = di.id
  WHERE di.is_active = true;

CREATE OR REPLACE VIEW public.mobile_navigation AS  SELECT ni.id,
    ni.route_key,
    ni.icon_key,
    ni.sort_order,
    nit.locale,
    nit.label,
    nit.title,
    nit.subtitle
   FROM mobile_navigation_items ni
     JOIN mobile_navigation_item_translations nit ON nit.navigation_item_id = ni.id
  WHERE ni.is_active = true;

CREATE OR REPLACE VIEW public.mobile_promotions AS  SELECT p.id,
    p.slug,
    pt.locale,
    pt.eyebrow,
    pt.title,
    pt.summary,
    pt.cta_label,
    p.discount_percent,
    p.accent_color,
    p.cta_url,
    p.sort_order
   FROM promotions p
     JOIN promotion_translations pt ON pt.promotion_id = p.id
  WHERE p.is_active = true AND (p.starts_at IS NULL OR p.starts_at <= now()) AND (p.ends_at IS NULL OR p.ends_at >= now());

CREATE OR REPLACE VIEW public.mobile_tickets AS  SELECT t.id,
    t.destination_id,
    t.title,
    t.qr_token,
    t.status,
    t.valid_from,
    t.valid_until,
    t.redeemed_at,
    t.created_at,
    COALESCE(hero.url, ''::text) AS image_url
   FROM tickets t
     LEFT JOIN LATERAL ( SELECT ma.url
           FROM media_assets ma
          WHERE ma.entity_type = 'destination'::text AND ma.entity_id = t.destination_id AND ma.role = 'hero'::text
          ORDER BY ma.sort_order
         LIMIT 1) hero ON true;

CREATE OR REPLACE VIEW public.public_content_overview AS  SELECT total_destinations,
    total_activities,
    total_events,
    total_trips,
    total_categories,
    total_cities,
    active_promotions,
    total_media_assets,
    total_offerings,
    ended_events,
    future_events,
    active_events_now,
    total_app_users
   FROM ( SELECT ( SELECT count(*) AS count
                   FROM destinations) AS total_destinations,
            ( SELECT count(*) AS count
                   FROM activities) AS total_activities,
            ( SELECT count(*) AS count
                   FROM events) AS total_events,
            ( SELECT count(*) AS count
                   FROM trips) AS total_trips,
            ( SELECT count(*) AS count
                   FROM categories) AS total_categories,
            ( SELECT count(*) AS count
                   FROM cities) AS total_cities,
            ( SELECT count(*) AS count
                   FROM promotions
                  WHERE promotions.is_active = true) AS active_promotions,
            ( SELECT count(*) AS count
                   FROM media_assets) AS total_media_assets,
            (( SELECT count(*) AS count
                   FROM destinations)) + (( SELECT count(*) AS count
                   FROM activities)) + (( SELECT count(*) AS count
                   FROM events)) + (( SELECT count(*) AS count
                   FROM trips)) AS total_offerings,
            ( SELECT count(*) AS count
                   FROM events
                  WHERE events.ends_at < now() OR events.ends_at IS NULL AND events.starts_at < now()) AS ended_events,
            ( SELECT count(*) AS count
                   FROM events
                  WHERE events.starts_at > now()) AS future_events,
            ( SELECT count(*) AS count
                   FROM events
                  WHERE events.starts_at <= now() AND (events.ends_at IS NULL OR events.ends_at >= now())) AS active_events_now,
            ( SELECT count(*) AS count
                   FROM profiles) AS total_app_users) _g
  WHERE is_executive_admin();

CREATE OR REPLACE VIEW public.public_destination_demand AS  SELECT destination_id,
    title_en,
    title_ar,
    ticket_count,
    active_count,
    redemption_count,
    cancelled_count,
    unique_bookers,
    last_booked_at,
    first_booked_at
   FROM ( SELECT t.destination_id,
            COALESCE(( SELECT dt.title
                   FROM destination_translations dt
                  WHERE dt.destination_id = t.destination_id AND dt.locale = 'en'::text
                 LIMIT 1), t.destination_id::text) AS title_en,
            COALESCE(( SELECT dt.title
                   FROM destination_translations dt
                  WHERE dt.destination_id = t.destination_id AND dt.locale = 'ar'::text
                 LIMIT 1), ( SELECT dt.title
                   FROM destination_translations dt
                  WHERE dt.destination_id = t.destination_id
                 LIMIT 1), t.destination_id::text) AS title_ar,
            count(*) AS ticket_count,
            count(*) FILTER (WHERE t.status = 'active'::text) AS active_count,
            count(*) FILTER (WHERE t.status = 'redeemed'::text) AS redemption_count,
            count(*) FILTER (WHERE t.status = 'cancelled'::text) AS cancelled_count,
            count(DISTINCT t.user_id) AS unique_bookers,
            max(t.created_at) AS last_booked_at,
            min(t.created_at) AS first_booked_at
           FROM tickets t
          GROUP BY t.destination_id) _g
  WHERE is_executive_admin();

CREATE OR REPLACE VIEW public.public_discount_summary AS  SELECT total_promotions,
    active_promotions,
    avg_discount_pct,
    max_discount_pct,
    estimated_savings_sar
   FROM ( SELECT count(*) AS total_promotions,
            count(*) FILTER (WHERE promotions.is_active = true) AS active_promotions,
            COALESCE(avg(promotions.discount_percent) FILTER (WHERE promotions.is_active = true), 0::numeric) AS avg_discount_pct,
            COALESCE(max(promotions.discount_percent) FILTER (WHERE promotions.is_active = true), 0) AS max_discount_pct,
            COALESCE((( SELECT avg(d.price_from) AS avg
                   FROM destinations d
                  WHERE d.price_from > 0::numeric)) * (COALESCE(avg(promotions.discount_percent) FILTER (WHERE promotions.is_active = true), 0::numeric) / 100.0) * (( SELECT count(*) AS count
                   FROM tickets
                  WHERE tickets.status = 'redeemed'::text))::numeric, 0::numeric) AS estimated_savings_sar
           FROM promotions) _g
  WHERE is_executive_admin();

CREATE OR REPLACE VIEW public.public_events_by_category AS  SELECT category_id,
    category_slug,
    name_en,
    name_ar,
    event_count
   FROM ( SELECT c.id AS category_id,
            c.slug AS category_slug,
            COALESCE(( SELECT ct.name
                   FROM category_translations ct
                  WHERE ct.category_id = c.id AND ct.locale = 'en'::text
                 LIMIT 1), c.slug) AS name_en,
            COALESCE(( SELECT ct.name
                   FROM category_translations ct
                  WHERE ct.category_id = c.id AND ct.locale = 'ar'::text
                 LIMIT 1), c.slug) AS name_ar,
            count(e.id) AS event_count
           FROM categories c
             LEFT JOIN events e ON e.category_id = c.id
          WHERE c.kind = ANY (ARRAY['event'::text, 'festival'::text, 'activity'::text])
          GROUP BY c.id, c.slug
         HAVING count(e.id) > 0
          ORDER BY (count(e.id)) DESC) _g
  WHERE is_executive_admin();

CREATE OR REPLACE VIEW public.public_events_monthly AS  SELECT year,
    month,
    event_count,
    free_count,
    ticketed_count
   FROM ( SELECT EXTRACT(year FROM (events.starts_at AT TIME ZONE 'Asia/Riyadh'::text))::integer AS year,
            EXTRACT(month FROM (events.starts_at AT TIME ZONE 'Asia/Riyadh'::text))::integer AS month,
            count(*) AS event_count,
            count(*) FILTER (WHERE events.is_free = true) AS free_count,
            count(*) FILTER (WHERE events.is_free = false) AS ticketed_count
           FROM events
          GROUP BY (EXTRACT(year FROM (events.starts_at AT TIME ZONE 'Asia/Riyadh'::text))::integer), (EXTRACT(month FROM (events.starts_at AT TIME ZONE 'Asia/Riyadh'::text))::integer)
          ORDER BY (EXTRACT(year FROM (events.starts_at AT TIME ZONE 'Asia/Riyadh'::text))::integer), (EXTRACT(month FROM (events.starts_at AT TIME ZONE 'Asia/Riyadh'::text))::integer)) _g
  WHERE is_executive_admin();

CREATE OR REPLACE VIEW public.public_experiences_by_region AS  SELECT city_id,
    city_slug,
    region,
    city_name_en,
    city_name_ar,
    destination_count,
    activity_count,
    event_count,
    total_experiences
   FROM ( SELECT ci.id AS city_id,
            ci.slug AS city_slug,
            ci.region,
            COALESCE(( SELECT ct.name
                   FROM city_translations ct
                  WHERE ct.city_id = ci.id AND ct.locale = 'en'::text
                 LIMIT 1), ci.slug) AS city_name_en,
            COALESCE(( SELECT ct.name
                   FROM city_translations ct
                  WHERE ct.city_id = ci.id AND ct.locale = 'ar'::text
                 LIMIT 1), ci.slug) AS city_name_ar,
            count(DISTINCT d.id) AS destination_count,
            count(DISTINCT a.id) AS activity_count,
            count(DISTINCT e.id) AS event_count,
            count(DISTINCT d.id) + count(DISTINCT a.id) + count(DISTINCT e.id) AS total_experiences
           FROM cities ci
             LEFT JOIN destinations d ON d.city_id = ci.id
             LEFT JOIN activities a ON a.city_id = ci.id
             LEFT JOIN events e ON e.city_id = ci.id
          GROUP BY ci.id, ci.slug, ci.region
          ORDER BY (count(DISTINCT d.id) + count(DISTINCT a.id) + count(DISTINCT e.id)) DESC) _g
  WHERE is_executive_admin();

CREATE OR REPLACE VIEW public.public_revenue_estimate AS  SELECT paid_ticket_count,
    gross_revenue_sar,
    provider_revenue_sar,
    platform_revenue_sar,
    client_revenue_sar,
    destinations_generating_revenue
   FROM ( SELECT count(tk.id) AS paid_ticket_count,
            COALESCE(sum(d.price_from), 0::numeric) AS gross_revenue_sar,
            COALESCE(sum(d.price_from) * 0.70, 0::numeric) AS provider_revenue_sar,
            COALESCE(sum(d.price_from) * 0.20, 0::numeric) AS platform_revenue_sar,
            COALESCE(sum(d.price_from) * 0.10, 0::numeric) AS client_revenue_sar,
            count(DISTINCT tk.destination_id) AS destinations_generating_revenue
           FROM tickets tk
             JOIN destinations d ON d.id = tk.destination_id
          WHERE d.price_from > 0::numeric AND (tk.status = ANY (ARRAY['active'::text, 'redeemed'::text]))) _g
  WHERE is_executive_admin();

CREATE OR REPLACE VIEW public.public_ticket_stats AS  SELECT total_tickets,
    active_tickets,
    redeemed_tickets,
    cancelled_tickets,
    expired_tickets,
    unique_bookers,
    destinations_with_bookings,
    last_booking_at,
    first_booking_at
   FROM ( SELECT count(*) AS total_tickets,
            count(*) FILTER (WHERE tickets.status = 'active'::text) AS active_tickets,
            count(*) FILTER (WHERE tickets.status = 'redeemed'::text) AS redeemed_tickets,
            count(*) FILTER (WHERE tickets.status = 'cancelled'::text) AS cancelled_tickets,
            count(*) FILTER (WHERE tickets.status = 'expired'::text) AS expired_tickets,
            count(DISTINCT tickets.user_id) AS unique_bookers,
            count(DISTINCT tickets.destination_id) AS destinations_with_bookings,
            max(tickets.created_at) AS last_booking_at,
            min(tickets.created_at) AS first_booking_at
           FROM tickets) _g
  WHERE is_executive_admin();

CREATE OR REPLACE VIEW public.public_tickets_by_region AS  SELECT city_id,
    city_slug,
    region,
    city_name_en,
    city_name_ar,
    ticket_count,
    active_count,
    redeemed_count,
    unique_bookers
   FROM ( SELECT ci.id AS city_id,
            ci.slug AS city_slug,
            ci.region,
            COALESCE(( SELECT ct.name
                   FROM city_translations ct
                  WHERE ct.city_id = ci.id AND ct.locale = 'en'::text
                 LIMIT 1), ci.slug) AS city_name_en,
            COALESCE(( SELECT ct.name
                   FROM city_translations ct
                  WHERE ct.city_id = ci.id AND ct.locale = 'ar'::text
                 LIMIT 1), ci.slug) AS city_name_ar,
            count(tk.id) AS ticket_count,
            count(tk.id) FILTER (WHERE tk.status = 'active'::text) AS active_count,
            count(tk.id) FILTER (WHERE tk.status = 'redeemed'::text) AS redeemed_count,
            count(DISTINCT tk.user_id) AS unique_bookers
           FROM cities ci
             LEFT JOIN destinations d ON d.city_id = ci.id
             LEFT JOIN tickets tk ON tk.destination_id = d.id
          GROUP BY ci.id, ci.slug, ci.region
          ORDER BY (count(tk.id)) DESC) _g
  WHERE is_executive_admin();

-- View access (public_* analytics are authenticated-only; gated by is_executive_admin())
REVOKE SELECT ON public.mobile_categories FROM anon, authenticated;
GRANT SELECT ON public.mobile_categories TO anon, authenticated;
REVOKE SELECT ON public.mobile_copy FROM anon, authenticated;
GRANT SELECT ON public.mobile_copy TO anon, authenticated;
REVOKE SELECT ON public.mobile_destinations FROM anon, authenticated;
GRANT SELECT ON public.mobile_destinations TO anon, authenticated;
REVOKE SELECT ON public.mobile_discover FROM anon, authenticated;
GRANT SELECT ON public.mobile_discover TO anon, authenticated;
REVOKE SELECT ON public.mobile_navigation FROM anon, authenticated;
GRANT SELECT ON public.mobile_navigation TO anon, authenticated;
REVOKE SELECT ON public.mobile_promotions FROM anon, authenticated;
GRANT SELECT ON public.mobile_promotions TO anon, authenticated;
REVOKE SELECT ON public.mobile_tickets FROM anon, authenticated;
GRANT SELECT ON public.mobile_tickets TO anon, authenticated;
REVOKE SELECT ON public.public_content_overview FROM anon, authenticated;
GRANT SELECT ON public.public_content_overview TO authenticated;
REVOKE SELECT ON public.public_destination_demand FROM anon, authenticated;
GRANT SELECT ON public.public_destination_demand TO authenticated;
REVOKE SELECT ON public.public_discount_summary FROM anon, authenticated;
GRANT SELECT ON public.public_discount_summary TO authenticated;
REVOKE SELECT ON public.public_events_by_category FROM anon, authenticated;
GRANT SELECT ON public.public_events_by_category TO authenticated;
REVOKE SELECT ON public.public_events_monthly FROM anon, authenticated;
GRANT SELECT ON public.public_events_monthly TO authenticated;
REVOKE SELECT ON public.public_experiences_by_region FROM anon, authenticated;
GRANT SELECT ON public.public_experiences_by_region TO authenticated;
REVOKE SELECT ON public.public_revenue_estimate FROM anon, authenticated;
GRANT SELECT ON public.public_revenue_estimate TO authenticated;
REVOKE SELECT ON public.public_ticket_stats FROM anon, authenticated;
GRANT SELECT ON public.public_ticket_stats TO authenticated;
REVOKE SELECT ON public.public_tickets_by_region FROM anon, authenticated;
GRANT SELECT ON public.public_tickets_by_region TO authenticated;

