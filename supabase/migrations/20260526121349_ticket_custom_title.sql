create or replace function public.create_ticket_for_destination(
  p_destination_id uuid,
  p_valid_until timestamp with time zone default null,
  p_title text default null
)
returns uuid
language plpgsql
security definer
set search_path to ''
set row_security to 'off'
as $function$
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
$function$;
