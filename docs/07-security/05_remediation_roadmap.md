# 05 — Security Remediation Roadmap

**Owner:** Visit Sharqia engineering · **Created:** 2026-06-15 ·
**Go-live target:** _to be aligned with customer_.

This is the committed plan to close every open security item before production
deployment to the government organization. Dates are **proposed** and will be
aligned to the customer's go-live and the independent pentest schedule.

**Status:** ✅ done · 🟢 in progress · ⚪ planned.

---

## At-a-glance

| ID | Item | Sev | Effort | Status | Target |
|----|------|-----|--------|--------|--------|
| H1 | Rate-limit the AI Edge Function (per-IP + global cap) | High | S | ✅ done | 2026-06-15 |
| C1 | Rotate leaked service-role key + access token; purge git history | Critical | S | 🟢 in progress | 2026-06-22 |
| A1 | Enable email verification (`enable_confirmations = true`) | Med | S | ⚪ planned | 2026-06-22 |
| A3 | Web security headers — CSP, HSTS, X-Frame-Options | Med | S | ⚪ planned | 2026-06-22 |
| H2 | Restrict Google Maps key (referrer/platform + budget cap) | High | S | ⚪ planned | 2026-06-22 |
| X1 | Lock AI function CORS to production origin (`ALLOWED_ORIGINS`) | Med | S | ⚪ planned | 2026-06-22 |
| C2 | Server-side scanner-role enforcement in `scan_ticket_qr` | Critical | S | ⚪ planned | 2026-06-29 |
| M1 | Validate paid amount against catalog price (server-side) | Med | S | ⚪ planned | 2026-06-29 |
| M2 | Make payment→item binding mandatory | Med | S | ⚪ planned | 2026-06-29 |
| A2 | MFA (TOTP) for admin + scanner roles | Med | M | ⚪ planned | 2026-07-13 |
| A4 | Automated tests for payment/ticket flows | Med | M | ⚪ planned | 2026-07-13 |
| A5 | Dependency scanning + SBOM | Med | S | ⚪ planned | 2026-07-13 |
| R1 | **Data residency** decision + in-Kingdom hosting / cross-border plan | High | L | ⚪ planned | 2026-07-15 (decision) |
| G1 | PDPL: DPIA, privacy policy, consent, retention policy | High | M | ⚪ planned | 2026-07-31 |
| G2 | Incident-response runbook + breach-notification process | High | M | ⚪ planned | 2026-07-31 |
| P1 | **Independent third-party penetration test** | — | L | ⚪ planned | 2026-07-31 |

_Effort: S = ≤1 day · M = a few days · L = multi-week / external dependency._

---

## Phase 0 — Done / immediate hardening (by 2026-06-22)

Quick, high-impact technical wins that convert "planned" answers into "done":

- **H1 ✅** AI Edge Function rate limiting — deployed & verified 2026-06-15.
- **C1** Rotate `SUPABASE_SERVICE_ROLE_KEY` + `SUPABASE_ACCESS_TOKEN`; remove from
  local `.env`; purge from git history; dismiss the secret-scanning alert.
- **A1** Turn on email verification in Supabase auth config.
- **A3** Add CSP / HSTS / X-Frame-Options (frame-ancestors) headers via
  `vercel.json`.
- **H2 / X1** Restrict the Maps key and pin the AI function CORS origin.

## Phase 1 — Authorization & payment correctness (by 2026-06-29)

The remaining confirmed code-level gaps:

- **C2** Enforce scanner role in the database (new `ticket_scanners` table +
  check inside `scan_ticket_qr`; revoke `anon`).
- **M1 / M2** Re-derive and enforce catalog price; require the bound item id in
  payment verification.

## Phase 2 — Assurance & operations (by 2026-07-13 → 2026-07-31)

- **A2** TOTP MFA for privileged roles (Supabase native).
- **A4 / A5** Payment/ticket test suite; Dependabot + SBOM.
- **G1 / G2** PDPL DPIA, privacy policy, consent, retention, IR runbook.
- **P1** Commission the independent penetration test; remediate findings.

## Phase 3 — Strategic / go-live gate

- **R1** Resolve data residency: host the backend in an in-Kingdom region (or
  obtain a written waiver) and finalize the AI/Maps cross-border data story.
  This is the primary go-live gate alongside the pentest.

---

## Go-live gate (definition of "ready")

The app is represented as government-ready **only when**: Phases 0–2 are
complete, **R1 (residency)** is resolved, and an **independent penetration test
(P1)** has been completed with findings remediated.
