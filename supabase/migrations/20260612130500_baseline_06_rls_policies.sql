-- Baseline: Row Level Security (enable + policies).
-- Note: executive_admins has RLS enabled and NO policies => not reachable via the API
-- (manage executive admins from the Supabase dashboard / service_role).

ALTER TABLE public.activities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_translations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.business_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.businesses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.category_translations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.city_translations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.destination_opening_hours ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.destination_translations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.destinations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_translations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.executive_admins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.media_assets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mobile_destination_info_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mobile_discover_item_translations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mobile_discover_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mobile_map_places ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mobile_navigation_item_translations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mobile_navigation_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promotion_translations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promotions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ticket_payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ticket_scans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trip_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trip_translations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trips ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ui_translations ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "public read activities" ON public.activities FOR SELECT TO public USING (true);
CREATE POLICY "public read activity translations" ON public.activity_translations FOR SELECT TO public USING (true);
CREATE POLICY "Allow public read" ON public.business_categories FOR SELECT TO public USING (true);
CREATE POLICY "Users insert own business" ON public.businesses FOR INSERT TO authenticated WITH CHECK ((auth.uid() = submitted_by));
CREATE POLICY "Users read own business" ON public.businesses FOR SELECT TO authenticated USING ((auth.uid() = submitted_by));
CREATE POLICY "public read categories" ON public.categories FOR SELECT TO public USING (true);
CREATE POLICY "public read category translations" ON public.category_translations FOR SELECT TO public USING (true);
CREATE POLICY "public read cities" ON public.cities FOR SELECT TO public USING (true);
CREATE POLICY "public read city translations" ON public.city_translations FOR SELECT TO public USING (true);
CREATE POLICY "public read destination opening hours" ON public.destination_opening_hours FOR SELECT TO public USING (true);
CREATE POLICY "public read destination translations" ON public.destination_translations FOR SELECT TO public USING (true);
CREATE POLICY "public read destinations" ON public.destinations FOR SELECT TO public USING (true);
CREATE POLICY "public read event translations" ON public.event_translations FOR SELECT TO public USING (true);
CREATE POLICY "public read events" ON public.events FOR SELECT TO public USING (true);
CREATE POLICY "users delete own favorites" ON public.favorites FOR DELETE TO public USING ((auth.uid() = user_id));
CREATE POLICY "users insert own favorites" ON public.favorites FOR INSERT TO public WITH CHECK ((auth.uid() = user_id));
CREATE POLICY "users read own favorites" ON public.favorites FOR SELECT TO public USING ((auth.uid() = user_id));
CREATE POLICY "public read media" ON public.media_assets FOR SELECT TO public USING (true);
CREATE POLICY "mobile destination info is readable" ON public.mobile_destination_info_items FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "public read mobile discover item translations" ON public.mobile_discover_item_translations FOR SELECT TO public USING (true);
CREATE POLICY "public read active mobile discover items" ON public.mobile_discover_items FOR SELECT TO public USING ((is_active = true));
CREATE POLICY "Allow public read" ON public.mobile_map_places FOR SELECT TO public USING (true);
CREATE POLICY "public read mobile navigation item translations" ON public.mobile_navigation_item_translations FOR SELECT TO public USING (true);
CREATE POLICY "public read active mobile navigation items" ON public.mobile_navigation_items FOR SELECT TO public USING ((is_active = true));
CREATE POLICY "users insert own profile" ON public.profiles FOR INSERT TO public WITH CHECK ((auth.uid() = id));
CREATE POLICY "users read own profile" ON public.profiles FOR SELECT TO public USING ((auth.uid() = id));
CREATE POLICY "users update own profile" ON public.profiles FOR UPDATE TO public USING ((auth.uid() = id)) WITH CHECK ((auth.uid() = id));
CREATE POLICY "public read promotion translations" ON public.promotion_translations FOR SELECT TO public USING (true);
CREATE POLICY "public read active promotions" ON public.promotions FOR SELECT TO public USING ((is_active = true));
CREATE POLICY "users delete own reviews" ON public.reviews FOR DELETE TO public USING ((auth.uid() = user_id));
CREATE POLICY "users insert own reviews" ON public.reviews FOR INSERT TO public WITH CHECK ((auth.uid() = user_id));
CREATE POLICY "public read reviews" ON public.reviews FOR SELECT TO public USING (true);
CREATE POLICY "users update own reviews" ON public.reviews FOR UPDATE TO public USING ((auth.uid() = user_id)) WITH CHECK ((auth.uid() = user_id));
CREATE POLICY "users read own ticket payments" ON public.ticket_payments FOR SELECT TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "users read ticket scans they made or own" ON public.ticket_scans FOR SELECT TO authenticated USING (((scanned_by = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM tickets t
  WHERE ((t.id = ticket_scans.ticket_id) AND (t.user_id = ( SELECT auth.uid() AS uid)))))));
CREATE POLICY "users read own tickets" ON public.tickets FOR SELECT TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "public read trip items" ON public.trip_items FOR SELECT TO public USING (true);
CREATE POLICY "public read trip translations" ON public.trip_translations FOR SELECT TO public USING (true);
CREATE POLICY "public read trips" ON public.trips FOR SELECT TO public USING (true);
CREATE POLICY "public read ui translations" ON public.ui_translations FOR SELECT TO public USING (true);

