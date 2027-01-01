---
id: ARGO-6
title: 'auth-security 01: Keycloak + SSO'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:12Z'
field_updated_at:
  content: '2027-01-01T12:12:12.210Z'
labels: []
milestone: m-1
dependencies: []
documentation:
  - docs/plans/auth-security/spec.md
type: task
ordinal: 6000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Keycloak + SSO (local DNS trickery).
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:12Z

---

2026-12-20 — dex is disabled on the Hub (`apps/infra/argo-cd/envs/kind-helm/values.yaml`)
until this is claimed: it served no SSO and its metrics target was down,
firing TargetDown. Re-enable it (or replace it) as part of this Ticket.

2026-12-20 — Triaged.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:12Z by @claude

> Do you still want Keycloak and SSO on the Hub? If yes, an agent first writes a short design for you to approve, including how a browser on the host resolves Keycloak's name.
<!-- SECTION:QUESTIONS:END -->
