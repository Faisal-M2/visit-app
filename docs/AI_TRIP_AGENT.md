# AI Trip Agent — Deploy Guide

The AI Trip Agent is a Supabase Edge Function that calls Google Gemini to
suggest a personalized day trip from real places in the `mobile_map_places`
table. The Flutter app falls back to the on-device `TripMatchingService` if
the function is absent or returns an error.

---

## 1. Get a Gemini API Key

1. Open [Google AI Studio](https://aistudio.google.com).
2. Sign in with a Google account.
3. Click **Get API key** → **Create API key**.
4. Copy the key — you will need it in step 2.

> **Note:** This function uses the **generativelanguage.googleapis.com**
> (AI Studio) endpoint. If you prefer a Vertex AI endpoint instead, that
> requires OAuth 2.0 service-account credentials and a different base URL.
> The AI Studio key is simpler for development and most production workloads.

---

## 2. Set Secrets

```bash
# Required: Gemini API key
supabase secrets set GEMINI_API_KEY=AIza...

# These are usually already set automatically for Supabase Edge Functions:
# SUPABASE_URL and SUPABASE_ANON_KEY
# Verify they exist with:
supabase secrets list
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

## 5. Gemini Model

The function uses **`gemini-2.5-flash`** with `responseMimeType:
"application/json"` and a structured `responseSchema` so the output is always
valid JSON (reply, title, subtitle, stopIds).

---

## 6. Flutter Local Fallback

If `supabase.functions.invoke('ai-trip-agent', ...)` throws an exception or
returns no usable trip (fewer than 2 resolved stops), `AiTripViewModel`
automatically converts the form inputs into `QuizAnswers` and runs
`TripMatchingService.suggest(answers, cachedPlaces)`. The user always sees
results — the fallback is silent.
