-- Baseline generated from live schema (project vdsuwbpvpdzdmmexmgzz) on 2026-06-12.
-- Extensions + tables. See migrations_archive/ for the previous (divergent) files.

CREATE EXTENSION IF NOT EXISTS pg_stat_statements WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS supabase_vault WITH SCHEMA vault;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;

CREATE TABLE IF NOT EXISTS public.activities (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  city_id uuid,
  destination_id uuid,
  category_id uuid,
  slug text NOT NULL,
  activity_type text,
  difficulty text,
  family_friendly boolean DEFAULT false NOT NULL,
  duration_minutes integer,
  price_from numeric,
  is_featured boolean DEFAULT false NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.activity_translations (
  activity_id uuid NOT NULL,
  locale text NOT NULL,
  title text NOT NULL,
  summary text NOT NULL,
  description text NOT NULL,
  included text,
  requirements text,
  seo_title text,
  seo_description text
);

CREATE TABLE IF NOT EXISTS public.business_categories (
  key text NOT NULL,
  label_en text NOT NULL,
  label_ar text NOT NULL,
  sort_order integer DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS public.businesses (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  commercial_registration_id text NOT NULL,
  name text NOT NULL,
  category_key text,
  contact_name text DEFAULT ''::text NOT NULL,
  phone text DEFAULT ''::text NOT NULL,
  email text DEFAULT ''::text NOT NULL,
  city text DEFAULT ''::text NOT NULL,
  description text DEFAULT ''::text NOT NULL,
  status text DEFAULT 'pending'::text NOT NULL,
  submitted_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.categories (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  slug text NOT NULL,
  kind text NOT NULL,
  icon_key text,
  color_hex text,
  sort_order integer DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS public.category_translations (
  category_id uuid NOT NULL,
  locale text NOT NULL,
  name text NOT NULL,
  description text NOT NULL
);

CREATE TABLE IF NOT EXISTS public.cities (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  slug text NOT NULL,
  region text DEFAULT 'sharqia'::text NOT NULL,
  latitude numeric,
  longitude numeric,
  is_featured boolean DEFAULT false NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.city_translations (
  city_id uuid NOT NULL,
  locale text NOT NULL,
  name text NOT NULL,
  summary text NOT NULL,
  description text NOT NULL,
  seo_title text,
  seo_description text
);

CREATE TABLE IF NOT EXISTS public.destination_opening_hours (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  destination_id uuid NOT NULL,
  locale text NOT NULL,
  day_label text NOT NULL,
  opens_at time without time zone,
  closes_at time without time zone,
  time_display text NOT NULL,
  sort_order integer DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS public.destination_translations (
  destination_id uuid NOT NULL,
  locale text NOT NULL,
  title text NOT NULL,
  subtitle text,
  summary text NOT NULL,
  description text NOT NULL,
  highlights text,
  visitor_tips text,
  seo_title text,
  seo_description text
);

CREATE TABLE IF NOT EXISTS public.destinations (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  city_id uuid,
  slug text NOT NULL,
  destination_type text,
  price_level text,
  duration_minutes integer,
  is_featured boolean DEFAULT false NOT NULL,
  is_recommended boolean DEFAULT false NOT NULL,
  latitude numeric,
  longitude numeric,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  price_from numeric(10,2),
  currency_code text DEFAULT 'SAR'::text NOT NULL,
  rating numeric(2,1),
  booking_url text,
  website_url text
);

CREATE TABLE IF NOT EXISTS public.event_translations (
  event_id uuid NOT NULL,
  locale text NOT NULL,
  title text NOT NULL,
  summary text NOT NULL,
  description text NOT NULL,
  seo_title text,
  seo_description text
);

CREATE TABLE IF NOT EXISTS public.events (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  city_id uuid,
  category_id uuid,
  slug text NOT NULL,
  starts_at timestamp with time zone NOT NULL,
  ends_at timestamp with time zone,
  venue text,
  ticket_url text,
  is_free boolean DEFAULT false NOT NULL,
  is_featured boolean DEFAULT false NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.executive_admins (
  user_id uuid NOT NULL,
  note text,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.favorites (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  entity_type text NOT NULL,
  entity_id uuid NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.media_assets (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  entity_type text NOT NULL,
  entity_id uuid NOT NULL,
  url text NOT NULL,
  alt_ar text NOT NULL,
  alt_en text NOT NULL,
  role text DEFAULT 'gallery'::text NOT NULL,
  sort_order integer DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS public.mobile_destination_info_items (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  destination_slug text NOT NULL,
  locale text DEFAULT 'en'::text NOT NULL,
  item_key text NOT NULL,
  label text NOT NULL,
  value text NOT NULL,
  icon_key text NOT NULL,
  action_label text,
  action_query text,
  sort_order integer DEFAULT 0 NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.mobile_discover_item_translations (
  discover_item_id uuid NOT NULL,
  locale text NOT NULL,
  title text NOT NULL
);

CREATE TABLE IF NOT EXISTS public.mobile_discover_items (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  slug text NOT NULL,
  image_url text NOT NULL,
  sort_order integer DEFAULT 0 NOT NULL,
  is_active boolean DEFAULT true NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.mobile_map_places (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  slug text NOT NULL,
  name text NOT NULL,
  category text NOT NULL,
  region text NOT NULL,
  latitude double precision NOT NULL,
  longitude double precision NOT NULL,
  price_from numeric DEFAULT 0 NOT NULL,
  currency_code text DEFAULT 'SAR'::text NOT NULL,
  avg_visit_minutes integer DEFAULT 60 NOT NULL,
  rating numeric DEFAULT 0 NOT NULL,
  image_url text,
  address text,
  description text DEFAULT ''::text NOT NULL,
  starts_at timestamp with time zone,
  tags text[] DEFAULT '{}'::text[] NOT NULL,
  locale text DEFAULT 'en'::text NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  user_rating_count integer DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS public.mobile_navigation_item_translations (
  navigation_item_id uuid NOT NULL,
  locale text NOT NULL,
  label text NOT NULL,
  title text NOT NULL,
  subtitle text NOT NULL
);

CREATE TABLE IF NOT EXISTS public.mobile_navigation_items (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  route_key text NOT NULL,
  icon_key text NOT NULL,
  sort_order integer DEFAULT 0 NOT NULL,
  is_active boolean DEFAULT true NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid NOT NULL,
  display_name text,
  avatar_url text,
  preferred_locale text DEFAULT 'ar'::text NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  account_type text DEFAULT 'user'::text NOT NULL,
  company_name text,
  permit_number text
);

CREATE TABLE IF NOT EXISTS public.promotion_translations (
  promotion_id uuid NOT NULL,
  locale text NOT NULL,
  eyebrow text,
  title text NOT NULL,
  summary text,
  cta_label text NOT NULL
);

CREATE TABLE IF NOT EXISTS public.promotions (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  slug text NOT NULL,
  discount_percent integer,
  accent_color text,
  cta_url text,
  starts_at timestamp with time zone,
  ends_at timestamp with time zone,
  is_active boolean DEFAULT true NOT NULL,
  sort_order integer DEFAULT 0 NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.reviews (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  entity_type text NOT NULL,
  entity_id uuid NOT NULL,
  rating integer NOT NULL,
  comment text,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ticket_payments (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  ticket_id uuid,
  destination_id uuid,
  provider text DEFAULT 'moyasar'::text NOT NULL,
  provider_payment_id text NOT NULL,
  provider_status text NOT NULL,
  amount_halalas integer NOT NULL,
  currency_code text DEFAULT 'SAR'::text NOT NULL,
  provider_payload jsonb DEFAULT '{}'::jsonb NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ticket_scans (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  ticket_id uuid NOT NULL,
  scanned_by uuid,
  scan_status text NOT NULL,
  scanned_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.tickets (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  destination_id uuid,
  title text NOT NULL,
  qr_token text DEFAULT encode(gen_random_bytes(32), 'hex'::text) NOT NULL,
  status text DEFAULT 'active'::text NOT NULL,
  valid_from timestamp with time zone DEFAULT now() NOT NULL,
  valid_until timestamp with time zone,
  redeemed_at timestamp with time zone,
  redeemed_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.trip_items (
  trip_id uuid NOT NULL,
  entity_type text NOT NULL,
  entity_id uuid NOT NULL,
  day_number integer NOT NULL,
  sort_order integer DEFAULT 0 NOT NULL
);

CREATE TABLE IF NOT EXISTS public.trip_translations (
  trip_id uuid NOT NULL,
  locale text NOT NULL,
  title text NOT NULL,
  summary text NOT NULL,
  description text NOT NULL
);

CREATE TABLE IF NOT EXISTS public.trips (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  slug text NOT NULL,
  duration_days integer NOT NULL,
  is_recommended boolean DEFAULT true NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.ui_translations (
  key text NOT NULL,
  locale text NOT NULL,
  value text NOT NULL
);

