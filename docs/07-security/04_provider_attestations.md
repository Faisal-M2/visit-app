# 04 — Third-Party Provider Attestations

The platform relies on established providers that carry independent security
certifications. **Obtain the current attestation PDFs before the meeting** and
file them alongside this document (or record the link + date in the table). This
lets you answer "are your providers certified?" with evidence rather than claims.

> Note: these certify the **providers**, not the Visit Sharqia application
> itself. Application-level compliance (NCA ECC alignment, PDPL DPIA) is tracked
> in `05_remediation_roadmap.md`.

---

## Providers & where to get the evidence

| Provider | Role in the system | Key attestations | How to obtain |
|----------|--------------------|------------------|---------------|
| **Supabase** | Backend: Postgres, Auth, Edge Functions | SOC 2 Type II; HIPAA (paid tiers); ISO 27001 (verify current) | Supabase Trust/Security Center → request report (often under NDA). Start: security@supabase.io / supabase.com/security |
| **Moyasar** | Payments / card processing | **PCI-DSS Level 1**; SAMA-licensed PSP | Request PCI AOC (Attestation of Compliance) from Moyasar account manager / support |
| **Vercel** | Web hosting / CDN | SOC 2 Type II; ISO 27001 | Vercel Trust Center (security.vercel.com) |
| **Anthropic** | AI trip planner (Claude API) | SOC 2 Type II | trust.anthropic.com — request report. *Relevant to the data-residency discussion: prompts include user location.* |
| **Google Maps Platform** | Map tiles / place photos | Google Cloud SOC/ISO/CSA STAR | cloud.google.com/security/compliance |

## Data-flow note for residency review

The following user-derived data leaves the immediate backend and should be
covered in the PDPL cross-border transfer assessment:

- **Anthropic (US):** trip-planner requests include approximate user
  location (lat/lng) and selected interests.
- **Google (global):** place photo / tile requests.
- **Supabase region:** confirm and record the project's hosting region — this is
  the central data-residency fact the customer will ask for first.

## Tracking checklist (fill in before the meeting)

| Item | Obtained? | Date | Stored where |
|------|-----------|------|--------------|
| Supabase SOC 2 Type II | ☐ | | |
| Moyasar PCI-DSS AOC | ☐ | | |
| Vercel SOC 2 / ISO 27001 | ☐ | | |
| Anthropic SOC 2 Type II | ☐ | | |
| Google Cloud compliance summary | ☐ | | |
| **Supabase project region confirmed** | ☐ | | |
