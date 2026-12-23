# 18 — Clean up GitHub's machine-owned branches

Status: ready-for-human — it deletes and force-pushes branches on GitHub
Blocked by: 17

**Why:** ADR 0002, decisions 3, 4 and 6. GitHub still holds three branches
of the old pipelines: `rendered` (Rendered Configs), `stage/cluster-test`
(the Hub's old Gate) and `stage/cluster-prod`, whose history is copies of
`apps/` and shares nothing with `main`. Nothing writes them while the Hub
reads its Gitea.

**What:**

- [ ] GitHub's `main` holds Ticket 17 (the Release was pushed).
- [ ] `origin/rendered` and `origin/stage/cluster-test` are deleted.
- [ ] `origin/stage/cluster-prod` is a commit of `main` (a force push,
      once): `git merge-base --is-ancestor origin/stage/cluster-prod
      origin/main` succeeds.
- [ ] A Workload Cluster brought up with `GIT_SERVER=github` boots from it.

## Comments

2026-12-23: Written from the grilling session that led to ADR 0002.
