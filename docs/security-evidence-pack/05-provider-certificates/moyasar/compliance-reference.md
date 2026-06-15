# Moyasar — Compliance Reference

**Role in platform:** Payment processing. Card data is handled entirely by
Moyasar — it never reaches the Visit Sharqia servers (see `../../02-payment-security/`).

## Certifications & status (verified, June 2026)

- **PCI DSS Level 1** — the highest PCI service-provider level.
- **Supervised by the Saudi Central Bank (SAMA)** — a locally licensed payment
  gateway.
- **Local hosting inside Saudi Arabia** — Moyasar describes itself as "the first
  locally licensed payment gateway with local hosting … under the Control and
  Supervision of the Saudi Central Bank."
- Supports Mada, Visa, Mastercard, Amex, Apple Pay, STC Pay.

> **Relevant to data residency:** payment data is processed by a SAMA-regulated,
> **in-Kingdom-hosted** provider — a strong point for the residency discussion.

## How to obtain the actual document (gated)

The **PCI DSS Attestation of Compliance (AOC)** is provided on request:

- Request the current AOC from your **Moyasar account manager / support**.
- Reference: https://moyasar.com/en/ and https://moyasar.com/blog/mpg-launch

## Action

**Action:** Request the PCI DSS AOC from Moyasar, then place the PDF in this
folder and update the checklist in `../README.md`.

## Sources
- https://moyasar.com/en/
- https://moyasar.com/blog/mpg-launch
