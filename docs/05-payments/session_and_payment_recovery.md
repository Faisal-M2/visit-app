# Session Freshness, Token Refresh & Payment Recovery

How the app keeps a signed-in user's Supabase session valid across long idle
periods (especially web tabs left open on Vercel), and how it guarantees a paid
ticket is never silently lost. Added 2026-06-12.

---

## 1. Refresh vs. re-auth — they are NOT the same thing

This is the single most important point. Two different mechanisms are easy to
confuse:

| | **Refresh** | **Re-auth** |
|---|---|---|
| What happens | The SDK swaps the **refresh token** for a new access token | The user is shown the **sign-in screen** |
| User sees | Nothing — fully silent, background | The `AuthScreen` |
| How often | ~once an hour, automatically | Only on **hard expiry** (rare) |
| Trigger | Access token expired/near-expiry | Refresh token itself is dead/revoked |

**A refresh does not log the user out and does not ask for a password.** It is a
silent background token swap.

## 2. Token lifetimes

- **Access token (JWT): ~1 hour.** Short-lived by design; sent on every
  authenticated request.
- **Refresh token: long-lived.** Used to mint new access tokens. A session
  stays alive as long as the refresh token is valid (governed by the Supabase
  project's session/inactivity settings, which are generous by default).

## 3. The 60-second buffer — why it does NOT cause frequent re-auth

The guard `SupabaseService.ensureFreshSession({buffer = 60s})`
(`lib/data/services/supabase_service.dart`) is called before every privileged
backend call. Its logic (`_needsRefresh`):

```
refresh only if  token.isExpired  OR  token expires within `buffer` (60s)
otherwise        return the current token unchanged (no network call)
```

So:

- A token with **50 minutes left → returned as-is**, instantly, no refresh, no
  network round-trip.
- A token with **≤ 60 seconds left (or already expired) → silently refreshed**
  once, then the call proceeds with the fresh token.

The 60s is **not** the token lifetime and **not** a re-auth interval. It is a
small safety margin that prevents a race: a token with ~5 seconds left would
pass a naive "is it expired?" check, then expire mid-request and 401. Refreshing
slightly early closes that window.

> **Net effect for the user:** the session renews itself invisibly roughly once
> an hour. The sign-in screen appears **only** when the refresh token can no
> longer renew the session (a genuine "your session ended, please sign in
> again" situation). Lowering the buffer changes how early a refresh fires, not
> how often the user signs in.

## 4. Where the guard is applied

`ensureFreshSession()` runs before each privileged call so a token that went
stale while backgrounded is renewed **before** the request — instead of relying
on the SDK's auto-refresh timer, which a backgrounded browser tab throttles or
suspends:

- `PaymentService.createTicketAfterMoyasarPayment` (the critical path).
- `TicketService.createTicketForDestination` / `refreshTicketQrToken` /
  `scanTicketQr`.
- App resume: `MainTabsViewModel.refreshSession()` (best-effort; the per-call
  guard above is the real safety net on web, where lifecycle events are
  unreliable).

## 5. Hard expiry → graceful re-auth

When a refresh is required but the refresh token is dead,
`ensureFreshSession()` throws `SessionExpiredException`. Callers map this to a
localized `errors.sessionExpired` message and route the user to
`AuthScreen.push(...)` instead of surfacing a raw error. (See
`PaymentCheckoutViewModel.requiresReauth` and
`TicketWalletViewModel.requiresReauth`.)

---

## 6. Payment recovery — "charged but no ticket" must never happen

A Moyasar payment uses only the publishable key, so it can succeed even when the
Supabase session is stale. The **next** step — `verify-moyasar-payment` (which
issues the ticket) — needs a valid session. Section 4 prevents the common
failure (a stale token), but a payment can still succeed while ticket creation
fails for another reason (hard expiry mid-checkout, a dropped network, an Edge
Function blip). The recovery path guarantees the paid ticket is never lost.

### Why retries are safe (idempotency)

`verify-moyasar-payment` re-fetches the payment from Moyasar by `paymentId` and
re-validates amount/currency/status/destination on **every** call, and
`ticket_payments` has a unique `(provider, provider_payment_id)` constraint. So
calling it twice with the same `paymentId` cannot double-charge or double-issue.
This is what makes a blind client retry correct.

### The flow

1. **Persist on failure.** When the payment succeeded but ticket creation throws,
   `PaymentCheckoutViewModel` saves a `PendingTicketGrant`
   (`lib/data/models/pending_ticket_grant.dart`) via
   `PendingTicketGrantService` (`lib/data/services/`). The store is the shared
   `app_cache` Hive box, keyed by `paymentId`. It records everything needed to
   re-issue: destination id, amount, currency, status, payload, and the display
   title/image.
2. **Reassure + route.** The checkout view shows `payment.ticketPending`
   (hard-expiry shows `errors.sessionExpired` + re-auth) and pops back as
   "booked", so the destination flow opens **My Tickets**.
3. **Redeem on wallet load.** `TicketWalletViewModel._redeemPendingGrants()`
   runs on **every authenticated wallet load**, before fetching tickets. It
   replays each pending grant through `PaymentService`, saves the display
   override, and removes the grant on success. This single hook covers all the
   natural recovery moments: opening the Tickets tab, app resume, re-auth (the
   auth-state listener refreshes the wallet), and returning from checkout.
4. **Bounded retries.** A `SessionExpiredException` stops the loop (retry after
   re-auth); other failures bump an attempt counter and retry next load, capped
   at `PendingTicketGrantService.maxRedeemAttempts` (8) — after which the record
   is kept for manual/support reconciliation instead of retrying forever.

### Scope boundary

This is **client-side** recovery: it depends on the user reopening the app while
signed in. It does **not** include a server-side reconciliation job/webhook that
would issue a ticket with no client involvement. If a user pays and never
returns, the `ticket_payments` row still records the charge for manual handling,
but no automatic server-side grant exists yet. That remains a possible future
hardening.
