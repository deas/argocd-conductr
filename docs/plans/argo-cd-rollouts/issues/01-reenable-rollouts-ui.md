# 01 — Re-enable Rollouts UI

Status: ready-for-human
Blocked by: 02

`server.enableRolloutsUI` is `false` in `apps/infra/argo-cd/envs/kind-olm/argocd-argocd.yaml` as a workaround for an upstream regression; catch up with upstream and re-enable once fixed.

## Comments

2026-12-20 — Blocked by 02: without Rollouts the UI has nothing to show. Only the
`kind-olm` ArgoCD CR has the toggle; the helm flavor configures no rollouts
extension at all.
