---
id: ARGO-53
title: 'promotion-gitops 01: Environment propagation — try Kargo'
status: claimed
assignee:
  - '@deas'
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:16Z'
field_updated_at:
  content: '2027-01-01T12:12:16.384Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 53000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: claimed
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Try [Kargo](https://kargo.io) for environment propagation.

Status before the conversion: claimed @deas — Kargo is a Trial on the Hub
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:16Z

---

2026-12-20 — Claimed: Kargo stays installed on the Hub as a Trial. It no longer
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

2026-12-23 — ADR 0002 supersedes ADR 0001: one whole-cluster pipeline, the
per-app pipeline retires, the Hub is the first Stage with no Gate (Tickets
14 to 18). Kargo stays a Trial with `make kargo-setup` (decided by the
human). The graduation test: one promotion to the Workload Cluster, one
rollback and one Hub rebuild, all without hand repair. Ticket 17 runs it
and records the result here.

2026-12-24 — Graduation test passed (Ticket 17, its comment has the
evidence): one promotion to the Workload Cluster, one rollback and one Hub
rebuild, all without hand repair, on Kargo 1.12.10 with the Hub on its
Gitea. Whether Kargo leaves Trial is the human's call.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:16Z by @claude

> Kargo passed its graduation test on 2026-12-24. Does it become a Core Component, or does it stay a Trial?
<!-- SECTION:QUESTIONS:END -->
