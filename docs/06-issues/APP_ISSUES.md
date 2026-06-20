# App Issues & Backlog

> **Note:** the full ranked register (ISS-001 … ISS-028) lives on the `main` line.
> This file currently holds issues raised on this branch — fold them into the main
> register when the branches merge.

## ISS-029 — Migrate the remaining Home content off bundled JSON

- **Area:** Content / CMS (`MockHomeContentRepository`, `mobile_*` tables)
- **Severity:** Medium (product/ops — not a crash)
- **Raised:** 2026-06-20

**Problem.** As of 2026-06-20, **offers** are the only Home content moved to Supabase
(new `offers` / `offer_translations` tables + `mobile_offers` view, read via
`VisitContentService.getOffers`). The rest of the Home feed still ships inside the app
bundle through `MockHomeContentRepository` (`assets/translations/{en,ar}.json` →
`homeContent.*`), so it **cannot be updated over-the-air** — any copy/content change needs
a new app release.

**Sections still JSON-backed:** featured carousel, quick-access items, promo-banner copy,
discover cards, category buttons, attractions, experiences, store products + store
subtitle/payment link, utility links, What's On, social links, footer, and the home text
labels.

**Proposed fix.** Migrate each section the same way offers were done — a normalized base
table + `*_translations` + a `mobile_*` view (RLS public-read), a `VisitContentService`
loader (cache-first), and a matching admin CMS form in the Next.js admin repo. Retire
`MockHomeContentRepository` only once every section it serves has a backend source (keep it
as a fallback until then). Track sub-tasks per section.

**References.** Pattern to copy: `supabase/migrations/20260620100000_create_offers.sql`,
`VisitContentService.getOffers`, and the offers migration plan.
