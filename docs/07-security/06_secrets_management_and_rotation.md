# 06 — Secrets Management & Key Rotation

**Claim:** Only **public** keys ship in the application build. Privileged
credentials live exclusively server-side. A service-role key that had been
present in local/dev artifacts is being rotated and purged.

**Primary evidence:** `scripts/vercel_build.sh`, `pubspec.yaml`,
`supabase/functions/*/index.ts`.

---

## 1. What ships in the deployed build (public only)

The Vercel build writes a `.env` containing **only public values**
(`scripts/vercel_build.sh`):

```bash
cat > .env <<ENV
SUPABASE_URL=${SUPABASE_URL}
SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY}            # public, RLS-constrained
MOYASAR_PUBLISHABLE_KEY=${MOYASAR_PUBLISHABLE_KEY} # publishable, not secret
MOYASAR_APPLE_PAY_MERCHANT_ID=...
MOYASAR_APPLE_PAY_LABEL=...
ENV
```

- The **Supabase anon/publishable key is public by design** — it grants nothing
  beyond what Row-Level Security allows (see `02_access_control_and_rls.md`).
- The **Moyasar publishable key** is the client-side key; the **secret** key is
  not present.
- **No `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_ACCESS_TOKEN`, `MOYASAR_SECRET_KEY`,
  or `ANTHROPIC_API_KEY`** is written to the build.

## 2. Where privileged secrets actually live

| Secret | Location | Used by |
|--------|----------|---------|
| `MOYASAR_SECRET_KEY` | Supabase Edge Function env | Server-side payment verification |
| `SUPABASE_SERVICE_ROLE_KEY` | Supabase Edge runtime (auto-injected) | Edge Functions only (ticket issuance, rate limiter) |
| `ANTHROPIC_API_KEY` | Supabase Edge Function secret | AI trip agent (server-side) |
| `SUPABASE_ACCESS_TOKEN` (PAT) | Developer/CI tooling env only | CLI / Management API — **never** an app secret |

## 3. Known issue & rotation status (disclose proactively)

**Issue (C1):** `SUPABASE_SERVICE_ROLE_KEY` and `SUPABASE_ACCESS_TOKEN` had been
present in a local development `.env` and in git history (the latter was flagged
by GitHub secret scanning). The service-role key bypasses RLS, so it must be
treated as compromised.

**Mitigating facts:**
- These keys are **not** in the deployed build (confirmed in §1).
- The app authenticates with the anon key only; it never uses the service-role
  key at runtime (verified across `lib/`).

**Remediation (tracked as C1 in `05_remediation_roadmap.md`):**

1. ☐ Rotate `SUPABASE_SERVICE_ROLE_KEY` (Supabase dashboard → API keys) and
   redeploy Edge Functions.
2. ☐ Revoke & reissue the `SUPABASE_ACCESS_TOKEN` personal access token.
3. ☐ Remove both from the local `.env`; keep only in CI/dev secret stores.
4. ☐ Purge the blobs from git history (e.g. `git filter-repo`) and force-push.
5. ☐ Dismiss the GitHub secret-scanning alert once rotated.

> Update this section to "✅ rotated on <date>" before the meeting if completed —
> it turns the strongest objection into a closed item.

## 4. Verification a reviewer can run

```bash
# Confirm the production web build contains no privileged secrets:
grep -RInE "service_role|SERVICE_ROLE|ACCESS_TOKEN|sk_live|MOYASAR_SECRET|ANTHROPIC_API_KEY" build/web/ || echo "none found"
```

Expected result: **no matches** — only the public anon/publishable keys appear.
