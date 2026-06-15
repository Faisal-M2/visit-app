# 06 — Security Controls Summary

A consolidated view of the platform's security controls, mapped to the
**NCA Essential Cybersecurity Controls (ECC)** and **Personal Data Protection
Law (PDPL)** themes. Status is stated honestly: implemented controls are
evidenced in this pack; in-progress items are part of an active, scheduled
security program with go-live gates.

**Status values:** "Implemented" (evidenced in this pack) · "In progress" ·
"Scheduled" (go-live gate).

## Implemented controls (evidenced in this pack)

| Control | Status | Evidence |
|---------|--------|----------|
| Database-enforced authorization (Row-Level Security), least privilege | Implemented | Section 01 |
| Privilege separation — administrators cannot be self-granted | Implemented | Section 01 |
| Card data never handled by the application (PCI scope minimized via Moyasar) | Implemented | Section 02 |
| Server-side payment verification with the payment provider | Implemented | Section 02 |
| Payment replay protection + capacity/oversell protection | Implemented | Section 02 |
| Encryption in transit (TLS) and at rest | Implemented | Section 03 |
| Cryptographically strong ticket tokens; audited redemption | Implemented | Section 03 |
| Data minimization; account self-deletion (PDPL erasure) | Implemented | Section 03 |
| Secrets isolation — only public keys ship in the build | Implemented | Section 04 |
| Hardened server functions (fixed search_path, role-scoped grants) | Implemented | Sections 01–02 |
| Abuse / cost rate-limiting on the public AI endpoint | Implemented | Backend (`edge_rate_limits`) |
| Independently certified providers (SOC 2 / PCI-DSS) | Implemented | Section 05 |

## In-progress & scheduled (active security program)

| Control | Status | Target |
|---------|--------|--------|
| Credential rotation & repository history hygiene | In progress | Pre-go-live |
| Server-side enforcement of the ticket-scanner staff role | In progress | Pre-go-live |
| Catalog-price validation on the server during payment | In progress | Pre-go-live |
| Email verification enforced; MFA for privileged roles | In progress | Pre-go-live |
| Web security headers (CSP, HSTS, anti-clickjacking) | In progress | Pre-go-live |
| Automated test coverage for payment/ticket flows | In progress | Pre-go-live |
| Dependency scanning + Software Bill of Materials (SBOM) | In progress | Pre-go-live |
| **Independent third-party penetration test** | Scheduled | Go-live gate |
| **Data residency / in-Kingdom hosting decision** | Scheduled | Go-live gate |
| PDPL DPIA, privacy policy, retention policy; incident-response runbook | Scheduled | Go-live gate |

## Framework alignment

| Theme | NCA ECC domain | How addressed |
|-------|----------------|---------------|
| Identity & access management | ECC-2 | RLS least-privilege, role isolation, MFA (planned) |
| Data protection & cryptography | ECC-2 | TLS, encryption at rest, strong tokens, minimization |
| Application & payment security | ECC-2 | Server-side verification, PCI-DSS provider, hardened functions |
| Secrets & secure configuration | ECC-2 | Public-only build, server-side secret isolation, rotation |
| Resilience & logging | ECC-2 / ECC-4 | Provider backups/PITR, audit logging (maturing) |
| Third-party / cloud security | ECC-4 / CST CCRF | Certified providers; residency decision in progress |
| Privacy (PDPL) | — | Minimization, erasure, consent & DPIA (in progress) |

## Statement

Visit Sharqia maintains an active security program. The controls marked
"Implemented" are in place today and verifiable from the artifacts in this pack. The remaining
items are scheduled, with an independent penetration test and the data-residency
decision as explicit go-live gates. We welcome the organization's own security
team to validate these controls and to participate in the penetration test.
