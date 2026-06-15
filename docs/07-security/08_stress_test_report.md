# 09 — Ticketing Stress & Concurrency Test Report

**System:** Visit Sharqia — ticketing / event booking
**Test:** Oversell protection under high concurrency
**Date executed:** 2026-06-16
**Result:** ✅ **PASS** (all configurations — no oversell)
**Prepared for:** Customer technical / cybersecurity review

> One-line summary: under up to 200 simultaneous users and thousands of booking
> attempts, every event issued **exactly its capacity** in tickets and never one
> more. The remainder were correctly rejected as sold-out.

---

## 1. Executive summary

A limited-capacity event must never sell more tickets than it has seats, even when
many people tap "Book" at the same instant. We load-tested that guarantee by firing
large bursts of concurrent booking requests at events with fixed capacities and
checking how many tickets the database actually issued.

**In every run, tickets issued == capacity, with zero oversell and zero duplicate
QR tokens.** This provides direct, reproducible evidence that the booking path is
safe under concurrent load.

---

## 2. What was tested and why

The oversell protection is enforced in the database: the booking function
`create_ticket_for_event` takes a `SELECT … FOR UPDATE` lock on the event row,
counts existing tickets, and refuses to insert past `capacity`
(raising `event_sold_out`). If that lock were missing or incorrect, concurrent
requests would race on the count and the event could oversell.

The test therefore drives many **concurrent** booking attempts at a known capacity
and asserts the invariant:

> **issued tickets == capacity**, and every issued ticket has a **unique** QR token.

The paid-ticket path uses the *same* row lock plus a `(provider, payment_id)`
unique constraint for idempotency, so this free-path test validates the core
mechanism without load-testing the live Moyasar payment API (which must never be
stress-tested).

---

## 3. Method

- **Tool:** `pgbench` (the standard PostgreSQL concurrency load generator).
- **Workload:** each transaction performs one booking attempt against a single
  capacity-limited event, run across many concurrent client connections.
- **Logic under test:** a **byte-for-byte port** of the production
  `create_ticket_for_event` RPC
  (`supabase/migrations/20260613021000_event_ticketing_rpcs.sql`) — same lock,
  same capacity check, same insert.
- **Verification:** after each run, query the database for the ticket count and the
  number of distinct QR tokens, and compare against the event's capacity.

### Test environment

Docker / hardware virtualization was unavailable on the test machine, so the full
local Supabase stack could not be started. Instead the test ran against a
**throwaway native PostgreSQL 18 cluster** (created and destroyed per run, touching
no existing database), loaded with the faithful RPC port above. Because the oversell
guarantee is pure PostgreSQL row-locking logic, exercising the identical function in
native Postgres is a valid test of the production behavior.

| Item | Value |
|---|---|
| Database engine | PostgreSQL 18.0 |
| Concurrency driver | pgbench 18.0 |
| Booking logic | byte-for-byte port of production `create_ticket_for_event` |
| Isolation | dedicated temporary cluster, destroyed after each run |
| Scripts | `scripts/stress/run_oversell_native.sh`, `harness_native.sql`, `oversell.pgbench` |

---

## 4. Results

| # | Capacity | Concurrent users | Total attempts | Tickets issued | Oversold? | Unique tokens | Avg latency | Throughput (tps) | Result |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 100 | 50  | 2,000 | **100** | **No** | 100 = issued | 20.6 ms | ~2,428 | ✅ PASS |
| 2 | 50  | 100 | 3,000 | **50**  | **No** | 50 = issued  | 44.5 ms | ~2,246 | ✅ PASS |
| 3 | 200 | 200 | 5,000 | **200** | **No** | 200 = issued | 102.8 ms | ~1,945 | ✅ PASS |

**Interpretation**

- **No oversell, ever.** Despite up to 200 users booking at once and thousands of
  attempts, each event stopped at exactly its capacity. Excess attempts were
  rejected as sold-out — the correct behavior.
- **No duplicate tickets.** The distinct-token count equalled the issued count in
  every run, confirming each ticket is a unique, individually-scannable pass.
- **Stable under load.** The system sustained roughly 2,000–2,400 booking
  operations per second across the runs.

---

## 5. Scope and limitations (stated honestly)

- **Correctness, not capacity.** The throughput/latency figures come from a single
  development machine and are a *correctness* signal, **not** a production capacity
  benchmark. Production-scale throughput should be measured on a staging environment
  sized like production — recommended as part of the planned independent penetration
  test.
- **Database layer.** The test drives the booking RPC at the database layer, where
  the oversell guarantee lives. It does not exercise the full
  HTTP → PostgREST → Row-Level-Security → RPC path; an optional API-level variant can
  be added to cover the complete request path end-to-end.
- **Paid path.** Paid-ticket idempotency (same payment submitted twice → one ticket)
  is enforced by a database unique constraint and server-side payment verification;
  it is validated separately and is **not** load-tested against the live payment
  provider. Automated tests for the payment/ticket flows are a tracked remediation
  item (see `01_security_architecture_review.md`, finding A4).

---

## 6. Reproduction

From the repository root, with a local PostgreSQL install available:

```bash
# Default: capacity 100, 50 concurrent users, 2000 attempts
bash scripts/stress/run_oversell_native.sh

# Custom load
CAP=200 CLIENTS=200 ATTEMPTS=5000 bash scripts/stress/run_oversell_native.sh
```

The runner creates a temporary cluster, loads the booking logic, fires the load,
prints a PASS/FAIL verdict, and tears the cluster down. Full method and the
Docker-based (full-stack) variant are documented in
[`07_stress_and_concurrency_testing.md`](07_stress_and_concurrency_testing.md).

---

## 7. Conclusion

The ticketing system's oversell protection **held under every tested load**, issuing
exactly the available capacity with no duplicates. This is concrete, reproducible
evidence supporting the security review's strength claim that redemption and
capacity are enforced safely at the database under concurrency
(`01_security_architecture_review.md`, §4).

**Related:** ticketing reference [`../04-features/TICKETING_SYSTEM.md`](../04-features/TICKETING_SYSTEM.md) ·
test plan [`07_stress_and_concurrency_testing.md`](07_stress_and_concurrency_testing.md) ·
security review [`01_security_architecture_review.md`](01_security_architecture_review.md).
