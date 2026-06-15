# 03 — Payment Security (Proof)

**Claims:**
1. **Card data never touches our servers** — handled entirely by Moyasar (PCI-DSS
   Level 1) and 3-D Secure.
2. **Payments are verified server-side** against Moyasar before any ticket is
   issued — the client is never trusted to assert "paid".
3. **Replay is prevented** by a database uniqueness constraint.

**Primary evidence:**
- `supabase/functions/verify-moyasar-payment/index.ts`
- `supabase/migrations/20260613021000_event_ticketing_rpcs.sql`
- `supabase/migrations/20260612130200_baseline_03_functions.sql`

---

## 1. PCI scope is minimized

The mobile/web client uses Moyasar's SDK + **3-D Secure** WebView. The
application code never sees, stores, or transmits the PAN / CVV — it only
receives a payment token/ID. Because Moyasar is **PCI-DSS Level 1**, our PCI
exposure falls in the lightest self-assessment class (SAQ-A-style). Moyasar is
also **licensed and supervised by SAMA** (Saudi Central Bank).

## 2. Server-side verification flow

When the client reports a payment, an Edge Function independently re-checks it
with Moyasar's API using a **secret key that exists only server-side** (never in
the app bundle), and only then calls a `service_role`-only RPC to issue the
ticket:

```
Client → Edge Function (verify-moyasar-payment)
          1. Require caller JWT (verify_jwt = true) → auth.getUser()
          2. GET Moyasar /v1/payments/{id}  (Basic auth, server-only secret key)
          3. Validate: id matches, status ∈ {paid, authorized},
             amount matches, currency matches, (item metadata matches)
          4. Call service_role RPC create_ticket_after_verified_moyasar_payment[_for_event]
Edge Function → issues ticket + records ticket_payments row
```

Key properties (from `verify-moyasar-payment/index.ts`):

- **Caller must be authenticated** — `verify_jwt = true` at the gateway *and*
  `supabase.auth.getUser()` inside the function.
- **Independent re-verification** — the decision to issue a ticket is based on
  Moyasar's authoritative response, not on client-supplied status.
- **Secret key isolation** — `MOYASAR_SECRET_KEY` is read from server env only;
  it is not in `.env` shipped to clients (the bundle carries only the
  **publishable** key).
- **Generic error surface** — internal errors are logged server-side; clients
  receive non-revealing messages.

## 3. Replay / double-issue protection

The issuance RPC inserts into `ticket_payments` with a unique
`provider_payment_id`; a duplicate raises `payment_already_used`:

```sql
INSERT INTO public.ticket_payments (..., provider_payment_id, ...) VALUES (..., p_payment_id, ...);
-- ...
EXCEPTION WHEN unique_violation THEN
  RAISE EXCEPTION 'payment_already_used';
```

Capacity is enforced under concurrency with `SELECT … FOR UPDATE` on the event
row, preventing oversell.

## 4. Honest gaps (in remediation)

- **M1 — price validation.** The function verifies the paid amount equals the
  *client-declared* amount, but does not yet re-derive the expected price from
  the catalog (`events.price_from` / destination price). A tampered client could
  under-declare. Fix: look up the authoritative price in the RPC and require
  `paid_amount >= catalog_price`.
- **M2 — item binding.** The destination/event match against Moyasar `metadata`
  is only enforced when the metadata field is present. Fix: make the bound item
  id mandatory.

Both are tracked in `05_remediation_roadmap.md`. Neither exposes card data or
allows issuing a ticket without a real, paid Moyasar transaction.

## 5. Reviewer verification

- Read `verify-moyasar-payment/index.ts` — confirm no card fields are handled and
  the secret key is server-only.
- Inspect `supabase/config.toml` → `[functions.verify-moyasar-payment] verify_jwt = true`.
- Confirm the issuance RPC is `GRANT EXECUTE … TO service_role` only.
