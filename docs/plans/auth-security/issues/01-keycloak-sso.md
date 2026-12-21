# 01 — Keycloak + SSO

Status: ready-for-human
Blocked by: none

Keycloak + SSO (local DNS trickery).

## Comments

2026-12-20 — dex is disabled on the Hub (`apps/infra/argo-cd/envs/kind-helm/values.yaml`)
until this is claimed: it served no SSO and its metrics target was down,
firing TargetDown. Re-enable it (or replace it) as part of this Ticket.

2026-12-20 — Triaged.
