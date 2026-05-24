create or replace function public.create_ticket_after_verified_moyasar_payment(
  p_user_id uuid,
  p_destination_id uuid,
  p_payment_id text,
  p_payment_status text,
  p_amount_halalas integer,
  p_currency_code text default 'SAR',
  p_provider_payload jsonb default '{}'::jsonb
)
returns uuid
language plpgsql
security definer
set search_path to ''
set row_security to 'off'
as $function$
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
$function$;

revoke all on function public.create_ticket_after_moyasar_payment(
  uuid,
  text,
  text,
  integer,
  text,
  jsonb
) from public, anon, authenticated;

revoke all on function public.create_ticket_after_verified_moyasar_payment(
  uuid,
  uuid,
  text,
  text,
  integer,
  text,
  jsonb
) from public, anon, authenticated;

grant execute on function public.create_ticket_after_verified_moyasar_payment(
  uuid,
  uuid,
  text,
  text,
  integer,
  text,
  jsonb
) to service_role;
