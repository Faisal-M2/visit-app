# Event ticketing & booking modes

How events (and, later, other listed things) are booked. Goal: a WeBook-style flow
where users buy a real in-app ticket for an event, see it in the wallet as a QR
pass, and staff scan it at the door — while keeping non-ticketed things (hotels,
restaurants) on logical link-out / location actions. Started 2026-06-13.

## The model — one `booking_mode` per item (bounded)

`events.booking_mode` (CHECK-constrained) drives the app's primary action and which
fields matter. Supporting info (phone/map/website) can still show regardless; the
mode only controls the primary CTA.

| `booking_mode` | Primary action | Fields used |
|---|---|---|
| `ticket` | Buy in-app → QR ticket in wallet → staff scan | `price_from`, `currency_code`, `capacity` |
| `external` | Open a link | `external_url` |
| `location` | Show Google Maps + call | `latitude`, `longitude`, `address`, `phone` |
| `info` | Announcement only, no action | — |

Free vs paid is just `price_from` (0 = free). A **free event can still be a real
ticket** (capacity-limited RSVP, scanned) when `booking_mode='ticket'`; or it can be
a pure announcement with `booking_mode='info'`/`location`. The admin chooses per event.

## Schema (DONE — migrations `20260613020000`, `…21000`, `…22000`)

- `events`: added `booking_mode` (CHECK `ticket|external|location|info`, default
  `ticket`), `capacity` (int, null = unlimited, CHECK ≥ 0), `external_url`, `phone`,
  `address`, `latitude`, `longitude`. (Price lives in `price_from`/`currency_code`
  from the Phase-1 events consolidation.)
- `tickets` + `ticket_payments`: added `event_id` (FK → events, ON DELETE SET NULL).
  Tickets can now attach to an **event** (not only a destination). `tickets_event_id_idx`.
- `mobile_events` view: exposes the new columns (appended).
- `mobile_tickets` view: `image_url` now falls back to `events.image_url` when there's
  no destination hero, and exposes `event_id` — so event tickets render in the wallet.

## Backend RPCs (DONE — migration `…21000`)

- `create_ticket_for_event(p_event_id, p_title?, p_valid_until?)` — **free** booking.
  `SECURITY DEFINER`, granted anon/authenticated/service_role. Locks the event row,
  requires `booking_mode='ticket'` and `price_from = 0`, **enforces capacity**
  (`event_sold_out`), inserts a ticket with `event_id`.
- `create_ticket_after_verified_moyasar_payment_for_event(p_user_id, p_event_id, …)` —
  **paid** path, `service_role` only. Enforces capacity, records `ticket_payments`
  with `event_id`, idempotent via the existing `(provider, provider_payment_id)`
  unique constraint (`payment_already_used`). Mirrors the destination equivalent.
- `event_capacity_status(p_event_id)` → `(capacity, sold, remaining, sold_out)`.
  `SECURITY DEFINER` so it can count owner-only tickets without exposing rows.
  For "sold out" UI. Granted anon/authenticated.

## Admin dashboard (DONE — website repo)

Event form has a **Booking** section: a `booking_mode` selector that conditionally
shows Capacity (ticket), External URL (external), or Lat/Long/Address/Phone (location).
The events list shows the mode and `sold / capacity` (· sold out). `lib/admin/events.ts`
reads/writes the new fields; `event_capacity_status` available for future UI.

## Flutter app — booking-mode actions (DONE for free + non-ticket; 2026-06-13)

The event detail screen now branches on `booking_mode` (event payload threaded
`home_view → DestinationDetailView`, `mobile_events` fields read in
`SupabaseHomeContentRepository._toEventCard` → `HomeEventCard`/`HomeEventDetail`):
- **`ticket` + free** → `TicketWalletViewModel.createTicketForEvent` →
  `TicketService.createTicketForEvent` → RPC `create_ticket_for_event` (real
  event-linked ticket; shows in wallet via the `mobile_tickets` image fallback;
  scannable). Same re-auth handling as the destination path.
- **`external`** → opens `external_url` (`launchUrl`).
- **`location`** → opens Google Maps (address, else lat/long, else subtitle).
- **`info`** → the booking sticky bar is hidden (announcement only).
- **Sold-out (capacity-limited ticket events)**:
  - **Card badge (before opening):** `mobile_events.sold_out` (computed by the
    SECURITY DEFINER `event_is_sold_out(event_id)` so the ticket count works for
    anon) → `HomeEventCard.soldOut` → a red **"Sold out"** badge + dimmed image on
    the event card (`SoldOutBadge` in `home_badges.dart`, shown by `EventCard`).
  - **Detail screen:** the Book button shows a **spinner while capacity loads**
    (no "Book now"→"Sold out" flip), then grays out to **"Sold out"** when full.
  - **Tap race:** if capacity is hit between load and tap, the `event_sold_out`
    RPC error is caught (`TicketWalletViewModel.lastBookingSoldOut`) → localized
    snackbar (`detail.eventSoldOut`). Copy added to `en.json`/`ar.json`.
## Paid event tickets — DONE (2026-06-13, additive; destination path byte-identical)

- **Edge Function** (`verify-moyasar-payment`): now accepts **exactly one** of
  `destinationId` / `eventId`. For events it validates the Moyasar `metadata.event_id`
  and calls `create_ticket_after_verified_moyasar_payment_for_event` (capacity +
  idempotency enforced in the RPC); destination calls are unchanged.
  **Deployed** with `verify_jwt = true` (per `config.toml`).
- **App**: `PaymentCheckoutArgs.eventId`; `PaymentService.createTicketAfterMoyasarPayment`
  takes `destinationId` **or** `eventId`; `PaymentCheckoutViewModel` routes by
  `_eventId`; the detail-screen paid branch sends `eventId` + `metadata.event_id` for
  ticket events. Moyasar card + 3DS flow unchanged.
- **Success UX**: on payment success the checkout screen is **replaced** by
  `PaymentSuccessView` (checkmark + message + "View my ticket" CTA) instead of a
  snackbar fired mid-navigation. The wallet is already refreshed by the ViewModel,
  and the duplicate post-pop refresh is avoided (the detail screen's awaited result
  resolves without re-navigating), which removes the dropped-frame glitch.
- **Payment recovery** covers events too: `PendingTicketGrant` carries `eventId`
  (destination is `''` for event grants) and `_redeemPendingGrants` replays via the
  event path. The "charged-but-no-ticket" guarantee now holds for events.

`flutter analyze lib/` = 0 new issues. **Not yet runtime-tested** with a real paid
Moyasar transaction (test card + 3DS + double-submit idempotency) — do this before relying on it.

## Web card payments (2026-06-14) — moyasar.js redirect flow

`webview_flutter` (the native 3DS path) has **no web implementation** and banks block
3DS in iframes, so web card payments use **Moyasar's `moyasar.js` form** instead:
- **`WebCardForm`** (`payments/view/web_card/*`, conditional web import) renders the
  card fields via `HtmlElementView` + `Moyasar.init({ methods: ['creditcard'], … })`.
  On web the checkout shows this instead of the native `VisitCardPaymentForm`.
  **Apple Pay (`WebApplePayForm`) is unchanged** — it's a separate form.
- **Redirect survival:** per Moyasar's docs, card submit fires `on_completed` then
  **redirects the whole page** to 3-D Secure and back to `callback_url?id=&status=&message=`.
  To survive that: the booking context is saved to Hive when checkout opens
  (`PaymentCheckoutViewModel._saveInFlightWebContext` → `PendingTicketGrantService`); on
  return, `MainTabsView._handlePaymentReturn` reads the URL (`web_payment_return.dart`),
  `promoteInFlightToGrant` turns it into a `PendingTicketGrant`, then pushes
  **`PaymentProcessingView`** ("Completing your payment…") which redeems the grant
  (idempotent `verify-moyasar-payment`) and shows the **`PaymentSuccessView`** thanks
  screen with a "View my ticket" CTA — so the return has clear feedback, not a silent wait.
- Apple Pay / non-3DS still complete in-page via `on_completed` (status `paid`/`authorized`).

**Needs live testing** on the deployed web domain with a Moyasar **test card** (incl. a
3DS card). Prereq: the deploy domain must be whitelisted in the **Moyasar dashboard**
(and is the `callback_url` origin). Verify: ticket issued once, no double-issue on refresh.

## PENDING

- **Booking-bar labels**: localized labels per mode (e.g. "Get tickets" / "Directions")
  — currently reuses the generic "Book now" copy.
- Scanner: works unchanged (`scan_ticket_qr` keys on the ticket token, not the entity)
  — but the **scanner-role authorization gap (ISS-011 / SEC-005) is still open** and
  unrelated to this work.
3. **Retire the legacy bridge:** once the app books via `event_id`,
   `events.booking_destination_slug` (and the destination-booking path for events)
   becomes vestigial. Keep it until the Flutter flow is migrated, then drop from the
   admin form + (optionally) the column.

## DEFERRED (by decision 2026-06-13) — hotels / restaurants / cafés

These live in **`mobile_map_places`** (the ~600 POIs), not in `events`/`destinations`.
The logical actions for them are `external` (their own site) and `location` (map +
phone) — they should **never** be ticketed. The map already does location + Uber/
directions; adding website/phone/external link-outs and a `booking_mode`-style field
to `mobile_map_places` is deferred until event ticketing is complete. (Note:
`mobile_map_places` normalization is also pending — see
`docs/03-backend/PHASE2_NORMALIZE_MOBILE_TABLES.md`.)
