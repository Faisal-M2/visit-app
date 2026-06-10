# Load / stress testing — Visit Sharqia

End-to-end load test that replays the real app journey
(**browse home → open destination → sign in → book → view tickets**)
against the Supabase backend, using [k6](https://k6.io).

## ⚠ Safety first

- **Run against a STAGING Supabase project, not production.** The booking
  step writes real `tickets` rows; heavy load can also trip rate limits and
  rack up egress/compute cost.
- **The paid Moyasar path is NOT load tested.** It needs real card charges.
  We exercise the free `create_ticket_for_destination` RPC instead. To test
  payment *logic* under load, point at a Moyasar test/sandbox key in staging
  and use test cards — never bulk-hit the live payment endpoint.
- Use a **separate service-role key** for staging when seeding users. Never
  commit keys; `loadtest/k6/users.json` is gitignored.

## 1. Stand up a staging backend

Create a second Supabase project and apply this repo's schema + seed:

```bash
supabase link --project-ref YOUR_STAGING_REF
supabase db push           # applies supabase/migrations/*
# optional: psql "$STAGING_DB_URL" -f supabase/seed.sql
```

You now have a staging URL + anon key (Project Settings → API).

## 2. Seed a pool of test users

```bash
SUPABASE_URL=https://YOUR-STAGING.supabase.co \
SUPABASE_SERVICE_ROLE=eyJ...service-role... \
COUNT=1000 \
node loadtest/k6/seed-users.mjs
# -> writes loadtest/k6/users.json
```

## 3. Install k6

- macOS: `brew install k6`
- Windows: `winget install k6 --source winget`  (or `choco install k6`)
- Linux: see https://k6.io/docs/get-started/installation/

## 4. Run

```bash
k6 run \
  -e BASE_URL=https://YOUR-STAGING.supabase.co \
  -e ANON_KEY=eyJ...anon... \
  -e AUTH_RATIO=0.15 \
  -e BOOK_DEST_ID=eee00000-0000-0000-0000-0000000000ee \
  -e BOOK_DEST_SLUG=test-event-half-sar \
  -e USERS_FILE=loadtest/k6/users.json \
  loadtest/k6/journey.js
```

`BOOK_DEST_ID` is the test event added in
`supabase/migrations/20260611000000_seed_test_event_half_sar.sql`.
Make sure that migration is applied to staging first.

### Tuning the load

Edit the `stages` in `journey.js` (`ramping-arrival-rate` = an *open* model:
users keep arriving even as the server slows, which is how you find the real
knee). Start gentle and climb:

| Goal | startRate → target |
|---|---|
| Smoke | 5 → 50 /s |
| Heavy (this default) | 20 → 2000 /s, `maxVUs: 5000` |
| Find breaking point | keep raising `target` until thresholds go red |

## 5. Reading results

k6 prints a summary; watch:

- `http_req_failed` — error rate (threshold <2%).
- `http_req_duration p(95)/p(99)` — latency under load.
- Per-step trends: `journey_home_load_ms`, `journey_detail_load_ms`,
  `journey_signin_ms`, `journey_book_ms`, `journey_book_success`.
- Tagged endpoints (`name:destinations`, `name:signin`, `name:book_rpc`, …)
  isolate which call degrades first — usually a missing index or `signin`
  (bcrypt) saturating CPU.

For dashboards: `k6 run --out json=run.json …`, or stream to InfluxDB/Grafana
(`--out influxdb=…`), or use **k6 Cloud** for distributed 1000s-of-VU runs from
multiple regions.

## 6. Generating true 1000s of concurrent VUs

One machine caps out on file descriptors and CPU. For real heavy runs:

- Raise OS limits: `ulimit -n 250000` (Linux/macOS) before running.
- Or run **distributed**: k6 Cloud, or `k6 operator` on Kubernetes, or
  several load-generator VMs each running a slice of the `stages`.

## What this does and does NOT cover

- ✅ Backend read load (PostgREST), auth (GoTrue), and ticket-write RPC.
- ✅ Realistic per-user think-time and a configurable browse:book ratio.
- ❌ Flutter client-side performance (frame/jank/memory) — that needs
  `flutter run --profile` + DevTools or integration-test driver, not k6.
- ❌ Real Moyasar charges — out of scope by design.
