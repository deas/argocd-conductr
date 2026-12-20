# 01 — Environment propagation — try Kargo

Status: claimed @deas — Kargo is an Experiment on the Hub
Blocked by: none

Try [Kargo](https://kargo.io) for environment propagation.

## Comments

2026-12-20 — Claimed: Kargo stays installed on the Hub as an Experiment. It no longer
gates the Hub's infra appsets (see docs/kargo-promotion.md, *Gate suspended*).
Open follow-ups: the `cluster-test` promotion's `argocd-update` step targets
hub apps that now track `wip`, so it cannot verify; `make set-gitops-rev`
would also rewrite `rendered-apps`' `revision: rendered` to the branch.
