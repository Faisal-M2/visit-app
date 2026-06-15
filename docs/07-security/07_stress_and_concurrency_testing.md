# 08 — Stress & concurrency testing (ticketing)

**Purpose:** prove the ticketing system behaves correctly under heavy concurrent
load — specifically that an event **cannot oversell**, no matter how many people
book at the same moment. This is the database guarantee a reviewer cares about
most for a paid/limited-capacity event.

> **Safety rule.** Run these tests against a **local** (or isolated staging)
> Supabase instance only. Never run a load test against production, against a
> database with real user data, or against the live Moyasar API.

---

## 1. What we test, and why it's the right test

The oversell protection lives in the database: `create_ticket_for_event` takes a
`SELECT … FOR UPDATE` lock on the event row, counts existing tickets, and refuses
to insert past `capacity` (`event_sold_out`). Concurrency safety therefore has to
be proven *at the database*, which is exactly what this test does:

> Fire **N concurrent booking attempts** at an event with capacity **C** (N ≫ C),
> then assert the database issued **exactly C** tickets and turned the rest away.

If the lock were missing or wrong, concurrent counters would race and the event
would oversell (C+ tickets). A **PASS (issued == capacity)** is direct evidence
the guarantee holds under load.

The **paid path** uses the same row lock plus a `(provider, payment_id)` unique
constraint for idempotency, so this free-path test validates the core mechanism
without hammering the Moyasar API (which must never be load-tested).

---

## 2. Prerequisites

| Tool | Why | Check |
|---|---|---|
| Docker Desktop (running) | hosts the local Supabase stack | `docker info` |
| Supabase CLI | `npx supabase …` (no install needed) | `npx supabase --version` |
| Postgres client tools (`psql`, `pgbench`) | seed + drive concurrency | bundled with PostgreSQL (e.g. `C:\Program Files\PostgreSQL\18\bin`) |
| Git Bash | run the `.sh` runner on Windows | — |

`pgbench` is the standard PostgreSQL load-generator; it ships with the Postgres
client tools, so there's nothing extra to install.

---

## 3. How to run it (one command)

**Option A — against local Supabase (full stack, needs Docker):**

```bash
# from the repo root
npx supabase start            # first run pulls images; one-time, a few minutes
bash scripts/stress/run_oversell.sh
```

**Option B — Docker-free (throwaway native Postgres cluster):** use this when
Docker/virtualization is unavailable. It spins up and destroys its own temporary
Postgres cluster and loads a **byte-for-byte port of the production
`create_ticket_for_event` RPC** (`scripts/stress/harness_native.sql`), so the
row-lock behavior under test is identical to production. It touches none of your
existing databases.

```bash
# needs only a local PostgreSQL install (psql/pgbench/initdb on PATH or PG_BIN)
bash scripts/stress/run_oversell_native.sh
```

Tune the load with environment variables:

```bash
CAP=100 CLIENTS=50 ATTEMPTS=2000 bash scripts/stress/run_oversell.sh
#   CAP      = event capacity (the cap that must be respected)
#   CLIENTS  = concurrent simulated users hitting the booking RPC at once
#   ATTEMPTS = total booking attempts fired
```

When finished, stop the local stack with `npx supabase stop`.

### What the runner does
1. **Seeds** one free, ticketed, capacity-`CAP` event + a test user
   (`scripts/stress/seed_oversell.sql`).
2. **Fires** `ATTEMPTS` booking attempts across `CLIENTS` concurrent connections
   via `pgbench` (`scripts/stress/oversell.pgbench`).
3. **Verifies** the invariant and prints **PASS/FAIL** (exit code 0/1).

---

## 4. How to read the results

```
 RESULT
   tickets issued  : 100   (capacity = 100)
   booked rejected : 1900   (correctly turned away as sold-out)
 ✅ PASS — issued exactly capacity. No oversell under concurrency.
```

- **tickets issued == capacity → PASS.** The lock held; the event did not
  oversell even with 50 users booking simultaneously.
- **issued > capacity → FAIL.** Would mean a broken lock — investigate
  immediately (this should not happen with the current code).
- The `pgbench` block above the result reports **throughput (tps)** and
  **latency** for the run. Useful as a sanity signal, but see the caveat below.

> **Throughput caveat for the meeting.** Numbers from a local laptop run are a
> *correctness* proof, not a *capacity* benchmark — a single dev machine is not
> the production cluster. Present the PASS as "no oversell under concurrency,"
> and reserve throughput/scalability figures for a staging environment sized like
> production (recommended during the independent penetration test).

---

## 5. Recorded results

Executed 2026-06-16 via **Option B** (Docker-free native Postgres, `pgbench`,
PostgreSQL 18). Docker/virtualization was unavailable on the test machine, so the
faithful RPC port was exercised instead — the locking logic is identical to
production.

| Date | CAP | CLIENTS | ATTEMPTS | Issued | Oversold? | Unique tokens | avg latency | tps | Result |
|------|-----|---------|----------|--------|-----------|---------------|-------------|-----|--------|
| 2026-06-16 | 100 | 50  | 2000 | 100 | **no** | 100 = issued | 20.6 ms | ~2,428 | ✅ PASS |
| 2026-06-16 | 50  | 100 | 3000 | 50  | **no** | 50 = issued  | 44.5 ms | ~2,246 | ✅ PASS |
| 2026-06-16 | 200 | 200 | 5000 | 200 | **no** | 200 = issued | 102.8 ms | ~1,945 | ✅ PASS |

**Reading:** in every run the event issued **exactly its capacity** despite up to
200 users booking simultaneously and thousands of attempts — the remainder were
correctly rejected as sold-out, and every issued ticket had a unique QR token. No
oversell occurred under any load. (The tps/latency figures are from a single
machine and are a correctness signal, not a production capacity benchmark — see §4.)

---

## 6. What this does and does not cover

**Covers**
- Oversell protection / capacity correctness under high concurrency (the row lock).
- Indirectly: insert throughput and DB behavior under burst booking load.

**Does not cover (and how it's handled instead)**
- **Paid-path idempotency** — validated by the `(provider, payment_id)` unique
  constraint and the server-side payment verification; cannot be load-tested
  against the live Moyasar API. A separate, low-volume idempotency test (submit
  the same payment id twice → one ticket) belongs in the automated test suite
  (open item **A4**).
- **Full HTTP path (PostgREST → RLS → RPC)** — this test drives the RPC at the
  database layer, where the guarantee lives. An optional API-level variant (real
  bearer tokens over HTTP) can be added if a reviewer wants the end-to-end path
  exercised.
- **Production-scale throughput** — see the caveat in §4; do this on staging.

---

## 7. Related

- Ticketing system reference — [`../04-features/TICKETING_SYSTEM.md`](../04-features/TICKETING_SYSTEM.md)
- Security review (lock & audit strengths; open items) — [`01_security_architecture_review.md`](01_security_architecture_review.md)
- Remediation roadmap (incl. automated payment/ticket tests, A4) — `05_remediation_roadmap.md`
