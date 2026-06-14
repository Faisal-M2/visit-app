# AI Trip Agent — Deploy Guide

The AI Trip Agent is a Supabase Edge Function that calls Anthropic's Claude
(model `claude-haiku-4-5`) to suggest a personalized day trip from real places
in the `mobile_map_places` table. The Flutter app falls back to the on-device
`TripMatchingService` if the function is absent or returns an error.

---

## 1. Get an Anthropic API Key

1. Open the [Anthropic Console](https://console.anthropic.com).
2. Sign in (or sign up), then add a payment method / credits under **Billing**
   — billing is self-serve, no Google Cloud project linking required.
3. Go to **API keys** → **Create Key** and copy it (starts with `sk-ant-`).

> **Note:** This function uses the Anthropic Messages API via the official
> `@anthropic-ai/sdk`. Structured output is guaranteed with **forced tool use**
> (`tool_choice` → `propose_trip`), so the model always returns a clean
> `{reply, title, subtitle, stopIds}` object.

---

## 2. Set Secrets

```bash
# Required: Anthropic API key
supabase secrets set ANTHROPIC_API_KEY=sk-ant-... --project-ref <your-ref>

# These are usually already set automatically for Supabase Edge Functions:
# SUPABASE_URL and SUPABASE_ANON_KEY
# Verify they exist with:
supabase secrets list --project-ref <your-ref>
```

---

## 3. Deploy the Function

```bash
supabase functions deploy ai-trip-agent
```

The function reads `mobile_map_places` using the anon key — the table must be
public-readable (no RLS required beyond what the anon role sees).

---

## 4. Request / Response Shape

### POST `/functions/v1/ai-trip-agent`

**Request body (JSON):**

```json
{
  "locale": "en",
  "form": {
    "regions": ["khobar", "dammam"],
    "budgetTier": "mid",
    "interests": ["foodie", "culture"],
    "userLat": 26.28,
    "userLng": 50.2
  },
  "message": "Make it cheaper",
  "history": [
    { "role": "assistant", "text": "Here is a trip for you..." },
    { "role": "user", "text": "Make it cheaper" }
  ],
  "currentStopIds": ["place-abc", "place-def"]
}
```

All fields are optional. `form` drives the initial suggestion; `message` and
`history` are used for chat-style refinement.

**Budget tiers → SAR ceiling:** `free` = 40, `low` = 200, `mid` = 500,
`high` = unlimited.

**Response body (JSON, HTTP 200):**

```json
{
  "reply": "Here is a Khobar foodie + culture day trip for you!",
  "trip": {
    "title": "Khobar Foodie Day",
    "subtitle": "Café, museum, and dinner on the corniche",
    "stopIds": ["place-abc", "place-xyz", "place-123"]
  }
}
```

`stopIds` contains only IDs present in `mobile_map_places` — hallucinated IDs
are filtered out server-side.

---

## 5. Model

The function uses **`claude-haiku-4-5`** (fast + cost-effective) with **forced
tool use** — `tool_choice` pins the `propose_trip` tool, so Claude's response
is always a validated `{reply, title, subtitle, stopIds}` object (no JSON-string
parsing, no schema drift). To switch models, change the `model` string in
`supabase/functions/ai-trip-agent/index.ts`.

---

## 6. Flutter Local Fallback

If `supabase.functions.invoke('ai-trip-agent', ...)` throws an exception or
returns no usable trip (fewer than 2 resolved stops), `AiTripViewModel`
automatically converts the form inputs into `QuizAnswers` and runs
`TripMatchingService.suggest(answers, cachedPlaces)`. The user always sees
results — the fallback is silent.
