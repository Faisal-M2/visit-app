# 04 — Secrets Management

**Control:** Only **public** keys are included in the application build.
Privileged credentials (database service-role key, payment secret key, AI API
key) exist **only on the server side** and are never shipped to clients.

## Evidence in this folder

| File | What it proves |
|------|----------------|
| `vercel_build.sh` | The production web build writes a configuration file containing **only public values** — no privileged secret is bundled. |

## How to read the evidence

In `vercel_build.sh`, the build configuration is generated with only public keys:

```bash
cat > .env <<ENV
SUPABASE_URL=${SUPABASE_URL}
SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY}             # public, constrained by RLS
MOYASAR_PUBLISHABLE_KEY=${MOYASAR_PUBLISHABLE_KEY}  # publishable, not a secret
MOYASAR_APPLE_PAY_MERCHANT_ID=...
MOYASAR_APPLE_PAY_LABEL=...
ENV
```

- The **Supabase anon/publishable key** is public by design — it grants nothing
  beyond what Row-Level Security permits (see Section 01).
- The **Moyasar publishable key** is the client-side key; the secret key is not
  present.
- The database **service-role key**, the **Moyasar secret key**, and the **AI
  API key** are **not** written to the build — they live only in server-side
  environments (Supabase Edge Function secrets / CI), where the payment
  verification and other server functions use them.

## Where privileged secrets live

| Secret | Location | Used by |
|--------|----------|---------|
| Payment secret key | Supabase Edge Function secret | Server-side payment verification |
| Database service-role key | Supabase Edge runtime (server only) | Server functions (ticket issuance, rate limiting) |
| AI provider API key | Supabase Edge Function secret | Server-side AI trip planner |

## Independent verification (run against a production web build)

```bash
# Expected result: no matches — only public keys appear in the shipped build.
grep -RInE "service_role|SERVICE_ROLE|MOYASAR_SECRET|sk_live|ANTHROPIC_API_KEY" build/web/ \
  || echo "No privileged secrets found in the build."
```

**Mapping:** NCA ECC — Cryptography & key management; secure configuration.
