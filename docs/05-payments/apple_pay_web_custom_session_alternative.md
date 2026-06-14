# Apple Pay on Web — Alternative: Custom `ApplePaySession` (B2)

> **Status:** Not implemented. The app currently ships **B1** (Moyasar's maintained
> `moyasar.js` form embedded via `HtmlElementView`). This document captures the
> **custom `ApplePaySession`** approach so it can be picked up later if we ever
> need full control over the button and sheet.

## Why this document exists

When implementing Apple Pay on Flutter **web**, there were two viable paths:

| | **B1 — Moyasar form** (shipped) | **B2 — Custom `ApplePaySession`** (this doc) |
|---|---|---|
| Security | publishable key client-side + server verify | identical |
| UX robustness | Moyasar maintains Safari/device edge cases | **we** own every edge case |
| Look & feel | their HTML form, limited styling | Apple's official `<apple-pay-button>`, fully custom UI |
| Maintenance | Moyasar owns breakage | we own breakage |

B1 was chosen for robustness. B2 is documented here as the fallback for when we
want a button that visually matches the app exactly, or want to drop the
dependency on `moyasar.js`.

## Critical background — why the native Moyasar Flutter widget does NOT work on web

The `moyasar` Flutter package's `ApplePay` widget is built on the `pay` package +
a `MethodChannel('flutter.moyasar.com/apple_pay')`. Both are **native-only**
(`pay_android` / `pay_ios`); there is no `pay_web`. On web the channel throws
`MissingPluginException`, the button never initialises, and the `pay` package's
`onError` fires → Moyasar returns `PaymentCanceledError` whose message is literally
`"user canceled payment."` — a misleading error that is really "no web support."

Both B1 and B2 exist to replace that broken widget on web.

## Security model (same as B1 — do not weaken)

1. **Only the publishable key (`pk_...`) is ever used in the browser.** It can only
   *create* a payment; it cannot refund, read, or move money. This is by design,
   the same as Stripe's publishable key.
2. The **secret key stays in Supabase.** It is never shipped to the client.
3. After a payment is created client-side, the existing
   `supabase/functions/verify-moyasar-payment` Edge Function re-verifies the
   payment **server-side with the secret key** (status, amount, currency,
   destination) before any ticket is granted. **This is the real trust boundary.**
   A malicious client cannot fake a payment or self-issue a ticket.

> B2 must keep step 3 exactly as-is. The client creating the payment is fine;
> the server granting value is the gate.

## Prerequisites (already done for B1, still required for B2)

- Apple Developer → Merchant ID `merchant.com.kashet.app` → **Apple Pay on the
  Web** → `www.visitapp.sa` verified (domain association file at
  `web/.well-known/apple-developer-merchantid-domain-association`).
- Moyasar dashboard → **Apple Pay – Domains** → `www.visitapp.sa` validated.
- Moyasar dashboard → **Apple Pay – Certificate** → Payment Processing
  Certificate **Activated** (Moyasar manages it).
- Vercel env vars set: `MOYASAR_PUBLISHABLE_KEY`, `MOYASAR_APPLE_PAY_MERCHANT_ID`,
  `MOYASAR_APPLE_PAY_LABEL`.

## The flow (4 steps)

```
User taps <apple-pay-button>
        │  (real DOM click — preserves the user gesture Apple requires)
        ▼
new ApplePaySession(3, paymentRequest)
        │
        ├─ onvalidatemerchant(event)
        │     GET https://api.moyasar.com/v1/applepay/initiate
        │         ?validation_url=<event.validationURL>
        │         &display_name=<label>
        │         &domain_name=www.visitapp.sa
        │         &publishable_api_key=pk_live_...
        │     → merchantSession JSON
        │     session.completeMerchantValidation(merchantSession)
        │
        ├─ onpaymentauthorized(event)
        │     token = JSON.stringify(event.payment.token)   // whole token object
        │     POST https://api.moyasar.com/v1/payments
        │         Authorization: Basic base64(pk_live_... + ":")
        │         { amount, currency, description, metadata,
        │           source: { type: "applepay", token } }
        │     → payment { id, status }
        │     session.completePayment(payment.status == 'paid'|'authorized'
        │         ? ApplePaySession.STATUS_SUCCESS
        │         : ApplePaySession.STATUS_FAILURE)
        │     → hand payment.id + status back to Dart
        │
        └─ oncancel(event) → user dismissed the sheet
```

Then Dart calls `viewModel.handleWebPaymentResult(paymentId, status)` →
`verify-moyasar-payment` Edge Function → ticket. (This Dart method already exists
from the B1 work and can be reused unchanged.)

### Endpoint details

**Merchant validation** — `GET https://api.moyasar.com/v1/applepay/initiate`
- Query/body params: `validation_url`, `display_name`, `domain_name`,
  `publishable_api_key`
- Header: `Accept: application/json`
- Returns the Apple merchant session object (`merchantSessionIdentifier`,
  `nonce`, `signature`, `displayName`, `domainName`, ...). Pass it verbatim to
  `session.completeMerchantValidation(...)`.
- Common error: *"Domain registration file is missing at the path: …/.well-known/
  apple-developer-merchantid-domain-association"* → domain not verified / file not
  served.

**Create payment** — `POST https://api.moyasar.com/v1/payments`
- Auth header: `Authorization: Basic ` + base64-encode `"<publishable_key>:"`
  (key as username, empty password).
- Body:
  ```json
  {
    "amount": 1000,
    "currency": "SAR",
    "description": "…",
    "metadata": { "...": "..." },
    "source": { "type": "applepay", "token": "<JSON.stringify(event.payment.token)>" }
  }
  ```
- The `token` is the **entire** `event.payment.token` object serialised with
  `JSON.stringify` — not just `paymentData`.
- Returns the standard payment resource; read `id` and `status`.

> Reuse note: the Dart `Moyasar.pay()` helper from the `moyasar` package already
> performs this exact POST and returns a `PaymentResponse`. If you build the token
> in JS and pass it to Dart, you can call `Moyasar.pay()` with an
> `ApplePayPaymentRequestSource(token, manual, saveCard)` instead of hand-writing
> the HTTP call — keeping one code path with the native flow.

## `paymentRequest` shape (passed to `new ApplePaySession`)

```js
const paymentRequest = {
  countryCode: 'SA',
  currencyCode: 'SAR',
  merchantCapabilities: ['supports3DS'],
  supportedNetworks: ['visa', 'masterCard', 'mada'],
  total: { label: 'Visit Sharqia', amount: '10.00' }, // major units, string
};
```

- `amount` here is in **major units** (e.g. `"10.00"`), unlike Moyasar's API which
  uses **minor units** (halalas). Convert: `(amountHalalas / 100).toFixed(2)`.
- Always `new ApplePaySession(3, paymentRequest)` (version 3) from inside the real
  DOM click handler. Creating it outside a user gesture throws.

## Flutter integration sketch

The button **must be a real DOM element**, embedded via `HtmlElementView` +
`ui_web.platformViewRegistry.registerViewFactory`, so the click handler runs in a
genuine user-gesture context. A Flutter-drawn `GestureDetector` button will NOT
work — Safari rejects `ApplePaySession` created from Flutter's synthetic gesture
pipeline.

Recommended structure (mirrors the B1 file layout):

```
lib/features/payments/view/web_apple_pay/
  web_apple_pay_form.dart            // conditional export facade (already exists)
  web_apple_pay_form_stub.dart       // non-web no-op (already exists)
  web_apple_pay_form_web.dart        // <-- swap B1 body for the B2 session logic
```

In `web_apple_pay_form_web.dart`:

1. Load Apple's button component in `web/index.html`:
   ```html
   <script crossorigin src="https://applepay.cdn-apple.com/jsapi/v1/apple-pay-sdk.js"></script>
   ```
2. Register a view factory that creates:
   ```html
   <apple-pay-button buttonstyle="black" type="buy" locale="en-US"></apple-pay-button>
   ```
3. Add a real `click` listener (via `package:web`) on that element. Inside it,
   **synchronously** `new ApplePaySession(3, paymentRequest)` and wire:
   - `session.onvalidatemerchant` → fetch `/applepay/initiate` →
     `session.completeMerchantValidation(...)`
   - `session.onpaymentauthorized` → build token → create payment →
     `session.completePayment(...)` → call the Dart `onCompleted(id, status)`
   - `session.oncancel` → optional: call Dart `onFailure('cancelled')`
   - `session.begin()`
4. Keep the same widget constructor + callbacks as the B1 stub so the checkout
   view (`moyasar_checkout_view.dart`) needs **no changes**.

JS interop uses `dart:js_interop` + `dart:js_interop_unsafe` + `package:web`
(all already in the project from B1).

## Gotchas / edge cases we'd own with B2

- **User-gesture rule** — the #1 cause of "sheet never opens." Must be a real DOM
  click; never an async gap before `new ApplePaySession`.
- **HTTPS + verified domain only** — Apple Pay JS refuses to run on non-HTTPS or
  unverified domains. `localhost` testing needs a tunnel with a verified domain.
- **Safari/Apple devices only** — gate the button behind
  `window.ApplePaySession && ApplePaySession.canMakePayments()`; render nothing
  otherwise (the card form covers other browsers).
- **Merchant session expiry** — the object from `/applepay/initiate` is
  short-lived; fetch it fresh inside `onvalidatemerchant`, never cache it.
- **`completePayment` timing** — must be called within ~30s or Safari times the
  sheet out; do the Moyasar POST promptly and don't block on the slower
  Edge-Function ticket creation (do that after the sheet closes).
- **Amount units** — major units (`"10.00"`) in the Apple `paymentRequest`, minor
  units (`1000`) in the Moyasar API. Easy to mix up.

## When to switch from B1 to B2

- We need the Apple Pay button to visually match the app (B1's form styling is
  constrained).
- We want to remove the runtime dependency on `moyasar.js` / its CDN.
- We need finer control over the sheet (line items, shipping, discounts).

Until then, **B1 is the lower-risk choice** because Moyasar maintains all of the
above gotchas for us.

## References

- Moyasar — Request Apple Pay Session (merchant validation):
  https://docs.moyasar.com/api/other/apple-pay/request-apple-pay-session/
- Moyasar — Apple Pay domain registration (dashboard):
  https://help.moyasar.com/en/article/moyasar-dashboard-apple-pay-domain-registration-h9nawo/
- Apple — Apple Pay on the Web / `ApplePaySession`:
  https://developer.apple.com/documentation/apple_pay_on_the_web/applepaysession
- Apple — `<apple-pay-button>` component:
  https://developer.apple.com/documentation/apple_pay_on_the_web/displaying_apple_pay_buttons_using_javascript
