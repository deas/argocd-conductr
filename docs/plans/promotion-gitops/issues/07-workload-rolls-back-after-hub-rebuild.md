# 07 — The Workload Cluster rolls back after a Hub rebuild

Status: done
Blocked by: none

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

- [x] The chosen behaviour is documented in the README (Choosing the Hub's
      git server) and docs/kargo-promotion.md.
- [x] A Hub rebuild with the Workload Cluster up shows that behaviour live.

## Comments

2026-12-20 — Decided: option 1, accept it. Documented in the README
(Choosing the Hub's git server) and docs/kargo-promotion.md (Running it).
Seen live the same day: after the networking 03 rebuild, the workload
cluster ran APP_VERSION 4 from GitHub's `stage/cluster-prod`.

2026-12-23 — ADR 0002 decision 8 replaces the accepted behaviour: a missing
Gate starts at that Git Server's `main`, nothing is seeded from GitHub, and
a Hub rebuild resets promotion state. After a rebuild the Workload Cluster
runs the pushed `main` until the first promotion (Ticket 17).
