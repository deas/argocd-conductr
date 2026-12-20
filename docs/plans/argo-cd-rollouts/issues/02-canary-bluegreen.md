# 02 — Canary / blue-green deployments via Argo Rollouts

Status: claimed @claude
Blocked by: none

Add canary / blue-green deployment strategies via Argo Rollouts.

## Comments

2026-12-20 — Goal: `orders` becomes a canary `Rollout` in stage `test`. argo-rollouts
was taken off the Hub because nothing defined a Rollout; re-add its
`appName: argo-rollouts` element to `appset-infra-helm.yaml` in every env as
part of this Ticket.
