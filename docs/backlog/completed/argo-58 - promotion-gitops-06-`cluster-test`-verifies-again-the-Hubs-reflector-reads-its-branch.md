---
id: ARGO-58
title: >-
  promotion-gitops 06: `cluster-test` verifies again: the Hub's reflector reads
  its branch
status: done
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:16Z'
field_updated_at:
  content: '2027-01-01T12:12:16.874Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 58000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: done
  - at: '2027-01-01T12:12:16Z'
    checked: {ac: [1, 2]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** Kargo's `cluster` pipeline verifies Freight in
`cluster-test` again, so it can be promoted to the workload cluster.

With the Gate suspended, `promote-cluster-test` waited for `gateway-api`
and `reflector` to sync to `stage/cluster-test`, which they no longer read:
the promotion never finished, and `cluster-prod` never got verified Freight.
Agreed with the human on 2026-12-20: gate one small Hub app again.

- On kind-helm and kind-olm, `reflector` reads `stage/cluster-test`; every
  other Hub app keeps reading `wip`. vind keeps `wip` (no Kargo there).
- `promote-cluster-test` waits for `reflector` only.
- A Hub on Gitea gets `stage/*` copied from GitHub on its first push, like
  `rendered`, so `reflector` has its branch before any promotion.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A fresh Hub (Gitea, the default) comes up Baseline-green before `make kargo-setup`.
- [x] #2 After `make kargo-setup`, a `cluster-test` promotion succeeds and its Freight is verified in `cluster-test`.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:16Z

---

2026-12-20 — Built; checked live on the Hub (on its Gitea): `reflector` moved
to `stage/cluster-test`, Synced/Healthy. A `cluster-test` promotion with the
new task succeeded, and its Freight was verified in `cluster-test` (stage
Healthy). Earlier promotions with the old task had timed out waiting for
`gateway-api`. Still open: the fresh-Hub Baseline before `make kargo-setup`,
to be checked with the rebuild for `git-server` 03.

2026-12-20 — Fresh Hub check: `make cluster-down` + `make cluster-up`
(Gitea) seeded `rendered` and both `stage/*` branches on Gitea; `reflector`
came up on `stage/cluster-test`, Synced/Healthy, before `make kargo-setup`.
The first Baseline run timed out on `gateway-api` only, because the shared
cloud-provider-kind helper missed the re-created cluster (networking 03,
unrelated); after restarting it, `make test` passed. The end-to-end
`make kargo-cluster-demo` passed with `git-server` 03.

---
<!-- COMMENTS:END -->
