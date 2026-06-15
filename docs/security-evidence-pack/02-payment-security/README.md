# 02 — Payment Security

**Controls:**
1. **Card data never reaches the application's servers** — it is handled
   end-to-end by Moyasar (PCI-DSS Level 1) with 3-D Secure.
2. **Every payment is verified server-side** with Moyasar before any ticket is
   issued; the client is never trusted to declare a payment "successful."
3. **Replay and double-issuance are prevented** by a database uniqueness
   constraint, and overselling is prevented by row-level locking.

## Evidence in this folder

| File | What it proves |
|------|----------------|
| `verify-moyasar-payment.ts` | The server-side Edge Function that re-verifies the payment with Moyasar using a secret key that never ships to clients. |
| `ticket_issuance_rpcs.sql` | The ticket-issuance database functions are granted to the trusted server role **only**, and enforce capacity + payment idempotency. |

> Exact copies of the deployed Edge Function and database migration.

## How to read the evidence

**1. No card data on our side.** The application uses Moyasar's SDK and a 3-D
Secure flow. It receives only a payment identifier — never the card number or
CVV. Because Moyasar is **PCI-DSS Level 1**, the application's PCI scope is
minimized to the lightest assessment class.

**2. Independent server-side verification.** In `verify-moyasar-payment.ts`, the
function:
- requires an authenticated caller (`verify_jwt = true` + `auth.getUser()`);
- calls Moyasar's API directly with a **server-only secret key** to fetch the
  authoritative payment record;
- validates payment **id, status, amount, and currency** before issuing
  anything:

```ts
const payment = await fetchMoyasarPayment(paymentId);   // server-side, secret key
validatePayment(payment, { amountHalalas, currencyCode, destinationId, eventId, paymentId });
// only then → service-role RPC issues the ticket
```

**3. Replay protection & no oversell.** In `ticket_issuance_rpcs.sql`, issuance is
restricted to the server role and is idempotent:

```sql
GRANT EXECUTE ON FUNCTION public.create_ticket_after_verified_moyasar_payment_for_event(...) TO service_role;
-- ...
perform 1 from public.events where id = p_event_id for update;  -- prevents oversell
-- duplicate payment id -> 'payment_already_used'
```

## Independent verification

- Read `verify-moyasar-payment.ts` — confirm no card fields are processed and the
  Moyasar secret key is read from server environment only.
- Confirm the issuance functions are `GRANT EXECUTE … TO service_role` (not to
  public/authenticated) in `ticket_issuance_rpcs.sql`.
- Provider evidence: Moyasar PCI-DSS Attestation of Compliance — see
  `../05-provider-certificates/moyasar/`.

**Mapping:** NCA ECC — Application & payment security; SAMA-regulated PSP;
PCI-DSS (scope minimized via Moyasar).
