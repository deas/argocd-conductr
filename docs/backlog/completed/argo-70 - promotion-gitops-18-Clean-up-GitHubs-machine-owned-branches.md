---
id: ARGO-70
title: 'promotion-gitops 18: Clean up GitHub''s machine-owned branches'
status: done
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:18Z'
field_updated_at:
  content: '2027-01-01T12:12:18.424Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 70000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: done
  - at: '2027-01-01T12:12:18Z'
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**Why:** ADR 0002, decisions 3, 4 and 6. GitHub still holds three branches
of the old pipelines: `rendered` (Rendered Configs), `stage/cluster-test`
(the Hub's old Gate) and `stage/cluster-prod`, whose history is copies of
`apps/` and shares nothing with `main`. Nothing writes them while the Hub
reads its Gitea.

**What:**
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 GitHub's `main` holds Ticket 17 (the Release was pushed).
- [x] #2 `origin/rendered` and `origin/stage/cluster-test` are deleted.
- [x] #3 `origin/stage/cluster-prod` is a commit of `main` (a force push, once): `git merge-base --is-ancestor origin/stage/cluster-prod origin/main` succeeds.
- [x] #4 A Workload Cluster brought up with `GIT_SERVER=github` boots from it.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:18Z

---

2026-12-23: Written from the grilling session that led to ADR 0002.

2026-12-24: the human pushed `main` (`a7364a5`), deleted `rendered` and
`stage/cluster-test` on GitHub and force-pushed `stage/cluster-prod` to
`a7364a5`; `git ls-remote` shows only `main`, `stage/cluster-prod` (both
`a7364a5`) and `wip`. Left: boot a Workload Cluster with `GIT_SERVER=github`,
which rebuilds the running one.

2026-12-24: `make cluster-down CLUSTER=workload`, then `make
cluster-workload-up GIT_SERVER=github` and `make kargo-connect`: root,
argo-cd, argo-rollouts, orders and kargo-shard Synced/Healthy, every git
source `https://github.com/deas/argocd-conductr.git` at `stage/cluster-prod`
= `a7364a5`. The Hub still reads its Gitea, so `cluster-prod` promotions
move Gitea's Gate, not this cluster's, until it is brought up on Gitea again.

---
<!-- COMMENTS:END -->
