# 05 — Third-Party Provider Certificates

The platform is built on providers that hold independent, audited security
certifications. Each subfolder contains a **`compliance-reference.md`** with the
provider's verified certifications, the official source links, and the request
path for the report.

> **Important — why the PDFs are not pre-filled here:** the full SOC 2 Type II
> reports (Supabase, Vercel, Anthropic) and Moyasar's PCI-DSS Attestation of
> Compliance are **confidential documents released only under NDA or via an
> authenticated customer portal**. They are not publicly downloadable, and we do
> not fabricate compliance evidence. The certifications below are **verified from
> each provider's official sources**; **download the gated report yourself and
> drop the PDF into the matching subfolder** before sharing this pack with the
> customer.

> These certify the **providers**. Application-level assurance items are
> summarized in [`../06-security-controls-summary.md`](../06-security-controls-summary.md).

## Verified certifications & where to get the report

| Provider | Verified certifications | Report access | Reference |
|----------|------------------------|---------------|-----------|
| **Supabase** | SOC 2 Type II, ISO 27001, HIPAA, PCI DSS, GDPR, NIST | NDA / request form | [`supabase/`](supabase/compliance-reference.md) |
| **Moyasar** | **PCI DSS Level 1**, SAMA-supervised, **in-Kingdom hosting** | Account manager (AOC) | [`moyasar/`](moyasar/compliance-reference.md) |
| **Vercel** | SOC 2 Type II (Security/Availability/Confidentiality), ISO 27001, GDPR | Trust Center (SafeBase) | [`vercel/`](vercel/compliance-reference.md) |
| **Anthropic** | SOC 2 Type II, ISO 27001, ISO 42001, CSA STAR, HIPAA, NIST 800-171 | NDA (Trust Portal) | [`anthropic/`](anthropic/compliance-reference.md) |
| **Google Maps Platform** | ISO 27001:2022, SOC 2, SOC 3, GDPR | Compliance Reports Manager | [`google-maps-platform/`](google-maps-platform/compliance-reference.md) |

## Status checklist

| Provider | PDF placed? | Document date | Notes |
|----------|-------------|---------------|-------|
| Supabase | No | | |
| Moyasar | No | | |
| Vercel | No | | |
| Anthropic | No | | |
| Google Maps Platform | No | | |

Also record, for the residency discussion, the **Supabase project hosting
region** (the customer will ask this first).
