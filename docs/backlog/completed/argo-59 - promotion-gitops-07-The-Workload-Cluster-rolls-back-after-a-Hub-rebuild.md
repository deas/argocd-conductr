---
id: ARGO-59
title: 'promotion-gitops 07: The Workload Cluster rolls back after a Hub rebuild'
status: done
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:16Z'
field_updated_at:
  content: '2027-01-01T12:12:16.994Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 59000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: done
  - at: '2027-01-01T12:12:16Z'
    checked: {ac: [1, 2]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** after a Hub rebuild on its in-cluster Gitea, the Workload
Cluster keeps running what was last promoted to `cluster-prod`, or the docs
say plainly that it does not and how to bring it forward.

Kargo writes `rendered` and `stage/*` to the git server the Hub reads. On
Gitea those branches live only on the Hub: a rebuild starts Gitea empty, and
`make gitea-push` seeds the missing ones from GitHub, whose copies are as old
as the last time anyone promoted on GitHub. Seen on 2026-12-20: after a Hub
rebuild the Workload Cluster went from `orders` APP_VERSION 7 back to 4
(GitHub's `stage/cluster-prod` from July), until the next
`make kargo-cluster-demo`.

Options, for a human to pick:

1. Accept it: Gitea is the fast, throwaway loop. Document that a Hub rebuild
   resets `rendered` and `stage/*` to GitHub's copies, and that a promotion
   brings them forward. (Recommended: Kargo's branches stay off GitHub.)
2. Copy the Kargo branches back to GitHub (on `gitea-push`, or before
   `cluster-down`): they survive a rebuild, but every promotion then also
   pushes to GitHub, which needs push rights and a human's OK.
3. Seed `stage/*` from the tracked branch's current tree instead of
   GitHub's copies: no rollback to old content, but a fresh Hub then serves
   unpromoted changes on `cluster-prod`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The chosen behaviour is documented in the README (Choosing the Hub's git server) and docs/kargo-promotion.md.
- [x] #2 A Hub rebuild with the Workload Cluster up shows that behaviour live.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:16Z

---

2026-12-20 — Decided: option 1, accept it. Documented in the README
(Choosing the Hub's git server) and docs/kargo-promotion.md (Running it).
Seen live the same day: after the networking 03 rebuild, the workload
cluster ran APP_VERSION 4 from GitHub's `stage/cluster-prod`.

2026-12-23 — ADR 0002 decision 8 replaces the accepted behaviour: a missing
Gate starts at that Git Server's `main`, nothing is seeded from GitHub, and
a Hub rebuild resets promotion state. After a rebuild the Workload Cluster
runs the pushed `main` until the first promotion (Ticket 17).

---
<!-- COMMENTS:END -->
