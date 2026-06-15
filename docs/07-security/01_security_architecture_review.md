# 01 — Security Architecture Review (Self-Assessment)

**System:** Visit Sharqia — Flutter app (iOS / Android / Web) + Supabase backend
+ Moyasar payments.
**Review type:** Internal architectural security review (code + configuration).
**Reviewed:** 2026-06-15.
**Status key:** ✅ implemented & verified · 🟡 partial / planned · 🔴 open gap.

> This is an honest internal assessment, not a third-party penetration test. An
> independent pentest is scheduled as a go-live gate (see `05_remediation_roadmap.md`).

---

## 1. Scope & method

Reviewed the full client codebase (`lib/`), the backend (`supabase/` — RLS
policies, RPC functions, two Edge Functions, project config), and the build /
secrets pipeline. Method: manual code review of authentication, authorization,
payment, data exposure, secrets, input handling, and the AI feature, plus
verification of live backend objects via the Supabase Management API.

## 2. Architecture summary

- **Client:** Flutter (MVVM + Provider). Authenticates with the **public anon /
  publishable key only**. Holds no privileged credentials.
- **Backend:** Supabase (PostgreSQL + GoTrue auth + PostgREST + Edge Functions).
  Authorization enforced in the database by **Row-Level Security (RLS)**.
- **Payments:** Moyasar (Saudi, SAMA-licensed, PCI-DSS Level 1). Card data is
  handled by Moyasar's SDK + 3-D Secure; verification is server-side.
- **Hosting:** Web on Vercel; backend on Supabase.

## 3. Trust boundaries / privilege tiers

| Tier | Principal | Capability |
|------|-----------|------------|
| anon | Signed-out visitor | Read public content only (RLS) |
| authenticated | Logged-in user | Own tickets / favorites / reviews only (RLS `auth.uid() = user_id`) |
| service_role | Server-side Edge Functions only | Full DB access — **key never ships to clients** |
| admin | `admin_users` table | Privileged dashboard; **not self-grantable** |

## 4. Strengths (verified)

- ✅ **Authorization in the database (RLS)** on every table, owner-scoped. Not
  bypassable from the client. *(02_access_control_and_rls.md)*
- ✅ **Privilege separation / no self-promotion** — admin status lives in
  `admin_users` (RLS on, **zero policies** → unreachable from the API); the
  user-writable `profiles.account_type` is deliberately **not** used for
  authorization.
- ✅ **Server-side payment verification** against Moyasar with a server-only
  secret key; **replay-protected** via a unique `provider_payment_id`. Card data
  never reaches our servers. *(03_payment_security.md)*
- ✅ **Secrets hygiene in the shipped build** — the deployed web build contains
  only public keys (verified in `scripts/vercel_build.sh`).
- ✅ **SECURITY DEFINER functions hardened** — all set `search_path = ''` and
  fully-qualify objects (prevents search_path injection); privileged ones are
  granted only to `service_role`.
- ✅ **Strong QR tokens** — 32-byte CSPRNG (`gen_random_bytes`); redemption uses
  `SELECT … FOR UPDATE` row locking (no double-redeem race); every scan is
  audit-logged to `ticket_scans`.
- ✅ **AI output is constrained** — model-proposed stop IDs are validated against
  the real candidate set server-side (drops hallucinated/injected IDs).
- ✅ **Transport** — HTTPS/TLS enforced (Vercel + Supabase); Postgres encrypted
  at rest (provider-managed AES-256).
- ✅ **Account deletion (PDPL right to erasure)** — `delete_user` RPC cascades
  user data; scoped to the caller's own account only.

## 5. Findings & status

| ID | Severity | Finding | Status |
|----|----------|---------|--------|
| H1 | High | `ai-trip-agent` Edge Function was unauthenticated & uncapped (cost/DoS) | ✅ **Fixed 2026-06-15** — per-IP + global daily rate limiting deployed & verified |
| C1 | Critical | Service-role key / PAT present in local `.env` + git history | 🟡 Not in shipped build; **rotation + history purge pending** *(06_…)* |
| C2 | Critical | `scan_ticket_qr` lacks a server-side scanner-role check (granted to anon/authenticated) | 🔴 Planned — add server-side role enforcement |
| M1 | Medium | Paid amount not re-validated against catalog price (under-charge edge case) | 🔴 Planned |
| M2 | Medium | Payment→item binding via Moyasar metadata is optional | 🔴 Planned |
| H2 | High | Google Maps key shipped to clients / in history | 🟡 Restrict to referrers/platforms + budget cap |
| A1 | Medium | Email verification disabled (`enable_confirmations = false`) | 🔴 Enable before go-live |
| A2 | Medium | No MFA for privileged (admin/scanner) accounts | 🔴 Planned (Supabase TOTP) |
| A3 | Medium | Web security headers (CSP / HSTS / X-Frame-Options) not set | 🔴 Planned |
| A4 | Medium | No automated tests for payment/ticket flows | 🔴 Planned |
| A5 | Medium | No SBOM / automated dependency scanning | 🔴 Planned |
| R1 | High | **Data residency** — backend/AI/Maps hosted outside KSA; AI sends location to Anthropic (US) | 🔴 Strategic — resolve hosting + cross-border story |

Severity/owner detail and target dates: see `05_remediation_roadmap.md`.

## 6. Residual-risk statement

With H1 fixed and the items in §5 closed per the roadmap, the residual risk is
assessed as **acceptable for a controlled go-live**, contingent on: (a) the data
residency decision, (b) an independent penetration test, and (c) completion of
the C2 / M1 / M2 authorization-and-payment fixes. Until then, the app is
**not** represented as fully government-ready.
