# 04 — Make `main` the tracked branch again

Status: ready-for-human
Blocked by: none

The whole Hub tracks `wip`, which is ~40 commits ahead of `main` after the
2026-12-20 settling session. Merge `wip` into `main`, then flip every tracked
revision (`make set-gitops-rev REV=main` — mind its `rendered` bug,
`tooling-dx` 05), Kargo Warehouse subscriptions, `envs/workload`, tf and docs.

Decide first: `tf/argocd-conductr-spoke-config` (a kubeconfig with dead certs)
sits in pushed history (c6b5ce0) — rewrite history or accept it.

## Comments

2026-12-21 — Tickets 09 (guard) and 10 (bootstrap picks the branch) make
the flip a one-time change rather than one redone on every merge; do 10 first if possible.
