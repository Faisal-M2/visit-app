-- Baseline: functions + privileges (generated from live schema).

CREATE OR REPLACE FUNCTION public.create_ticket_after_verified_moyasar_payment(p_user_id uuid, p_destination_id uuid, p_payment_id text, p_payment_status text, p_amount_halalas integer, p_currency_code text DEFAULT 'SAR'::text, p_provider_payload jsonb DEFAULT '{}'::jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
 SET row_security TO 'off'
AS $function$
declare
  v_title text;
  v_ticket_id uuid;
  v_status text;
begin
  if p_user_id is null then
    raise exception 'user_id_required';
  end if;

  v_status := lower(coalesce(p_payment_status, ''));
  if v_status not in ('paid', 'authorized') then
    raise exception 'payment_not_successful';
  end if;

  if p_payment_id is null or btrim(p_payment_id) = '' then
    raise exception 'payment_id_required';
  end if;

  if p_amount_halalas is null or p_amount_halalas <= 0 then
    raise exception 'payment_amount_invalid';
  end if;

  select coalesce(dt.title, d.slug) into v_title
  from public.destinations d
  left join public.destination_translations dt
    on dt.destination_id = d.id and dt.locale = 'en'
  where d.id = p_destination_id;

  if v_title is null then
    raise exception 'destination_not_found';
  end if;

  insert into public.tickets (user_id, destination_id, title)
  values (p_user_id, p_destination_id, v_title)
  returning id into v_ticket_id;

  insert into public.ticket_payments (
    user_id,
    ticket_id,
    destination_id,
    provider,
    provider_payment_id,
    provider_status,
    amount_halalas,
    currency_code,
    provider_payload
  )
  values (
    p_user_id,
    v_ticket_id,
    p_destination_id,
    'moyasar',
    p_payment_id,
    v_status,
    p_amount_halalas,
    upper(coalesce(nullif(btrim(p_currency_code), ''), 'SAR')),
    coalesce(p_provider_payload, '{}'::jsonb)
  );

  return v_ticket_id;
exception
  when unique_violation then
    raise exception 'payment_already_used';
end;
$function$
;

CREATE OR REPLACE FUNCTION public.create_ticket_for_destination(p_destination_id uuid, p_valid_until timestamp with time zone DEFAULT NULL::timestamp with time zone, p_title text DEFAULT NULL::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
 SET row_security TO 'off'
AS $function$
declare
  v_user_id uuid;
  v_title text;
  v_ticket_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  select coalesce(nullif(btrim(p_title), ''), dt.title, d.slug) into v_title
  from public.destinations d
  left join public.destination_translations dt
    on dt.destination_id = d.id and dt.locale = 'en'
  where d.id = p_destination_id;

  if v_title is null then
    raise exception 'destination_not_found';
  end if;

  insert into public.tickets (user_id, destination_id, title, valid_until)
  values (v_user_id, p_destination_id, v_title, p_valid_until)
  returning id into v_ticket_id;

  return v_ticket_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.delete_user()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if auth.uid() is null then
    raise exception 'not_authenticated';
  end if;
  delete from auth.users where id = auth.uid();
end;
$function$
;

CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  INSERT INTO public.profiles (id, account_type, display_name, company_name, permit_number)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data ->> 'account_type', 'user'),
    NEW.raw_user_meta_data ->> 'display_name',
    NEW.raw_user_meta_data ->> 'company_name',
    NEW.raw_user_meta_data ->> 'permit_number'
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.is_executive_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (select 1 from public.executive_admins ea where ea.user_id = auth.uid());
$function$
;

CREATE OR REPLACE FUNCTION public.refresh_ticket_qr_token(p_ticket_id uuid)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
 SET row_security TO 'off'
AS $function$
declare
  v_user_id uuid;
  v_new_token text;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  v_new_token := encode(extensions.gen_random_bytes(32), 'hex');

  update public.tickets
    set qr_token = v_new_token
  where id = p_ticket_id
    and user_id = v_user_id
    and status = 'active'
    and redeemed_at is null
  returning qr_token into v_new_token;

  if v_new_token is null then
    raise exception 'ticket_not_refreshable';
  end if;

  return v_new_token;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.scan_ticket_qr(p_token text)
 RETURNS TABLE(status text, ticket_id uuid, ticket_title text, ticket_owner uuid, scanned_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
 SET row_security TO 'off'
AS $function$
declare
  v_scanner_id uuid;
  v_ticket record;
  v_status text;
  v_scanned_at timestamptz := now();
begin
  v_scanner_id := auth.uid();
  if v_scanner_id is null then
    raise exception 'not_authenticated';
  end if;

  select * into v_ticket
  from public.tickets t
  where t.qr_token = p_token
  for update;

  if v_ticket is null then
    return query select
      'invalid_ticket'::text,
      null::uuid,
      null::text,
      null::uuid,
      v_scanned_at;
    return;
  end if;

  if v_ticket.status = 'cancelled' then
    v_status := 'ticket_cancelled';
  elsif v_ticket.status = 'redeemed' or v_ticket.redeemed_at is not null then
    v_status := 'ticket_already_redeemed';
  elsif v_ticket.valid_until is not null and now() > v_ticket.valid_until then
    update public.tickets
      set status = 'expired'
    where id = v_ticket.id;
    v_status := 'ticket_expired';
  elsif v_ticket.valid_from > now() then
    v_status := 'ticket_not_started';
  else
    update public.tickets
      set status = 'redeemed',
          redeemed_at = v_scanned_at,
          redeemed_by = v_scanner_id
    where id = v_ticket.id;
    v_status := 'ticket_redeemed';
  end if;

  insert into public.ticket_scans (ticket_id, scanned_by, scan_status, scanned_at)
  values (v_ticket.id, v_scanner_id, v_status, v_scanned_at);

  return query select
    v_status::text,
    v_ticket.id,
    v_ticket.title::text,
    v_ticket.user_id,
    v_scanned_at;
end;
$function$
;

-- Function privileges
REVOKE ALL ON FUNCTION public.create_ticket_after_verified_moyasar_payment(p_user_id uuid, p_destination_id uuid, p_payment_id text, p_payment_status text, p_amount_halalas integer, p_currency_code text, p_provider_payload jsonb) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_ticket_after_verified_moyasar_payment(p_user_id uuid, p_destination_id uuid, p_payment_id text, p_payment_status text, p_amount_halalas integer, p_currency_code text, p_provider_payload jsonb) TO service_role;
REVOKE ALL ON FUNCTION public.create_ticket_for_destination(p_destination_id uuid, p_valid_until timestamp with time zone, p_title text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_ticket_for_destination(p_destination_id uuid, p_valid_until timestamp with time zone, p_title text) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_ticket_for_destination(p_destination_id uuid, p_valid_until timestamp with time zone, p_title text) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_ticket_for_destination(p_destination_id uuid, p_valid_until timestamp with time zone, p_title text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_ticket_for_destination(p_destination_id uuid, p_valid_until timestamp with time zone, p_title text) TO anon;
REVOKE ALL ON FUNCTION public.delete_user() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.delete_user() TO authenticated;
GRANT EXECUTE ON FUNCTION public.delete_user() TO service_role;
REVOKE ALL ON FUNCTION public.handle_new_user() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.handle_new_user() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.handle_new_user() TO anon;
GRANT EXECUTE ON FUNCTION public.handle_new_user() TO authenticated;
GRANT EXECUTE ON FUNCTION public.handle_new_user() TO service_role;
REVOKE ALL ON FUNCTION public.is_executive_admin() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_executive_admin() TO service_role;
GRANT EXECUTE ON FUNCTION public.is_executive_admin() TO authenticated;
REVOKE ALL ON FUNCTION public.refresh_ticket_qr_token(p_ticket_id uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.refresh_ticket_qr_token(p_ticket_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.refresh_ticket_qr_token(p_ticket_id uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.refresh_ticket_qr_token(p_ticket_id uuid) TO anon;
REVOKE ALL ON FUNCTION public.scan_ticket_qr(p_token text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.scan_ticket_qr(p_token text) TO service_role;
GRANT EXECUTE ON FUNCTION public.scan_ticket_qr(p_token text) TO anon;
GRANT EXECUTE ON FUNCTION public.scan_ticket_qr(p_token text) TO authenticated;

