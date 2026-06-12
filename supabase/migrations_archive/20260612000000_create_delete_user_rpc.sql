-- ============================================================
-- delete_user(): account self-deletion RPC.
-- The app (auth_service.dart) calls rpc('delete_user'); the function was missing.
-- Deleting the auth.users row cascades to the user's data (profiles, favorites,
-- reviews, tickets, ticket_payments are FK ON DELETE CASCADE); redeemed_by /
-- scanned_by / submitted_by are SET NULL. SECURITY DEFINER so it can remove the
-- auth.users row. Only the authenticated user can delete their own account.
-- ============================================================
create or replace function public.delete_user()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'not_authenticated';
  end if;
  delete from auth.users where id = auth.uid();
end;
$$;

revoke all on function public.delete_user() from public, anon;
grant execute on function public.delete_user() to authenticated;
