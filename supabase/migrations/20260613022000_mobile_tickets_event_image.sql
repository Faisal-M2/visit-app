-- Make event-linked tickets display correctly in the wallet.
-- mobile_tickets previously only resolved an image via destination_id (hero media).
-- Event tickets have no destination, so fall back to the event's image_url, and
-- expose event_id. Append-only column change keeps CREATE OR REPLACE valid
-- (existing columns keep name/order/type; event_id appended at the end).

create or replace view public.mobile_tickets as
select
  t.id,
  t.destination_id,
  t.title,
  t.qr_token,
  t.status,
  t.valid_from,
  t.valid_until,
  t.redeemed_at,
  t.created_at,
  coalesce(hero.url, ev.image_url, '') as image_url,
  t.event_id
from public.tickets t
  left join lateral (
    select ma.url
    from public.media_assets ma
    where ma.entity_type = 'destination'
      and ma.entity_id = t.destination_id
      and ma.role = 'hero'
    order by ma.sort_order
    limit 1
  ) hero on true
  left join public.events ev on ev.id = t.event_id;
