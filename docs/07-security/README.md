# Visit Sharqia — Security & Assurance Pack

**Audience:** Customer cybersecurity / governance reviewers (e.g. a Saudi
government organization evaluating the app for deployment).
**Maintained by:** Visit Sharqia engineering.
**Last updated:** 2026-06-15.

This folder is the single, self-contained evidence pack to bring to a security
review meeting. It documents how the system enforces security, what is already
proven, and what remains on a dated remediation plan.

> **Posture statement.** The application is built on a production-grade security
> architecture (database-enforced authorization, server-side payment
> verification, privilege separation, no card data on our servers). A defined
> hardening checklist and an independent penetration test are go-live gates. We
> align to **NCA ECC**, **PDPL**, and the **CST Cloud Computing Regulatory
> Framework**. We do **not** claim certifications we do not hold.

## Contents

| # | Document | What it proves |
|---|----------|----------------|
| 01 | [`01_security_architecture_review.md`](01_security_architecture_review.md) | Self-assessed security review: scope, method, findings (with severities), and current status. Shows proactive self-assessment. |
| 02 | [`02_access_control_and_rls.md`](02_access_control_and_rls.md) | Least privilege & authorization enforced in the database (Row-Level Security) + non-self-promotable admin model. |
| 03 | [`03_payment_security.md`](03_payment_security.md) | Card data never touches our servers; payments verified server-side; replay-protected. |
| 04 | [`04_provider_attestations.md`](04_provider_attestations.md) | Where to obtain Supabase SOC 2, Moyasar PCI-DSS, Vercel/Anthropic/Google attestations + tracking checklist. |
| 05 | [`05_remediation_roadmap.md`](05_remediation_roadmap.md) | One-page dated plan to close every open item before go-live. **Most persuasive artifact.** |
| 06 | [`06_secrets_management_and_rotation.md`](06_secrets_management_and_rotation.md) | What ships in the build (only public keys), and the service-role key rotation status. |
| 07 | [`07_stress_and_concurrency_testing.md`](07_stress_and_concurrency_testing.md) | How to run the ticketing oversell/concurrency stress test, read results, and reproduce. |
| 08 | [`08_stress_test_report.md`](08_stress_test_report.md) | **Executed stress-test report (2026-06-16): no oversell under load.** Reproducible evidence for the capacity guarantee. |
| 09 | [`09_performance_and_load_testing.md`](09_performance_and_load_testing.md) | **Performance & system-health suite + recorded results.** Standard test taxonomy, SLOs, k6 suite, device & live-backend measurements, and the honest path to 100k–1M-user tests. |

## How to use this in the meeting

1. Lead with **02** and **03** (provable strengths).
2. Hand over **01** to show you assess yourself honestly.
3. Close with **05** (the roadmap) — it answers "are you ready?" with a plan, not a claim.
4. Keep **04** and **06** ready for the secrets / compliance probes.

## Source-of-truth references (live in the repo)

The claims here are backed by checked-in code; reviewers can verify directly:

- Row-Level Security policies — `supabase/migrations/20260612130500_baseline_06_rls_policies.sql`
- Privileged-role isolation — `supabase/migrations/20260613010000_technical_admin_authz.sql`
- Backend functions & grants — `supabase/migrations/20260612130200_baseline_03_functions.sql`
- Event ticketing RPCs (service_role only) — `supabase/migrations/20260613021000_event_ticketing_rpcs.sql`
- Payment verification Edge Function — `supabase/functions/verify-moyasar-payment/index.ts`
- AI function rate limiter — `supabase/migrations/20260615000000_edge_rate_limit.sql`, `supabase/functions/ai-trip-agent/index.ts`
- Build secrets handling — `scripts/vercel_build.sh`
- Ticketing stress-test scripts — `scripts/stress/`
