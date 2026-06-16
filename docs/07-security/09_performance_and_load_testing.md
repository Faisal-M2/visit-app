# 09 — Performance, Load & System-Health Testing

**Purpose:** show how the system behaves under load, how its health is measured,
and what the evidence says today. Written so a technical reviewer can see we
follow standard practice and report numbers honestly.

**Last run:** 2026-06-16 (against staging project `bekjhsyqllqvcdvbbsjr`).

---

## 0. Honest framing (read this first)

> **You cannot prove "1,000,000 concurrent users" from a laptop.** At high
> concurrency a single machine's CPU, sockets, and home/office internet saturate
> long before a cloud backend does — so the result would measure *the test
> machine*, not the system. Genuine 100k–1M-user tests are run from **distributed
> cloud load generators** across many machines and regions (see §6).

What a single machine *can* honestly establish:
1. **Correctness under concurrency** (e.g. no ticket oversell) — proven separately
   in [`08_stress_test_report.md`](08_stress_test_report.md).
2. **The system is healthy and responsive**, and **scales linearly** as load rises
   (a strong signal the backend is not the bottleneck) — §4.
3. **This device's own generation/handling ceiling** — §4.1.
4. A **ready-to-run k6 suite** that the same way scales to cloud for the big runs.

---

## 1. The standard test taxonomy (what the industry runs)

| Test | Question it answers | When |
|---|---|---|
| **Smoke** | Does it work at all under 1 user? | every deploy / CI |
| **Load** | Healthy at expected peak traffic? | pre-release |
| **Stress** | Where does it start to degrade beyond peak? | capacity planning |
| **Spike** | Survives a sudden flash crowd (e.g. tickets-on-sale)? | before big events |
| **Soak / endurance** | Any leaks or drift over hours of steady load? | pre-go-live |
| **Breakpoint** | What is the actual ceiling before SLOs break? | capacity planning |

All six are implemented as selectable profiles in
`scripts/loadtest/k6/loadtest.js` (`-e PROFILE=smoke|load|stress|spike|soak|breakpoint`).

---

## 2. Service-level objectives (SLOs) we test against

| Metric | Target |
|---|---|
| Availability (health endpoints return 200) | ≥ 99.9% |
| Error rate under load (`http_req_failed`) | < 1% |
| Latency `p95` (API round trip) | < 800 ms |
| Ticket oversell under concurrency | **0** (hard invariant) |

These thresholds are encoded in the k6 script — a run exits non-zero if any is breached.

---

## 3. The toolkit (in this repo)

| Tool | File | What it does |
|---|---|---|
| **k6 suite** | `scripts/loadtest/k6/loadtest.js` | Industry-standard load tool; 6 profiles; scales to k6 Cloud for big runs. |
| **Concurrency sweeper** | `scripts/loadtest/loadtest.mjs` | Node, no deps. Ramps concurrency, reports req/s + p50/p90/p95/p99 + error codes. Runs anywhere Node runs. |
| **Device-capacity server** | `scripts/loadtest/local_server.mjs` | Loopback server to measure this machine's own ceiling (no network). |
| **Health / SLO check** | `scripts/loadtest/health_check.mjs` | One-shot up/down + latency-budget check. Good for CI / uptime cron. |
| **Oversell concurrency test** | `scripts/stress/` | Correctness-under-load (see report 08). |

---

## 4. Recorded results (2026-06-16)

### 4.1 Device capacity — local loopback (this machine's own ceiling)
Removes the network so the number reflects the test machine itself.

| Concurrency | Throughput | p50 | p95 | p99 | Success |
|---|---|---|---|---|---|
| 10  | 3,924 req/s | 2 ms | 5 ms | 7 ms | 100% |
| 50  | **4,718 req/s** (peak) | 10 ms | 15 ms | 17 ms | 100% |
| 100 | 4,475 req/s | 22 ms | 29 ms | 38 ms | 100% |
| 250 | 3,857 req/s | 62 ms | 90 ms | 108 ms | 100% |
| 500 | 3,698 req/s | 127 ms | 190 ms | 270 ms | 100% |
| 1,000 | 2,522 req/s | 379 ms | 542 ms | 691 ms | **100% (0 errors)** |

**Reading:** the machine sustains ~4,700 req/s and handles **1,000 concurrent
connections with zero errors** (throughput tapers as concurrency rises, but nothing
fails). This is the *client-side* ceiling — useful context for interpreting remote runs.

### 4.2 Live backend round-trip — Supabase (managed)
Concurrency sweep against a lightweight managed endpoint. Kept modest to respect the
managed project; watched for rate-limiting.

| Concurrency | Throughput | p50 | p95 | Success | Rate-limited? |
|---|---|---|---|---|---|
| 5   | 16 req/s  | 261 ms | 448 ms | 100% | no |
| 10  | 36 req/s  | 256 ms | 311 ms | 100% | no |
| 25  | 87 req/s  | 257 ms | 320 ms | 100% | no |
| 50  | 170 req/s | 258 ms | 311 ms | 100% | no |
| 100 | 340 req/s | 256 ms | 309 ms | **100%** | no |

**Reading (this is the important one):** as concurrency rose 20×, **median latency
stayed flat at ~256 ms** and **throughput scaled linearly** with no errors and no
rate-limiting. Flat latency under rising load means the **managed backend absorbed
the traffic comfortably** — the limiter here is network round-trip × concurrency
(per Little's Law), i.e. the client/network, *not* the server. That is exactly the
healthy shape you want to see. (The ~256 ms floor is the geographic round trip from
the test location to the project's region, a fixed cost — lower it by hosting closer
to users; see finding R1 on data residency.)

### 4.3 Health / SLO check
```
Auth (GoTrue) health   status=200 (549ms)   PASS
REST (PostgREST) up    status=200 (430ms)   PASS
ALL HEALTHY ✅
```

---

## 5. How to run

```bash
# Load credentials (staging)
set -a; . scripts/stress/staging.env; set +a       # bash/git-bash

# Health / SLO check (fast, safe)
node scripts/loadtest/health_check.mjs

# Device-capacity sweep (local, no external impact)
node scripts/loadtest/local_server.mjs &           # terminal 1
LT_TARGET=http://127.0.0.1:8787/ LT_LEVELS=10,50,100,250,500,1000 LT_SECONDS=4 \
  node scripts/loadtest/loadtest.mjs               # terminal 2

# Live round-trip sweep (modest; respect managed limits)
LT_TARGET="$SUPABASE_URL/auth/v1/health" LT_HEADERS="{\"apikey\":\"$SUPABASE_SERVICE_ROLE_KEY\"}" \
  LT_LEVELS=5,10,25,50,100 LT_SECONDS=4 node scripts/loadtest/loadtest.mjs

# Full k6 profiles (install k6 first)
k6 run -e PROFILE=smoke -e BASE_URL="$SUPABASE_URL" -e APIKEY="$SUPABASE_ANON_KEY" \
  scripts/loadtest/k6/loadtest.js
```

To load-test the **actual booking path** end-to-end, push the schema to staging,
then pass `-e EVENT_ID=...` (and a user `-e TOKEN=...`) so k6 hits the
`create_ticket_for_event` RPC instead of the health endpoint.

---

## 6. Reaching 100k–1M users (the real way)

The same k6 script is the path to big numbers — you change *where it runs*, not the test:

1. **k6 Cloud / Grafana Cloud k6** — runs the identical script from distributed cloud
   load zones; comfortably generates 100k–1M+ virtual users across regions.
2. **Self-hosted distributed k6** (operator / multiple runners), **Gatling**, or
   **Locust** swarms — same idea, your own fleet.
3. **Test against production-sized infrastructure**, not the free tier — the managed
   plan's connection/rate limits must be raised to match the target, or you measure
   the plan, not the code.
4. **Do it during the planned independent test** so the numbers are third-party-credible.

Until then, the honest claims are: *healthy and linearly scaling under tested load,
zero oversell under concurrency, with a ready suite that scales to cloud for
full-scale figures* — **not** a specific production max-user number.

---

## 7. Related
- Oversell correctness under load — [`08_stress_test_report.md`](08_stress_test_report.md)
- Ticketing system reference — [`../04-features/TICKETING_SYSTEM.md`](../04-features/TICKETING_SYSTEM.md)
- Security review (incl. R1 data residency / region latency) — [`01_security_architecture_review.md`](01_security_architecture_review.md)
