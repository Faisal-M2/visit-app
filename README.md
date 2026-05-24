# Visit Sharqia

Flutter tourism app for browsing destinations, booking tickets, and managing QR passes.

## Vercel Web Deployment

The project includes `vercel.json` and `scripts/vercel_build.sh` for Flutter web hosting on Vercel. The Vercel build script installs Flutter, creates the gitignored `.env` asset from Vercel environment variables, and builds `build/web`.

Set these Vercel environment variables before deploying:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `MOYASAR_PUBLISHABLE_KEY`
- `MOYASAR_APPLE_PAY_MERCHANT_ID` optional for web
- `MOYASAR_APPLE_PAY_LABEL` optional, defaults to `Visit Sharqia`

Vercel settings:

- Framework preset: Other
- Build command: `bash scripts/vercel_build.sh`
- Output directory: `build/web`

For local web verification:

```bash
flutter pub get
flutter build web --release --base-href=/ --pwa-strategy=none
```
