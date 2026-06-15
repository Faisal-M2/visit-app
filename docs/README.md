# Visit Sharqia — Documentation

Welcome. This folder is the single home for everything written about the project:
how it works, why it's built this way, what's done, and what's still open.

## 🚀 Start here

**New to the project? Read [`ONBOARDING.md`](./ONBOARDING.md) first.** It explains the
product, the tech stack, how to set up your machine, how the code is organized, and how
to make your first change — written for people who have not worked on a project like
this before.

After onboarding, use the map below to go deeper on whatever you're working on.

## 🗂️ How the docs are organized

Docs are grouped into numbered folders, roughly in the order a newcomer would read them:

| Folder | What's inside |
|---|---|
| [`01-product/`](./01-product/) | What we're building and why — vision, requirements, market |
| [`02-architecture/`](./02-architecture/) | How the app code is structured and the rules we follow |
| [`03-backend/`](./03-backend/) | The Supabase/Postgres database, views, functions |
| [`04-features/`](./04-features/) | Deep dives on specific features |
| [`05-payments/`](./05-payments/) | Payments, Apple Pay, and session/recovery details |
| [`06-issues/`](./06-issues/) | The known-issues backlog (read before you "fix" something) |
| [`07-security/`](./07-security/) | Security & assurance pack — the evidence bundle for customer / government security reviews |

## 📑 Full index

### 01 · Product & strategy — _what and why_
- [`01-product/visit_context.md`](./01-product/visit_context.md) — the pitch deck / strategic overview of the "Visit" platform (vision, monetization, roadmap).
- [`01-product/market_study_visit_competitive_analysis.md`](./01-product/market_study_visit_competitive_analysis.md) — competitive positioning vs WeBook, Visit Saudi, etc.
- [`01-product/visit_sharqia_srs_en.md`](./01-product/visit_sharqia_srs_en.md) — Software Requirements Specification (**English**).
- [`01-product/visit_sharqia_srs.md`](./01-product/visit_sharqia_srs.md) — Software Requirements Specification (**Arabic** / العربية).
- [`01-product/srs_style_convention_guide.md`](./01-product/srs_style_convention_guide.md) — how the SRS documents are written (style guide).
- [`01-product/requirements/`](./01-product/requirements/) — the requirements traceability spreadsheets (`requirements.csv`, `feature_requirements_map.csv`, `user_feature_requirements_map.csv`).

### 02 · Architecture & conventions — _how the code works_
- [`02-architecture/AI_CONTEXT.md`](./02-architecture/AI_CONTEXT.md) — the deep architecture reference: services, view models, screens, data models, navigation. (Detailed but slightly behind the code — see its freshness note at the top.)
- [`02-architecture/REFACTORING_PLAN.md`](./02-architecture/REFACTORING_PLAN.md) — the file-structure & code-quality rules, and the history of the big refactor that produced them. Pairs with [`/CLAUDE.md`](../CLAUDE.md) at the repo root.

### 03 · Backend & database — _Supabase / Postgres_
- [`03-backend/DATABASE.md`](./03-backend/DATABASE.md) — full database reference: every table, view, RPC function, and the RLS security model. Tells you how to inspect the live DB.
- [`03-backend/PHASE2_NORMALIZE_MOBILE_TABLES.md`](./03-backend/PHASE2_NORMALIZE_MOBILE_TABLES.md) — a deferred clean-up task for two denormalized tables (handoff notes).

### 04 · Features — _deep dives_
- [`04-features/TICKETING_SYSTEM.md`](./04-features/TICKETING_SYSTEM.md) — **complete ticketing-system reference**: data model, RPCs, services, the free/paid/web/scan flows, payment recovery, and the security model (incl. the open scanner-auth gap).
- [`04-features/EVENT_TICKETING_AND_BOOKING_MODES.md`](./04-features/EVENT_TICKETING_AND_BOOKING_MODES.md) — how events are booked (the `booking_mode` model: ticket / external / location / info), capacity & sold-out, and paid-event tickets.
- [`04-features/AI_TRIP_AGENT.md`](./04-features/AI_TRIP_AGENT.md) — the AI Trip Agent Edge Function (Claude `claude-haiku-4-5`) and its on-device fallback. Includes the deploy guide.

### 05 · Payments & sessions — _the highest-risk code_
- [`05-payments/session_and_payment_recovery.md`](./05-payments/session_and_payment_recovery.md) — how the signed-in session stays valid, and the "charged-but-no-ticket must never happen" recovery flow. **Read this before touching payment code.**
- [`05-payments/apple_pay_web_custom_session_alternative.md`](./05-payments/apple_pay_web_custom_session_alternative.md) — an alternative Apple Pay-on-web approach we did **not** ship (kept for reference).

### 06 · Issues & backlog
- [`06-issues/APP_ISSUES.md`](./06-issues/APP_ISSUES.md) — the ranked register of open issues, product gaps, and security items (ISS-001 … ISS-028). Check here before assuming something is a new bug.

### 07 · Security & assurance — _the customer review evidence pack_
- [`07-security/README.md`](./07-security/README.md) — index + posture statement for the whole pack.
- [`07-security/01_security_architecture_review.md`](./07-security/01_security_architecture_review.md) — self-assessed security review with findings & status.
- [`07-security/02_access_control_and_rls.md`](./07-security/02_access_control_and_rls.md) — proof of database-enforced authorization and privilege separation.
- [`07-security/03_payment_security.md`](./07-security/03_payment_security.md) — proof card data never hits our servers; server-side verification.
- [`07-security/04_provider_attestations.md`](./07-security/04_provider_attestations.md) — Supabase/Moyasar/Vercel/Anthropic/Google certs + tracking checklist.
- [`07-security/05_remediation_roadmap.md`](./07-security/05_remediation_roadmap.md) — the dated plan to close every open item before go-live.
- [`07-security/06_secrets_management_and_rotation.md`](./07-security/06_secrets_management_and_rotation.md) — what ships in the build + service-role key rotation status.

## ✍️ Keeping these docs healthy

- When you change behavior, update the doc that describes it **in the same PR**.
- Don't let a doc claim something the code no longer does. If you spot a mismatch, fix
  it or add a dated note (see the "Freshness note" at the top of `AI_CONTEXT.md` for the
  pattern).
- New doc? Put it in the right numbered folder and add a line to this index.
- The repo-root [`/CLAUDE.md`](../CLAUDE.md) holds the **hard coding rules** — it is not
  optional reading.
