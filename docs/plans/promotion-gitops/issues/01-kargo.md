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

2026-12-20 — Workload Cluster: it is not running. Its tofu bootstrap reads
the cilium pin from `envs/kind-helm/appset-infra-helm.yaml`, so its next
`make cluster-workload-up` gets 1.19.12 (1.19.5 and older crash on kernel
7.3). `envs/workload` also still runs ingress-nginx (see `networking` 01).

2026-12-21 — The *Gate suspended* section above is now *Gate narrowed*
(promotion-gitops 06). History, current state and the open decisions for
this Ticket are recorded in docs/adr/0001-stage-propagation.md.
