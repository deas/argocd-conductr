# 06 — `cluster-test` verifies again: the Hub's reflector reads its branch

Status: claimed @claude
Blocked by: none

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

- [ ] A fresh Hub (Gitea, the default) comes up Baseline-green before
      `make kargo-setup`.
- [ ] After `make kargo-setup`, a `cluster-test` promotion succeeds and its
      Freight is verified in `cluster-test`.

## Comments

2026-12-20 — Built; checked live on the Hub (on its Gitea): `reflector` moved
to `stage/cluster-test`, Synced/Healthy. A `cluster-test` promotion with the
new task succeeded, and its Freight was verified in `cluster-test` (stage
Healthy). Earlier promotions with the old task had timed out waiting for
`gateway-api`. Still open: the fresh-Hub Baseline before `make kargo-setup`,
to be checked with the rebuild for `git-server` 03.
