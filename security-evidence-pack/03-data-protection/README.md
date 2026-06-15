# 03 — Data Protection & Privacy

**Controls:** Data is encrypted in transit and at rest, personal data collection
is minimized, sensitive tokens use strong cryptography, and users can delete
their own account and data (a PDPL data-subject right).

## Encryption

| Layer | Control |
|-------|---------|
| In transit | HTTPS / TLS enforced on all endpoints (Supabase, Vercel, Moyasar). |
| At rest | PostgreSQL data encrypted at rest (provider-managed AES-256). |
| Tokens | Ticket QR tokens are generated from a **cryptographically secure 32-byte random source** (`gen_random_bytes(32)`), making them infeasible to guess. |

## Ticket redemption integrity

Redemption is transactional and audited:
- The ticket row is locked (`SELECT … FOR UPDATE`) so a ticket cannot be redeemed
  twice under concurrency.
- Every scan — successful or not — is recorded in a `ticket_scans` audit table
  (who scanned, when, and the result).

## Personal data collected (minimized)

The application collects only what the experience requires: account email and
display name, the user's tickets, favorites, reviews, and — for the optional AI
trip planner — approximate location and selected interests at the time of use.

## Data-subject rights (PDPL)

Account self-deletion is implemented as a server-side function scoped to the
caller's own account; deleting the account cascades to the user's associated
records (profile, favorites, reviews, tickets, payment records).

```sql
-- Caller can delete ONLY their own account:
create function public.delete_user() ... security definer as $$
begin
  if auth.uid() is null then raise exception 'not_authenticated'; end if;
  delete from auth.users where id = auth.uid();   -- cascades user data
end; $$;
```

## Cross-border data flows (disclosed for the residency assessment)

For transparency in a data-residency / PDPL cross-border review, the following
user-derived data leaves the immediate backend during specific features:

- **AI trip planner:** approximate location and interests are sent to the AI
  provider (Anthropic) to generate suggestions.
- **Maps:** place-photo / map-tile requests are served by Google Maps Platform.

The backend hosting region and the in-Kingdom hosting / cross-border plan are
addressed as part of the data-residency discussion. (The AI feature can be
configured per-tenant or disabled where required.)

**Mapping:** PDPL — data minimization, storage limitation, right to erasure,
cross-border transfer; NCA ECC — Data & cryptography.
