# 02 — Access Control & Row-Level Security (Proof)

**Claim:** Authorization is enforced **in the database**, not in app code, so it
cannot be bypassed by a tampered or reverse-engineered client. Privilege
separation is real: no user can read another user's data, and no user can
promote themselves to admin.

**Primary evidence:**
- `supabase/migrations/20260612130500_baseline_06_rls_policies.sql`
- `supabase/migrations/20260613010000_technical_admin_authz.sql`
- `supabase/migrations/20260612130200_baseline_03_functions.sql`

---

## 1. RLS is enabled on every table

Row-Level Security is enabled on all 30+ application tables, then policies grant
the *minimum* access each role needs. Representative owner-scoped policies:

```sql
-- A user can read ONLY their own tickets
CREATE POLICY "users read own tickets" ON public.tickets
  FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()));

-- A user can read/insert/delete ONLY their own favorites
CREATE POLICY "users read own favorites"   ON public.favorites FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "users insert own favorites" ON public.favorites FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "users delete own favorites" ON public.favorites FOR DELETE USING (auth.uid() = user_id);

-- A user can read/update ONLY their own profile
CREATE POLICY "users update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id) WITH CHECK (auth.uid() = id);

-- Payment records are owner-only
CREATE POLICY "users read own ticket payments" ON public.ticket_payments
  FOR SELECT TO authenticated USING (user_id = (SELECT auth.uid()));
```

**Why it's bypass-proof:** the client only holds the **anon/publishable key**.
Every query it makes is filtered by these policies at the database layer. There
is no code path in the app that can read another user's rows.

Public content tables (destinations, events, map places) use deliberate
`SELECT … USING (true)` read-only policies — they contain no private data.

## 2. Privileged roles cannot be self-granted

Admin authority is **not** derived from any user-writable field. It lives in a
dedicated table that is unreachable from the public API:

```sql
-- admin_users: RLS enabled, NO policies => no anon/authenticated access at all.
ALTER TABLE public.admin_users ENABLE ROW LEVEL SECURITY;
-- (intentionally no policies: only service_role / is_admin() can read it)

CREATE FUNCTION public.is_admin() RETURNS boolean
  LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO '' AS $$
  SELECT EXISTS (SELECT 1 FROM public.admin_users a WHERE a.user_id = auth.uid());
$$;
```

The design note in the migration is explicit: `profiles.account_type` is
**user-writable** via signup metadata, so it is deliberately **not** used to
gate privileged access. This closes the classic "user edits their own role to
become admin" attack. The same pattern protects `executive_admins`.

## 3. SECURITY DEFINER functions are hardened

Functions that must run with elevated rights (e.g. ticket issuance) are written
defensively:

- `SET search_path = ''` and **fully-qualified** object names → no search_path
  hijacking.
- `SET row_security = 'off'` only inside tightly-scoped, validated functions.
- **Least-privilege grants** — the paid-ticket issuance function is granted to
  `service_role` **only**:

```sql
REVOKE ALL ON FUNCTION public.create_ticket_after_verified_moyasar_payment(...) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_ticket_after_verified_moyasar_payment(...) TO service_role;
```

## 4. Honest exception (in remediation)

`scan_ticket_qr(p_token)` is currently granted to `anon, authenticated` and only
checks that the caller is authenticated — it does **not** yet verify a
scanner-staff role on the server (the role gate is enforced in the UI today).
Practical exposure is bounded by the 32-byte token's secrecy, but the
authorization boundary is incomplete. Tracked as **C2** in
`05_remediation_roadmap.md`. Fix: add a server-side scanner-role check (mirroring
the `admin_users` pattern) and revoke `anon`.

## 5. How a reviewer can verify this themselves

```sql
-- Confirm RLS is on everywhere and list policies:
SELECT relname, relrowsecurity FROM pg_class WHERE relkind='r' AND relnamespace='public'::regnamespace;
SELECT tablename, policyname, cmd, qual FROM pg_policies WHERE schemaname='public' ORDER BY tablename;

-- Confirm admin_users has RLS on and zero policies:
SELECT relrowsecurity,
       (SELECT count(*) FROM pg_policies WHERE tablename='admin_users') AS policies
FROM pg_class WHERE relname='admin_users';
```
