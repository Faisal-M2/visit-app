# Visit Sharqia

Flutter tourism app (iOS, Android, web) for browsing Eastern Province destinations,
booking tickets, managing QR passes, and planning trips on an interactive map.

> 👋 **New to the project?** Start with **[`docs/ONBOARDING.md`](docs/ONBOARDING.md)** —
> it explains the product, the stack, how to set up and run the app, and how the code is
> organized, from scratch. All documentation is indexed in
> **[`docs/README.md`](docs/README.md)**.

## Features

- **Destinations & home feed** — curated cards, categories, promotions (Supabase CMS).
- **Tickets** — book free/paid experiences, Moyasar checkout, QR wallet + scanner role.
- **Interactive map** (`lib/features/map/`) — ~600 real Eastern Province places (cafes,
  restaurants, hotels, attractions) on a dark `flutter_map`:
  - Per-place dots that expand into photo circles as you zoom in.
  - Filters by category, area, budget, and visit time.
  - **Trip planning**: select places and see the estimated budget + time for *your* trip.
  - A Google-Maps-style results/trip list, and a brand-magenta **crowd heatmap**
    (popularity × time-of-day proxy).
  - Per-place **Uber** and **Google Maps Directions** deep links; user location.
- **Bilingual** — full English/Arabic localization (`assets/translations/`).
- **AI concierge** — lightweight assistant (backend RPC pending).

Place data is seeded into the `mobile_map_places` Supabase table; the one-off importer is
`tools/import_google_places.mjs` (pulls from the Google Places API). Open issues and
security notes live in `docs/06-issues/APP_ISSUES.md`; architecture details in `docs/02-architecture/AI_CONTEXT.md`.

## Vercel Web Deployment

The project includes `vercel.json` and `scripts/vercel_build.sh` for Flutter web hosting on Vercel. The Vercel build script installs Flutter, creates the gitignored `.env` asset from Vercel environment variables, and builds `build/web`.

Set these Vercel environment variables before deploying:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `MOYASAR_PUBLISHABLE_KEY`
- `MOYASAR_APPLE_PAY_MERCHANT_ID` optional for web
- `MOYASAR_APPLE_PAY_LABEL` optional, defaults to `Visit Sharqia`
- `GOOGLE_MAPS_API_KEY` for map place photos (restrict it to the Places API + your
  domains — see `docs/06-issues/APP_ISSUES.md`)

Vercel settings:

- Framework preset: Other
- Build command: `bash scripts/vercel_build.sh`
- Output directory: `build/web`

For local web verification:

```bash
flutter pub get
flutter build web --release --base-href=/ --pwa-strategy=none
```
