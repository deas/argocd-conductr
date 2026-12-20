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
