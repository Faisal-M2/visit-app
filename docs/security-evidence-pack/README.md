# Visit Sharqia — Security Evidence Pack

**Prepared for:** Customer security & governance review.
**Prepared by:** Visit Sharqia engineering.
**Version date:** 2026-06-15.

This pack contains concrete, verifiable evidence of the security controls built
into the Visit Sharqia platform. Where a control is enforced by code or
configuration, the **actual source artifact is included** in this bundle so your
team can inspect it directly — not a summary or a screenshot.

---

## System at a glance

- **Client:** Flutter application (iOS / Android / Web).
- **Backend:** Supabase — managed PostgreSQL, authentication, and serverless
  Edge Functions. Authorization is enforced **inside the database** via
  Row-Level Security.
- **Payments:** Moyasar — a Saudi, **SAMA-licensed**, **PCI-DSS Level 1**
  payment service provider. Card data is handled entirely by Moyasar; it never
  reaches the application's servers.
- **Hosting:** Web tier on Vercel; backend on Supabase.
- **Transport:** HTTPS / TLS enforced end-to-end. Data encrypted at rest.

## What's in this pack

| Folder | Control area | Evidence included |
|--------|--------------|-------------------|
| [`01-access-control/`](01-access-control/) | Authorization & least privilege | Live Row-Level Security policies; admin-role isolation SQL |
| [`02-payment-security/`](02-payment-security/) | Payment integrity & PCI scope | Server-side payment-verification function; ticket-issuance RPC grants |
| [`03-data-protection/`](03-data-protection/) | Encryption, data minimization, privacy rights | Control description + data-flow disclosure |
| [`04-secrets-handling/`](04-secrets-handling/) | Secrets management | Build pipeline showing only public keys ship; verification command |
| [`05-provider-certificates/`](05-provider-certificates/) | Third-party assurance | Index + slots for Supabase / Moyasar / Vercel / Anthropic / Google certificates |
| [`06-security-controls-summary.md`](06-security-controls-summary.md) | Consolidated controls matrix | Implemented vs. planned, mapped to NCA ECC / PDPL themes |

## How to verify

Every claim in this pack is backed by an artifact you can read in this bundle,
or by a query your reviewers can run against the database. Each section's
`README.md` explains what to look at and includes verification steps.

## Assurance posture (stated plainly)

The platform is built on a production-grade security architecture, evidenced
here. Visit Sharqia operates an **active security program**: a defined hardening
checklist and an **independent third-party penetration test** are scheduled as
go-live gates, and the design aligns to the **NCA Essential Cybersecurity
Controls (ECC)** and the **Personal Data Protection Law (PDPL)**. Provider-level
certifications (Section 05) are independently audited; application-level
assurance items in progress are summarized in Section 06. We do not represent
certifications the application does not yet hold.
