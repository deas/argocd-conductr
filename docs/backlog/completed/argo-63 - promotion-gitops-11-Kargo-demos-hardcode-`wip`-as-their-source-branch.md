---
id: ARGO-63
title: 'promotion-gitops 11: Kargo demos hardcode `wip` as their source branch'
status: done
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:17Z'
field_updated_at:
  content: '2027-01-01T12:12:17.502Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 63000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: done
  - at: '2027-01-01T12:12:17Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** `tools/kargo-promo-demo.sh` and `tools/kargo-cluster-demo.sh`
work with the branch the checkout tracks, the way `tools/gitops-push` does,
instead of a hardcoded `source_branch=wip`.

Seen on 2026-12-21 when the demos ran from `main`, with the Hub on its Gitea.
They worked: on Gitea they push through `make gitea-push`, which pushes the
current branch. The only symptom was the final log line, "promoted wip -> …".
On GitHub, though (`tools/gitea active` false), `push_source` runs
`git push origin wip`. A demo run from `main` would therefore push its
version-bump commit to `wip`, while the Warehouses, set up from `main`,
watch `main`. The comments in both scripts and in
`assets/kargo/manifest-kargo.yaml` also say "wip".

Read the tracked branch the way `tools/gitops-push` does
(`.spec.source.targetRevision` of `envs/kind-helm/app-root.yaml`), or from
the Warehouse's subscription. Once Ticket 10 lands, that pin is gone, so
the demo should take it from the Warehouse or the cluster.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Neither demo script names `wip`. On GitHub, a run from `main` pushes to `main`, and a run from `wip` pushes to `wip`.
- [x] #2 Log lines and comments name the actual branch, or none.
- [x] #3 Live on the Hub (Main checkout): `make kargo-demo` and `make kargo-cluster-demo` still pass on Gitea.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:17Z

---

2026-12-21: Both demos read the branch from their Warehouse on the Hub
(`.spec.subscriptions[0].git.branch`, which `make kargo-setup` applied from
the checkout), so they keep working once Ticket 10 drops the envs pin. They
refuse to run when the checkout is on another branch: the bump commit must
land on the watched branch to become Freight, on Gitea (`make gitea-push`
pushes the current branch) as on GitHub. Checked live: from a scratch branch
`make kargo-demo` stops with "Warehouse 'orders' watches 'wip' but the
checkout is on 'scratch-11'".
Both demos then passed live on the Hub's Gitea from `wip`: `make kargo-demo`
(APP_VERSION 11, "promoted wip -> test -> prod") and
`make kargo-cluster-demo` (12, wip -> cluster-test -> cluster-prod).

---
<!-- COMMENTS:END -->
