-- ============================================================
-- Remove a superseded payment RPC and an ambiguous unused overload.
-- - create_ticket_after_moyasar_payment(...): replaced by
--   create_ticket_after_verified_moyasar_payment(...) (the version the
--   verify-moyasar-payment edge function actually calls). The old one has no
--   caller in the app or any edge function.
-- - create_ticket_for_destination(uuid, timestamptz): the 2-arg overload is
--   unused (the app calls the 3-arg form with p_title) and made calls passing
--   only p_destination_id ambiguous between the two overloads.
-- ============================================================
drop function if exists public.create_ticket_after_moyasar_payment(
  p_destination_id uuid,
  p_payment_id text,
  p_payment_status text,
  p_amount_halalas integer,
  p_currency_code text,
  p_provider_payload jsonb
);

drop function if exists public.create_ticket_for_destination(
  p_destination_id uuid,
  p_valid_until timestamp with time zone
);
