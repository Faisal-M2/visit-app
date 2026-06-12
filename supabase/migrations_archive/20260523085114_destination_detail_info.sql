create table if not exists public.mobile_destination_info_items (
  id uuid primary key default gen_random_uuid(),
  destination_slug text not null,
  locale text not null default 'en',
  item_key text not null,
  label text not null,
  value text not null,
  icon_key text not null,
  action_label text,
  action_query text,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (destination_slug, locale, item_key)
);

alter table public.mobile_destination_info_items enable row level security;

drop policy if exists "mobile destination info is readable" on public.mobile_destination_info_items;
create policy "mobile destination info is readable"
on public.mobile_destination_info_items
for select
to anon, authenticated
using (true);

grant select on public.mobile_destination_info_items to anon, authenticated;

insert into public.mobile_destination_info_items (
  destination_slug,
  locale,
  item_key,
  label,
  value,
  icon_key,
  action_label,
  action_query,
  sort_order
) values
  (
    'khobar-corniche',
    'en',
    'price',
    'Price',
    'From SAR 120 per person',
    'payments',
    null,
    null,
    10
  ),
  (
    'khobar-corniche',
    'en',
    'schedule',
    'Schedule',
    'Available from 28 May to 31 May',
    'calendar',
    null,
    null,
    20
  ),
  (
    'khobar-corniche',
    'en',
    'booking',
    'Booking',
    'Advanced booking required',
    'ticket',
    null,
    null,
    30
  ),
  (
    'khobar-corniche',
    'en',
    'experience_type',
    'Experience type',
    'Guided (English - Arabic)',
    'guide',
    null,
    null,
    40
  ),
  (
    'khobar-corniche',
    'en',
    'duration',
    'Duration',
    '1 hour and 30 minutes',
    'duration',
    null,
    null,
    50
  ),
  (
    'khobar-corniche',
    'en',
    'arrival_time',
    'Arrival time',
    'At least 15 minutes before booking time',
    'arrival',
    null,
    null,
    60
  ),
  (
    'khobar-corniche',
    'en',
    'age_restrictions',
    'Age restrictions',
    '5 years and above',
    'age',
    null,
    null,
    70
  ),
  (
    'khobar-corniche',
    'en',
    'parking',
    'Parking',
    'Old Town South Parking',
    'parking',
    'Get directions',
    'Old Town South Parking, Sharqia, Saudi Arabia',
    80
  )
on conflict (destination_slug, locale, item_key) do update set
  label = excluded.label,
  value = excluded.value,
  icon_key = excluded.icon_key,
  action_label = excluded.action_label,
  action_query = excluded.action_query,
  sort_order = excluded.sort_order,
  updated_at = now();
