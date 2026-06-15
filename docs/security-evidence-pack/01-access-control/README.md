# 01 — Access Control & Least Privilege

**Control:** Authorization is enforced **inside the database** using PostgreSQL
Row-Level Security (RLS), not in application code. A signed-in user can access
**only their own data**, and no user can elevate themselves to an administrator.

## Evidence in this folder

| File | What it proves |
|------|----------------|
| `row_level_security_policies.sql` | The live RLS policies: every table has RLS enabled, with owner-scoped read/write policies. |
| `admin_role_isolation.sql` | Administrator authority lives in a dedicated table that is unreachable from the public API and cannot be self-granted. |

> These are exact copies of the deployed database migrations.

## How to read the evidence

**1. Users can only see their own records.** In `row_level_security_policies.sql`:

```sql
CREATE POLICY "users read own tickets" ON public.tickets
  FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()));
```

The same owner-scoping (`auth.uid() = user_id`) is applied to favorites,
reviews, profiles, and payment records. Public catalog tables (destinations,
events, places) are explicitly read-only and contain no personal data.

**2. The application cannot bypass these rules.** The client authenticates with a
**public, RLS-constrained key only** (see Section 04). It holds no privileged
credential, so every request it makes is filtered by these policies at the
database layer.

**3. Administrators cannot be self-appointed.** In `admin_role_isolation.sql`:

```sql
ALTER TABLE public.admin_users ENABLE ROW LEVEL SECURITY;
-- intentionally NO policies: unreachable from anon/authenticated API
```

Admin status is held in `admin_users`, which has RLS enabled and **no access
policies**, so it cannot be read or written through the public API. The
user-editable profile field (`account_type`) is deliberately **not** used to
grant privileged access — closing the "user edits their own role to become
admin" attack.

## Independent verification (run against the database)

```sql
-- Every public table has RLS enabled:
SELECT relname, relrowsecurity
FROM pg_class
WHERE relkind = 'r' AND relnamespace = 'public'::regnamespace
ORDER BY relname;

-- List all policies:
SELECT tablename, policyname, cmd, qual
FROM pg_policies WHERE schemaname = 'public' ORDER BY tablename;

-- admin_users is RLS-on with zero policies:
SELECT relrowsecurity,
       (SELECT count(*) FROM pg_policies WHERE tablename = 'admin_users') AS policy_count
FROM pg_class WHERE relname = 'admin_users';
```

**Mapping:** NCA ECC — Identity & Access Management (least privilege, need-to-know);
PDPL — access limitation / data minimization.
