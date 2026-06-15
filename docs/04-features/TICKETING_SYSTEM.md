# Ticketing system — complete reference

This is the end-to-end reference for the in-app ticket system: buying/booking a
ticket, storing it in the wallet as a QR pass, and scanning it at the door.

It is the **system reference** (data model, RPCs, services, flows, failure modes).
For the *product* framing of booking modes (`ticket` / `external` / `location` /
`info`) and the build log, see the companion doc
[`EVENT_TICKETING_AND_BOOKING_MODES.md`](./EVENT_TICKETING_AND_BOOKING_MODES.md).
For the session/recovery guarantees, see
[`../05-payments/session_and_payment_recovery.md`](../05-payments/session_and_payment_recovery.md).

---

## 1. What it does (one paragraph)

A user opens an event (or legacy destination), taps **Book now**, and gets a ticket
in their wallet rendered as a QR pass. Free events mint the ticket directly; paid
events mint it only **after** a Moyasar card payment is verified server-side. Capacity
is enforced in the database under row locks so an event can't oversell. Every payment
is idempotent, so a retry or a page-refresh never issues two tickets. If the network
or session dies *after* a charge, the booking is persisted locally and auto-redeemed
later — the "charged-but-no-ticket" case must never happen. At the venue, staff scan
the QR; the first scan redeems the ticket and every scan is logged for audit.

---

## 2. Component map

```
lib/data/models/
  ticket.dart                       Ticket (wallet pass)
  ticket_scan_result.dart           TicketScanResult (scan outcome)
  pending_ticket_grant.dart         PendingTicketGrant (charged-but-unredeemed booking)
  event_capacity_status.dart        EventCapacityStatus (sold-out UI)
  payment_checkout_args.dart        PaymentCheckoutArgs (checkout context; carries eventId)

lib/data/services/
  ticket_service.dart               getMyTickets / create* / scanTicketQr / capacity / QR refresh
  payment_service.dart              createTicketAfterMoyasarPayment → Edge Function
  pending_ticket_grant_service.dart Hive persistence for recovery + web-redirect survival

lib/features/tickets/
  viewmodel/ticket_wallet_viewmodel.dart    wallet list, free booking, pending-grant replay
  viewmodel/ticket_scanner_viewmodel.dart   scan dedupe + status copy
  view/ticket_wallet_view.dart              "My tickets" screen
  view/ticket_scanner_view.dart             camera + QR scanning (staff)
  view/ticket_scanner_role_view.dart        staff scanner entry

lib/features/payments/
  viewmodel/payment_checkout_viewmodel.dart paid path: routes by eventId/destinationId
  view/payment_processing_view.dart         web 3DS redirect-return redemption
  view/payment_success_view.dart            "View my ticket" thanks screen

supabase/functions/verify-moyasar-payment/index.ts   server-side payment verification
supabase/migrations/
  20260612130000_baseline_01_extensions_tables.sql   tickets / ticket_payments / ticket_scans tables
  20260612130200_baseline_03_functions.sql           scan_ticket_qr, destination RPCs, refresh
  20260612130400_baseline_05_views.sql                mobile_tickets view
  20260613020000_event_booking_model.sql              booking_mode, capacity, event_id on tickets
  20260613021000_event_ticketing_rpcs.sql             event booking RPCs + capacity status
  20260613022000_mobile_tickets_event_image.sql       wallet image fallback to events.image_url
```

---

## 3. Data model

### `public.tickets` — the wallet pass
`baseline_01_extensions_tables.sql:320`

| Column | Notes |
|---|---|
| `id` uuid PK | |
| `user_id` uuid | owner (FK → auth.users) |
| `destination_id` uuid? | legacy booking target |
| `event_id` uuid? | event booking target (added `20260613020000`, `ON DELETE SET NULL`) |
| `title` text | display title |
| `qr_token` text | **default `encode(gen_random_bytes(32),'hex')`** — 64-char random hex, unique per ticket; this is what's encoded in the QR |
| `status` text | `active` (default) → `redeemed` / `cancelled` / `expired` |
| `valid_from` / `valid_until` | validity window (`valid_until` null = no expiry) |
| `redeemed_at` / `redeemed_by` | set on first successful scan (`redeemed_by` = staff user_id) |
| `created_at` | |

Index: `tickets_event_id_idx`. A ticket attaches to **exactly one** of
`destination_id` (legacy) or `event_id` (current).

### `public.ticket_payments` — the paid record (idempotency anchor)
| Column | Notes |
|---|---|
| `id`, `user_id`, `ticket_id` | |
| `destination_id?` / `event_id?` | which target was paid for |
| `provider` | `moyasar` |
| `provider_payment_id` | Moyasar payment id |
| `provider_status` | `paid` / `authorized` |
| `amount_halalas`, `currency_code` | |
| `provider_payload` jsonb | full verified Moyasar payment + client echo |
| **`UNIQUE (provider, provider_payment_id)`** | the idempotency key — a duplicate raises `payment_already_used` |

### `public.ticket_scans` — audit log
`ticket_id`, `scanned_by`, `scan_status`, `scanned_at`. One row **per scan attempt**
(valid or not), written even when redemption fails.

### `public.mobile_tickets` — the read view the app queries
`TicketService.getMyTickets` selects from this view (not the table). It exposes
`event_id` and resolves `image_url` with a fallback chain (destination hero →
`events.image_url`, per `20260613022000`). RLS scopes it to the caller's own rows.

### Dart models
- **`Ticket`** — `id, title, qrToken, status, validFrom, validUntil, redeemedAt, imageUrl, destinationId`.
- **`TicketScanResult`** — `status, ticketId, title, ownerId, scannedAt`. Status values:
  `ticket_redeemed`, `ticket_already_redeemed`, `ticket_cancelled`, `ticket_expired`,
  `ticket_not_started`, `invalid_ticket`.
- **`EventCapacityStatus`** — `capacity, sold, remaining, soldOut` (`remaining`/`soldOut`
  null/false when capacity is unlimited).
- **`PendingTicketGrant`** — keyed by `paymentId`; carries `eventId` **or** non-empty
  `destinationId`, `paymentStatus`, `amountHalalas`, `currencyCode`, `providerPayload`,
  display `title`/`imageUrl`, `createdAt`, `attempts` (replay counter, capped at 8).

---

## 4. Booking modes

`events.booking_mode` (CHECK `ticket|external|location|info`, default `ticket`)
decides the primary action. Only `ticket` mints a ticket; the others are link-out /
map / announcement. Free vs paid is `price_from` (0 = free). Full table in the
[companion doc](./EVENT_TICKETING_AND_BOOKING_MODES.md#the-model--one-booking_mode-per-item-bounded).

---

## 5. Flow A — free event booking

```
Event detail (booking_mode='ticket', price_from=0)
  → user taps "Book now"
  → TicketWalletViewModel.createTicketForEvent(eventId)
  → TicketService.createTicketForEvent  (ticket_service.dart:129)
  → ensureFreshSession()  then  RPC create_ticket_for_event
```

`create_ticket_for_event` (`20260613021000_event_ticketing_rpcs.sql:8`,
`SECURITY DEFINER`):
1. `auth.uid()` or raise `not_authenticated`.
2. `SELECT 1 FROM events WHERE id = … FOR UPDATE` — **row lock** so concurrent buyers serialize.
3. Resolve title/mode/price; raise `event_not_found` / `event_not_ticketed` /
   `event_requires_payment` (price > 0).
4. If `capacity` set: count non-cancelled tickets; raise `event_sold_out` if `sold >= capacity`.
5. Insert ticket with `event_id`; return `id`.

The ticket then appears in the wallet (image resolved via `mobile_tickets` fallback).
Legacy `createTicketForDestination` → `create_ticket_for_destination` is the same
shape against a destination.

**Sold-out UX:** the card shows a "Sold out" badge before opening
(`mobile_events.sold_out` via `event_is_sold_out`); the detail Book button spins while
`event_capacity_status` loads, then grays out. A tap that loses the capacity race
catches `event_sold_out` (`TicketWalletViewModel.lastBookingSoldOut`) → localized snackbar.

---

## 6. Flow B — paid event booking

```
Event detail (booking_mode='ticket', price_from>0)
  → PaymentCheckoutViewModel opens with PaymentCheckoutArgs.eventId + metadata.event_id
  → Moyasar card form  (mobile: native VisitCardPaymentForm 3DS; web: moyasar.js WebCardForm)
  → on success → PaymentCheckoutViewModel.handlePaymentResult(PaymentResponse)
  → PaymentService.createTicketAfterMoyasarPayment(eventId | destinationId, paymentId, …)
  → POST Edge Function verify-moyasar-payment
```

### Edge Function `verify-moyasar-payment` (`index.ts`)
Deployed with `verify_jwt = true`. It does **not** trust the client's claim of success:
1. Require `Authorization`; resolve the caller via the anon client (`auth.getUser`).
2. Require **exactly one** of `destinationId` / `eventId` (`index.ts:68`).
3. **Fetch the real payment from Moyasar** (`GET /v1/payments/{id}` with the secret key).
4. `validatePayment` cross-checks: id matches, status ∈ `{paid, authorized}`, **amount
   matches `amountHalalas`**, currency matches, and `metadata.event_id` /
   `metadata.destination_id` matches the requested target.
5. Build a server-authored `provider_payload` (verified payment + client echo) and call,
   **with the service-role client**, `create_ticket_after_verified_moyasar_payment_for_event`
   (events) or `…_payment` (destinations).
6. Return `{ ticketId }`.

### RPC `create_ticket_after_verified_moyasar_payment_for_event`
`20260613021000_event_ticketing_rpcs.sql:64` — `SECURITY DEFINER`, **service_role only**:
- Re-validate status/payment id/amount; lock the event row; re-check capacity
  (`event_sold_out`); insert the ticket; insert `ticket_payments`.
- A duplicate `(provider, provider_payment_id)` hits the unique constraint → caught and
  re-raised as **`payment_already_used`** (idempotency). The same Moyasar payment can be
  submitted any number of times and only ever yields one ticket.

### Success UX
On success the checkout screen is **replaced** by `PaymentSuccessView` (checkmark +
"View my ticket"). The wallet was already refreshed by the ViewModel; the duplicate
post-pop refresh is intentionally skipped to avoid a dropped-frame glitch.

---

## 7. Flow C — web card payments (moyasar.js redirect)

`webview_flutter` has no web implementation and banks block 3DS in iframes, so web uses
Moyasar's hosted `moyasar.js` form (`WebCardForm`), which **redirects the whole page**
to 3-D Secure and back to `callback_url?id=&status=&message=`. To survive losing app state:
1. On checkout open, booking context → Hive (`PaymentCheckoutViewModel._saveInFlightWebContext`
   → `PendingTicketGrantService.saveInFlightContext`).
2. On return, `MainTabsView._handlePaymentReturn` reads the URL (`web_payment_return.dart`),
   `promoteInFlightToGrant` makes a `PendingTicketGrant`.
3. `PaymentProcessingView` ("Completing your payment…") redeems the grant via the same
   idempotent Edge Function, then shows `PaymentSuccessView`.

Apple Pay / non-3DS still complete in-page via `on_completed`. Apple Pay (`WebApplePayForm`)
is a separate, unchanged form.

> **Prereq for live web testing:** the deploy domain must be whitelisted in the Moyasar
> dashboard (it's the `callback_url` origin). Verify: ticket issued once, no double-issue on refresh.

---

## 8. Payment recovery — "charged-but-no-ticket must never happen"

If the Edge Function call fails *after* Moyasar charged the card,
`PaymentCheckoutViewModel.handlePaymentResult` persists the booking as a
`PendingTicketGrant` in Hive instead of dropping it:
- **`SessionExpiredException`** → save grant + `requiresReauth = true` (route to re-auth).
- **Network/other error** → save grant + `ticketPending = true` (reassurance message).

On the next wallet load, `TicketWalletViewModel._redeemPendingGrants()` replays every
grant through the same Edge Function path. Because redemption is idempotent on
`paymentId`, replays are safe; each grant retries up to **8 attempts** before it stops.
A grant carries `eventId` (destination `''`) or a non-empty `destinationId`, so the replay
re-routes correctly. See [`session_and_payment_recovery.md`](../05-payments/session_and_payment_recovery.md).

---

## 9. Flow D — scanning & redemption (staff)

```
TicketScannerView (mobile_scanner camera, BarcodeFormat.qrCode)
  → QR decoded → TicketScannerViewModel.scanToken(token)
  → 2-second same-token dedupe  (ticket_scanner_viewmodel.dart:71)
  → TicketService.scanTicketQr(token) → RPC scan_ticket_qr
  → ScannerResultDialog shows localized status (ticket.status.<status>)
```

`scan_ticket_qr(p_token)` (`baseline_03_functions.sql:194`, `SECURITY DEFINER`):
1. `auth.uid()` or `not_authenticated`.
2. `SELECT … FROM tickets WHERE qr_token = p_token FOR UPDATE` — lock the ticket.
3. Branch on state and return a status:
   - no row → `invalid_ticket`
   - `cancelled` → `ticket_cancelled`
   - already `redeemed` / `redeemed_at` set → `ticket_already_redeemed`
   - past `valid_until` → set `status='expired'`, return `ticket_expired`
   - before `valid_from` → `ticket_not_started`
   - otherwise → set `status='redeemed'`, `redeemed_at`, `redeemed_by = scanner` → `ticket_redeemed`
4. Always insert a `ticket_scans` row (valid or not).
5. Return `(status, ticket_id, ticket_title, ticket_owner, scanned_at)`.

The `FOR UPDATE` lock + the "already redeemed" branch mean a ticket redeems **at most once**,
even if two staff scan it simultaneously. The scanner keys on the **token**, not the
entity, so event and destination tickets scan identically. `refresh_ticket_qr_token`
lets a user rotate their `qr_token` (anti-screenshot-sharing) — the old token stops working.

---

## 10. Security model & known gap

| Function | `SECURITY DEFINER` | Granted to | Why |
|---|---|---|---|
| `create_ticket_for_event` | yes | anon, authenticated, service_role | needs to read/lock events + count tickets under RLS |
| `create_ticket_after_verified_moyasar_payment_for_event` | yes | **service_role only** | trusted post-verification mint |
| `event_capacity_status` | yes | anon, authenticated | count owner-only tickets without exposing rows |
| `scan_ticket_qr` | yes | **anon, authenticated**, service_role | — |

- The Edge Function is the **only** place a paid ticket is minted, and it independently
  re-fetches and validates the payment with Moyasar's API before calling the service-role
  RPC. The client is never trusted on amount, status, or target.
- Idempotency is enforced at the database (`UNIQUE (provider, provider_payment_id)`), not
  the app — the strongest place for it.

> ⚠️ **Open gap — ISS-011 / SEC-005 (scanner authorization).** `scan_ticket_qr` is granted
> to `anon` and `authenticated`, and the scanner UI is gated **client-side only**. Any
> authenticated user who reaches the scanner screen can redeem any ticket whose token they
> obtain. The RPC has no staff-role check. This is the highest-risk item in the ticketing
> subsystem; it is **not** resolved by the booking/payment work. Tracked as finding
> **C2** in [`../07-security/01_security_architecture_review.md`](../07-security/01_security_architecture_review.md).

---

## 11. Status & testing notes

- Free booking, non-ticket modes, sold-out UI, and the destination path: **done & wired.**
- Paid event tickets and web redirect flow: **implemented**, `flutter analyze lib/` clean,
  but **not yet runtime-tested** with a real Moyasar transaction. Before relying on them,
  test with a Moyasar **test card** (incl. a 3DS card): ticket issued exactly once, no
  double-issue on refresh/double-submit, and the recovery replay redeems idempotently.
- Pending product polish: per-mode booking-bar labels ("Get tickets" / "Directions");
  retiring the legacy `booking_destination_slug` bridge once the app books purely by `event_id`.
